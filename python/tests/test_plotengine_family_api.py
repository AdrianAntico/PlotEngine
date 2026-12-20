import inspect
import polars as pl
import pytest
import plotengine as pe

@pytest.mark.parametrize('family,data,roles,native',[
 ('Heatmap',{'x':['a','b'],'y':['u','v'],'v':[1.0000000000000002,2.]},{'x':'x','y':'y','value':'v'},'heatmap'),
 ('Candles',{'x':['a','b'],'open':[2.,3.],'close':[3.,2.],'low':[1.,1.],'high':[4.,4.]},{'x':'x'},'candlestick'),
 ('Pie',{'label':['a','b'],'v':[1.,2.]},{'label':'label','value':'v'},'pie'),
 ('Parallel',{'a':[1.,2.],'b':[3.,4.]},{'variables':['a','b']},'parallel'),
 ('Funnel',{'label':['a','b'],'v':[1.,2.]},{'label':'label','value':'v'},'funnel'),
 ('Boxes',{'label':['a'],'lo':[1.],'q1':[2.],'mid':[3.],'q3':[4.],'hi':[5.]},{'label':'label','lower':'lo','q1':'q1','median':'mid','q3':'q3','upper':'hi'},'boxplot'),
 ('Histogram',{'lo':[0.,1.],'hi':[1.,2.],'n':[3.,4.]},{'lower':'lo','upper':'hi','count':'n'},'custom'),
 ('Tree',{'id':['a','b'],'parent':[None,'a']},{},'tree'),
 ('Ternary',{'a':[.2,.3],'b':[.3,.3],'c':[.5,.4]},{'a':'a','b':'b','c':'c'},'scatter'),
 ('Points3D',{'x':[1.,2.],'y':[3.,4.],'z':[5.,6.]},{'x':'x','y':'y','z':'z'},'scatter3D'),
])
def test_family(family,data,roles,native,tmp_path):
    frame=pl.DataFrame(data)
    fn=getattr(pe,family)
    assert all(v.kind not in (v.VAR_KEYWORD,v.VAR_POSITIONAL) for v in inspect.signature(fn).parameters.values())
    chart=fn(frame,**roles,TitleParams=pe.TitleParams(text=family,TextStyleParams=pe.TextStyleParams(fontSize=21)))
    option=pe.PlotOption(chart)
    assert any(x['type']==native for x in option['series'])
    assert option['title']['text']=='%s'%family
    changed=pe.Update(chart,TitleParams=pe.TitleParams(text=family+' changed'))
    assert pe.PlotOption(changed)['series']==option['series']
    path=tmp_path/(family+'.json')
    pe.Save(changed,path)
    assert pe.PlotOption(pe.Open(path))==pe.PlotOption(changed)


def test_authored_heatmap_zoom_replaces_the_category_placeholder():
    months=[f'2020-{i:02d}' for i in range(1,25)]
    rows={'month':[],'tenor':[],'yield_percent':[]}
    for month in months:
        for tenor in ('2 year','10 year'):
            rows['month'].append(month);rows['tenor'].append(tenor);rows['yield_percent'].append(1.5)
    frame=pl.DataFrame(rows)
    plain=pe.PlotOption(pe.Heatmap(frame,x='month',y='tenor',value='yield_percent'))
    assert plain['grid']['viCategoryAuto'] is True
    assert all(str(z.get('id','')).startswith('vi-category-') for z in plain['dataZoom'])
    assert any(z.get('disabled') is True and z.get('endValue')==19 for z in plain['dataZoom'] if z.get('xAxisIndex') is not None)
    opened=pe.PlotOption(pe.Heatmap(frame,x='month',y='tenor',value='yield_percent',DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(xAxisIndex=0,start=0,end=100,filterMode='none'),
        SliderZoomParams=pe.SliderZoomParams(xAxisIndex=0,start=0,end=100,filterMode='none',show=True))))
    assert [z['type'] for z in opened['dataZoom']]==['inside','slider']
    assert all(z.get('start')==0 and z.get('end')==100 and 'startValue' not in z and 'endValue' not in z and z.get('disabled') is not True for z in opened['dataZoom'])
    assert opened['grid']['viCategoryAuto'] is False
    assert len(opened['series'][0]['data'])==48
    ordered=frame.with_columns(pl.col('tenor').cast(pl.Enum(['10 year','2 year'])))
    labels=pe.PlotOption(pe.Heatmap(ordered,x='month',y='tenor',value='yield_percent'))['yAxis']['data']
    assert labels==['10 year','2 year']


