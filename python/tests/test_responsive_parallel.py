# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Candles as _engine_Candles
from plotengine.remaining import Parallel as _engine_Parallel
from plotengine.core import open_chart as _engine_open_chart
import polars as pl


def test_ten_dimension_mobile_uses_native_vertical_axes_without_data_changes(tmp_path):
 d=pl.DataFrame({f'Long dimension {i}':[float(j)*10**i for j in range(12)] for i in range(10)})
 c=_engine_Parallel(d,d.columns);source=c.option['dataset']
 phone,tablet=c.option['media'][:2]
 assert phone['option']['parallel']['layout']=='vertical'
 assert tablet['option']['parallel']['layout']=='horizontal'
 assert len(phone['option']['parallelAxis'])==10
 for raw,a in zip(d.columns,phone['option']['parallelAxis']):assert ''.join(a['name'].split())==''.join(raw.split())
 for theme in ['journal','blueprint','nocturne']:
  c=c._customize(theme=theme);assert c.option['dataset']==source
  assert c.option['media'][0]['option']['parallel']['layout']=='vertical'
 c.save(tmp_path/'ten.vi');assert _engine_open_chart(tmp_path/'ten.vi').option['dataset']==source
 own=c._customize(native={'parallel':{'layout':'horizontal','left':70}})
 assert own.option['media'][0]['option']['parallel']['layout']=='horizontal'
 assert own.option['media'][0]['option']['parallel']['left']==70

def test_dense_parallel_keeps_all_dimensions_and_exact_values(tmp_path):
 d=pl.DataFrame({f'Long dimension {i}':[float(j)*10**i for j in range(640)] for i in range(6)})
 c=_engine_Parallel(d,d.columns);source=c.option['dataset'];axes=c.option['parallelAxis']
 assert c.option['series'][0]['lineStyle']==dict(width=.9,opacity=.12)
 narrow=c.option['media'][0]['option']
 assert [a['nameLocation'] for a in narrow['parallelAxis']]==['end','start']*3
 assert narrow['parallelAxis'][0]['nameTextStyle']['align']=='left'
 assert narrow['parallelAxis'][-1]['nameTextStyle']['align']=='right'
 assert all('splitNumber' not in a and 'min' not in a and 'max' not in a for a in narrow['parallelAxis'])
 for raw,a in zip(d.columns,narrow['parallelAxis']):assert ''.join(a['name'].split())==''.join(raw.split())
 assert all('min' not in a and 'max' not in a for a in axes)
 c=c._customize(theme='journal');assert c.option['dataset']==source
 c.save(tmp_path/'dense.vi');assert _engine_open_chart(tmp_path/'dense.vi').option['dataset']==source
 own=_engine_Parallel(d,d.columns,opacity=.7,line_width=3,native={'media':[{'query':{'maxWidth':500},'option':{'parallel':{'left':90}}}]})
 assert own.option['series'][0]['lineStyle']['opacity']==.7
 assert own.option['media'][0]['option']['parallel']['left']==90
 own=c._customize(native={'parallelAxis':[{'axisLabel':{'formatter':'OWN','fontSize':15}}]})
 assert own.option['media'][0]['option']['parallelAxis'][0]['axisLabel']['formatter']=='OWN'
 assert own._customize(theme='aurora').option['media'][0]['option']['parallelAxis'][0]['axisLabel']['fontSize']==15

def test_theme_change_resets_axis_glow_and_candles_keep_name_room():
 d=pl.DataFrame({'day':['a','b'],'open':[2.,3.],'close':[3.,2.],'low':[1.,1.],'high':[4.,4.]})
 c=_engine_Candles(d,'day')._customize(theme='journal')
 assert c.option['xAxis']['nameTextStyle']['textShadowBlur']==0
 assert c.option['grid']['left']==60
 own=_engine_Candles(d,'day',native={'grid':{'left':88},'xAxis':{'nameTextStyle':{'textShadowBlur':7}}})._customize(theme='journal')
 assert own.option['grid']['left']==88
 assert own.option['xAxis']['nameTextStyle']['textShadowBlur']==7
