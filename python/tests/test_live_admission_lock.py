import threading
from concurrent.futures import ThreadPoolExecutor
import pytest
import plotengine.live as module
from test_live_ordering import chart,command,ack


def gate_serializer(monkeypatch):
    original=module.dumps;entered=threading.Event();release=threading.Event()
    def gated(value,**kw):
        if isinstance(value,list) and value and isinstance(value[0],dict) and value[0].get('option',{}).get('title',{}).get('text')=='gated admission':
            entered.set();assert release.wait(5)
        return original(value,**kw)
    monkeypatch.setattr(module,'dumps',gated)
    return entered,release


def test_unrelated_http_ack_completes_while_admission_is_encoding(monkeypatch):
    with chart(0).serve() as live,ThreadPoolExecutor(max_workers=2) as pool:
        with pytest.raises(TimeoutError):live._patch_native({'title':{'text':'first'}},timeout=0)
        first=command(live);entered,release=gate_serializer(monkeypatch)
        pending=pool.submit(live._patch_native,{'title':{'text':'gated admission'}},timeout=0)
        assert entered.wait(2)
        received=pool.submit(ack,live,first)
        try:received.result(timeout=.5)
        finally:release.set()
        with pytest.raises(TimeoutError):pending.result(timeout=2)
        assert live.receipt(first['sequence'])['ok']
        second=command(live);ack(live,second)
        assert second['sequence']==first['sequence']+1


def test_following_admission_cannot_overtake_encoding_command(monkeypatch):
    with chart(0).serve() as live,ThreadPoolExecutor(max_workers=2) as pool:
        entered,release=gate_serializer(monkeypatch)
        first=pool.submit(live._patch_native,{'title':{'text':'gated admission'}},timeout=0)
        assert entered.wait(2)
        second=pool.submit(live._patch_native,{'title':{'text':'second'}},timeout=1)
        try:assert not second.done()
        finally:release.set()
        for f in (first,second):
            with pytest.raises(TimeoutError):f.result(timeout=2)
        a,b=command(live),command(live)
        assert [a['option']['title']['text'],b['option']['title']['text']]==['gated admission','second']
        assert [a['sequence'],b['sequence']]==[1,2]


def test_close_during_encoding_does_not_admit_command(monkeypatch):
    with chart(0).serve() as live,ThreadPoolExecutor(max_workers=2) as pool:
        entered,release=gate_serializer(monkeypatch)
        pending=pool.submit(live._patch_native,{'title':{'text':'gated admission'}},timeout=0)
        assert entered.wait(2)
        closed=pool.submit(live.close)
        try:closed.result(timeout=1)
        finally:release.set()
        with pytest.raises(RuntimeError,match='VI_CLOSED'):pending.result(timeout=2)
        assert live._sequence==0 and not live._inflight and not live._waiters and not live._template_pending
