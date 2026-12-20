import plotengine as p
import polars as pl
import pytest

@pytest.mark.parametrize('family',['Points3D','Surface3D','Bar3D'])
def test_phone_viewport_retains_camera_box_science_and_native_priority(family,tmp_path):
    data=pl.DataFrame({'x':[-0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[1.0000000000000002,2.,3.,4.]})
    c=getattr(p,family)(data,x='x',y='y',z='z')
    o=p.PlotOption(c);phone=next(x['option']['grid3D']for x in o['media']if x.get('query',{}).get('maxWidth')==420)
    assert (phone['left'],phone['right'])==(24,24)
    assert (phone['boxWidth'],phone['boxDepth'],phone['boxHeight'])==(72,72,50)
    assert phone['viewControl']['distance']==220
    path=tmp_path/'scene.json';p.Save(c,path);assert p.PlotOption(p.Open(path))==o
    native=getattr(p,family)(data,x='x',y='y',z='z',XAxis3DParams=p.XAxis3DParams(min=-2,max=2),MediaParams=p.MediaParams(ComponentsParams=p.ComponentsParams(p.MediaParams(QueryParams=p.QueryParams(maxWidth=420),OptionParams=p.OptionParams(Grid3DParams=p.Grid3DParams(left=64,right=18,ViewControlParams=p.ViewControlParams(distance=310)))))))
    n=p.PlotOption(native);assert n['xAxis3D']['min']==-2 and n['xAxis3D']['max']==2
    override=next(x['option']['grid3D']for x in n['media']if x.get('query',{}).get('maxWidth')==420)
    assert (override['left'],override['right'],override['viewControl']['distance'])==(64,18,310)
    assert n['series'][0]['data']==o['series'][0]['data']
