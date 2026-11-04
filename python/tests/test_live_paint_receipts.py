# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine._data import VIError as _engine_VIError
import pytest

from test_live_ordering import chart


def finished(index, revision=1):
    return dict(index=index,chart_id=f'engine-{index}',revision=revision,status='applied',stage='render_finished')


def test_nonzero_receipt_selects_its_output(monkeypatch):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        calls=[]
        def state(**kw):
            calls.append(kw['index']);return finished(kw['index'])
        monkeypatch.setattr(live,'state',state)
        assert live.wait_painted(finished(1))==finished(1)
        assert calls==[1]


def test_batch_receipt_waits_all_in_requested_order(monkeypatch):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        calls=[]
        def state(**kw):
            calls.append(kw['index']);return finished(kw['index'])
        monkeypatch.setattr(live,'state',state)
        outputs=[dict(index=i,state=finished(i)) for i in (1,0)]
        receipt=dict(finished(1),outputs=outputs)
        assert live.wait_painted(receipt)==receipt
        assert calls==[1,0]


def test_explicit_batch_index_selects_corresponding_receipt(monkeypatch):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        monkeypatch.setattr(live,'state',lambda **kw:finished(kw['index']))
        receipt=dict(finished(1),outputs=[dict(index=i,state=finished(i)) for i in (1,0)])
        assert live.wait_painted(receipt,index=0)==finished(0)


def test_batch_uses_shared_deadline_and_visits_unpainted_targets(monkeypatch):
    import time
    with _engine_Display(chart(0),chart(0)).serve() as live:
        calls=[]
        def state(**kw):
            calls.append(kw)
            time.sleep(min(.015,kw['timeout']))
            return dict(finished(kw['index']),stage='model_applied')
        monkeypatch.setattr(live,'state',state)
        receipt=dict(finished(1),outputs=[dict(index=i,state=finished(i)) for i in (1,0)])
        start=time.monotonic()
        with pytest.raises(TimeoutError,match='VI_TIMEOUT'):
            live.wait_painted(receipt,timeout=.06)
        assert time.monotonic()-start<.15
        assert {c['index'] for c in calls}=={0,1}
        assert calls[-1]['timeout']<calls[0]['timeout']


@pytest.mark.parametrize('changed', ['revision','failure'])
def test_batch_later_output_failure_is_not_hidden(monkeypatch,changed):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        def state(**kw):
            s=finished(kw['index'])
            if kw['index']==0:
                s.update(revision=2) if changed=='revision' else s.update(status='failed',error='paint failed')
            return s
        monkeypatch.setattr(live,'state',state)
        receipt=dict(finished(1),outputs=[dict(index=i,state=finished(i)) for i in (1,0)])
        with pytest.raises(_engine_VIError,match='VI_SUPERSEDED' if changed=='revision' else 'VI_BROWSER: paint failed'):
            live.wait_painted(receipt)


@pytest.mark.parametrize('explicit', [None,1])
def test_legacy_single_receipt_and_explicit_override(monkeypatch,explicit):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        target=0 if explicit is None else explicit
        receipt=finished(target);receipt.pop('index')
        monkeypatch.setattr(live,'state',lambda **kw:finished(kw['index']))
        assert live.wait_painted(receipt,index=explicit)==finished(target)


def test_finished_batch_output_not_repolled_while_other_paints(monkeypatch):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        calls=[]
        def state(**kw):
            i=kw['index'];calls.append(i)
            return dict(finished(i),stage='model_applied') if i==0 and calls.count(0)==1 else finished(i)
        monkeypatch.setattr(live,'state',state)
        receipt=dict(finished(1),outputs=[dict(index=i,state=finished(i)) for i in (1,0)])
        result=live.wait_painted(receipt)
        assert calls==[1,0,0]
        assert all(o['state']['stage']=='render_finished' for o in result['outputs'])


@pytest.mark.parametrize('index', [True,'1',2])
def test_explicit_invalid_batch_target_refused_without_state(monkeypatch,index):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        monkeypatch.setattr(live,'state',lambda **kw:pytest.fail('invalid target enqueued'))
        receipt=dict(finished(1),outputs=[dict(index=1,state=finished(1))])
        with pytest.raises(_engine_VIError,match='VI_INDEX'):live.wait_painted(receipt,index=index)
