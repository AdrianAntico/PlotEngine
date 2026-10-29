import copy, math
import polars as pl
import pytest
import visualization_intelligence as vi

BAD=[{}, {'type':'line'}, {'y':'z'}, 1, {'y':'z','type':'line','axis':True}, {'y':'z','type':'line','axis':.5}, {'y':'z','type':'line','native':'bad'}, {'y':'z','type':'line','options':[]}, {'y':'z','type':'line','options':{},'native':{}}, {'y':['z'],'type':'line'}, {'y':'','type':'line'}]

def chart():return vi.Lines(pl.DataFrame({'x':[-0.,1.+2**-52],'y':[1.,2.],'z':[.2,.8]}),'x','y')

@pytest.mark.parametrize('entry',['constructor','update','spec'])
@pytest.mark.parametrize('bad',BAD)
def test_malformed_layer_has_coded_refusal_and_no_caller_changes(entry,bad):
    c=chart();old=c.to_spec();layers=[copy.deepcopy(bad)];before=copy.deepcopy(layers)
    with pytest.raises(vi.VIError,match='VI_LAYER: layer 0:'):
        if entry=='constructor':vi.Lines(c.data(),'x','y',layers=layers)
        elif entry=='update':c.update(layers=layers)
        else:
            s=c.to_spec();s['layers']=layers;vi.from_spec(s,{'data':c.data()})
    assert c.to_spec()==old and layers==before

@pytest.mark.parametrize('kwargs',[{'y':None},{'y':''},{'y':['z']},{'y':'z','axis':True},{'y':'z','axis':1.0},{'y':'z','native':[]},{'y':'z','native':'bad'}])
def test_public_layer_helper_refuses_malformed_envelope(kwargs):
    with pytest.raises(vi.VIError,match='VI_LAYER'):vi.layer(**kwargs)

def test_bad_layer_refuses_before_materializing_supplied_data(monkeypatch):
    import visualization_intelligence._data as data
    c=chart()
    def forbidden(*a,**kw):raise AssertionError('must not materialize observations')
    monkeypatch.setattr(data,'frame',forbidden)
    with pytest.raises(vi.VIError,match='VI_LAYER'):c.update(object(),layers=[{}])
    import visualization_intelligence.charts as charts
    monkeypatch.setattr(charts,'frame',forbidden)
    with pytest.raises(vi.VIError,match='VI_LAYER'):vi.Lines(object(),'x','y',layers=[{}])

def test_valid_native_layer_and_empty_removal_round_trip_without_value_checks(tmp_path):
    c=chart();l=vi.layer('z',axis=1,native={'lineStyle':{'curveness':.25},'markLine':{'data':[{'yAxis':.5}]}})
    r=c.update(layers=[l]);path=r.save(tmp_path/'mixed.vi');opened=vi.open_chart(path)
    assert opened.to_spec()==r.to_spec() and opened.data().equals(c.data())
    assert math.copysign(1,opened.data()['x'][0])==-1 and opened.data()['x'][1]==1.+2**-52
    assert opened.option['series'][1]['lineStyle']['curveness']==.25
    assert len(opened.update(layers=[]).option['series'])==1


def test_existing_public_axis_refusal_code_is_preserved():
    with pytest.raises(vi.VIError,match='VI_AXIS'):vi.layer('z',axis=2)
