"""Exact target vectors over the pinned native schema; never observation vectors."""
import inspect,struct,typing
import polars as pl
import pytest
import plotengine as pe

TARGETS=['Revenue','Costs','Profit']

def chart(family=pe.Lines):
    return family(pl.DataFrame({'x':[1.,2.], 'Revenue':[-0.,1.0000000000000002], 'Costs':[3.,4.], 'Profit':[5.,6.]}),x='x',y=TARGETS)

def options(c):return pe.PlotOption(c)['series']
def styles(c):return [s['lineStyle'] for s in options(c)]

def test_scalar_positional_named_and_successive_equivalence(tmp_path):
    original=chart()
    vector=pe.Update(original,series=pe.series(target=TARGETS,lineStyle=pe.lineStyle(width=[4,2,3],type={'Costs':'dashed'},opacity=.8)))
    sequential=original
    for name,width in zip(TARGETS,[4,2,3]):
        sequential=pe.Update(sequential,series=pe.series(target=name,lineStyle=pe.lineStyle(width=width,opacity=.8)))
    sequential=pe.Update(sequential,series=pe.series(target='Costs',lineStyle=pe.lineStyle(type='dashed')))
    assert pe.PlotOption(vector)==pe.PlotOption(sequential)
    assert [s['width'] for s in styles(vector)]==[4,2,3]
    assert styles(vector)[1]['type']=='dashed'
    assert 'type' not in styles(vector)[0]
    path=tmp_path/'vectors.json';pe.Save(vector,path)
    assert pe.PlotOption(pe.Open(path))==pe.PlotOption(sequential)
    assert [struct.pack('>d',x) for x in vector.data()['Revenue']]==[struct.pack('>d',-0.),struct.pack('>d',1.0000000000000002)]

@pytest.mark.parametrize('width',[[2,3],[2,3,4,5],{'Unknown':2}])
def test_bad_coverage_refuses_without_mutating_chart(width):
    original=chart();before=pe.PlotOption(original)
    with pytest.raises(ValueError):pe.Update(original,series=pe.series(target=TARGETS,lineStyle=pe.lineStyle(width=width)))
    assert before==pe.PlotOption(original)

@pytest.mark.parametrize('targets',[['Revenue','Revenue'],['Revenue','Missing'],[]])
def test_bad_targets_refuse(targets):
    with pytest.raises(ValueError):pe.Update(chart(),series=pe.series(target=targets,lineStyle=pe.lineStyle(width=2)))

def test_id_name_alias_duplicates_and_ambiguous_names_refuse():
    c=chart();identity=options(c)[0]['id']
    with pytest.raises(ValueError,match='Duplicate'):pe.Update(c,series=pe.series(target=['Revenue',identity],lineStyle=pe.lineStyle(width=2)))

def test_selective_omission_clearing_and_native_array_semantics():
    c=chart();original=styles(c)
    c=pe.Update(c,series=pe.series(target=TARGETS,lineStyle=pe.lineStyle(width={'Costs':2},type={'Revenue':'solid','Profit':'dashed'})))
    assert styles(c)[0]['width']==original[0]['width']
    assert styles(c)[1]['width']==2
    c=pe.Update(c,series=pe.series(target=TARGETS,lineStyle=pe.lineStyle(width={'Costs':None})))
    assert styles(c)[1]['width'] is None
    assert pe.lineStyle(type=[4,2]).native()=={'type':[4,2]}
    c=pe.Update(c,series=pe.series(target=TARGETS,symbolSize=[8,12]))
    assert [s['symbolSize'] for s in options(c)]==[[8,12]]*3
    c=pe.Update(c,series=pe.series(target=TARGETS,symbolSize=pe.perTarget(values=[[8,12],[9,13],[10,14]])))
    assert [s['symbolSize'] for s in options(c)]==[[8,12],[9,13],[10,14]]
    with pytest.raises(ValueError):pe.Update(c,series=pe.series(target='Costs',lineStyle=pe.lineStyle(width=[1,2])))

@pytest.mark.parametrize('family',[pe.Lines,pe.Areas,pe.Bars,pe.Points])
def test_nested_properties_and_native_family_applicability(family):
    c=chart(family)
    c=pe.Update(c,series=pe.series(target=TARGETS,itemStyle=pe.itemStyle(opacity=[.3,.5,.8]),label=pe.label(show=[True,False,True]),emphasis=pe.emphasis(itemStyle=pe.itemStyle(opacity={'Costs':.9}))))
    s=options(c)
    assert [v['itemStyle']['opacity'] for v in s]==[.3,.5,.8]
    assert [v['label']['show'] for v in s]==[True,False,True]
    assert s[1]['emphasis']['itemStyle']['opacity']==.9
    with pytest.raises(ValueError,match='not applicable'):pe.Update(chart(),series=pe.series(target=TARGETS,lineStyle=pe.lineStyle(curveness=[.1,.2,.3])))

