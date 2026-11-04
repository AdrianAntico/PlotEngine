# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
import json
import threading
from urllib.error import HTTPError
from urllib.request import Request,urlopen

import pytest



def post(live,kind,payload):
    try:
        with urlopen(Request(live.url+kind,data=json.dumps(payload).encode(),headers={"Content-Type":"application/json"}),timeout=3) as response:
            return response.status,json.load(response)
    except HTTPError as error:
        return error.code,json.load(error)


@pytest.mark.parametrize("payload", [{}, {"state":{}}, {"index":0}, {"index":[],"state":{}}, {"index":True,"state":{}}, {"index":-1,"state":{}}, {"index":1,"state":{}}, {"index":0,"state":None}])
def test_bad_ready_refuses_without_poisoning_gate_and_valid_ready_recovers(payload):
    with _engine_Chart({"series":[]}).serve() as live:
        status,body=post(live,"ready",payload)
        assert status==400 and body["error"].startswith("VI_READY")
        assert not live._ready
        assert post(live,"ready",dict(index=0,state={}))[0]==200
        assert list(live._ready)==[0]


@pytest.mark.parametrize("payload", [{}, {"event":[]}, {"event":{}}, {"event":None}, {"event":"click","index":True}, {"event":"click","index":-1}, {"event":"click","index":1}, {"event":"click","index":"0"}])
def test_bad_event_refuses_then_flexible_valid_payload_recovers(payload):
    done=threading.Event();seen=[]
    with _engine_Chart({"series":[]}).serve() as live:
        live.on("click",lambda data:(seen.append(data),done.set()))
        status,body=post(live,"event",payload)
        assert status==400 and body["error"].startswith(("VI_EVENT","VI_INDEX"))
        assert not seen and live._event_queue.empty()
        valid=dict(event="click",value=[None,-0.0,1+2**-52],custom={"any":[1,"prepared",None]})
        assert post(live,"event",valid)[0]==200
        assert done.wait(2)
        assert seen==[valid]


def test_unknown_event_string_and_extra_fields_remain_compatible():
    with _engine_Chart({"series":[]}).serve() as live:
        assert post(live,"event",dict(event="future-extension",index=0,custom={}))[0]==200
        assert post(live,"ready",dict(index=0,state={},extra="allowed"))[0]==200
