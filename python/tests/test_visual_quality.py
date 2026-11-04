"""Visual defaults must improve reading without changing supplied observations."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Pie as _engine_Pie
from plotengine.design import designs as _engine_designs
import polars as pl



def test_builtin_value_label_contrast():
    def luminance(color):
        channels=[int(color[i:i+2],16)/255 for i in (1,3,5)]
        return sum(w*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for w,v in zip((.2126,.7152,.0722),channels))
    for name,theme in _engine_designs().inspect().items():
        paper=luminance(theme['native']['backgroundColor'])
        for color in theme['settings']['colors']:
            a,b=sorted((paper,luminance(color)))
            assert (b+.05)/(a+.05)>=4.5,(name,color)


def test_line_theme_does_not_turn_a_line_into_an_area():
    data=pl.DataFrame({'x':list(range(36)),'value':[100+i for i in range(36)]})
    for name,theme in _engine_designs().inspect().items():
        assert 'areaStyle' not in theme['native'].get('line',{})
        chart=_engine_Lines(data,'x','value',theme=name)
        assert 'areaStyle' not in chart.option['series'][0]
        assert chart.data().equals(data)


def test_reading_defaults_preserve_explicit_native_intent():
    data=pl.DataFrame({'x':['A','B','C'],'value':[3,8,5]})
    chart=_engine_Bars(data,'x','value',native={'series':{'barMaxWidth':23},'aria':{'decal':{'show':True}}})
    assert chart.option['series'][0]['barMaxWidth']==23
    assert chart.option['aria']['decal']['show'] is True
    plain=_engine_Bars(data,'x','value')
    assert plain.option['title']['text']=='Value by x'
    assert plain.option['xAxis']['name']=='x'
    assert _engine_Bars(data,'x','value',title='').option['title']['text']==''
    assert plain.option['series'][0]['barMaxWidth']==96
    assert plain.option['aria']['decal']['show'] is False
    line=_engine_Lines(data,'x','value',show_symbol=True,native={'series':{'lineStyle':{'width':8}}})
    assert line.option['series'][0]['showSymbol'] is True
    assert line.option['series'][0]['lineStyle']['width']==8


def test_pie_reading_changes_do_not_recompute_slices():
    data=pl.DataFrame({'region':['North','East','South','West'],'value':[38,27,21,14]})
    chart=_engine_Pie(data,'region','value')
    assert chart.option['title']['text']=='Value by region'
    assert [row['value'] for row in chart.option['series'][0]['data']]==[38,27,21,14]
    own=_engine_Pie(data,'region','value',title='Explicit title',native={'series':{'label':{'color':'#FF0000'}}})
    assert own.option['title']['text']=='Explicit title'
    for branch in own.option.get('media',[]):
        for series in branch.get('option',{}).get('series',[]):
            if series.get('label',{}).get('position')=='inside':assert series['label']['color']=='#FF0000'
