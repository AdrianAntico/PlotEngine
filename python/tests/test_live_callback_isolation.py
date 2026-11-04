# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
import math
import threading

import pytest

from test_live_events import post


@pytest.mark.parametrize("fails", [False, True])
def test_handler_mutation_does_not_change_next_handler_values(fails):
    done=threading.Event();seen=[];retained=[]
    def mutate(data):
        retained.append(data)
        data["value"][0]=0.0
        data["value"][1]=0
        data["selection"]["keys"].append("invented")
        data["event"]="changed"
        if fails:raise ValueError("mutating handler failed")
    def inspect(data):
        seen.append(data);done.set()
    with _engine_Chart({"series":[]}).serve() as live:
        live.on("click",mutate).on("click",inspect)
        payload=dict(event="click",value=[-0.0,1+2**-52],selection={"keys":["scientific-id"]})
        assert post(live,payload)==200
        assert done.wait(2)
        value=seen[0]
        assert math.copysign(1,value["value"][0])<0
        assert value["value"][1]==1+2**-52
        assert value["selection"]["keys"]==["scientific-id"]
        assert value["event"]=="click"
        # Handlers can retain and further mutate their own snapshot later.
        retained[0]["value"].append(999)
        assert len(value["value"])==2
        assert bool(live.callback_errors)==fails
        assert len(live._event_threads)==2


def test_mutation_isolated_across_all_registered_handlers():
    done=threading.Event();seen=[]
    def handler(data):
        seen.append(list(data["value"]))
        data["value"].append(len(seen))
        if len(seen)==3:done.set()
    with _engine_Chart({"series":[]}).serve() as live:
        for _ in range(3):live.on("click",handler)
        assert post(live,dict(event="click",value=[7]))==200
        assert done.wait(2)
        assert seen==[[7],[7],[7]]
