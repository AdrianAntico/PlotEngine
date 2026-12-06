"""Theme-owned contract checks; no family/layout implementation assumptions."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Surface3D as _engine_Surface3D
from plotengine._data import VIError as _engine_VIError
from plotengine.design import designs as _engine_designs
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
from plotengine.design import theme as _engine_theme
import json
import pytest
import polars as pl


def contrast(a,b):
    def lum(s):
        rgb=[int(s[i:i+2],16)/255 for i in (1,3,5)]
        return sum(w*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for w,v in zip((.2126,.7152,.0722),rgb))
    x,y=sorted((lum(a),lum(b)))
    return (y+.05)/(x+.05)

def test_catalog_and_contrast():
    entries=_engine_designs().inspect()
    assert len(entries)>=30
    assert {'studio','nocturne','editorial','aurora','copper','ink'}<=entries.keys()
    signatures=set()
    for n,r in entries.items():
        t=r['native']
        assert contrast(t['backgroundColor'],t['textStyle']['color'])>=4.5,n
        for color in t['visualMap']['inRange']['color']:
            assert contrast(t['backgroundColor'],color)>=3,n
        signatures.add(json.dumps({k:t.get(k) for k in ('title','categoryAxis','line','bar','legend')},sort_keys=True))
    assert len(signatures)==len(entries)

def test_semantics_roundtrip_and_copy(tmp_path):
    parent=_engine_theme('journal')
    before=parent.inspect()
    child=_engine_theme('report-team',extends=parent,background='#F4F6FA',foreground='#18263B',
                   grid_type='dotted',grid_color='#CED4DF',font_size=15,title_size=23,
                   corner_radius=4,line_width=3,selection_color='#AF3366')
    assert parent.inspect()==before
    assert child.inspect()['native']['title']['textStyle']['fontSize']==23
    path=child.save(tmp_path/'theme.json')
    assert _engine_theme(path).inspect()==child.inspect()
    again=_engine_theme('large',extends=child,font_size=17)
    assert again.inspect()['native']['tooltip']['textStyle']['fontSize']==17
    assert again.inspect()['native']['backgroundColor']=='#F4F6FA'
    with pytest.raises(_engine_VIError):child.save(path)
    with pytest.raises(_engine_VIError):_engine_theme('bad',extends='absent')
    for kwargs in ({'font_size':float('nan')},{'corner_radius':-1},{'grid_type':'wavy'},{'foreground':'bad'}):
        with pytest.raises(_engine_VIError):_engine_theme('bad',extends=parent,**kwargs)

@pytest.mark.parametrize('name',list(_engine_designs().inspect()))
def test_chart_fidelity_override_and_archive(name,tmp_path):
    data=pl.DataFrame({'period':['A','B','C','D'],'value':[2.,None,-1.,5.]})
    theme=_engine_theme('derived',extends=name,background='#FFFFFF',foreground='#14253D',font_size=16)
    chart=_engine_Bars(data,'period','value',theme=theme,native={'backgroundColor':'#FDFDFD'})
    assert chart.option['backgroundColor']=='#FDFDFD'
    assert chart.data().equals(data)
    file=tmp_path/'chart.vi';chart.save(file)
    reopened=_engine_open_chart(file)
    assert reopened.data().equals(data)
    assert reopened.option==chart.option

def test_family_paint_and_explicit_strokes(tmp_path):
    data=pl.DataFrame({'x':['A','B'],'y':[1.,2.]})
    chart=_engine_Lines(data,'x','y',theme='contrast-dark')
    assert chart.option['series'][0]['lineStyle']['width']==3.5
    explicit=_engine_Lines(data,'x','y',theme='contrast-dark',line_width=7)
    assert explicit.option['series'][0]['lineStyle']['width']==7
    changed=chart._customize(design='blueprint')
    assert changed.option['series'][0]['lineStyle']['width']==1.6
    changed.save(tmp_path/'stroke.vi')
    reopened=_engine_open_chart(tmp_path/'stroke.vi')
    assert reopened.data().equals(changed.data())
    assert reopened.option['series'][0]['lineStyle']['width']==1.6
    assert reopened.option['color']==changed.option['color']
    surface=_engine_Surface3D(pl.DataFrame({'x':[0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[1.,2.,3.,4.]}),'x','y','z',design='blueprint')
    assert surface.option['xAxis3D']['axisLabel']['color']==_engine_designs().inspect('blueprint')['native']['yAxis']['axisLabel']['color']
    assert surface.option['xAxis3D']['axisLabel']['fontFamily']=='Consolas, monospace'
    quiet=_engine_Surface3D(pl.DataFrame({'x':[0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[1.,2.,3.,4.]}),'x','y','z',design='studio')
    assert quiet.option['xAxis3D'].get('axisLine',{}).get('show') is not False

def test_theme_transition_preserves_equal_default_override_and_focus():
    data=pl.DataFrame({'x':['A','B'],'y':[1.,2.],'z':[3.,4.]})
    for constructor in (_engine_Bars,_engine_Lines,_engine_Areas):
        chart=constructor(data,'x',['y','z'],theme='studio')._customize(theme='journal')
        assert all(s['emphasis']['focus']=='series' for s in chart.option['series'])
    chart=_engine_Lines(data,'x','y',theme='studio',line_width=3,layers=[_engine_layer('z',name='plan',line_width=3)])
    changed=chart._customize(theme='journal')
    assert [s['lineStyle']['width'] for s in changed.option['series']]==[3,3]

def test_named_chart_defaults_are_reused_without_leaking_authored_settings(monkeypatch):
    import importlib
    design_module = importlib.import_module("plotengine.design")
    design_module._chart_defaults.cache_clear()
    original = design_module.designs
    calls = []

    def counted():
        calls.append(True)
        return original()

    monkeypatch.setattr(design_module, "designs", counted)
    try:
        name, registry = design_module._theme_design("nocturne")
        untouched = registry.get(name)
        revision = registry.register("custom", extends=name, value={"font_size": 27})
        registry.inspect(name)["settings"].clear()
        _, again = design_module._theme_design(name)
        assert again.get(name) == untouched
        assert revision.get("custom")["font_size"] == 27
        assert "custom" not in again.inspect()
        assert len(calls) == 1
    finally:
        design_module._chart_defaults.cache_clear()
