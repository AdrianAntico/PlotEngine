# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Scene as _engine_Scene
from plotengine.remaining import TransitionBoard as _engine_TransitionBoard
from plotengine.advanced import TransitionGraph as _engine_TransitionGraph
from plotengine.advanced import Transitions as _engine_Transitions
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
import polars as pl
import pytest


def tables():
 return pl.DataFrame({'id':['A','B'],'label':['First','Second']}),pl.DataFrame({'source':['A','A','B'],'target':['A','B','A'],'value':[0.,1.0000000000000002,-0.]})

def test_board_components_replay_and_edits(tmp_path):
 s,t=tables();h=pl.DataFrame({'state':['A','B'],'duration':[0.,1.],'value':[1.0000000000000002,-0.]});p=pl.DataFrame({'state':['A','B'],'time':[0.,2.],'value':[2.,3.]})
 c=_engine_TransitionBoard(s,t,focus='A',holding=h,populations=p,title='Supplied transitions');c.save(tmp_path/'a.vi');r=_engine_open_chart(tmp_path/'a.vi')
 assert len(r.charts)==4
 for a,b in zip(c.charts,r.charts):
  assert a.option['series']==b.option['series']
  assert len(a.data_refs)==len(b.data_refs)
  for ref in a.data_refs: assert any(a.data(ref).equals(b.data(other)) for other in b.data_refs)
 r=r._edit_view(0,title='Changed matrix');r.save(tmp_path/'b.vi');q=_engine_open_chart(tmp_path/'b.vi');assert q.charts[0].option['title']['text']=='Changed matrix'
 assert len(q.charts[0].option['series'][0]['data'])==3
 assert len(q.charts[1].option['series'][0]['links'])==2
 assert q.charts[0].option['series'][0]['data'][1]['value'][2]==1.0000000000000002

def test_explicit_transition_workflows(tmp_path):
 s,t=tables();g=_engine_TransitionGraph(s,t,value='value',focus='A');assert len(g.option['series'][0]['links'])==3;assert g.option['series'][0]['data'][0]['selected'] is True
 g.save(tmp_path/'g.vi');assert _engine_open_chart(tmp_path/'g.vi').option['series']==g.option['series']
 for display in ['grid','tabs','sections']:
  c=_engine_Transitions(s,t,value='value',display=display,focus='B');assert len(c.charts)==2
 with pytest.raises(_engine_VIError,match='focus'):_engine_TransitionGraph(s,t,focus='missing')
 with pytest.raises(_engine_VIError,match='graph-only'):_engine_Transitions(s,t,display='grid',layout='force')


def test_scene_explicit_layouts_and_supplied_coordinates(tmp_path):
 n=pl.DataFrame({'id':['A','B','C'],'label':['One','Two','Three'],'x':[-0.,1.0000000000000002,3.],'y':[1.,2.,0.]});e=pl.DataFrame({'source':['A','B','C'],'target':['B','C','A']})
 for layout in ['supplied','layered','force','circular']:
  c=_engine_Scene(n,e,layout=layout);c.save(tmp_path/(layout+'.vi'));r=_engine_open_chart(tmp_path/(layout+'.vi'));assert c.option['series']==r.option['series']
  assert r.data('nodes').equals(n)
  if layout=='supplied':
   nodes=next(s for s in c.option['series'] if s['id']=='vi-scene-nodes')['data']
   assert [x['value'][0] for x in nodes]==n['x'].to_list()
  if layout=='layered':
   nodes=next(s for s in c.option['series'] if s['id']=='vi-scene-nodes')['data']
   assert all(b['value'][0]-a['value'][0]>=(a['value'][2]+b['value'][2])/2 for a,b in zip(nodes,nodes[1:]))
 with pytest.raises(_engine_VIError,match='VI_SCENE_LAYOUT'):_engine_Scene(n,e,layout='typo')
 with pytest.raises(_engine_VIError,match='VI_SCENE_COORDINATE'):_engine_Scene(n,e,x='x')
 with pytest.raises(_engine_VIError,match='finite'):_engine_Scene(n.with_columns(pl.lit(float('inf')).alias('x')),e,layout='supplied')
