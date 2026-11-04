# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine import World as _public_World
from plotengine.core import open_chart as _engine_open_chart
from copy import deepcopy
import json
from zipfile import ZipFile,ZIP_DEFLATED
import polars as pl
import pytest


KEY='node:19:character:character2:VA'
def world():
 d=pl.DataFrame(dict(t=[0,0,7,7],id=['A','B']*2,x=[1.,2.]*2,y=[1.,2.,3.,4.]))
 return _public_World(d,[_engine_Points(d.head(2),'x','y'),_engine_Bars(d.head(2),'id','y')],time='t',keys='id')
def receipt(chart):
 f=chart._frames
 return dict(chart_id='engine',revision=2,status='applied',stage='render_finished',metadata_status='current',metadata=deepcopy(f['frames'][1]['metadata']),playback=dict(index=2,key=f['keys'][1],playing=False,in_sync=True,error=None),selection=dict(keys=[KEY],active=[KEY],latent=[]),error=None,recovery_required=False)
def test_selected_identities_save_reopen_and_edit_without_dataset_reconstruction(monkeypatch,tmp_path):
 w=world()
 with w.serve() as live:
  monkeypatch.setattr(live,'state',lambda *,index,timeout:receipt(w.charts[index]))
  snap=live.snapshot(capture_position=True)
 path=snap.save(tmp_path/'selected.vi');restored=_engine_open_chart(path)
 from plotengine.display import chart_payload
 assert all(chart_payload(c)['view_state']['selection']==[KEY] for c in restored.charts)
 assert all(c._frames['index']==2 for c in restored.charts)
 edited=restored._edit_view(0,title='Edited')._evolve(interval=125)
 assert all(chart_payload(c)['view_state']['selection']==[KEY] for c in edited.charts)
 assert edited.charts[1]._frames['frames'] is restored.charts[1]._frames['frames']
 with ZipFile(path) as z:stored=json.loads(z.read('visualization.json'))
 assert stored['view_state']['children'][0]['selection']==[KEY]
 assert stored['spec']==snap.to_spec() and all(c._selection_keys is None for c in w.charts)

def test_selection_changes_during_capture_refuse(monkeypatch):
 w=world()
 with w.serve() as live:
  calls=[]
  def read(*,index,timeout):
   r=receipt(w.charts[index]);calls.append(index)
   if len(calls)>2:r['selection']['keys']=[]
   return r
  monkeypatch.setattr(live,'state',read)
  with pytest.raises(_engine_VIError,match='VI_SNAPSHOT_CHANGED'):live.snapshot(capture_position=True)

def test_malformed_archive_ui_state_refuses(tmp_path):
 p=world().save(tmp_path/'original.vi')
 with ZipFile(p) as z:entries={n:z.read(n) for n in z.namelist()}
 content=json.loads(entries['visualization.json']);content['view_state']={'version':1,'children':[{'version':1,'selection':[1]},None]};entries['visualization.json']=json.dumps(content).encode()
 bad=tmp_path/'bad.vi'
 with ZipFile(bad,'w',ZIP_DEFLATED) as z:
  for n,v in entries.items():z.writestr(n,v)
 with pytest.raises(_engine_VIError,match='VI_VIEW_STATE'):_engine_open_chart(bad)


def test_static_capture_does_not_mutate_the_live_retained_object(monkeypatch):
 d=pl.DataFrame(dict(id=['A'],x=[-0.],y=[1.+2**-52]))
 chart=_engine_Points(d,'x','y',keys='id')
 with chart.serve() as live:
  observed=dict(chart_id='static',revision=2,status='applied',stage='render_finished',metadata_status='current',metadata=chart.metadata,selection=dict(keys=[KEY],active=[KEY],latent=[]),error=None,recovery_required=False)
  monkeypatch.setattr(live,'state',lambda **kwargs:deepcopy(observed))
  captured=live.snapshot(capture_position=True)
 assert chart._selection_keys is None and captured._selection_keys==(KEY,)
 assert captured._option is chart._option
 assert captured._datasets is chart._datasets


def test_composed_data_reference_edit_preserves_selected_identity_state(monkeypatch,tmp_path):
 w=world()
 with w.serve() as live:
  monkeypatch.setattr(live,'state',lambda *,index,timeout:receipt(w.charts[index]))
  captured=live.snapshot(capture_position=True)
 opened=_engine_open_chart(captured.save(tmp_path/'base.vi'))
 name=opened.data_refs[0];changed=opened.data(name).with_columns((pl.col('y')+1).alias('y'))
 revised=opened._replace_data(data_refs={name:changed})
 from plotengine.display import chart_payload
 assert all(chart_payload(c)['view_state']['selection']==[KEY] for c in revised.charts)
 assert opened.data(name)['y'].to_list()==[1.,2.,3.,4.]
 assert revised.data(name)['y'].to_list()==[2.,3.,4.,5.]