def test_supplied_family_roles_are_explicit_and_preserved(tmp_path):
 states=pl.DataFrame({'state':['A','B'],'caption':['Start','End']})
 edges=pl.DataFrame({'origin':['A','B'],'destination':['B','B'],'weight':[1.0000000000000002,-0.0],'edge':['ab','bb']})
 c=pe.Transitions(states,transitions=edges,id='state',label='caption',source='origin',target='destination',value='weight',relationship_id='edge')
 o=pe.PlotOption(c);s=o['series'][0]
 assert s['type']=='graph'
 assert [x['value'] for x in s['links']]==edges['weight'].to_list()
 assert len(s['links'])==2 and s['links'][1]['source']==s['links'][1]['target']
 assert all(x.get('viKey') for x in s['links'])
 pe.Save(c,tmp_path/'transitions.json')
 assert pe.PlotOption(pe.Open(tmp_path/'transitions.json'))==o
 h=pe.Heatmap(pl.DataFrame({'x':['A','B'],'y':['U','V'],'v':[1.,2.]}),x='x',y='y',value='v',domain=[-2.,4.])
 vm=pe.PlotOption(h)['visualMap'];vm=vm[0] if isinstance(vm,list) else vm
 assert vm['min']==-2. and vm['max']==4.
 t=pe.Ternary(pl.DataFrame({'a':[.2],'b':[.3],'c':[.5]}),a='a',b='b',c='c',labels=['Alpha','Beta','Gamma'])
 assert all(x in str(pe.PlotOption(t)) for x in ['Alpha','Beta','Gamma'])
 b=pe.Boxes(pl.DataFrame({'box_id':['A'],'lo':[1.],'q1':[2.],'mid':[3.],'q3':[4.],'hi':[5.]}),label='box_id',id='box_id',lower='lo',q1='q1',median='mid',q3='q3',upper='hi',outliers=pl.DataFrame({'box_id':['A'],'oid':['o1'],'value':[8.]}),outlier_id='box_id')
 assert len(pe.PlotOption(b)['series'])==2


def test_network_column_roles_and_relationship_identity(tmp_path):
 nodes=pl.DataFrame({'entity':['A','B'],'caption':['Alpha','Beta']})
 edges=pl.DataFrame({'origin':['A'],'destination':['B'],'weight':[1.0000000000000002],'edge':['ab']})
 c=pe.Network(nodes,relationships=edges,id='entity',label='caption',source='origin',target='destination',value='weight',relationship_id='edge')
 s=pe.PlotOption(c)['series'][0]
 assert s['type']=='graph'
 assert [n['name'] for n in s['data']]==['Alpha','Beta']
 assert s['links'][0]['value']==edges['weight'][0] and s['links'][0]['viKey']
 path=tmp_path/'network.json';pe.Save(c,path)
 assert pe.PlotOption(pe.Open(path))==pe.PlotOption(c)