def test_stable_style_binding_survives_reordered_replacement(tmp_path):
    d=pl.DataFrame({'x':[1,2,1,2,1,2],'g':['a','a','b','b','c','c'],'y':[-0.,1.0000000000000002,3.,4.,5.,6.]})
    c=pe.Lines(d,x='x',y='y',group='g')
    targets=[s['name'] for s in options(c)]
    c=pe.Update(c,series=pe.series(target=targets,lineStyle=pe.lineStyle(width=[4,2,3])))
    before={s['id']:(s['name'],s['lineStyle']['width']) for s in options(c)}
    c=pe.Update(c,data=d.reverse())
    assert [s['name'] for s in options(c)]==list(reversed(targets))
    assert {s['id']:(s['name'],s['lineStyle']['width']) for s in options(c)}==before
    file=tmp_path/'reorder.json';pe.Save(c,file)
    assert {s['id']:(s['name'],s['lineStyle']['width']) for s in options(pe.Open(file))}==before


def test_explicit_discoverable_signatures_and_array_refusals():
    assert typing.get_type_hints(pe.perTarget.__init__)['return'] is type(None)
    assert 'target' in inspect.signature(pe.series).parameters
    assert 'Sequence[str]' in str(inspect.signature(pe.series).parameters['target'])
    assert 'width' in inspect.signature(pe.lineStyle).parameters
    assert 'perTarget' in str(inspect.signature(pe.series).parameters['symbolSize'])
    with pytest.raises((TypeError,ValueError)):pe.lineStyle(width=[1,float('inf')])
    with pytest.raises((TypeError,ValueError)):pe.perTarget(values={})
    with pytest.raises(ValueError):pe.lineStyle(width=[2,3]).native()
    # Native dataset/data arrays never get expanded into target assignments.
    assert pe.series(type='line',data=[1,2,3]).native()['data']==[1,2,3]


def test_constructor_stack_mixed_layers_and_native_3d(tmp_path):
    d=pl.DataFrame({'x':[1.,2.],'Revenue':[-0.,1.0000000000000002],'Costs':[3.,4.],'Profit':[5.,6.]})
    stacked=pe.Bars(d,x='x',y=TARGETS,stack='supplied',series=pe.series(target=TARGETS,itemStyle=pe.itemStyle(opacity=[.3,.5,.8])))
    assert [s['stack'] for s in options(stacked)]==['supplied']*3
    assert [s['itemStyle']['opacity'] for s in options(stacked)]==[.3,.5,.8]
    mixed=pe.Lines(d,x='x',y='Revenue',layers=[pe.BarLayer(y='Costs'),pe.AreaLayer(y='Profit')],series=pe.series(target=TARGETS,itemStyle=pe.itemStyle(opacity=[.3,.5,.8])))
    assert [s['itemStyle']['opacity'] for s in options(mixed)]==[.3,.5,.8]
    with pytest.raises(ValueError,match='not applicable'):
        pe.Update(mixed,series=pe.series(target=TARGETS,lineStyle=pe.lineStyle(width=[4,2,3])))
    rows=[[-0.,1.,1.0000000000000002],[1.,2.,3.]]
    gl=pe.NativeChart(series=[pe.series(type='scatter3D',id='a',name='A',data=rows),pe.series(type='scatter3D',id='b',name='B',data=rows)],grid3D=pe.grid3D(),xAxis3D=pe.xAxis3D(type='value'),yAxis3D=pe.yAxis3D(type='value'),zAxis3D=pe.zAxis3D(type='value'))
    changed=pe.Update(gl,series=pe.series(target=['A','B'],symbolSize=pe.perTarget(values=[8,12]),itemStyle=pe.itemStyle(opacity=[.4,.8])))
    assert [s['symbolSize'] for s in options(changed)]==[8,12]
    assert [struct.pack('>d',v) for s in options(changed) for r in s['data'] for v in r]==[struct.pack('>d',v) for s in options(gl) for r in s['data'] for v in r]
    path=tmp_path/'gl.json';pe.Save(changed,path)
    assert pe.PlotOption(pe.Open(path))==pe.PlotOption(changed)
