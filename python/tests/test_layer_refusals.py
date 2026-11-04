# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines as _engine_Lines
from plotengine._data import VIError as _engine_VIError
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
import copy, math
import polars as pl
import pytest


BAD=[{}, {'type':'line'}, {'y':'z'}, 1, {'y':'z','type':'line','axis':True}, {'y':'z','type':'line','axis':.5}, {'y':'z','type':'line','native':'bad'}, {'y':'z','type':'line','options':[]}, {'y':'z','type':'line','options':{},'native':{}}, {'y':['z'],'type':'line'}, {'y':'','type':'line'}]

def chart():return _engine_Lines(pl.DataFrame({'x':[-0.,1.+2**-52],'y':[1.,2.],'z':[.2,.8]}),'x','y')

@pytest.mark.parametrize('entry',['constructor','update','spec'])
@pytest.mark.parametrize('bad',BAD)
def test_malformed_layer_has_coded_refusal_and_no_caller_changes(entry,bad):
    c=chart();old=c.to_spec();layers=[copy.deepcopy(bad)];before=copy.deepcopy(layers)
    with pytest.raises(_engine_VIError,match='VI_LAYER: layer 0:'):
        if entry=='constructor':_engine_Lines(c.data(),'x','y',layers=layers)
        elif entry=='update':c._replace_data(layers=layers)
        else:
            s=c.to_spec();s['layers']=layers;_engine_from_spec(s,{'data':c.data()})
    assert c.to_spec()==old and layers==before

@pytest.mark.parametrize('kwargs',[{'y':None},{'y':''},{'y':['z']},{'y':'z','axis':True},{'y':'z','axis':1.0},{'y':'z','native':[]},{'y':'z','native':'bad'}])
def test_public_layer_helper_refuses_malformed_envelope(kwargs):
    with pytest.raises(_engine_VIError,match='VI_LAYER'):_engine_layer(**kwargs)

def test_bad_layer_refuses_before_materializing_supplied_data(monkeypatch):
    import plotengine._data as data
    c=chart()
    def forbidden(*a,**kw):raise AssertionError('must not materialize observations')
    monkeypatch.setattr(data,'frame',forbidden)
    with pytest.raises(_engine_VIError,match='VI_LAYER'):c._replace_data(object(),layers=[{}])
    import plotengine.charts as charts
    monkeypatch.setattr(charts,'frame',forbidden)
    with pytest.raises(_engine_VIError,match='VI_LAYER'):_engine_Lines(object(),'x','y',layers=[{}])

def test_valid_native_layer_and_empty_removal_round_trip_without_value_checks(tmp_path):
    c=chart();l=_engine_layer('z',axis=1,native={'lineStyle':{'curveness':.25},'markLine':{'data':[{'yAxis':.5}]}})
    r=c._replace_data(layers=[l]);path=r.save(tmp_path/'mixed.vi');opened=_engine_open_chart(path)
    assert opened.to_spec()==r.to_spec() and opened.data().equals(c.data())
    assert math.copysign(1,opened.data()['x'][0])==-1 and opened.data()['x'][1]==1.+2**-52
    assert opened.option['series'][1]['lineStyle']['curveness']==.25
    assert len(opened._replace_data(layers=[]).option['series'])==1


def test_existing_public_axis_refusal_code_is_preserved():
    with pytest.raises(_engine_VIError,match='VI_AXIS'):_engine_layer('z',axis=2)
