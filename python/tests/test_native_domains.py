import json
from pathlib import Path
import polars as pl
import pytest
import plotengine as pe

ROOT=Path(__file__).resolve().parents[2]
GEO=json.loads((ROOT/'inst/examples/plotengine/domains/regions.geojson').read_text())

def charts():
    m=pe.MapDefinition('Example',GEO)
    d=pl.DataFrame({'region':['West','East','North'],'value':[1.0000000000000002,2.,3.], 'lon':[5.,17.,11.], 'lat':[5.,5.,17.]})
    routes=pl.DataFrame({'x':[5.,17.],'y':[5.,5.],'tx':[17.,11.],'ty':[5.,17.]})
    polar=pl.DataFrame({'a':[0.,90.,180.,270.],'r':[1.,3.,2.,4.]})
    river=pl.DataFrame({'x':[0.,0.,1.,1.,2.,2.],'v':[1.,2.,2.,3.,1.,4.],'g':['A','B']*3})
    return [pe.Choropleth(d,'region','value',map=m),pe.GeoPoints(d,'lon','lat',map=m),
            pe.GeoRoutes(routes,'x','y','tx','ty',map=m),pe.ThemeRiver(river,'x','v','g'),
            pe.PictorialBar(d,'region','value'),pe.EffectScatter(d,'lon','lat'),
            pe.PolarLines(polar,'a','r'),pe.PolarBars(polar,'a','r'),pe.PolarScatter(polar,'a','r')]

@pytest.mark.parametrize('index',range(9))
def test_native_domain_lifecycle(index,tmp_path):
    c=charts()[index];p=tmp_path/'chart.pe';pe.Save(c,p);o=pe.Open(p)
    assert o.data().equals(c.data())
    assert o.option['series']==c.option['series']
    assert o.to_spec()==c.to_spec()
    changed=pe.Update(o,TitleParams=pe.TitleParams(text='Updated'))
    assert changed.data().equals(c.data())
    assert changed.option['series']==c.option['series']
    pe.Export(changed,tmp_path/'html')
    assert (tmp_path/'html/index.html').exists()
    assert 'registerMaps' in changed.to_html() if index<3 else True


def test_resource_detachment_and_conflicting_names():
    a=pe.MapDefinition('same',GEO);g=json.loads(json.dumps(GEO));g['features'][0]['properties']['name']='Other'
    b=pe.MapDefinition('same',g);assert a['id']!=b['id']
    g['features'].clear();assert len(b['geoJSON']['features'])==3


def test_no_implicit_missing_or_aggregation():
    d=pl.DataFrame({'x':[0,1,1],'v':[1.,2.,3.],'g':['A','A','B']})
    with pytest.raises(ValueError,match='complete'):pe.ThemeRiver(d,'x','v','g')
    with pytest.raises(ValueError,match='resolve'):
        pe.PolarBars(pl.DataFrame({'a':[0.],'r':[1.]}),'a','r',SeriesParams=pe.SeriesParams(target='absent',symbolSize=20))
    with pytest.raises(ValueError,match='constructor-owned'):
        pe.PolarBars(pl.DataFrame({'a':[0.],'r':[1.]}),'a','r',SeriesParams=pe.SeriesParams(type='line'))
    m=pe.MapDefinition('local',GEO)
    with pytest.raises(ValueError,match='longitude'):pe.GeoPoints(pl.DataFrame({'x':[181.],'y':[1.]}),'x','y',map=m)


def test_matrix_and_recognizable_variants(tmp_path):
    d=pl.DataFrame({'x':['A','B','A','B'],'y':['p','p','q','q'],'v':[1.,2.,3.,4.],'g':['one','one','two','two']})
    matrix=pe.MatrixHeatmap(d,'x','y','v')
    assert matrix.option['series'][0]['coordinateSystem']=='matrix'
    assert matrix.data().equals(d)
    cases=[
        ('grouped', pe.Bars(d,'x','v',group='g', barGap='10%'), 'barGap', '10%'),
        ('stacked-bars', pe.Bars(d,'x','v',group='g', stacked=True), 'stack', 'supplied'),
        ('stacked-areas', pe.Areas(d,'x','v',group='g', stacked=True), 'stack', 'supplied'),
        ('step', pe.Lines(d,'x','v',group='g', step='end'), 'step', 'end'),
        ('smooth', pe.Lines(d,'x','v',group='g', smooth=True), 'smooth', True),
    ]
    for name,c,key,value in cases:
        assert len(c.option['series'])==2
        assert all(s[key]==value for s in c.option['series'])
        assert c.data().equals(d)
        file=tmp_path/(name+'.pe');pe.Save(c,file);assert pe.Open(file).data().equals(d)


def test_new_native_theme_contrast_and_authored_priority():
    d=pl.DataFrame({'x':['a'],'y':['b'],'v':[1.]})
    c=pe.MatrixHeatmap(d,'x','y','v')
    assert c.option['matrix']['x']['label']['color']==c.option['textStyle']['color']
    light=pe.Update(c,theme='editorial')
    assert light.option['matrix']['x']['label']['color']==light.option['textStyle']['color']
    custom=pe.MatrixHeatmap(d,'x','y','v',MatrixParams=pe.MatrixParams(XParams=pe.XParams(data=['a'],LabelParams=pe.LabelParams(color='#123456')),YParams=pe.YParams(data=['b'])))
    assert custom.option['matrix']['x']['label']['color']=='#123456'


