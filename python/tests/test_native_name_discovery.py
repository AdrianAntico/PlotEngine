"""The copy-parameter -> callable -> signature contract, not declaration count."""
import inspect,struct,typing
import polars as pl
import pytest
import plotengine as pe
from plotengine._configuration import PUBLIC,SCHEMA

def test_every_exported_configuration_has_explicit_resolvable_signature():
    for name,record in PUBLIC.items():
        constructor=getattr(pe,name)
        params=inspect.signature(constructor).parameters
        assert not any(p.kind in (p.VAR_KEYWORD,p.VAR_POSITIONAL) for p in params.values())
        typing.get_type_hints(constructor.__init__)
        for key in record['properties']:
            assert key+('_' if key=='global' else '') in params or key in params
        assert constructor().native()=={}
    assert not hasattr(pe,'Grid3DStyle')
    assert not hasattr(pe,'ViewControlStyle')

def test_nested_gl_copy_name_workflow_and_native_semantics():
    camera=pe.viewControl(alpha=32,beta=35,distance=260)
    value=pe.grid3D(viewControl=camera,light=pe.light(main=pe.main(intensity=1.2)))
    assert value.native()['viewControl']=={'alpha':32,'beta':35,'distance':260}
    assert value.native()['light']['main']['intensity']==1.2
    assert 'viewControl' in inspect.signature(pe.grid3D).parameters
    assert 'main' in inspect.signature(pe.light).parameters

def test_shared_union_is_refused_in_incompatible_native_context():
    d=pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002]})
    original=pe.Lines(d,x='x',y='y')
    with pytest.raises(ValueError,match='not applicable'):
        pe.Update(original,lineStyle=pe.lineStyle(curveness=.4))
    with pytest.raises(ValueError,match='not applicable'):
        pe.LineLayer(y='y',lineStyle=pe.lineStyle(curveness=.4))
    before=pe.PlotOption(original)
    assert before==pe.PlotOption(original)

def test_native_names_targeting_theme_precision_and_archive(tmp_path):
    d=pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002],'z':[3.,4.]})
    chart=pe.Lines(d,x='x',y=['y','z'],theme=pe.Theme('Named',extends='studio',lineStyle=pe.lineStyle(width=3)))
    changed=pe.Update(chart,series=pe.series(target='y',lineStyle=pe.lineStyle(width=5)))
    assert pe.PlotOption(changed)['series'][0]['lineStyle']['width']==5
    assert pe.PlotOption(changed)['series'][1]['lineStyle']['width']==3
    archive=tmp_path/'named.json';pe.Save(changed,archive)
    reopened=pe.Open(archive)
    assert pe.PlotOption(changed)==pe.PlotOption(reopened)
    assert [struct.pack('>d',v) for v in reopened.data()['y']]==[struct.pack('>d',v) for v in d['y']]


def test_axis_union_uses_its_declared_native_component_context():
    with pytest.raises(ValueError,match='not applicable'):
        pe.axis(axis='x',grid3DIndex=0)
    with pytest.raises(ValueError,match='not applicable'):
        pe.axis(axis='x3D',gridIndex=0)
    assert pe.axis(axis='x3D',grid3DIndex=0,min=-2,max=5).native()=={'grid3DIndex':0,'max':5,'min':-2}
    assert pe.axis(axis='x',gridIndex=0,min=-2,max=5).native()=={'gridIndex':0,'max':5,'min':-2}
    assert 'x3D' in str(inspect.signature(pe.axis))
