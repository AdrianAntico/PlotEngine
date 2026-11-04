# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
from plotengine._data import VIError as _engine_VIError
import gc
import threading
import time
import weakref

import pytest

from test_live_events import post


def test_off_removes_specific_handler_by_identity_and_is_idempotent():
    seen=[];done=threading.Event()
    class Handler:
        def __init__(self,name):self.name=name
        def __eq__(self,other):raise AssertionError("must not execute callback equality")
        def __call__(self,data):seen.append(self.name);done.set()
    first,second=Handler("first"),Handler("second")
    with _engine_Chart({"series":[]}).serve() as live:
        live.on("click",first).on("click",first).on("click",second)
        assert live.off("click",first) is live
        assert live.off("click",first) is live
        assert post(live,dict(event="click"))==200
        assert done.wait(2)
        assert seen==["second"]
        assert live.off("click") is live
        assert "click" not in live._callbacks


def test_off_affects_future_admissions_and_preserves_already_accepted_work():
    release=threading.Event();cv=threading.Condition();started=[];finished=[]
    def blocked(data):
        with cv:started.append(data["number"]);cv.notify_all()
        assert release.wait(5)
        with cv:finished.append(data["number"]);cv.notify_all()
    with _engine_Chart({"series":[]}).serve() as live:
        live.on("click",blocked)
        try:
            for n in (1,2):assert post(live,dict(event="click",number=n))==200
            with cv:assert cv.wait_for(lambda:len(started)==2,timeout=2)
            assert post(live,dict(event="click",number=3))==200
            live.off("click",blocked)
            assert post(live,dict(event="click",number=4))==200
            assert live._event_queue.qsize()==1
        finally:release.set()
        with cv:assert cv.wait_for(lambda:len(finished)==3,timeout=2)
        assert sorted(finished)==[1,2,3]


def test_callback_can_remove_itself_without_deadlock():
    done=threading.Event();seen=[]
    with _engine_Chart({"series":[]}).serve() as live:
        def callback(data):
            seen.append(data);live.off("click",callback);done.set()
        live.on("click",callback)
        assert post(live,dict(event="click"))==200
        assert done.wait(2)
        assert "click" not in live._callbacks
        assert post(live,dict(event="click"))==200
        assert len(seen)==1


def test_repeated_on_off_releases_unqueued_callbacks_without_closing_chart():
    references=[]
    with _engine_Chart({"series":[]}).serve() as live:
        for _ in range(100):
            callback=lambda data:None
            references.append(weakref.ref(callback))
            live.on("click",callback).off("click",callback)
        del callback
        gc.collect()
        assert all(ref() is None for ref in references)
        assert not live._callbacks
        assert len(live._event_threads)==2


def test_off_validates_event_and_refuses_closed_session():
    with _engine_Chart({"series":[]}).serve() as live:
        with pytest.raises(_engine_VIError,match="VI_EVENT"):
            live.off("unsupported")
        live.close()
        with pytest.raises(RuntimeError,match="VI_CLOSED"):
            live.off("click")


@pytest.mark.parametrize("builtin",[False,True])
def test_off_recognizes_new_access_to_same_bound_method(builtin):
    seen=[]
    class Controller:
        def handler(self,data):seen.append(data)
    controller=Controller()
    with _engine_Chart({"series":[]}).serve() as live:
        if builtin:
            live.on("click",seen.append)
            live.off("click",seen.append)
        else:
            live.on("click",controller.handler)
            live.off("click",controller.handler)
        assert "click" not in live._callbacks


def test_completed_delivery_releases_detached_callback_before_another_event():
    with _engine_Chart({"series":[]}).serve() as live:
        def register_and_deliver():
            done=threading.Event()
            def callback(data):done.set()
            reference=weakref.ref(callback)
            live.on("click",callback)
            assert post(live,dict(event="click"))==200
            assert done.wait(2)
            live.off("click",callback)
            return reference
        reference=register_and_deliver()
        deadline=time.monotonic()+1
        while reference() is not None and time.monotonic()<deadline:
            gc.collect();time.sleep(.01)
        assert reference() is None
        assert not live._callbacks
