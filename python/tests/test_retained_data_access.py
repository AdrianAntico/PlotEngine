# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
from pathlib import Path
import tempfile,math
import polars as pl


def test_reopened_player_exposes_exact_native_data_with_caller_ownership():
 d=pl.DataFrame({'t':[0,0,7,7],'id':['A','B']*2,'x':[-0.,1.+2**-52]*2,'y':[1.,2.,3.,4.]})
 c=_engine_Points(d.head(2),'x','y')._evolve(d,time='t',keys='id')
 with tempfile.TemporaryDirectory() as tmp:
  opened=_engine_open_chart(c.save(Path(tmp)/'source.vi'));read=opened.data()
  assert read.equals(d) and read.schema==d.schema and opened.data_refs==('data',)
  assert math.copysign(1.,read['x'][0])==-1. and read['x'][1]==1.+2**-52
  read.replace_column(3,pl.Series('y',[9.,9.,9.,9.]))
  assert opened.data().equals(d)
  changed=opened.data().with_columns(pl.when((pl.col('t')==7)&(pl.col('id')=='B')).then(pl.lit(4.25)).otherwise(pl.col('y')).alias('y'))
  updated=opened._evolve(changed);assert updated.data()['y'].to_list()==[1.,2.,3.,4.25]
  assert opened.data().equals(d)

def test_display_references_are_explicit_stable_and_caller_isolated():
 d=pl.DataFrame({'x':[1.],'y':[2.]});board=_engine_Display(_engine_Points(d,'x','y'),_engine_Lines(d,'x','y'))
 with tempfile.TemporaryDirectory() as tmp:
  opened=_engine_open_chart(board.save(Path(tmp)/'board.vi'))
  assert len(opened.data_refs)==2 and isinstance(opened.data_refs,tuple)
  assert all(opened.data(name).equals(d) for name in opened.data_refs)
  for name in (None,'missing',True):
   try:opened.data(name)
   except _engine_VIError as error:assert str(error).startswith('VI_DATA_REF:')
   else:raise AssertionError(name)
  first=opened.data_refs[0];changed=opened.data(first).with_columns(pl.lit(3.).alias('y'))
  updated=opened._replace_data(data_refs={first:changed})
  assert updated.data(first)['y'][0]==3. and updated.data(updated.data_refs[1])['y'][0]==2.
 assert d['y'][0]==2.

def test_native_without_retained_data_refuses_explicitly():
 chart=_engine_Chart({'series':[]});assert chart.data_refs==()
 try:chart.data()
 except _engine_VIError as error:assert str(error).startswith('VI_DATA_REF:')
 else:raise AssertionError('Invented retained observations')
