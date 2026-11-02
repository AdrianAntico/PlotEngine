import pytest, polars as pl
import visualization_intelligence as vi
def d():return pl.DataFrame(dict(x=['A','B','A','B'],y=['P','P','Q','Q'],v=[-0.,1.0000000000000002,None,-1.]))
def area():return vi.Areas(pl.DataFrame(dict(x=[0,1,2],a=[-0.,1.0000000000000002,3.],b=[2.,None,4.])),'x',['a','b'],theme='nocturne')
def test_heatmap_aliases_domain_missing_and_reopen(tmp_path):
 c=vi.Heatmap(data=d(),x='x',y='y',value='v',domain=(-1,1),theme='nocturne',palette=['#3182bd','#f8fafc','#ef6a55'])
 assert c.data().equals(d()) and c.option['series'][0]['data'][2][2] is None
 assert c.option['visualMap']['min']==-1 and c.option['visualMap']['max']==1
 assert c.option['visualMap']['orient']=='horizontal'
 assert c.option['series'][0]['label']['show']
 c.save(tmp_path/'matrix.vi');o=vi.open_chart(tmp_path/'matrix.vi');assert o.option==c.option and o.data().equals(d())
 r=c.customize(theme='copper');assert r.data().equals(d()) and r.option['visualMap']['min']==-1
 assert c.to_spec()['args']['domain']==[-1,1] or tuple(c.to_spec()['args']['domain'])==(-1,1)
@pytest.mark.parametrize('domain',[(-1,-1),(2,1),[0,float('inf')],True,[0]])
def test_domain_refusals(domain):
 with pytest.raises(vi.VIError,match='VI_HEATMAP'):vi.Heatmap(d(),'x','y','v',domain=domain)
def test_explicit_native_heat_style_wins():
 c=vi.Heatmap(d(),'x','y','v',cell_border_width=1,native={'series':[{'itemStyle':{'borderWidth':3}}],'visualMap':{'orient':'vertical'}})
 assert c.option['series'][0]['itemStyle']['borderWidth']==3 and c.option['visualMap']['orient']=='vertical'
def test_large_matrix_labels_are_quiet():
 c=vi.Heatmap(pl.DataFrame(dict(x=list(range(101)),y=['A']*101,v=list(range(101)))),'x','y','v')
 assert not c.option['series'][0]['label']['show']
def test_area_fill_controls_target_save_and_native(tmp_path):
 c=area();q=c.customize(series='b',fill_opacity=.8,area_gradient=False)
 assert q.option['series'][1]['areaStyle']['opacity']==.8
 assert isinstance(q.option['series'][1]['areaStyle']['color'],str)
 assert q.option['series'][0]==c.option['series'][0] and q.data().equals(c.data())
 q.save(tmp_path/'area.vi');o=vi.open_chart(tmp_path/'area.vi');assert o.option==q.option
 z=c.customize(fill_opacity=.6,area_gradient=True,native={'series':[{'areaStyle':{'opacity':.9}}]})
 assert z.option['series'][0]['areaStyle']['opacity']==.9
def test_area_constructor_and_layer_opacity():
 c=vi.Areas(pl.DataFrame(dict(x=[0,1],a=[1.,2.],b=[2.,3.])),'x','a',fill_opacity=.5,layers=[vi.layer('b',type='area',opacity=.2)])
 assert c.option['series'][0]['areaStyle']['opacity']==.5
 l=vi.Areas(pl.DataFrame(dict(x=[0,1],a=[1.,2.],b=[2.,3.])),'x','a',layers=[vi.layer('b',type='area',opacity=.2)])
 assert l.option['series'][1]['areaStyle']['opacity']==.2 and 'opacity'not in l.option['series'][1]['itemStyle']
@pytest.mark.parametrize('v',[-.1,1.1,True,float('nan')])
def test_fill_refusals(v):
 with pytest.raises(vi.VIError,match='VI_STYLE'):area().customize(fill_opacity=v)

def test_area_markers_are_quiet_and_explicit_show_wins():
 c=area();assert all(not s['showSymbol']for s in c.option['series'])
 d=pl.DataFrame(dict(x=[0,1],y=[1,2]));assert vi.Areas(d,'x','y',show_symbol=True).option['series'][0]['showSymbol']
def test_fill_choice_survives_theme_change():
 c=area().customize(fill_opacity=.4,area_gradient=False).customize(theme='copper')
 assert c.option['series'][0]['areaStyle']['opacity']==.4 and isinstance(c.option['series'][0]['areaStyle']['color'],str)

def test_fill_edit_is_immutable_and_produces_real_live_patch():
 from visualization_intelligence.core import presentation_patch
 c=area();before=c.option;q=c.customize(series='b',fill_opacity=.85,area_gradient=False)
 assert c.option==before
 patch=presentation_patch(c._option,q._option)
 assert patch['series'][1]['areaStyle']['opacity']==.85 and 'dataset'not in patch

def test_explicit_area_zoom_reserves_automatic_legend_space():
 c=area().customize(zoom=True);assert c.option['legend']['bottom']==50
 assert c.customize(zoom=False).option['legend']['bottom']!=50
 assert area().customize(legend='left').customize(zoom=True).option['legend']['left']==0
 assert area().customize(zoom=True,native={'legend':{'bottom':9}}).option['legend']['bottom']==9

def test_zoom_enable_refreshes_generated_legend_queries():
 d=pl.DataFrame(dict(x=list(range(96)),a=list(range(96)),b=list(range(96))))
 c=vi.Areas(d,'x',['a','b']).customize(zoom=True)
 nav=[q for q in c.option['media'] if isinstance((q.get('option') or {}).get('dataZoom'), list)]
 if nav: assert all(q['option']['legend']['bottom']==50 for q in nav)
 assert c.option['dataZoom'][1]['height']==22 and c.option['dataZoom'][1]['bottom']==12
 assert c.option['dataZoom'][1]['filterMode']=='none' and c.option['grid']['bottom']==96
