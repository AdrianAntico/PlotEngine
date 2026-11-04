import pytest
from test_live_ordering import chart, command, ack


@pytest.mark.parametrize("ok", [True, False])
def test_old_unacknowledged_timeout_remains_late_after_other_timeouts_complete(ok):
    with chart(0).serve() as live:
        with pytest.raises(TimeoutError):
            live._replace_chart(chart(5), timeout=0)
        oldest = command(live)
        for _ in range(260):
            with pytest.raises(TimeoutError):
                live.state(timeout=0)
            ack(live, command(live))
            assert len(live._expired) == 1
        assert len(live._inflight) == 1
        ack(live, oldest, ok=ok)
        assert live.receipt(oldest["sequence"])["late"] is True
        assert not live._expired
        assert not live._inflight
