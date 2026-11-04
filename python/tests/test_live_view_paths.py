# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine.experience import Tabs as _engine_Tabs
from plotengine._data import VIError as _engine_VIError
from plotengine import World as _public_World
from concurrent.futures import ThreadPoolExecutor
import polars as pl
import pytest

from test_live_ordering import command,ack

def world():
 d=pl.DataFrame(dict(t=[0,0,7,7],id=['A','B']*2,x=[-0.,1.+2**-52]*2,y=[1.,2.,3.,4.]))
 w=_public_World(d,[_engine_Points(d.head(2),'x','y',title='Phase'),_engine_Bars(d.head(2),'id','y',title='Magnitude')],time='t',keys='id')
 return _engine_Tabs(_engine_Lines(d.head(2),'x','y'),w,titles=['Context','Dynamics'])

@pytest.mark.parametrize('view',[('Dynamics','Phase'),[1,0]])
def test_live_nested_presentation_uses_existing_frame_overlay_for_only_target(view):
 w=world()
 with w.serve()as live,ThreadPoolExecutor(max_workers=1)as pool:
  old=dict(live._templates);call=pool.submit(live._customize,view=view,title='Revised phase',x_label='Real component')
  cmd=command(live);assert cmd['op']=='frame_style' and cmd['index']==1
  assert 'chart'not in cmd and 'charts'not in cmd and 'dataset'not in cmd
  state=ack(live,cmd);assert call.result(timeout=3)==state
  assert live._templates[0] is old[0] and live._templates[2] is old[2]
  assert live._templates[1]._frames['frames'] is old[1]._frames['frames']
  assert old[1].data()['x'].to_list()==[-0.,1.+2**-52]*2
  assert live.snapshot().charts[1].charts[0].option['title']['text']=='Revised phase'
  assert w.charts[1].charts[0].option['title']['text']=='Phase'

def test_live_static_title_selector_uses_existing_style_protocol_and_preserves_indices():
 w=world()
 with w.serve()as live,ThreadPoolExecutor(max_workers=1)as pool:
  old=dict(live._templates);call=pool.submit(live._customize,view='Context',title='Context edited')
  cmd=command(live);assert cmd['op']=='style'and cmd['index']==0;ack(live,cmd);call.result(timeout=3)
  assert live._templates[1]is old[1]and live._templates[2]is old[2]
  call=pool.submit(live._customize,index=2,title='Legacy index')
  cmd=command(live);assert cmd['index']==2;ack(live,cmd);call.result(timeout=3)

@pytest.mark.parametrize('view',[(),[],True,('Missing',),('Dynamics',),('Context',0),(1,8),(1,False)])
def test_invalid_or_nonleaf_path_refuses_before_admission(view):
 with world().serve()as live:
  before=dict(live._templates)
  with pytest.raises(_engine_VIError,match='VI_VIEW'):live._customize(view=view,title='No send',timeout=0)
  assert live._sequence==0 and live._templates==before and not live._inflight

@pytest.mark.parametrize('index',[1,True,0.0])
def test_explicit_view_and_nondefault_index_refuse(index):
 with world().serve()as live:
  with pytest.raises(_engine_VIError,match='VI_VIEW'):live._customize(view=('Dynamics','Phase'),index=index,title='No send',timeout=0)
  assert live._sequence==0

def test_single_chart_view_selector_requires_a_display():
 d=pl.DataFrame(dict(x=[1.],y=[2.]))
 with _engine_Lines(d,'x','y').serve()as live:
  with pytest.raises(_engine_VIError,match='VI_VIEW'):live._customize(view=0,title='No send',timeout=0)
  assert live._sequence==0
