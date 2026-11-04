# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Forest as _engine_Forest
from plotengine.advanced import Points3D as _engine_Points3D
from plotengine._data import VIError as _engine_VIError
from plotengine.discovery import discover as _engine_discover
from plotengine.core import open_chart as _engine_open_chart
from pathlib import Path
import tempfile,math
import polars as pl


def data():return pl.DataFrame({'time':[0,0,7,7],'id':['A','B']*2,'value':[1.+2**-52,-0.,2.,3.],'lo':[.5,-1.,1.5,2.5],'hi':[1.5,1.,2.5,3.5],'note':['supplied']*4})

def test_interval_roles_and_named_selection_survive_saved_evolving_lifecycle():
 d=data();c=_engine_Forest(d.head(2),'id','value','lo','hi',keys='id',selection_group='units',tooltip_fields=['id','lo','value','hi','note'])
 assert c.option['series'][0]['data'][0]['value'][:4]==[1.+2**-52,'A',.5,1.5]
 assert c.option['series'][0]['encode']['tooltip']==[1,2,0,3,4]
 assert c.option['series'][0]['data'][1]['viKey'].endswith('VB')
 assert math.copysign(1.,c.option['series'][0]['data'][1]['value'][0])==-1.
 e=c._evolve(d,time='time',keys='id')
 with tempfile.TemporaryDirectory() as tmp:
  opened=_engine_open_chart(e.save(Path(tmp)/'interval.vi'))
  changed=d.with_columns(pl.when((pl.col('time')==7)&(pl.col('id')=='B')).then(pl.lit(3.25)).otherwise(pl.col('value')).alias('value'))
  edited=opened._evolve(changed,interval=250)
  rows=edited._frames['frames'][1]['widget']['option']['series'][0]['data']
  assert rows[1]['value'][:4]==[3.25,'B',2.5,3.5]
  assert rows[1]['viKey'].endswith('VB')
  assert edited._frames['frames'][1]['widget']['controls']['group']=='units'
  assert opened.to_spec()['interactions']==c.to_spec()['interactions']
 assert d['value'].to_list()==[1.+2**-52,-0.,2.,3.]

def test_existing_interval_shape_and_explicit_native_overrides_are_preserved():
 d=data().head(2);c=_engine_Forest(d,'id','value','lo','hi')
 assert isinstance(c.option['series'][0]['data'][0],list)
 assert c.option['series'][0]['data'][0]==[1.+2**-52,'A',.5,1.5]
 assert _engine_Forest(d,'id','value','lo','hi',keys='id',selection='none').option['series'][0]['selectedMode'] is False
 assert _engine_Forest(d,'id','value','lo','hi',native={'xAxis':{'min':-9}}).option['xAxis']['min']==-9
 assert any('keys' in r['signature'] for c in _engine_discover('supplied uncertainty',limit=3) for r in c['routes'] if r['callable']=='Forest')

def test_interval_structural_refusals_and_entity_scope():
 d=data()
 for settings in ({'keys':42},{'keys':['missing']},{'keys':'id'},{'tooltip_fields':[]},{'tooltip_fields':['missing']},{'selection_group':42},{'selection_scope':'unknown'}):
  try:_engine_Forest(d,'id','value','lo','hi',**settings)
  except _engine_VIError:pass
  else:raise AssertionError(settings)
 assert _engine_Forest(d,'id','value','lo','hi',keys='id',selection_scope='entity').option['series'][0]['selectedMode']=='multiple'

def test_named_scientific_placement_survives_saved_and_frame_edits():
 d=data();c=_engine_Forest(d.head(2),'id','value','lo','hi',keys='id',width=720,height=350)
 assert (c.width,c.height)==(720,350)
 with tempfile.TemporaryDirectory() as tmp:
  opened=_engine_open_chart(c._evolve(d,time='time',keys='id').save(Path(tmp)/'sized.vi'))
  assert (opened.width,opened.height)==(720,350)
  assert (opened._evolve(interval=250).width,opened._evolve(d).height)==(720,350)
 geometry=_engine_Points3D(pl.DataFrame({'x':[1.],'y':[2.],'z':[3.]}),'x','y','z',width=600,height=360)
 assert (geometry.width,geometry.height)==(600,360)
 assert geometry.to_spec()['args']['height']==360
