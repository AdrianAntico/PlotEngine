# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Bars as _engine_Bars
from plotengine.core import Chart as _engine_Chart
from plotengine.advanced import Forest as _engine_Forest
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine import World as _public_World
from plotengine.core import open_chart as _engine_open_chart
import math
from pathlib import Path
import polars as pl
import pytest


def supplied():
 return pl.DataFrame(dict(t=[0,0,7,7],id=['A','B']*2,x=[-0.,1.+2**-52]*2,y=[1.,2.,3.,4.],lower=[0.,1.,2.,3.],upper=[2.,3.,4.,5.]))

def test_world_common_lifecycle_exact_values_and_isolated_groups(tmp_path):
 d=supplied();a=_engine_Points(d.head(2),'x','y');b=_engine_Bars(d.head(2),'id','y');original=a.to_spec()
 w=_public_World(d,[a,b],time='t',keys='id',interval=250)
 assert w.to_spec()['family']=='board' and w.charts[0]._frames['group']==w.charts[1]._frames['group']
 assert w.charts[0]._controls['group']==w.charts[1]._controls['group']
 assert w.charts[0]._frames['group']!=_public_World(d,a,time='t',keys='id').charts[0]._frames['group']
 assert a.to_spec()==original and not a._frames and d.equals(supplied())
 opened=_engine_open_chart(w.save(tmp_path/'world.vi'))
 assert opened.to_spec()==w.to_spec()
 for name in opened.data_refs:assert opened.data(name).equals(d)
 changed=d.with_columns(pl.when((pl.col('t')==7)&(pl.col('id')=='B')).then(pl.lit(4.25)).otherwise(pl.col('y')).alias('y'))
 updated=opened._replace_data(changed)._evolve(index=2,interval=400)
 assert all(c._frames['index']==2 and c._frames['interval']==400 for c in updated.charts)
 assert all(c.data().equals(changed) for c in updated.charts)
 assert all(c.data().equals(d) for c in opened.charts)
 assert math.copysign(1.,opened.charts[0].data()['x'][0])==-1.
 assert opened.charts[0].data()['x'][1]==1.+2**-52

def test_world_supplied_intervals_and_scenarios(tmp_path):
 d=supplied().with_columns(pl.Series('scenario',['base','base','other','other']))
 w=_public_World(d,_engine_Forest(d.head(2),'id','y','lower','upper'),time='t',keys='id',scenario='scenario',playback_group='g',selection_group='s')
 c=w.charts[0];assert c._controls['group']=='s' and c._frames['group']=='g'
 assert len(c._frames['navigation']['scenarios'])==2
 assert c._frames['frames'][1]['widget']['option']['series'][0]['data'][1]['value'][0::2]==[4.,3.] and c._frames['frames'][1]['widget']['option']['series'][0]['data'][1]['value'][3]==5.
 assert _engine_open_chart(w.save(tmp_path/'bounds.vi')).to_spec()==w.to_spec()

@pytest.mark.parametrize('call',[lambda d:_public_World(d,[],time='t',keys='id'),lambda d:_public_World(d,_engine_Chart({}),time='t',keys='id'),lambda d:_public_World(d,_engine_Points(d,'x','y'),time='t',keys='id',columns=True),lambda d:_public_World(d,_engine_Points(d,'x','y'),time='t',keys='id',linked_selection=1)])
def test_world_structural_refusals(call):
 with pytest.raises(_engine_VIError,match='VI_WORLD:'):call(supplied())

def test_targeted_edit_keeps_untouched_players_and_reopens(tmp_path):
 d=supplied();w=_public_World(d,[_engine_Points(d.head(2),'x','y',title='Outcomes'),_engine_Bars(d.head(2),'id','y',title='Allocations')],time='t',keys='id')
 revised=w._edit_view('Outcomes',title='Changed outcome view')
 assert revised.charts[1] is w.charts[1]
 assert revised.charts[0]._frames['frames'] is w.charts[0]._frames['frames'] or revised.charts[0]._frames['frames']==w.charts[0]._frames['frames']
 assert w.charts[0]._option['title']['text']=='Outcomes'
 assert _engine_open_chart(revised.save(tmp_path/'one-view.vi')).charts[0]._option['title']['text']=='Changed outcome view'
 for index in (-1,True,'absent',2):
  with pytest.raises(_engine_VIError,match='VI_VIEW:'):w._edit_view(index,title='bad')

@pytest.mark.parametrize('constructor',[_engine_Lines,_engine_Areas])
def test_named_line_markers_are_retained_through_world_edit_and_reopen(constructor,tmp_path):
 d=supplied();template=constructor(d.head(2),'x','y',show_symbol=True,symbol_size=10,smooth=False,line_width=3)
 w=_public_World(d,template,time='t',keys='id')
 reopened=_engine_open_chart(w.save(tmp_path/'markers.vi'))
 for frame in reopened.charts[0]._frames['frames']:
  series=frame['widget']['option']['series'][0]
  assert series['showSymbol'] is True and series['symbolSize']==10 and series['smooth'] is False and series['lineStyle']['width']==3
 with pytest.raises(_engine_VIError,match='VI_STYLE:'):constructor(d,'x','y',show_symbol='yes')

def test_visible_caption_uses_existing_native_subtitle_and_explicit_overrides_win(tmp_path):
 d=supplied();w=_public_World(d,_engine_Lines(d.head(2),'x','y',show_symbol=True),time='t',keys='id',caption='Fixture only\nNo scientific authority')
 opened=_engine_open_chart(w.save(tmp_path/'caption.vi'))
 assert all(f['widget']['option']['title']['subtext']=='Fixture only\nNo scientific authority' for f in opened.charts[0]._frames['frames'])
 overridden=_public_World(d,_engine_Points(d.head(2),'x','y',native={'title':{'subtext':'Explicit owner scope'}}),time='t',keys='id',caption='Default scope')
 assert overridden.charts[0]._option['title']['subtext']=='Explicit owner scope'
 assert 'Fixture only' in opened.to_html()
