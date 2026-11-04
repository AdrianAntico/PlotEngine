# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine._data import VIError as _engine_VIError
import json
from concurrent.futures import ThreadPoolExecutor
from urllib.request import Request, urlopen
from urllib.error import HTTPError

import pytest

from test_live_ordering import chart, command, ack


def post(live, payload):
    try:
        with urlopen(Request(live.url + "ack", data=json.dumps(payload).encode(), headers={"Content-Type": "application/json"}), timeout=3) as response:
            return response.status
    except HTTPError as error:
        return error.code


def test_returned_state_cannot_mutate_completion_receipt():
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live._replace_chart, chart(1))
        cmd = command(live)
        original = ack(live, cmd)
        returned = future.result(timeout=2)
        returned["revision"] = -999
        returned["extra"] = {"corrupt": True}
        assert live.receipt(cmd["sequence"])["state"] == original


def test_first_completion_is_authoritative_even_after_contradictory_duplicate():
    newest = chart(1)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live._replace_chart, newest)
        cmd = command(live)
        ack(live, cmd)
        future.result(timeout=2)
        original = live.receipt(cmd["sequence"])
        assert post(live, {"sequence": cmd["sequence"], "ok": False, "error": "duplicate contradiction"}) == 200
        assert live.receipt(cmd["sequence"]) == original
        assert live._templates[0] is newest


@pytest.mark.parametrize("payload", [{"sequence": True, "ok": True, "state": {}}, {"sequence": 1, "ok": "yes", "state": {}}, {"sequence": 1, "ok": True}])
def test_malformed_completion_refused_then_valid_completion_recovers(payload):
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live._replace_chart, chart(1))
        cmd = command(live)
        assert post(live, payload) == 400
        assert live.receipt(cmd["sequence"]) is None
        ack(live, cmd)
        assert future.result(timeout=2)["status"] == "applied"


def test_failed_many_invalidates_uncertain_context_then_known_update_recovers():
    with _engine_Display(chart(0), chart(0)).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live._replace_many, {0: chart(1), 1: chart(2)})
        cmd = command(live)
        ack(live, cmd, ok=False)
        with pytest.raises(_engine_VIError, match="VI_BROWSER"):
            future.result(timeout=2)
        for index in (0, 1):
            with pytest.raises(_engine_VIError, match="VI_LIVE_STYLE"):
                live._customize(index=index, title="unsafe")
        newest = chart(9)
        recovery = pool.submit(live._replace_chart, newest, index=0)
        ack(live, command(live))
        recovery.result(timeout=2)
        assert live._templates[0] is newest
        assert live._templates[1] is None


def test_older_failure_cannot_invalidate_newer_successful_context():
    newest = chart(2)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=2) as pool:
        first = pool.submit(live._replace_chart, chart(1))
        a = command(live)
        second = pool.submit(live._replace_chart, newest)
        b = command(live)
        ack(live, b)
        second.result(timeout=2)
        ack(live, a, ok=False)
        with pytest.raises(_engine_VIError):
            first.result(timeout=2)
        assert live._templates[0] is newest


def test_failed_completion_cannot_be_rewritten_as_success():
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live._replace_chart, chart(1))
        cmd = command(live)
        ack(live, cmd, ok=False)
        with pytest.raises(_engine_VIError):
            future.result(timeout=2)
        original = live.receipt(cmd["sequence"])
        ack(live, cmd, ok=True)
        assert live.receipt(cmd["sequence"]) == original
        assert live._templates[0] is None


def test_unacknowledged_reads_are_bounded_and_unsent_sequence_is_refused():
    with chart(0).serve() as live:
        for _ in range(256):
            with pytest.raises(TimeoutError):
                live.state(timeout=0)
            command(live)
        with pytest.raises(RuntimeError, match="VI_QUEUE"):
            live.state(timeout=0)
        assert len(live._inflight) == 256
        assert post(live, {"sequence": 257, "ok": True, "state": {}}) == 400
        assert post(live, {"sequence": 1, "ok": True, "state": {}}) == 200
        with pytest.raises(TimeoutError):
            live.state(timeout=0)
        assert command(live)["sequence"] == 257
