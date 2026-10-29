import math
import polars as pl
import pytest
import visualization_intelligence as vi

def player():
    d=pl.DataFrame({'branch':['base','base','changed','changed'],'t':[-0.,1.+2**-52,-0.,1.+2**-52],'id':['A']*4,'x':[1.,2.,3.,4.],'y':[.1,.2,.3,.4]})
    return vi.World(d,vi.Lines(d.head(1),'x','y'),time='t',keys='id',scenario='branch').charts[0].evolve(index=4)

def test_retained_position_is_typed_authored_coordinate_and_not_live():
    c=player();r=c.inspect()
    assert r['position']['index']==4 and r['position']['count']==4
    assert r['position']['coordinate']=={'branch':'changed','t':1.+2**-52}
    assert 'retained'in r['binding']and 'live browser update'in r['binding']
    assert 'playing'not in r['position']and r['view_state']is None
    z=c.evolve(index=3).inspect()['position']['coordinate']['t'];assert math.copysign(1,z)==-1

def test_unknown_selection_differs_from_retained_empty_and_is_isolated(tmp_path):
    c=player();assert c.inspect()['view_state']is None
    c._selection_keys=();assert c.inspect()['view_state']=={'version':1,'selection':[]}
    c._selection_keys=('node:retained:A',);r=c.inspect();r['view_state']['selection'].clear();r['position']['coordinate']['branch']='caller'
    assert c.inspect()['view_state']['selection']==['node:retained:A']
    assert c.inspect()['position']['coordinate']['branch']=='changed'
    opened=vi.open_chart(c.save(tmp_path/'state.vi'));assert opened.inspect()==c.inspect()

def test_nested_inspection_exposes_stable_titles_without_making_a_new_selector():
    c=player();w=vi.Tabs(vi.Display(c,c.customize(title='Peer'),titles=['Density','Cumulative']),titles=['Supplied laws'])
    r=w.inspect();assert r['titles']==['Supplied laws'];assert r['children'][0]['titles']==['Density','Cumulative']
    r['titles'][0]='caller';r['children'][0]['titles'].clear();assert w.inspect()['titles']==['Supplied laws']
    assert w.inspect()['children'][0]['children'][0]['position']['index']==4

def test_inspection_does_not_scan_or_materialize_observations(monkeypatch):
    c=player()
    def forbidden(*a,**k):raise AssertionError('observation scan')
    monkeypatch.setattr(pl.DataFrame,'to_dicts',forbidden);monkeypatch.setattr(pl.DataFrame,'clone',forbidden)
    import visualization_intelligence._data as data
    monkeypatch.setattr(data,'frame',forbidden)
    assert c.inspect()['position']['index']==4

def test_plain_native_chart_has_no_invented_position_or_selection():
    c=vi.Chart({'series':[]});r=c.inspect();assert r['position']is None and r['view_state']is None and r['frames']==0
