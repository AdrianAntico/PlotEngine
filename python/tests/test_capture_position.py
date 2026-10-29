from copy import deepcopy
import polars as pl
import pytest
import visualization_intelligence as vi

def make():
 d=pl.DataFrame(dict(t=[0,0,7,7],id=['A','B']*2,x=[1.,2.,1.,2.],y=[1.,2.,3.,4.]))
 return vi.World(d,vi.Points(d.head(2),'x','y'),vi.Bars(d.head(2),'id','y'),time='t',keys='id')

def receipt(chart,index=2):
 return dict(chart_id='chart',revision=7,status='applied',stage='render_finished',metadata_status='current',metadata=deepcopy(chart._frames['frames'][index-1]['metadata']),playback=dict(index=index,key=chart._frames['keys'][index-1],playing=False,in_sync=True,error=None),selection=dict(keys=[],active=[],latent=[]),error=None,recovery_required=False)

def test_capture_uses_proved_paused_indices_without_changing_live_recipe(monkeypatch,tmp_path):
 world=make()
 with world.serve() as live:
  calls=[]
  def state(*,index,timeout):calls.append((index,timeout));return receipt(world.charts[index])
  monkeypatch.setattr(live,'state',state)
  assert all(c._frames['index']==1 for c in live.snapshot().charts) and not calls
  captured=live.snapshot(capture_position=True)
  assert len(calls)==4 and all(c._frames['index']==2 for c in captured.charts)
  assert all(c._frames['index']==1 for c in live.snapshot().charts)
  reopened=vi.open_chart(captured.save(tmp_path/'paused.vi'))
  assert all(c._frames['index']==2 and c._option['dataset'][0]['source']['y']==[3.,4.] for c in reopened.charts)
  assert captured.charts[0]._frames['frames'] is world.charts[0]._frames['frames']

@pytest.mark.parametrize('patch,code',[
 ({'stage':'model_applied'},'VI_SNAPSHOT_UNSETTLED'),({'metadata_status':'unknown'},'VI_SNAPSHOT_CONTEXT'),
 ({'playback':{'playing':True}},'VI_SNAPSHOT_PLAYING'),({'playback':{'playing':False,'in_sync':False}},'VI_SNAPSHOT_UNSETTLED'),
 ({'metadata':{'frame':{'index':1}}},'VI_SNAPSHOT_CONTEXT')])
def test_unproved_or_playing_positions_refuse(monkeypatch,patch,code):
 world=make()
 with world.serve() as live:
  def state(*,index,timeout):r=receipt(world.charts[index]);r.update(deepcopy(patch));return r
  monkeypatch.setattr(live,'state',state)
  with pytest.raises(vi.VIError,match=code):live.snapshot(capture_position=True)

def test_changed_second_readback_and_pending_commands_refuse(monkeypatch):
 world=make()
 with world.serve() as live:
  calls=[]
  def state(*,index,timeout):
   r=receipt(world.charts[index]);calls.append(index)
   if len(calls)>2:r['revision']=8
   return r
  monkeypatch.setattr(live,'state',state)
  with pytest.raises(vi.VIError,match='VI_SNAPSHOT_CHANGED'):live.snapshot(capture_position=True)
  with live._cv:live._inflight.add(1)
  with pytest.raises(vi.VIError,match='VI_SNAPSHOT_PENDING'):live.snapshot(capture_position=True)
  with live._cv:live._inflight.clear()

def test_capture_deadline_and_flags_are_structural(monkeypatch):
 with make().serve() as live:
  with pytest.raises(TimeoutError,match='VI_TIMEOUT:'):live.snapshot(capture_position=True,timeout=0)
  with pytest.raises(vi.VIError,match='VI_SNAPSHOT:'):live.snapshot(capture_position=1)

def test_overlaid_position_selection_keeps_styles_and_controls():
 world=make().customize(title='Revised presentation')
 changed=world.charts[0].evolve(index=2)
 assert changed._option['title']['text']=='Revised presentation'
 assert changed._option['dataset'][0]['source']['y']==[3.,4.]
 assert changed._controls==world.charts[0]._controls
 with pytest.raises(vi.VIError,match='VI_FRAME_INDEX:'):world.charts[0].evolve(index=99)
