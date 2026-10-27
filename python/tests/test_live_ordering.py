import json
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from urllib.request import Request, urlopen

import polars as pl
import pytest
import visualization_intelligence as vi


def chart(value):
    return vi.Bars(pl.DataFrame({"x": ["A"], "y": [value]}), "x", "y", native={"animation": False})


def command(live):
    with urlopen(live.url + "events", timeout=3) as response:
        return json.load(response)[0]


def ack(live, cmd, *, ok=True):
    state = {"chart_id": "stable-engine", "revision": cmd["sequence"], "status": "applied"}
    payload = {"sequence": cmd["sequence"], "ok": ok, "state": state, "error": None if ok else "deliberate refusal"}
    with urlopen(Request(live.url + "ack", data=json.dumps(payload).encode(), headers={"Content-Type": "application/json"}), timeout=3) as response:
        assert response.status == 200
    return state


@pytest.mark.parametrize("kind", ["chart", "many"])
def test_return_order_cannot_roll_back_applied_template(kind):
    initial, older, newest = chart(0), chart(1), chart(2)
    with initial.serve() as live, ThreadPoolExecutor(max_workers=2) as pool:
        original = live._send
        received = threading.Event()
        release = threading.Event()
        def delayed(op, **kwargs):
            state = original(op, **kwargs)
            if state["revision"] == 1:
                received.set()
                assert release.wait(3)
            return state
        live._send = delayed
        call = (lambda c: live.update(c)) if kind == "chart" else (lambda c: live.update_many({0: c}))
        first = pool.submit(call, older)
        a = command(live)
        first_state = ack(live, a)
        assert received.wait(2)
        second = pool.submit(call, newest)
        b = command(live)
        second_state = ack(live, b)
        assert second.result(timeout=2) == second_state
        release.set()
        assert first.result(timeout=2) == first_state
        assert live._templates[0] is newest
        assert live.receipt(a["sequence"])["state"] == first_state
        assert live.receipt(b["sequence"])["state"] == second_state


def test_late_success_syncs_context_without_changing_timeout_result():
    newest = chart(9)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        pending = pool.submit(live.update, newest, timeout=.05)
        cmd = command(live)
        with pytest.raises(TimeoutError, match="VI_TIMEOUT"):
            pending.result(timeout=2)
        assert live._templates[0] is not newest
        state = ack(live, cmd)
        assert live._templates[0] is newest
        receipt = live.receipt(cmd["sequence"])
        assert receipt["late"] is True and receipt["state"] == state


def test_delayed_data_patch_invalidation_cannot_erase_newer_update():
    newest = chart(9)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=2) as pool:
        original = live._send
        received, release = threading.Event(), threading.Event()
        def delayed(op, **kwargs):
            state = original(op, **kwargs)
            if op == "patch":
                received.set()
                assert release.wait(3)
            return state
        live._send = delayed
        first = pool.submit(live.patch, {"series": []})
        a = command(live)
        ack(live, a)
        assert received.wait(2)
        second = pool.submit(live.update, newest)
        b = command(live)
        ack(live, b)
        second.result(timeout=2)
        release.set()
        first.result(timeout=2)
        assert live._templates[0] is newest


def test_ack_order_cannot_revert_a_newer_sequence():
    older, newest = chart(1), chart(2)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=2) as pool:
        first = pool.submit(live.update, older)
        a = command(live)
        second = pool.submit(live.update, newest)
        b = command(live)
        ack(live, b)
        second.result(timeout=2)
        ack(live, a)
        first.result(timeout=2)
        assert live._templates[0] is newest


def test_pending_template_retention_is_bounded_and_private():
    with chart(0).serve() as live:
        for _ in range(256):
            with pytest.raises(TimeoutError):
                live.update(chart(1), timeout=0)
        assert len(live._template_pending) == 256
        with pytest.raises(RuntimeError, match="VI_QUEUE"):
            live.update(chart(2), timeout=0)
        first = command(live)
        assert "_retain" not in first and "_expected" not in first
    assert not live._template_pending and not live._template_versions


def test_style_prepared_before_a_replacement_does_not_claim_old_data_context():
    initial, newest = chart(0), chart(9)
    prepared, release = threading.Event(), threading.Event()
    customize = initial.customize
    def delayed(**settings):
        result = customize(**settings)
        prepared.set()
        assert release.wait(3)
        return result
    initial.customize = delayed
    with initial.serve() as live, ThreadPoolExecutor(max_workers=2) as pool:
        style = pool.submit(live.customize, title="New title")
        assert prepared.wait(2)
        replacement = pool.submit(live.update, newest)
        a = command(live)
        ack(live, a)
        replacement.result(timeout=2)
        release.set()
        b = command(live)
        ack(live, b)
        style.result(timeout=2)
        assert live._templates[0] is None
        with pytest.raises(vi.VIError, match="VI_LIVE_STYLE"):
            live.customize(title="Do not reconstruct stale data")
