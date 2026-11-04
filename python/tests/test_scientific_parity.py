# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.scientific import SurfaceViews as _engine_SurfaceViews
from plotengine.scientific import Ternary as _engine_Ternary
from plotengine._data import VIError as _engine_VIError
from plotengine.scientific import Vectors as _engine_Vectors
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.core import open_chart as _engine_open_chart
import math
import polars as pl
import pytest



def test_ternary_preserves_components_projection_and_input():
 d=pl.DataFrame({'id':['a','b','c'],'a':[1.0000000000000002,-0.,.2],'b':[.2,.4,.3],'c':[.3,.6,.5]});before=d.clone()
 z=_engine_Ternary(d,'a','b','c',id='id');p=z.option['series'][3]['data']
 assert p[0]['value'][2]==1.0000000000000002
 assert math.copysign(1,p[1]['value'][2])==-1
 assert p[2]['value']==[.55,math.sqrt(3)/4,.2,.3,.5]
 assert len(z.option['series'][1]['data'])==9 and d.equals(before)
 assert z.option['series'][3]['encode']['tooltip']==[2,3,4]
 assert z.metadata['geometry']['identities']==['a','b','c']

@pytest.mark.parametrize('bad',[None,float('nan'),float('inf')])
def test_missing_ternary_coordinates_refuse(bad):
 d=pl.DataFrame({'a':[bad],'b':[0.2],'c':[0.8]},schema_overrides={'a':pl.Float64})
 with pytest.raises(_engine_VIError):_engine_Ternary(d,'a','b','c')


def test_vectors_preserve_endpoints_and_native_precedence(tmp_path):
 d=pl.DataFrame({'id':['reverse','negative-zero'],'x':[3.,-0.],'y':[-4.,1.],'xe':[-2.,1.0000000000000002],'ye':[5.,-6.]})
 z=_engine_Vectors(d,'x','y','xe','ye',id='id',native={'title':{'text':'Explicit title'}})
 assert z.option['series'][0]['data'][0]['coords']==[[3.,-4.],[-2.,5.]]
 assert z.option['series'][0]['lineStyle']['curveness']==0
 assert z.option['title']['text']=='Explicit title'
 path=tmp_path/'vectors.vi';z.save(path);r=_engine_open_chart(path)
 assert r.option['series'][0]['data']==z.option['series'][0]['data']
 assert r._customize(title='Edited').option['series'][0]['data']==z.option['series'][0]['data']


def test_ternary_replay_and_groups(tmp_path):
 d=pl.DataFrame({'a':[1.,0.],'b':[0.,1.],'c':[0.,0.],'scenario':['L','R']})
 z=_engine_Ternary(d,'a','b','c');p=tmp_path/'ternary.vi';z.save(p);r=_engine_open_chart(p)
 assert r.option['series'][3]['data']==z.option['series'][3]['data']
 board=_engine_Ternary(d,'a','b','c',group='scenario',display='grid');assert len(board.charts)==2
 with pytest.raises(_engine_VIError,match='VI_DISPLAY'):_engine_Ternary(d,'a','b','c',group='scenario')


def test_surface_sections_distinguish_absence_and_supplied_missing(tmp_path):
 d=pl.DataFrame({'x':[0.,1.,0.],'y':[0.,0.,1.],'z':[1.0000000000000002,None,-0.]})
 z=_engine_SurfaceViews(d,'x','y','z',at_x=1.,at_y=0.)
 a,b,c=z.charts
 assert a.option['series'][0]['data'][0]['value']==[0,0,1.0000000000000002]
 assert b.option['series'][0]['data']==[[0.,1.0000000000000002],[1.,None]]
 assert c.option['series'][0]['data']==[[0.,None],[1.,None]]
 assert c.metadata['surface']['input_rows']==[2,None]
 assert c.metadata['surface']['supplied_missing']==[True,False]
 assert b.option['series'][0]['connectNulls'] is False
 p=tmp_path/'surface.vi';z.save(p);r=_engine_open_chart(p)
 for before,after in zip(z.charts,r.charts):assert before.option['series']==after.option['series']

@pytest.mark.parametrize('x,y,z,code',[
 ([0.,0.],[0.,0.],[1.,2.],'SURFACE_CELL'),
 ([0.,1.,3.],[0.,0.,0.],[1.,2.,3.],'SURFACE_SPACING'),
 ([0.],[0.],[float('inf')],'SURFACE_VALUE')])
def test_surface_refusals(x,y,z,code):
 with pytest.raises(_engine_VIError,match=code):_engine_SurfaceViews(pl.DataFrame({'x':x,'y':y,'z':z}),'x','y','z')


def test_scientific_discovery_uses_existing_catalog():
 assert any('Ternary' in row['python_constructors'] for row in _engine_capabilities('ternary'))
 assert any('Vectors' in row['python_constructors'] for row in _engine_capabilities('phase_space'))
 assert any('SurfaceViews' in row['python_constructors'] for row in _engine_capabilities('partialdependence_heatmap'))

@pytest.mark.parametrize('args',[{'labels':'abc'},{'grid':1}])
def test_ternary_structural_refusals(args):
 with pytest.raises(_engine_VIError):_engine_Ternary(pl.DataFrame({'a':[1.],'b':[0.],'c':[0.]}),'a','b','c',**args)
