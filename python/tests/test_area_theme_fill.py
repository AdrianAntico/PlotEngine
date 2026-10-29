import polars as pl
import visualization_intelligence as vi

def test_area_theme_gradient_restyle_archive_and_native_precedence(tmp_path):
 d=pl.DataFrame({'x':[0.,1.,2.],'y':[-0.,1.0000000000000002,3.],'other':[2.,3.,4.]})
 c=vi.Areas(dt=d,XVar='x',YVar='y')
 assert c.option['series'][0]['areaStyle']['color']['type']=='linear'
 assert c.data().equals(d)
 flat=c.customize(design='ink');assert isinstance(flat.option['series'][0]['areaStyle']['color'],str)
 grad=flat.customize(design='nocturne');assert grad.option['series'][0]['areaStyle']['color']['type']=='linear'
 p=tmp_path/'area.vi';grad.save(p);assert vi.open_chart(p).option==grad.option
 explicit=vi.Areas(dt=d,XVar='x',YVar='y',native=vi.options(**{'series[0].areaStyle.color':'#B01133'})).customize(design='nocturne')
 assert explicit.option['series'][0]['areaStyle']['color']=='#B01133'
 layered=vi.Lines(dt=d,XVar='x',YVar='y',layers=[vi.layer(y='other',type='area',native={'areaStyle':{'color':'#B01133'}})]).customize(design='copper')
 assert layered.option['series'][1]['areaStyle']['color']=='#B01133'
 assert layered.data().equals(d)
