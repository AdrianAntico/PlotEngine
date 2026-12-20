"""Typed authoring boundary and representative native/lifecycle verification."""
import inspect,json,struct
from pathlib import Path
import pytest,polars as pl,plotengine as pe
from plotengine._configuration import SCHEMA,UNSET
from plotengine._public_parameters import _public_values

def test_complete_public_configuration_signatures_and_collection_admission():
    count=0
    for kind in ('constructors','operations'):
        for owner,fields in SCHEMA['public_api']['interface'][kind].items():
            public=owner[0].upper()+owner[1:]+'Params' if kind=='constructors' else owner
            sig=inspect.signature(getattr(pe,public))
            expected={k+'_' if __import__('keyword').iskeyword(k) else k for k,v in fields.items() if 'Python' in v.get('hosts',['R','Python'])}
            assert set(sig.parameters)==expected,public
            assert not any(v.kind in (v.VAR_KEYWORD,v.VAR_POSITIONAL) for v in sig.parameters.values()),public
            for key,f in fields.items():
                if f['kind']!='params':continue
                annotation=str(sig.parameters[key].annotation)
                if f.get('record'):assert 'NamedComponentsParams' not in annotation and 'Mapping[' not in annotation
                if f.get('array') and f['constructor']!='dataZoom':assert 'ComponentsParams' not in annotation and 'Sequence[' not in annotation
                ctor=f['constructor'][0].upper()+f['constructor'][1:]+'Params'
                child=pe.AxisParams(axis='y') if ctor=='AxisParams' else getattr(pe,ctor)()
                context=('config:' if kind=='constructors' else 'operation:')+owner
                if owner!='axis':
                    with pytest.raises(TypeError):_public_values(context,{key:[child]})
                if f.get('array') and f['constructor']!='dataZoom':
                    group = pe.ComponentsParams(child)
                    with pytest.raises(TypeError):
                        _public_values(context, {key: group})
                    wrapped = getattr(pe,ctor)(ComponentsParams=group)
                    native=_public_values(context,{key:wrapped})
                    assert isinstance(native[f['native']],list)
                    count+=1
                if f.get('record'):
                    group = pe.NamedComponentsParams(names=['supplied'],ComponentsParams=pe.ComponentsParams(child))
                    with pytest.raises(TypeError):
                        _public_values(context, {key: group})
                    wrapped = getattr(pe,ctor)(NamedComponentsParams=group)
                    native=_public_values(context,{key:wrapped})
                    assert list(native[f['native']])==['supplied'];count+=1
    expected=sum((int(bool(f.get('array') and f['constructor']!='dataZoom'))+int(bool(f.get('record')))) for kind in ('constructors','operations') for fields in SCHEMA['public_api']['interface'][kind].values() for f in fields.values() if f['kind']=='params')
    assert count==expected>1300

def test_zoom_parent_and_specialized_modes_are_explicit_and_independent(tmp_path):
    assert set(inspect.signature(pe.DataZoomParams).parameters)=={'InsideZoomParams','SliderZoomParams','ComponentsParams'}
    assert 'type' not in inspect.signature(pe.InsideZoomParams).parameters
    with pytest.raises(TypeError):pe.InsideZoomParams(bottom=38)
    with pytest.raises(TypeError):pe.DataZoomParams(type='inside')
    with pytest.raises(TypeError):pe.DataZoomParams(InsideZoomParams=pe.SliderZoomParams())
    data=pl.DataFrame({'x':list(range(120)),'a':[-0.,1.0000000000000002]+[float(i) for i in range(118)]})
    z=pe.DataZoomParams(InsideZoomParams=pe.InsideZoomParams(id='inside',filterMode='none',start=5,end=90),SliderZoomParams=pe.SliderZoomParams(id='slider',filterMode='none',bottom=38,start=10,end=80),ComponentsParams=pe.ComponentsParams(pe.SliderZoomParams(id='extra',xAxisIndex=0,top=0,height=12)))
    chart=pe.Lines(data,'x','a',DataZoomParams=z)
    native=pe.PlotOption(chart);assert [x['type'] for x in native['dataZoom']]==['inside','slider','slider']
    assert native['dataZoom'][1]['bottom']==38
    assert native['dataZoom'][0]['filterMode']=='none'
    assert native['dataset'][0]['source']['a']==data['a'].to_list()
    edited=pe.Update(chart,DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(id='slider',bottom=44)),replaceMerge=['dataZoom'])
    assert len(pe.PlotOption(edited)['dataZoom'])==1
    pe.Save(edited,tmp_path/'typed.pe');assert pe.PlotOption(pe.Open(tmp_path/'typed.pe'))==pe.PlotOption(edited)
    assert pe.PlotOption(edited)['dataset']==native['dataset']
    with pytest.raises(ValueError,match='duplicate'):pe.ComponentsParams(pe.TitleParams(id='same'),pe.TitleParams(id='same'))
    with pytest.raises(TypeError):pe.ComponentsParams([pe.TitleParams()])

