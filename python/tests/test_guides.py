import polars as pl
import pytest
import visualization_intelligence as vi

def supplied():
 return pl.DataFrame(dict(t=[0,2],id=['A','A'],x=[.1,.2],y=[1.,2.],heading=['First','Then'],text=['Observe the state.','Reverse to compare.'],lo=[-1.,-2.],hi=[1.,2.]))

def test_supplied_guide_rewinds_and_persists(tmp_path):
 d=supplied();w=vi.Points(d,'x','y').evolve(time='t',keys='id',guide={'heading':'heading','text':'text','xlim':['lo','hi']})
 assert 'First' in w._option['title']['subtext']
 v=w.evolve(index=2);assert 'Then' in v._option['title']['subtext']
 a=v._option['xAxis'];a=a[0]if isinstance(a,list)else a
 assert a['min']==-2. and a['max']==2.
 path=tmp_path/'guide.vi';v.save(path);o=vi.open_chart(path)
 assert 'Then' in o._option['title']['subtext']
 assert 'First' in o.evolve(index=1)._option['title']['subtext']
 assert o.data().equals(d)

def test_world_and_changed_guide_recompile():
 d=supplied();w=vi.World(d,vi.Points(d,'x','y'),time='t',keys='id',guide={'text':'text'},height=560)
 assert w.charts[0].height==560
 assert 'Observe' in w.charts[0]._option['title']['subtext']
 c=w.charts[0].evolve(guide={'heading':'heading'})
 assert 'First' in c._option['title']['subtext'] and 'Observe' not in c._option['title']['subtext']

@pytest.mark.parametrize('guide',[{'bad':'text'},{'text':['text']},{'xlim':['lo']},{'text':'missing'}])
def test_bad_guide_refuses(guide):
 with pytest.raises(ValueError):vi.Points(supplied(),'x','y').evolve(time='t',keys='id',guide=guide)
