# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine import World as _public_World
from copy import deepcopy
import polars as pl
import pytest



def world():
 d=pl.DataFrame(dict(t=[0,0,7,7,21,21]*2,branch=['tight']*6+['wide']*6,id=['A','B']*6,x=[-0.,1.+2**-52]*6,y=[float(i) for i in range(12)]))
 return _public_World(d,[_engine_Points(d.head(2),'x','y'),_engine_Bars(d.head(2),'id','y')],time='t',keys='id',scenario='branch')


def state(chart,position=2):
 return dict(chart_id='chart',revision=7,status='applied',stage='model_applied',metadata_status='current',metadata=deepcopy(chart._frames['frames'][position-1]['metadata']),playback=dict(index=position,key=chart._frames['keys'][position-1],playing=False,in_sync=True,error=None),error=None,recovery_required=False)


def harness(live,monkeypatch,position=2):
 calls=[]
 def send(op,**kw):
  calls.append((op,kw));return state(live.chart.charts[kw.get('index',0)],kw.get('frame',position))
 monkeypatch.setattr(live,'_send',send)
 return calls


def test_exact_coordinates_and_partial_scenario_reuse_supplied_registry(monkeypatch):
 w=world()
 with w.serve() as live:
  calls=harness(live,monkeypatch)
  r=live.seek(time=21,scenario='wide')
  assert calls[-1][0]=='seek' and calls[-1][1]['frame']==6 and r['playback']['index']==6
  calls.clear();live.seek(scenario='wide')
  assert [op for op,_ in calls]==['state','seek'] and calls[-1][1]['frame']==5
  assert w.charts[0]._frames['index']==1


def test_step_and_rewind_pause_without_fabricating_states(monkeypatch):
 with world().serve() as live:
  calls=harness(live,monkeypatch)
  result=live.step()
  assert [op for op,_ in calls]==['pause','seek'] and calls[-1][1]['frame']==3
  assert result['stage']=='model_applied'
  calls.clear();live.step(-1);assert calls[-1][1]['frame']==1
  calls.clear();live.rewind();assert calls[-1][1]['frame']==1


@pytest.mark.parametrize('args',[dict(time=99,scenario='tight'),dict(time='7',scenario='tight'),dict(time=7,scenario={'unknown':'tight'}),dict(frame=2,time=7)])
def test_unsupplied_or_ambiguous_coordinates_refuse(monkeypatch,args):
 with world().serve() as live:
  calls=harness(live,monkeypatch)
  with pytest.raises(_engine_VIError,match='VI_SEEK:'):live.seek(**args)
  assert not any(op=='seek' for op,_ in calls)


def test_boundary_and_unsettled_playback_refuse(monkeypatch):
 with world().serve() as live:
  calls=harness(live,monkeypatch,position=3)
  with pytest.raises(_engine_VIError,match='VI_STEP_BOUNDARY:'):live.step()
  assert [op for op,_ in calls]==['pause']
  monkeypatch.setattr(live,'_send',lambda op,**kw:dict(state(live.chart.charts[0]),playback={'playing':True}))
  with pytest.raises(_engine_VIError,match='VI_NAV_STATE:'):live.step()


def test_flags_and_native_context_refuse_before_commands(monkeypatch):
 with world().serve() as live:
  calls=harness(live,monkeypatch)
  for value in [True,0,1.5]:
   with pytest.raises(_engine_VIError,match='VI_STEP:'):live.step(value)
  with pytest.raises(_engine_VIError,match='VI_INDEX:'):live.seek(time=7,scenario='tight',index='0')
  assert not calls


def test_nanosecond_coordinates_use_native_polars_scalar_without_truncation(monkeypatch):
 times=pl.Series('t',[1700000000000000001,1700000000000000002],dtype=pl.Int64).cast(pl.Datetime('ns'))
 d=pl.DataFrame(dict(id=['A','A'],x=[1.,2.],y=[3.,4.])).with_columns(times)
 chart=_engine_Points(d.head(1),'x','y')._evolve(d,time='t',keys='id')
 with chart.serve() as live:
  calls=[];monkeypatch.setattr(live,'_send',lambda op,**kw:calls.append((op,kw)) or {})
  live.seek(time=times.slice(1,1));assert calls[-1][1]['frame']==2
  with pytest.raises(_engine_VIError,match='VI_SEEK:'):live.seek(time=times[1])


def test_context_changed_after_pause_refuses_before_seek_admission(monkeypatch):
 w=world()
 with w.serve() as live:
  def pause(**kwargs):
   prior=state(w.charts[0]);live._templates[0]=w.charts[0]._customize(title='Concurrent');return prior
  monkeypatch.setattr(live,'pause',pause)
  with pytest.raises(_engine_VIError,match='VI_NAV_CHANGED:'):live.step()
  assert live._sequence==0 and live._commands.empty()


def test_context_changed_during_encoding_has_no_sequence_or_pending_ownership(monkeypatch):
 import plotengine.live as module
 with world().serve() as live:
  context=live._navigation_context(0);original=module.dumps
  def encode(value,**kwargs):
   wire=original(value,**kwargs);live._template_versions[0]=1;return wire
  monkeypatch.setattr(module,'dumps',encode)
  with pytest.raises(_engine_VIError,match='VI_NAV_CHANGED:'):live._send('seek',frame=2,timeout=0,_context=context)
  assert live._sequence==0 and live._commands.empty() and not live._waiters and not live._inflight


@pytest.mark.parametrize('timeout',[float('inf'),float('nan'),True,-1])
def test_navigation_deadline_refusal(timeout):
 with world().serve() as live:
  with pytest.raises(_engine_VIError,match='VI_NAV_TIMEOUT:'):live.step(timeout=timeout)


def test_play_defaults_preserve_registered_cadence_and_loop(monkeypatch):
 with world().serve() as live:
  calls=harness(live,monkeypatch)
  live.play();assert calls[-1][1]['settings']=={}
  live.play(interval=125,loop=True);assert calls[-1][1]['settings']==dict(interval=125,loop=True)
  for invalid in [True,0,15,float('nan')]:
   with pytest.raises(_engine_VIError,match='VI_PLAY:'):live.play(interval=invalid)