def test_nested_collections_records_and_native_options():
    label=pe.LabelParams(RichParams=pe.RichParams(NamedComponentsParams=pe.NamedComponentsParams(names=['emphasis','quiet'],ComponentsParams=pe.ComponentsParams(pe.RichParams(fontSize=18),pe.RichParams(fontSize=12)))))
    assert label.native()['rich']['emphasis']['fontSize']==18
    with pytest.raises(TypeError):pe.LabelParams(RichParams={'emphasis':pe.RichParams()})
    gradient=pe.ColorParams(type='linear',ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(pe.ColorStopsParams(offset=0,color='#112233'),pe.ColorStopsParams(offset=1,color='#445566'))))
    assert [s['offset'] for s in gradient.native()['colorStops']]==[0,1]
    with pytest.raises(TypeError):pe.AreaStyleParams(color={'type':'linear'})
    tool=pe.FeatureParams(ToolboxZoomParams=pe.ToolboxZoomParams(filterMode='none'))
    assert tool.native()['dataZoom']=={'filterMode':'none'}
    with pytest.raises(TypeError):pe.FeatureParams(DataZoomParams=pe.DataZoomParams())
    assert pe.SeriesParams(type='line',data=[[1,2],[3,4]]).native()['data']==[[1,2],[3,4]]

def test_typed_host_layout_and_supplied_guide():
    bp=pe.DisplayBreakpointParams(700,['a','b'])
    dp=pe.DisplayParams(type='grid',ids=['a','b'],breakpoints=pe.ComponentsParams(bp))
    assert dp._resolve()['breakpoints']=={'700':['a','b']}
    with pytest.raises(TypeError):pe.DisplayParams(type='grid',breakpoints=[bp])
    with pytest.raises(TypeError):pe.Update(pe.Lines(pl.DataFrame({'x':[1],'y':[2]}),'x','y'),breakpoints={'700':['a']})
    from plotengine.guide_params import _guide_value
    assert _guide_value(pe.GuideParams(heading='supplied',point=['x','y','text']))=={'heading':'supplied','point':['x','y','text']}
    with pytest.raises(TypeError):_guide_value({'heading':'supplied'})

def test_explicit_per_target_typed_collections_preserve_native_arrays():
    from plotengine._public_parameters import _public_values
    stops=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(pe.ColorStopsParams(offset=0,color='#112233'),pe.ColorStopsParams(offset=1,color='#445566')))
    values=_public_values('config:color',{'ColorStopsParams':pe.perTarget([stops,stops])})
    assert len(values['colorStops'].values)==2
    assert all(len(v)==2 for v in values['colorStops'].values)
    data=pl.DataFrame({'x':[1,2],'a':[2.,3.],'b':[-0.,1.0000000000000002]})
    gradient=pe.ColorParams(type='linear',ColorStopsParams=pe.perTarget([stops,stops]))
    chart=pe.Areas(data,'x',['a','b'],SeriesParams=pe.SeriesParams(target=['a','b'],AreaStyleParams=pe.AreaStyleParams(ColorParams=gradient)))
    assert all(len(s['areaStyle']['color']['colorStops'])==2 for s in pe.PlotOption(chart)['series'])

def test_atlas_graphics_use_matching_typed_collections():
    marks = [pe.GraphicParams(type="text", StyleParams=pe.StyleParams(text=str(i))) for i in range(3)]
    group = pe.GraphicParams(ComponentsParams=pe.ComponentsParams(items=marks))
    assert group.native() == [mark.native() for mark in marks]
    with pytest.raises(TypeError, match="GraphicParams requires matching"):
        pe.NativeChart(SeriesParams=pe.SeriesParams(type="line"), GraphicParams=pe.ComponentsParams(items=marks))
    with pytest.raises(TypeError):
        pe.GraphicParams(ComponentsParams=pe.ComponentsParams(items=[group]))
    with pytest.raises(TypeError):
        pe.ComponentsParams(marks[0], items=marks)
    with pytest.raises(TypeError):
        pe.GraphicParams(type="text", ComponentsParams=pe.ComponentsParams(items=marks))

def test_text_marks_broadcast_only_scalars_and_preserve_order():
    def labels(y):
        return pe.NativeChart(
            SeriesParams=pe.SeriesParams(type="line", data=[[0, 1], [1, 2]]),
            GraphicParams=pe.GraphicParams(
                type="text", x=[25, 50], y=y,
                StyleParams=pe.StyleParams(text=["West", "East"], fill="#5588ff"),
            ),
        )
    rows = pe.PlotOption(labels(15))["graphic"]
    assert [(r["x"], r["y"], r["style"]["text"], r["style"]["fill"]) for r in rows] == [
        (25, 15, "West", "#5588ff"), (50, 15, "East", "#5588ff")
    ]
    with pytest.raises(ValueError, match="equal lengths"):
        labels([1, 2, 3])
    with pytest.raises(ValueError, match="positional"):
        labels(pe.perTarget(values={"unknown": 15}))
