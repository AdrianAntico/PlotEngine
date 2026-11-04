from concurrent.futures import ThreadPoolExecutor, TimeoutError as FutureTimeout
import pytest
from test_live_ordering import chart, command, ack
from test_live_admission_lock import gate_serializer


@pytest.mark.parametrize('timeout', [0, 0.02])
def test_busy_admission_refuses_before_holder_releases(timeout):
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        live._admission.acquire()
        pending = pool.submit(live._replace_chart, chart(1), timeout=timeout)
        try:
            # The result must be available while the admission holder is still
            # blocked, not merely after its command eventually finishes.
            try:
                error = pending.exception(timeout=0.5)
            except FutureTimeout:
                pytest.fail('call exceeded admission timeout while mutex remained held')
            assert isinstance(error, TimeoutError)
            assert 'VI_ADMISSION_TIMEOUT' in str(error)
            assert 'not queued' in str(error)
            assert live._sequence == 0 and live._commands.empty()
            assert not live._waiters and not live._inflight
            assert not live._template_pending and not live._expired
        finally:
            live._admission.release()
            pending.exception(timeout=2)
        # Refusal releases no foreign lock and consumes no command identity.
        with pytest.raises(TimeoutError, match='browser may apply it later'):
            live._patch_native({'title': {'text': 'recovery'}}, timeout=0)
        accepted = command(live)
        assert accepted['sequence'] == 1
        ack(live, accepted)
        assert live.receipt(1)['late']


def test_available_zero_timeout_still_enqueues():
    with chart(0).serve() as live:
        with pytest.raises(TimeoutError, match='VI_TIMEOUT: request 1 unacknowledged'):
            live._patch_native({'title': {'text': 'immediate'}}, timeout=0)
        accepted = command(live)
        assert accepted['option']['title']['text'] == 'immediate'
        ack(live, accepted)
        assert live.receipt(1)['late']


def test_expired_positive_budget_during_encoding_is_not_admitted(monkeypatch):
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        entered, release = gate_serializer(monkeypatch)
        pending = pool.submit(live._patch_native, {'title': {'text': 'gated admission'}}, timeout=0.02)
        assert entered.wait(2)
        try:
            # Serialization is synchronous and cannot be interrupted; expire
            # the budget before allowing it to finish.
            import time
            time.sleep(0.05)
        finally:
            release.set()
        with pytest.raises(TimeoutError, match='VI_ADMISSION_TIMEOUT.*not queued'):
            pending.result(timeout=2)
        assert live._sequence == 0 and live._commands.empty()
        assert not live._inflight and not live._waiters and not live._expired


def test_serialization_failure_releases_admission_lock():
    with chart(0).serve() as live:
        with pytest.raises((TypeError, ValueError)):
            live._patch_native({'unsupported': object()}, timeout=1)
        with pytest.raises(TimeoutError, match='browser may apply it later'):
            live._patch_native({'title': {'text': 'after failure'}}, timeout=0)
        assert command(live)['sequence'] == 1
