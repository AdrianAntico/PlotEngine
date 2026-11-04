# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine._data import VIError as _engine_VIError
import threading
from concurrent.futures import ThreadPoolExecutor

import pytest

from test_live_ordering import chart, command, ack


@pytest.mark.parametrize("ok", [True, False])
def test_history_eviction_cannot_erase_active_call_completion(ok):
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=2) as pool:
        parked, release = threading.Event(), threading.Event()
        victim_thread = []
        original_wait = live._cv.wait
        def wait(timeout=None):
            result = original_wait(timeout)
            if threading.get_ident() in victim_thread and not parked.is_set():
                # Model a caller descheduled after notification while allowing
                # real HTTP ACK handlers and other callers to keep running.
                lock_state = live._cv._release_save()
                try:
                    parked.set()
                    assert release.wait(8)
                finally:
                    live._cv._acquire_restore(lock_state)
            return result
        live._cv.wait = wait
        def victim():
            victim_thread.append(threading.get_ident())
            return live._replace_chart(chart(1), timeout=4)
        first = pool.submit(victim)
        cmd = command(live)
        ack(live, cmd, ok=ok)
        assert parked.wait(2)
        try:
            for _ in range(257):
                other = pool.submit(live.state)
                ack(live, command(live))
                assert other.result(timeout=2)["status"] == "applied"
            assert len(live._acks) == 256
            assert live.receipt(cmd["sequence"]) is None
            ack(live, cmd, ok=not ok)  # Retry after public-history eviction.
        finally:
            release.set()
        if ok:
            assert first.result(timeout=2)["revision"] == cmd["sequence"]
        else:
            with pytest.raises(_engine_VIError, match="VI_BROWSER: deliberate refusal"):
                first.result(timeout=2)
        assert not live._inflight
        assert not live._template_pending
        assert not live._waiters


def test_timeout_and_close_release_active_waiter_slots():
    with chart(0).serve() as live:
        with pytest.raises(TimeoutError):
            live.state(timeout=0)
        assert not live._waiters
        assert len(live._inflight) == 1
        ack(live, command(live))
        assert not live._inflight
    assert not live._waiters and not live._inflight


def test_close_wakes_uncompleted_caller_and_discards_waiter_slot():
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        future = pool.submit(live.state)
        command(live)
        assert len(live._waiters) == 1
        live.close()
        with pytest.raises(RuntimeError, match="VI_CLOSED"):
            future.result(timeout=2)
        assert not live._waiters and not live._inflight


def test_completed_but_parked_caller_still_counts_toward_capacity():
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        parked, release = threading.Event(), threading.Event()
        original_wait = live._cv.wait
        def wait(timeout=None):
            result = original_wait(timeout)
            lock_state = live._cv._release_save()
            try:
                parked.set()
                assert release.wait(8)
            finally:
                live._cv._acquire_restore(lock_state)
            return result
        live._cv.wait = wait
        future = pool.submit(live.state)
        ack(live, command(live))
        assert parked.wait(2)
        try:
            for _ in range(255):
                with pytest.raises(TimeoutError):
                    live.state(timeout=0)
                command(live)
            assert len(live._waiters) == 1 and len(live._inflight) == 255
            with pytest.raises(RuntimeError, match="VI_QUEUE"):
                live.state(timeout=0)
        finally:
            release.set()
        assert future.result(timeout=2)["status"] == "applied"
        assert not live._waiters
        with pytest.raises(TimeoutError):
            live.state(timeout=0)
        assert len(live._inflight) == 256
