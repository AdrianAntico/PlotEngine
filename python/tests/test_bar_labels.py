import polars as pl
import pytest
import visualization_intelligence as vi

@pytest.mark.parametrize('horizontal',[False,True])
def test_automatic_labels_follow_native_bar_endpoints_and_keep_tables(horizontal,tmp_path):
 d=pl.DataFrame({'category':['A','B','C'],'v':[-0.,-1.0000000000000002,3.]})
 c=vi.Bars(data=d,x='category',y='v',horizontal=horizontal)
 assert c.option['series'][0]['label']['position']=='outside'
 assert c.data().equals(d)
 c.save(tmp_path/'bars.vi');q=vi.open_chart(tmp_path/'bars.vi')
 assert q.option==c.option and q.data().equals(d)

def test_explicit_native_and_layer_positions_keep_priority():
 d=pl.DataFrame({'category':['A','B'],'a':[1,2],'b':[3,4]})
 c=vi.Bars(data=d,x='category',y='a',native={'series':[{'label':{'position':'inside'}}]})
 assert c.option['series'][0]['label']['position']=='inside'
 q=vi.Bars(data=d,x='category',y='a',layers=[vi.layer('b',type='bar',native={'label':{'color':'#ff00ff'}})])
 label=q.option['series'][1]['label']
 assert label['position']=='outside' and label['show'] is True and label['color']=='#ff00ff'
 r=vi.Bars(data=d,x='category',y='a',layers=[vi.layer('b',type='bar',native={'label':{'position':'inside','show':False}})])
 assert r.option['series'][1]['label']['position']=='inside'
 assert r.option['series'][1]['label']['show'] is False

def test_mixed_overlay_labels_are_quiet_unless_requested():
 d=pl.DataFrame({'category':['A','B'],'a':[92,78],'goal':[95,84]})
 q=vi.Bars(data=d,x='category',y='a',layers=[vi.layer('goal',type='scatter')])
 assert q.option['series'][0]['label']['show'] is False
 assert vi.Bars(data=d,x='category',y='a').option['series'][0]['label']['show'] is True
 p=vi.Bars(data=d,x='category',y='a',layers=[vi.layer('goal',type='scatter')],labels=True)
 assert p.option['series'][0]['label']['show'] is True
