# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine._data import VIError as _engine_VIError
import json
from concurrent.futures import ThreadPoolExecutor
from urllib.request import Request, urlopen

import pytest

from test_live_ordering import chart, command


def deliver(live, cmd, state):
    with urlopen(Request(live.url + "ack", data=json.dumps(dict(sequence=cmd["sequence"],ok=True,state=state)).encode(), headers={"Content-Type":"application/json"}), timeout=3) as response:
        assert response.status == 200


@pytest.mark.parametrize("status,stage,recovery", [("failed","not_applied",True),("refused","not_applied",False),("disposed","not_applied",False),("unmounted","not_applied",False),("applied","render_finished",True),("failed","render_finished",True)])
def test_paint_wait_reports_known_failure_not_timeout_or_stale_success(status,stage,recovery):
    receipt = dict(chart_id="same-engine",revision=1)
    state = dict(receipt,status=status,stage=stage,recovery_required=recovery,error="original renderer failure")
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        waiting = pool.submit(live.wait_painted, receipt, timeout=.1)
        cmd = command(live)
        deliver(live,cmd,state)
        with pytest.raises(_engine_VIError,match="VI_BROWSER: original renderer failure"):
            waiting.result(timeout=2)
        assert live._sequence == 1  # Do not poll a known terminal failure.


def test_paint_wait_keeps_supersession_distinct_from_current_failure():
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        waiting=pool.submit(live.wait_painted,dict(chart_id="old-engine",revision=1))
        cmd=command(live)
        deliver(live,cmd,dict(chart_id="new-engine",revision=2,status="failed",stage="not_applied",recovery_required=True))
        with pytest.raises(_engine_VIError,match="VI_SUPERSEDED"):
            waiting.result(timeout=2)


def test_paint_wait_still_returns_healthy_finished_target():
    state=dict(chart_id="same-engine",revision=1,status="applied",stage="render_finished",recovery_required=False)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        waiting=pool.submit(live.wait_painted,dict(chart_id="same-engine",revision=1))
        deliver(live,command(live),state)
        assert waiting.result(timeout=2)==state
