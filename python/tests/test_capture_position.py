# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Points as _engine_Points
from plotengine import World as _public_World
import plotengine as vi
from copy import deepcopy
import polars as pl
import pytest

from plotengine._data import VIError

def make():
 d=pl.DataFrame(dict(t=[0,0,7,7],id=['A','B']*2,x=[1.,2.,1.,2.],y=[1.,2.,3.,4.]))
 return _public_World(d,[_engine_Points(d.head(2),'x','y'),_engine_Bars(d.head(2),'id','y')],time='t',keys='id')

def receipt(chart,index=2):
 return dict(chart_id='chart',revision=7,status='applied',stage='render_finished',metadata_status='current',metadata=deepcopy(chart._frames['frames'][index-1]['metadata']),playback=dict(index=index,key=chart._frames['keys'][index-1],playing=False,in_sync=True,error=None),selection=dict(keys=[],active=[],latent=[]),error=None,recovery_required=False)

def test_capture_uses_proved_paused_indices_without_changing_live_recipe(monkeypatch,tmp_path):
 world=make()
 with vi.Live(world) as live:
  calls=[]
  def state(*,index,timeout):calls.append((index,timeout));return receipt(world.charts[index])
  monkeypatch.setattr(live,'state',state)
  assert all(c._frames['index']==1 for c in live.snapshot().charts) and not calls
  captured=vi.Snapshot(live)
  assert len(calls)==4 and all(c._frames['index']==2 for c in captured.charts)
  assert all(c._frames['index']==1 for c in live.snapshot().charts)
  vi.Save(captured,tmp_path/'paused.vi')
  reopened=vi.Open(tmp_path/'paused.vi')
  assert all(c._frames['index']==2 and c._option['dataset'][0]['source']['y']==[3.,4.] for c in reopened.charts)
  assert captured.charts[0]._frames['frames'] is world.charts[0]._frames['frames']

@pytest.mark.parametrize('patch,code',[
 ({'stage':'model_applied'},'VI_SNAPSHOT_UNSETTLED'),({'metadata_status':'unknown'},'VI_SNAPSHOT_CONTEXT'),
 ({'playback':{'playing':True}},'VI_SNAPSHOT_PLAYING'),({'playback':{'playing':False,'in_sync':False}},'VI_SNAPSHOT_UNSETTLED'),
 ({'metadata':{'frame':{'index':1}}},'VI_SNAPSHOT_CONTEXT')])
def test_unproved_or_playing_positions_refuse(monkeypatch,patch,code):
 world=make()
 with vi.Live(world) as live:
  def state(*,index,timeout):r=receipt(world.charts[index]);r.update(deepcopy(patch));return r
  monkeypatch.setattr(live,'state',state)
  with pytest.raises(VIError,match=code):vi.Snapshot(live)

def test_changed_second_readback_and_pending_commands_refuse(monkeypatch):
 world=make()
 with vi.Live(world) as live:
  calls=[]
  def state(*,index,timeout):
   r=receipt(world.charts[index]);calls.append(index)
   if len(calls)>2:r['revision']=8
   return r
  monkeypatch.setattr(live,'state',state)
  with pytest.raises(VIError,match='VI_SNAPSHOT_CHANGED'):vi.Snapshot(live)
  with live._cv:live._inflight.add(1)
  with pytest.raises(VIError,match='VI_SNAPSHOT_PENDING'):vi.Snapshot(live)
  with live._cv:live._inflight.clear()

def test_capture_deadline_and_flags_are_structural(monkeypatch):
 with vi.Live(make()) as live:
  with pytest.raises(TimeoutError,match='VI_TIMEOUT:'):vi.Snapshot(live,timeout=0)
  with pytest.raises(VIError,match='VI_SNAPSHOT:'):live.snapshot(capture_position=1)

def test_overlaid_position_selection_keeps_styles_and_controls():
 world=vi.Update(make(),TitleParams=vi.TitleParams(text='Revised presentation'))
 changed=world.charts[0]._evolve(index=2)
 assert changed._option['title']['text']=='Revised presentation'
 assert changed._option['dataset'][0]['source']['y']==[3.,4.]
 assert changed._controls==world.charts[0]._controls
 with pytest.raises(VIError,match='VI_FRAME_INDEX:'):world.charts[0]._evolve(index=99)