def test_flow_and_bubble_retained_values(tmp_path):
    d=pl.DataFrame({'x':[-0.,1.,0.,1.],'y':[0.,0.,1.,1.],'u':[1.0000000000000002]*4,'v':[.5]*4})
    c=pe.FlowGL(d,'x','y','u','v');pe.Export(c,tmp_path/'flow-html');assert (tmp_path/'flow-html/assets/echarts-gl.min.js').exists();pe.Save(c,tmp_path/'flow.pe');o=pe.Open(tmp_path/'flow.pe')
    assert o.data().equals(d)
    assert [list(x) for x in d.rows()]==o.option['series'][0]['data']
    m=pe.MapDefinition('local',GEO)
    bubbles=pe.GeoBubbles(d,'x','y','u',map=m)
    assert bubbles.option['visualMap']['dimension']==2
    assert bubbles.option['series'][0]['data'][0]['value'][2]==1.0000000000000002


def test_partial_native_configuration_keeps_coordinate_contract():
    m=pe.MapDefinition('local',GEO);d=pl.DataFrame({'x':[5.],'y':[5.]})
    c=pe.GeoPoints(d,'x','y',map=m,GeoParams=pe.GeoParams(roam=False))
    assert c.option['geo']['map']==m['id'] and c.option['geo']['roam'] is False
    assert c.option['geo']['top']==75
    regions=pe.Choropleth(pl.DataFrame({'name':['West'],'v':[1.]}),'name','v',map=m)
    assert regions.option['series'][0]['label']['backgroundColor']==regions.option['backgroundColor']
    with pytest.raises(ValueError,match='MapDefinition'):pe.GeoPoints(d,'x','y',map=m,GeoParams=pe.GeoParams(map='unknown'))
    cells=pl.DataFrame({'x':['a'],'y':['b'],'v':[1.]})
    c=pe.MatrixHeatmap(cells,'x','y','v',MatrixParams=pe.MatrixParams(XParams=pe.XParams(LabelParams=pe.LabelParams(color='red'))))
    assert c.option['matrix']['x']['data']==['a']
    c=pe.PolarLines(d,'x','y',AngleAxisParams=pe.AngleAxisParams(startAngle=30))
    assert c.option['angleAxis']['type']=='value' and c.option['angleAxis']['max']==360


def test_ordinary_native_symbol_values_are_validated():
    d=pl.DataFrame({'x':['a'],'v':[10.]})
    assert pe.PictorialBar(d,'x','v',symbolSize=12).option['series'][0]['symbolSize']==12
    with pytest.raises(ValueError,match='symbolClip'):pe.PictorialBar(d,'x','v',symbolClip='not-a-boolean')
    c=pe.PolarLines(pl.DataFrame({'a':[0.],'r':[1.]}),'a','r')
    with pytest.raises(ValueError,match='primary data mapping'):pe.Update(c,data=pl.DataFrame({'a':[0.],'r':[9.]}))


def test_bubble_color_and_route_groups_keep_supplied_coordinates():
    m=pe.MapDefinition('local',GEO)
    points=pl.DataFrame({'lon':[5.,17.],'lat':[5.,5.],'mag':[5.4,6.8],'depth':[12.5,410.]})
    bubbles=pe.GeoBubbles(points,'lon','lat','mag',map=m,color_value='depth',symbolSize=(6,30))
    maps=bubbles.option['visualMap']
    assert isinstance(maps,list) and [item['dimension'] for item in maps]==[2,3]
    assert maps[0]['inRange']['symbolSize']==[6,30] and 'color' not in maps[0]['inRange']
    assert maps[1]['inRange']['color'][0]=='#7dd3fc' and 'symbolSize' not in maps[1]['inRange']
    assert bubbles.option['series'][0]['data'][1]['value']==[17.,5.,6.8,410.]
    plain=pe.GeoBubbles(points,'lon','lat','mag',map=m)
    assert plain.option['visualMap']['dimension']==2 and len(plain.option['series'][0]['data'][0]['value'])==3
    routes=pl.DataFrame({'x':[5.,17.],'y':[5.,5.],'tx':[17.,11.],'ty':[5.,17.],'storm':['Ada','Bea']})
    grouped=pe.GeoRoutes(routes,'x','y','tx','ty',map=m,group='storm',SeriesParams=pe.SeriesParams(LineStyleParams=pe.LineStyleParams(curveness=0)))
    assert [series['name'] for series in grouped.option['series']]==['Ada','Bea']
    assert grouped.option['series'][0]['data'][0]['coords']==[[5.,5.],[17.,5.]]
    assert grouped.option['series'][0]['lineStyle']['curveness']==0
    assert grouped.option['series'][0]['lineStyle']['color']!=grouped.option['series'][1]['lineStyle']['color']
    assert grouped.option['legend']['show'] is True


def test_theme_river_typed_dates_are_time_not_numeric(tmp_path):
    from datetime import date
    d=pl.DataFrame({'x':[date(2026,1,1),date(2026,1,1),date(2026,1,2),date(2026,1,2)],'v':[1.,2.,3.,4.],'g':['a','b','a','b']})
    c=pe.ThemeRiver(d,'x','v','g')
    assert c.option['singleAxis']['type']=='time'
    pe.Save(c,tmp_path/'river.pe');assert pe.Open(tmp_path/'river.pe').data().equals(d)
    pe.Export(c,tmp_path/'river-html')