def test_surface_views_exposes_existing_supplied_registry_and_domain(tmp_path):
    d=pl.DataFrame({'x':[0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[-0.,1.0000000000000002,3.,4.]})
    c=pe.SurfaceViews(d,x='x',y='y',z='z',x_values=[0.,1.],y_values=[0.,1.],domain=[-2.,5.])
    assert [ch._option['series'][0]['type'] for ch in c.charts]==['heatmap','line','line']
    vm=c.charts[0]._option['visualMap'];vm=vm[0] if isinstance(vm,list) else vm
    assert (vm['min'],vm['max'])==(-2.,5.)
    pe.Save(c,tmp_path/'surface.json')
    assert pe.PlotOption(pe.Open(tmp_path/'surface.json'))==pe.PlotOption(c)


def test_scene_explicit_native_graph_layout():
    nodes=pl.DataFrame({'id':['A','B'],'label':['Alpha','Beta']})
    edges=pl.DataFrame({'source':['A'],'target':['B']})
    c=pe.Scene(nodes,relationships=edges,layout='force',SeriesParams=pe.SeriesParams(roam=True))
    assert c._option['series'][0]['type']=='graph'
    assert c._option['series'][0]['layout']=='force' and c._option['series'][0]['roam'] is True


def test_inapplicable_common_configuration_refuses_but_mixed_shared_style_works():
    d=pl.DataFrame({'x':[1.,2.],'y':[2.,3.]})
    line=pe.Lines(d,x='x',y='y');points=pe.Points(d,x='x',y='y')
    with pytest.raises(ValueError,match='not applicable'):pe.Update(line,SeriesParams=pe.SeriesParams(roam=True))
    board=pe.Display([line,points])
    edited=pe.Update(board,LineStyleParams=pe.LineStyleParams(width=8))
    assert edited.charts[0]._option['series'][0]['lineStyle']['width']==8
    assert edited.charts[1]._option['series']==points._option['series']
    with pytest.raises(ValueError,match='not applicable'):pe.Update(board,SeriesParams=pe.SeriesParams(roam=True))


def test_network_default_relationships_mean_no_invented_edges(tmp_path):
    nodes=pl.DataFrame({'id':['A','B'],'label':['Alpha','Beta']})
    c=pe.Network(nodes)
    series=pe.PlotOption(c)['series'][0]
    assert series['type']=='graph' and series['links']==[]
    assert [row['id'] for row in series['data']]==['A','B']
    f=tmp_path/'isolated-nodes.json';pe.Save(c,f)
    assert pe.PlotOption(pe.Open(f))==pe.PlotOption(c)


@pytest.mark.parametrize('theme',['nocturne','editorial'])
def test_generated_forest_inspector_reserves_space_and_native_geometry_wins(theme,tmp_path):
    d=pl.DataFrame({'term':['A','B','C','D'],'estimate':[1.2,.75,1.6,.95],'lower':[.8,.4,1.1,.65],'upper':[1.7,1.2,2.,1.3]})
    c=pe.Forest(d,label='term',estimate='estimate',lower='lower',upper='upper',theme=theme)
    option=pe.PlotOption(c)
    width=option['graphic'][0]['children'][0]['shape']['width']
    assert option['grid']['right']>=width+40
    fallback=next(m['option'] for m in option['media'] if not m.get('query'))
    assert fallback['grid']['right']==option['grid']['right'] and fallback['graphic']=={'elements':option['graphic']}
    assert option['graphic'][0]['id']=='pe:forest-supplied-rows'
    assert option['graphic'][0]['ignore'] is False
    compact=next(m['option'] for m in option['media'] if (m.get('query') or {}).get('maxWidth')==980)
    group=compact['graphic']['elements'][0]
    assert group['id']=='pe:forest-supplied-rows' and group['ignore'] is False
    assert group['top']=='auto' and group['bottom']==14 and group['left']=='center'
    assert group['children'][0]['shape']['width']==330
    assert compact['grid']['bottom']>group['children'][0]['shape']['height']
    assert fallback['graphic']['elements'][0]['bottom']=='auto'
    changed=pe.Update(c,TitleParams=pe.TitleParams(text='Supplied bounds'))
    assert pe.PlotOption(changed)['grid']['right']>=width+40
    assert pe.PlotOption(changed)['series']==option['series']
    explicit=pe.Update(c,GridParams=pe.GridParams(right=72))
    assert pe.PlotOption(explicit)['grid']['right']==72
    assert next(m['option']['grid']['right'] for m in pe.PlotOption(explicit)['media'] if not m.get('query'))==72
    path=tmp_path/(theme+'.json');pe.Save(changed,path)
    assert pe.PlotOption(pe.Open(path))==pe.PlotOption(changed)
    assert changed.data().equals(d)
    switched=pe.Update(c,theme='copper');o=pe.PlotOption(switched)
    assert next(m['option'] for m in o['media'] if not m.get('query'))['graphic']=={'elements':o['graphic']}


def test_caller_media_is_a_complete_collection_not_component_index_merging(tmp_path):
    d=pl.DataFrame({'term':['A','B'],'estimate':[1.,2.],'lower':[.5,1.5],'upper':[1.5,2.5]})
    c=pe.Forest(d,label='term',estimate='estimate',lower='lower',upper='upper')
    units=pe.ComponentsParams(pe.MediaParams(QueryParams=pe.QueryParams(maxWidth=600),OptionParams=pe.OptionParams(GridParams=pe.GridParams(right=18))),pe.MediaParams(OptionParams=pe.OptionParams(GridParams=pe.GridParams(right=500))))
    edited=pe.Update(c,MediaParams=pe.MediaParams(ComponentsParams=units))
    assert pe.PlotOption(edited)['media']==[u.native() for u in units.items]
    assert [{k:v for k,v in item.items() if k!='viHeaderAuto'} for item in pe.PlotOption(edited)['series']]==[{k:v for k,v in item.items() if k!='viHeaderAuto'} for item in pe.PlotOption(c)['series']]
    assert all(item['viHeaderAuto'] is False for item in pe.PlotOption(edited)['series'])
    path=tmp_path/'media.json';pe.Save(edited,path)
    assert pe.PlotOption(pe.Open(path))['media']==pe.PlotOption(edited)['media']
    assert pe.Open(path).data().equals(d)
    with pytest.raises(ValueError,match='native component'):
        pe.Update(c,replaceMerge='media')


def test_scientific_viewport_defaults_preserve_caller_height():
    import inspect
    assert inspect.signature(pe.Forest).parameters['height'].default is None
    for family in ['Surface3D', 'Points3D', 'Path3D', 'Bar3D', 'Vectors3D']:
        assert inspect.signature(getattr(pe, family)).parameters['height'].default == 640
    data = pl.DataFrame({'term':['A'], 'estimate':[1.], 'lower':[.5], 'upper':[1.5]})
    chart = pe.Forest(data, label='term', estimate='estimate', lower='lower', upper='upper', height=520)
    assert chart.height == 520
