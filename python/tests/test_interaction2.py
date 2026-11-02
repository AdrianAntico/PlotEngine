import polars as pl
import pytest
import visualization_intelligence as vi

def test_relationship_roles_replay_and_distinct_keys(tmp_path):
 n=pl.DataFrame({'id':['A','B'],'label':['A','B'],'x':[-0.,1.0000000000000002],'y':[0.,1.]});e=pl.DataFrame({'edge':['aa1','aa2','ab1','ab2'],'source':['A','A','A','A'],'target':['A','A','B','B'],'value':[2.,3.,-2.,-0.]})
 for build in [vi.Scene,vi.TransitionGraph]:
  c=build(n,e,x='x',y='y',value='value',relationship_id='edge');o=c.option['series'][0];assert o['viGraphRelations'];assert len({x['viKey'] for x in o['links']})==4
  assert all(x['viKey'].startswith('relationship:') for x in o['links']);assert all(x['viKey'].startswith('node:') for x in o['data'])
  f=tmp_path/(build.__name__+'.vi');c.save(f);r=vi.open_chart(f);assert r.option['series']==c.option['series']
 with pytest.raises(vi.VIError,match='RELATIONSHIP_IDENTITY'):vi.Scene(n,e.with_columns(pl.lit('duplicate').alias('edge')),relationship_id='edge')

def test_parallel_mixed_categories_preserves_source_and_domains(tmp_path):
 d=pl.DataFrame({'id':['a','b','c'],'x':[-0.,1.0000000000000002,3.],'category':['2','10','2'],'rank':pl.Series(['high','low','high'],dtype=pl.Enum(['low','medium','high']))})
 c=vi.Parallel(d,['x','category','rank'],id='id');axes=c.option['parallelAxis'];assert axes[0]['type']=='value';assert axes[1]['data']==['2','10'];assert axes[2]['data']==['low','medium','high'];assert all(a['type']=='category' for a in axes[1:]);assert c.data().equals(d)
 c.save(tmp_path/'p.vi');r=vi.open_chart(tmp_path/'p.vi');assert r.data().schema==d.schema;assert r.data().equals(d);assert r.option['parallelAxis']==axes
 with pytest.raises(vi.VIError,match='missing'):vi.Parallel(d.with_columns(pl.lit(None,dtype=pl.String).alias('category')),['x','category'])


def test_chord_supplied_masses_and_persistence(tmp_path):
 n=pl.DataFrame({'id':['A','B'],'label':['One','Two']});e=pl.DataFrame({'edge':['ab','ba','aa'],'source':['A','B','A'],'target':['B','A','A'],'value':[1.0000000000000002,2.,-0.]})
 c=vi.Chord(n,e,relationship_id='edge');assert c.option['series'][0]['type']=='chord';assert [x['value'] for x in c.option['series'][0]['links']]==e['value'].to_list();assert all('value' not in x for x in c.option['series'][0]['data'])
 c.save(tmp_path/'c.vi');r=vi.open_chart(tmp_path/'c.vi');assert r.data('relationships').equals(e);assert c.option['series']==r.option['series']
 with pytest.raises(vi.VIError,match='CHORD_VALUE'):vi.Chord(n,e.with_columns(pl.lit(-1.).alias('value')))
 with pytest.raises(vi.VIError,match='RELATIONSHIP_IDENTITY'):vi.Chord(n,pl.concat([e,e]))


def test_leaf_relationship_table_update_uses_existing_reference_grammar(tmp_path):
 n=pl.DataFrame({'id':['A','B'],'label':['A','B']});e=pl.DataFrame({'edge':['ab','ba'],'source':['A','B'],'target':['B','A'],'value':[1.,2.]})
 c=vi.TransitionGraph(n,e,value='value',relationship_id='edge');r=c.update(data_refs={'transitions':e.reverse()})
 assert r.data('transitions').equals(e.reverse());assert c.data('transitions').equals(e);assert r.data('states').equals(n)
 assert [q['viKey'] for q in r.option['series'][0]['links']]==list(reversed([q['viKey'] for q in c.option['series'][0]['links']]))
 r.save(tmp_path/'r.vi');assert vi.open_chart(tmp_path/'r.vi').data('transitions').equals(e.reverse())
 with pytest.raises(vi.VIError,match='VI_DATA_REF'):c.update(data_refs={'unknown':e})
