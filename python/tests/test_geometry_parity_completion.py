# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Boxes as _engine_Boxes
from plotengine.advanced import Distribution as _engine_Distribution
from plotengine.advanced import Path3D as _engine_Path3D
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
import math
import polars as pl
import pytest



def test_supplied_outliers_keep_typed_join_order_and_replay(tmp_path):
 d=pl.DataFrame({'id':[2,1],'label':['A','B'],'lo':[0.,1.],'q1':[1.,2.],'m':[2.,3.],'q3':[3.,4.],'hi':[4.,5.]})
 o=pl.DataFrame({'id':[1,2,1],'value':[10.,-0.,1.0000000000000002]})
 z=_engine_Boxes(d,'label','lo','q1','m','q3','hi',id='id',outliers=o)
 assert z.option['series'][1]['data']==[[1,10.],[0,-0.],[1,1.0000000000000002]]
 assert math.copysign(1,z.option['series'][1]['data'][1][1])==-1
 assert z.metadata['geometry']['outliers']['category_index']==[1,0,1]
 p=tmp_path/'boxes.vi';z.save(p);r=_engine_open_chart(p)
 assert r.option['series']==z.option['series']
 assert r.data('outliers').equals(o)
 for bad in [pl.DataFrame({'id':[9],'value':[1.]}),pl.DataFrame({'id':['1'],'value':[1.]})]:
  with pytest.raises(_engine_VIError):_engine_Boxes(d,'label','lo','q1','m','q3','hi',id='id',outliers=bad)


def path_data():
 return pl.DataFrame({'a':['a\rb','a','a\rb','a'],'b':['c','b\rc','c','b\rc'],'step':[2,2,1,1],'x':[2.,20.,-0.,10.],'y':[1.,4.,0.,3.],'z':[1.0000000000000002,5.,0.,4.]})


def test_paths_never_merge_composite_keys_and_keep_order(tmp_path):
 d=path_data();z=_engine_Path3D(d,'x','y','z',path=['a','b'],order='step')
 paths=[s for s in z.option['series'] if s['type']=='line3D']
 assert len(paths)==2 and paths[0]['data']==[[-0.,0.,0.],[2.,1.,1.0000000000000002]]
 assert paths[1]['data']==[[10.,3.,4.],[20.,4.,5.]]
 assert z.metadata['geometry']['paths']['input_rows']==[[3,1],[4,2]]
 assert len(set(s['id'] for s in paths))==2
 p=tmp_path/'paths.vi';z.save(p);r=_engine_open_chart(p);assert r.option['series']==z.option['series']
 assert _engine_Path3D(d,'x','y','z').option['series'][0]['id']=='vi:geometry'
 with pytest.raises(_engine_VIError,match='PATH'):_engine_Path3D(d.head(2),'x','y','z',path=['a','b'])


def test_grouped_density_keeps_supplied_values_and_monotone_display_curve(tmp_path):
 d=pl.DataFrame({'x':[0.,1.,0.,1.],'y':[.1,.3,.2,.4],'g':['A','A','B','B']})
 z=_engine_Distribution(d,'x','y',group='g')
 assert [q['name'] for q in z.option['series']]==['A / y','B / y']
 assert all(q['smooth'] is True and q['smoothMonotone']=='x' and not q.get('connectNulls',False) for q in z.option['series'])
 assert z.data('data').select(d.columns).equals(d)
 p=tmp_path/'density.vi';z.save(p);r=_engine_open_chart(p)
 assert r.option['dataset']==z.option['dataset']


def test_box_missing_summary_geometry_refuses():
 d=pl.DataFrame({'label':['A'],'lo':[None],'q1':[1.],'m':[2.],'q3':[3.],'hi':[4.]},schema_overrides={'lo':pl.Float64})
 with pytest.raises(_engine_VIError,match='MISSING_GEOMETRY'):_engine_Boxes(d,'label','lo','q1','m','q3','hi')
