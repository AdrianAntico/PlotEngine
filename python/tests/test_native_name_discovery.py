"""The copy-parameter -> callable -> signature contract, not declaration count."""
import inspect,struct,typing
import polars as pl
import pytest
import plotengine as pe
from plotengine._configuration import PUBLIC,SCHEMA

def test_every_exported_configuration_has_explicit_resolvable_signature():
    for name,record in PUBLIC.items():
        constructor=getattr(pe,name[0].upper()+name[1:]+"Params")
        params=inspect.signature(constructor).parameters
        assert not any(p.kind in (p.VAR_KEYWORD,p.VAR_POSITIONAL) for p in params.values())
        typing.get_type_hints(constructor.__init__)
        for key in record['properties']:
            if name=='dataZoom':
                assert key=='type' or any(key in PUBLIC[n]['properties'] for n in ('insideZoom','sliderZoom','toolboxZoom'))
            elif name=='axis':
                roles=('xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis','xAxis3D','yAxis3D','zAxis3D')
                assert any(key in PUBLIC[role]['properties'] for role in roles), key
            else:assert any(v['native']==key and (k+'_' if __import__('keyword').iskeyword(k) else k) in params for k,v in SCHEMA['public_api']['interface']['constructors'][name].items())
        expected=[] if name=='dataZoom' else {'type':'inside' if name=='insideZoom' else 'slider'} if name in ('insideZoom','sliderZoom') else {}
        if name=='axis':
            with pytest.raises(ValueError, match='axis types'):
                constructor()
        else:
            assert constructor().native()==expected
    assert not hasattr(pe,'Grid3DStyle')
    assert not hasattr(pe,'ViewControlStyle')

def test_nested_gl_copy_name_workflow_and_native_semantics():
    camera=pe.ViewControlParams(alpha=32,beta=35,distance=260)
    value=pe.Grid3DParams(ViewControlParams=camera,LightParams=pe.LightParams(MainParams=pe.MainParams(intensity=1.2)))
    assert value.native()['viewControl']=={'alpha':32,'beta':35,'distance':260}
    assert value.native()['light']['main']['intensity']==1.2
    assert 'ViewControlParams' in inspect.signature(pe.Grid3DParams).parameters
    assert 'MainParams' in inspect.signature(pe.LightParams).parameters

def test_shared_union_is_refused_in_incompatible_native_context():
    d=pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002]})
    original=pe.Lines(d,x='x',y='y')
    with pytest.raises(ValueError,match='not applicable'):
        pe.Update(original,LineStyleParams=pe.LineStyleParams(curveness=.4))
    with pytest.raises(ValueError,match='not applicable'):
        pe.LineLayer(y='y',LineStyleParams=pe.LineStyleParams(curveness=.4))
    before=pe.PlotOption(original)
    assert before==pe.PlotOption(original)

def test_native_names_targeting_theme_precision_and_archive(tmp_path):
    d=pl.DataFrame({'x':[1.,2.],'y':[-0.,1.0000000000000002],'z':[3.,4.]})
    chart=pe.Lines(d,x='x',y=['y','z'],theme=pe.Theme('Named',extends='studio',LineStyleParams=pe.LineStyleParams(width=3)))
    changed=pe.Update(chart,SeriesParams=pe.SeriesParams(target='y',LineStyleParams=pe.LineStyleParams(width=5)))
    assert pe.PlotOption(changed)['series'][0]['lineStyle']['width']==5
    assert pe.PlotOption(changed)['series'][1]['lineStyle']['width']==3
    archive=tmp_path/'named.json';pe.Save(changed,archive)
    reopened=pe.Open(archive)
    assert pe.PlotOption(changed)==pe.PlotOption(reopened)
    assert [struct.pack('>d',v) for v in reopened.data()['y']]==[struct.pack('>d',v) for v in d['y']]


def test_axis_union_uses_its_declared_native_component_context():
    with pytest.raises(TypeError):
        pe.XAxisParams(grid3DIndex=0)
    with pytest.raises(TypeError):
        pe.XAxis3DParams(gridIndex=0)
    assert pe.AxisParams(
        axis='x3D',
        grid3DIndex=0,
        min=-2,
        max=5,
    ).native()=={'xAxis3D':{'grid3DIndex':0,'max':5,'min':-2}}
    assert pe.AxisParams(
        axis='x',
        gridIndex=0,
        min=-2,
        max=5,
    ).native()=={'xAxis':{'gridIndex':0,'max':5,'min':-2}}
    assert 'axis' in inspect.signature(pe.AxisParams).parameters
    assert 'XAxis3DParams' not in inspect.signature(pe.AxisParams).parameters
    assert hasattr(pe, 'XAxis3DParams')
