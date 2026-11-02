import math
import polars as pl
import pytest
import visualization_intelligence as vi

def charts():
 return [vi.Radar(pl.DataFrame({'a':[1.0000000000000002],'b':[2.],'c':[-0.]}),['a','b','c'],dict(a=[0,3],b=[0,3],c=[-1,1])),vi.Calendar(pl.DataFrame({'day':['2026-01-01','2026-01-03'],'v':[1.0000000000000002,None]}),'day','v'),vi.Tree(pl.DataFrame({'id':['root','a','b'],'parent':[None,'root','root'],'value':[1.,-2.,None]}),value='value'),vi.Bar3D(pl.DataFrame({'x':[-0.,1.],'y':[0.,1.],'z':[-2.,1.0000000000000002]}),'x','y','z')]

@pytest.mark.parametrize('i',range(4))
def test_native_family_replay_and_customize(i,tmp_path):
 z=charts()[i];p=tmp_path/'saved.vi';z.save(p);r=vi.open_chart(p)
 assert r.option['series']==z.option['series']
 e=r.customize(title='Edited');assert e.option['series']==r.option['series']
 assert any(type(s)==dict for s in z.option['series'])


def test_radar_explicit_scales_no_normalization():
 z=charts()[0];assert z.option['series'][0]['data'][0]['value']==[1.0000000000000002,2.,-0.]
 assert math.copysign(1,z.option['series'][0]['data'][0]['value'][2])==-1
 d=pl.DataFrame({'a':[1.],'b':[2.],'c':[3.]})
 with pytest.raises(vi.VIError,match='BOUNDS'):vi.Radar(d,['a','b','c'],dict(a=[0,1],b=[0,1],c=[0,1]))


def test_calendar_missing_and_duplicate_contract():
 z=charts()[1];assert z.option['series'][0]['data']==[['2026-01-01',1.0000000000000002],['2026-01-03',None]]
 for days in [['2026-02-30'],['2026-01-01','2026-01-01']]:
  with pytest.raises(vi.VIError):vi.Calendar(pl.DataFrame({'d':days,'v':[1.]*len(days)}),'d','v')


def test_tree_preserves_topology_and_annotations():
 z=charts()[2];r=z.option['series'][0]['data'][0]
 assert r['id']=='root' and [v['id'] for v in r['children']]==['a','b']
 assert [v['value'] for v in r['children']]==[-2.,None]
 for parents in [['b','a'],[None,'missing']]:
  with pytest.raises(vi.VIError):vi.Tree(pl.DataFrame({'id':['a','b'],'parent':parents}))


def test_bar3d_duplicates_refuse_without_aggregation():
 with pytest.raises(vi.VIError,match='CELL'):vi.Bar3D(pl.DataFrame({'x':[0.,0.],'y':[1.,1.],'z':[2.,3.]}),'x','y','z')


def test_existing_discovery_and_group_display():
 for name in ['radar','tree','calendar','bar3D']:
  assert any(row['python_available'] for row in vi.capabilities('echarts.'+name))
 d=pl.DataFrame({'a':[1.,2.],'b':[2.,1.],'c':[3.,2.],'g':['A','B']})
 z=vi.Radar(d,['a','b','c'],dict(a=[0,4],b=[0,4],c=[0,4]),group='g',display='grid')
 assert len(z.charts)==2

@pytest.mark.parametrize('family,columns,mapping,args',[
 ('echarts.radar',{'a':[1.],'b':[2.],'c':[3.]},{'variables':['a','b','c']},{'bounds':{'a':[0,4],'b':[0,4],'c':[0,4]}}),
 ('echarts.tree',{'id':['r','a'],'parent':[None,'r']},{},{}),
 ('echarts.calendar',{'day':['2026-01-01'],'v':[-0.]},{'date':'day','value':'v'},{}),
 ('echarts.bar3D',{'x':[0.],'y':[0.],'z':[-2.]},{'x':'x','y':'y','z':'z'},{}),
])
def test_native_family_shared_spec_routes(family,columns,mapping,args):
 z=vi.from_spec(vi.spec(family,'d',mapping=mapping,args=args,native={'title':{'text':'Native'}}),{'d':pl.DataFrame(columns)})
 assert z.option['title']['text']=='Native'
