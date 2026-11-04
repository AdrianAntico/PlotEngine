# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.design import options as _engine_options
import pytest


@pytest.mark.parametrize("fields",[
 {"xAxis.min":0,"xAxis[0].max":2},
 {"series[0].label.color":"red","series.label.show":True},
 {"xAxis[0]":{},"xAxis[00].name":"x"},
 {"xAxis[00].name":"x","xAxis[0]":{}},
 {"xAxis[00].name":"x","xAxis[0].name":"y"},
 {"series[0].label":{"show":True},"series[00].label.color":"red"},
])
def test_conflicts_are_structured_and_order_independent(fields):
 for candidate in (fields,dict(reversed(list(fields.items())))):
  with pytest.raises(ValueError,match="VI_OPTIONS"):
   _engine_options(**candidate)

def test_disjoint_native_paths_and_caller_ownership():
 value={"color":"#B01133"}
 fields={"series[00].lineStyle":value,"series[1].label.show":True,"xAxis[0].min":-0.,"xAxis[1].max":1.0000000000000002}
 out=_engine_options(**fields);value["color"]="changed"
 assert out['series'][0]['lineStyle']['color']=='#B01133'
 assert out['series'][1]['label']['show'] is True
 assert out['xAxis'][1]['max']==1.0000000000000002
 assert _engine_options()=={}
