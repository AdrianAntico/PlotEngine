import polars as pl
import pytest
import visualization_intelligence as vi

def tables():
 return pl.DataFrame({'id':['A','B'],'label':['First','Second']}),pl.DataFrame({'source':['A','A','B'],'target':['A','B','A'],'value':[0.,1.0000000000000002,-0.]})

def test_board_components_replay_and_edits(tmp_path):
 s,t=tables();h=pl.DataFrame({'state':['A','B'],'duration':[0.,1.],'value':[1.0000000000000002,-0.]});p=pl.DataFrame({'state':['A','B'],'time':[0.,2.],'value':[2.,3.]})
 c=vi.TransitionBoard(s,t,focus='A',holding=h,populations=p,title='Supplied transitions');c.save(tmp_path/'a.vi');r=vi.open_chart(tmp_path/'a.vi')
 assert len(r.charts)==4
 for a,b in zip(c.charts,r.charts):
  assert a.option['series']==b.option['series']
  assert len(a.data_refs)==len(b.data_refs)
  for ref in a.data_refs: assert any(a.data(ref).equals(b.data(other)) for other in b.data_refs)
 r=r.edit_view(0,title='Changed matrix');r.save(tmp_path/'b.vi');q=vi.open_chart(tmp_path/'b.vi');assert q.charts[0].option['title']['text']=='Changed matrix'
 assert len(q.charts[0].option['series'][0]['data'])==3
 assert len(q.charts[1].option['series'][0]['links'])==2
 assert q.charts[0].option['series'][0]['data'][1]['value'][2]==1.0000000000000002

def test_explicit_transition_workflows(tmp_path):
 s,t=tables();g=vi.TransitionGraph(s,t,value='value',focus='A');assert len(g.option['series'][0]['links'])==3;assert g.option['series'][0]['data'][0]['selected'] is True
 g.save(tmp_path/'g.vi');assert vi.open_chart(tmp_path/'g.vi').option['series']==g.option['series']
 for display in ['grid','tabs','sections']:
  c=vi.Transitions(s,t,value='value',display=display,focus='B');assert len(c.charts)==2
 with pytest.raises(vi.VIError,match='focus'):vi.TransitionGraph(s,t,focus='missing')
 with pytest.raises(vi.VIError,match='graph-only'):vi.Transitions(s,t,display='grid',layout='force')


def test_scene_explicit_layouts_and_supplied_coordinates(tmp_path):
 n=pl.DataFrame({'id':['A','B','C'],'label':['One','Two','Three'],'x':[-0.,1.0000000000000002,3.],'y':[1.,2.,0.]});e=pl.DataFrame({'source':['A','B','C'],'target':['B','C','A']})
 for layout in ['supplied','layered','force','circular']:
  c=vi.Scene(n,e,layout=layout);c.save(tmp_path/(layout+'.vi'));r=vi.open_chart(tmp_path/(layout+'.vi'));assert c.option['series']==r.option['series']
  assert r.data('nodes').equals(n)
  if layout=='supplied':assert [x['x'] for x in c.option['series'][0]['data']]==n['x'].to_list()
  if layout=='layered':assert c.option['series'][0]['layout']=='none';assert [z['x'] for z in c.option['series'][0]['data']]==[0,1,2]
 with pytest.raises(vi.VIError,match='VI_SCENE_LAYOUT'):vi.Scene(n,e,layout='typo')
 with pytest.raises(vi.VIError,match='VI_SCENE_COORDINATE'):vi.Scene(n,e,x='x')
 with pytest.raises(vi.VIError,match='VI_MISSING_GEOMETRY'):vi.Scene(n.with_columns(pl.lit(float('inf')).alias('x')),e,layout='supplied')
