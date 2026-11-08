import inspect, json
from pathlib import Path
import pytest
import polars as pl
import plotengine as pe
from plotengine.experience import Composition

def data():
    return pl.DataFrame({'x':[1,2,1,2],'y':[-0.,1.0000000000000002,3.,4.],'g':['a','a','b','b']})

def test_explicit_complete_display_signatures():
    fields={'type','columns','layout','widths','breakpoints','ids','gap','min_column','row_height','aspects','height','label'}
    assert set(inspect.signature(pe.DisplayParams).parameters)==fields
    from plotengine._configuration import SCHEMA
    for name in SCHEMA['public_api']['family_roles']:
        sig=inspect.signature(getattr(pe,name));assert 'DisplayParams' in sig.parameters and 'display' not in sig.parameters,name
    for name in ['GroupedBars','StackedBars','StackedAreas','StepLines','SmoothLines']:
        assert 'DisplayParams' in inspect.signature(getattr(pe,name)).parameters

@pytest.mark.parametrize('family',['Areas','Lines','Bars','Points','GroupedBars','StackedBars','StackedAreas','StepLines','SmoothLines'])
def test_partition_defaults_values_and_roundtrip(family,tmp_path):
    d=data();c=getattr(pe,family)(d,'x','y',group='g',DisplayParams=pe.DisplayParams(type='grid',columns=1,gap=12))
    assert isinstance(c,Composition) and c.columns==1 and c._placement_args['gap']==12
    assert len(c.charts)==2
    for child,part in zip(c.charts,d.partition_by('g',maintain_order=True)):assert child.data().equals(part)
    pe.Save(c,tmp_path/(family+'.pe'));opened=pe.Open(tmp_path/(family+'.pe'))
    assert opened.columns==1 and opened._placement_args['gap']==12
    assert [x.data().to_dicts() for x in opened.charts]==[x.data().to_dicts() for x in c.charts]

@pytest.mark.parametrize('mode',['single','tabs','sections'])
def test_modes(mode):
    c=pe.Areas(data(),'x','y',group='g',DisplayParams=pe.DisplayParams(type=mode))
    if mode=='single':assert not isinstance(c,Composition)
    else:assert c.kind==mode and len(c.charts)==2

def test_layout_breakpoints_aspects_and_isolation():
    layout=['a a','b b'];bp=pe.DisplayBreakpointParams(max_width=700,layout=['a','b'])
    config=pe.DisplayParams(type='grid',layout=layout,widths=[2,1],breakpoints=pe.ComponentsParams(bp),aspects=pe.DisplayAspectParams(id='a',ratio=1.5))
    layout[0]='wrong';c=pe.Areas(data(),'x','y',group='g',DisplayParams=config)
    assert c._placement_args['layout']==['a a','b b'] or tuple(c._placement_args['layout'])==('a a','b b')
    assert c._placement_args['breakpoints']=={'700':['a','b']}
    assert c._placement_args['aspects']=={'a':1.5}
    changed=pe.Update(c,view=0,title='Targeted');assert changed.charts[1] is c.charts[1]
    assert changed.charts[0].data().equals(c.charts[0].data())
    standalone=pe.Display([c.charts[0],c.charts[1]],columns=2,gap=20);assert standalone.columns==2

@pytest.mark.parametrize('kwargs',[{'type':'board'},{'type':'grid','columns':True},{'type':'grid','gap':float('nan')},{'type':'tabs','columns':2},{'type':'single','height':300},{'type':'grid','label':'ignored'},{'type':'grid','breakpoints':{700:['a']}},{'type':'grid','aspects':{'a':1.5}},{'type':'grid','widths':[-1]},{'type':'grid','ids':'ab'}])
def test_refuses_bad_config(kwargs):
    with pytest.raises((ValueError,TypeError)):pe.DisplayParams(**kwargs)

def test_no_obsolete_or_silent_paths():
    d=data()
    with pytest.raises(TypeError):pe.Areas(d,'x','y',group='g',display='grid')
    with pytest.raises(TypeError):pe.Areas(d,'x','y',group='g',DisplayParams={'type':'grid'})
    with pytest.raises(TypeError):pe.DisplayParams(type='grid',colums=1)
    with pytest.raises(ValueError,match='group'):pe.Areas(d,'x','y',DisplayParams=pe.DisplayParams(type='grid'))
    with pytest.raises(ValueError,match='does not support'):pe.Scene(data=d,DisplayParams=pe.DisplayParams(type='grid'))

def test_transitions_uses_existing_composition():
    states=pl.DataFrame({'id':['a','b'],'label':['A','B']});edges=pl.DataFrame({'source':['a'],'target':['b'],'value':[1.]})
    c=pe.Transitions(states,transitions=edges,DisplayParams=pe.DisplayParams(type='grid',columns=1,gap=12))
    assert isinstance(c,Composition) and c.columns==1 and c._placement_args['gap']==12
