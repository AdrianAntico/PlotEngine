# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
import json
import threading
import time
from urllib.request import Request, urlopen
from urllib.error import HTTPError

import pytest



def post(live, payload):
    request = Request(live.url + "event", data=json.dumps(payload).encode(), headers={"Content-Type": "application/json"})
    try:
        with urlopen(request, timeout=3) as result:
            return result.status
    except HTTPError as error:
        return error.code


def test_event_callbacks_have_bounded_workers_backpressure_and_recovery():
    release = threading.Event()
    started = threading.Event()
    active = 0
    maximum = 0
    finished = []
    lock = threading.Lock()
    def callback(event):
        nonlocal active, maximum
        with lock:
            active += 1
            maximum = max(maximum, active)
            started.set()
        release.wait(5)
        with lock:
            active -= 1
            finished.append(event["number"])
    with _engine_Chart({"series": []}).serve() as live:
        live.on("click", callback)
        try:
            codes = [post(live, {"event": "click", "number": n}) for n in range(80)]
            assert started.wait(1)
            assert 429 in codes
            assert maximum <= 2
            assert len(live._event_threads) == 2
            assert live._event_queue.qsize() <= 64
            assert any("VI_EVENT_QUEUE" in e for e in live.callback_errors)
        finally:
            release.set()
        deadline = time.monotonic() + 3
        while len(finished) < codes.count(200) and time.monotonic() < deadline:
            time.sleep(.005)
        assert len(finished) == codes.count(200)
        assert len(finished) == len(set(finished))
        assert post(live, {"event": "click", "number": 100}) == 200
    assert live._event_queue.empty()


def test_callback_errors_do_not_kill_delivery_and_close_drops_queued_work():
    release = threading.Event()
    entered = threading.Event()
    finished = []
    def fail(_):
        raise ValueError("visible callback failure")
    def blocked(data):
        entered.set()
        release.wait(5)
        finished.append(data["number"])
    live = _engine_Chart({"series": []}).serve()
    live.on("click", fail).on("click", blocked)
    try:
        assert post(live, {"event": "click", "number": 1}) == 200
        assert entered.wait(1)
        assert any("visible callback failure" in e for e in live.callback_errors)
        for n in range(2, 12):
            assert post(live, {"event": "click", "number": n}) == 200
        start = time.monotonic()
        live.close()
        assert time.monotonic() - start < 2
        assert live._event_queue.empty()
        with pytest.raises(RuntimeError, match="VI_CLOSED"):
            live.on("click", blocked)
    finally:
        release.set()
        live.close()
    for worker in live._event_threads:
        worker.join(timeout=1)
        assert not worker.is_alive()
    assert len(finished) <= 2


def test_event_payload_limit_does_not_affect_normal_event():
    with _engine_Chart({"series": []}).serve() as live:
        assert post(live, {"event": "click", "data": "x" * (1024 * 1024)}) == 413
        assert post(live, {"event": "click", "data": "small"}) == 200
