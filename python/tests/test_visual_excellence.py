"""Source-bound first-call presentation, scientific fidelity and theme continuation."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.design import theme as _engine_theme
import json
from pathlib import Path
import polars as pl



def test_source_contract_and_y_value_channel(tmp_path):
    contract=json.loads((Path(__file__).parents[2]/'dev/tools/visual_quality/autoplots-contract.json').read_text())
    assert contract['cascade'][-1]=='explicit-caller'
    data=pl.DataFrame({'x':[1,2,3,4],'y':[2.,9.,2.,None]})
    chart=_engine_Lines(data,'x','y')
    o=chart.option
    assert o['backgroundColor']=='#100C2A'
    assert o['series'][0]['smooth'] is False and not o['series'][0]['showSymbol']
    assert o['series'][0]['lineStyle']['width']==2
    m=o['visualMap']
    assert m['dimension']==1 and (m['min'],m['max'])==(2,9)
    assert m['inRange']['color']==['#DEEAFC','#91C1FF','#1474FF']
    assert chart.data().equals(data)
    assert {'restore','saveAsImage','dataZoom','dataView','magicType'}<=o['toolbox']['feature'].keys()
    assert all('xAxisIndex' in z for z in o['dataZoom'])
    assert o['brush']['brushLink']=='all'
    assert any('yAxisIndex' in z for z in _engine_Lines(data,'x','y',zoom='both').option['dataZoom'])
    assert o['tooltip']['axisPointer']['type']=='cross'
    changed=chart._customize(theme='editorial')
    assert changed.option['visualMap']['min']==2
    assert changed.option['visualMap']['inRange']['color']!=m['inRange']['color']
    assert changed.data().equals(data)
    colored=chart._customize(palette=['#ff0000'])
    assert 'visualMap' not in colored.option
    assert colored.option['series'][0]['lineStyle']['color']=='#ff0000'


def test_native_and_group_context():
    d=pl.DataFrame({'x':[1,2,1,2],'y':[2.,9.,4.,3.],'g':['A','A','B','B']})
    c=_engine_Lines(d,'x','y',group='g')
    assert 'visualMap' not in c.option
    assert c.option['legend']['show']
    c=_engine_Lines(d,'x','y',smooth=False,zoom=False,native={'series':{'lineStyle':{'color':'red','width':7}},'toolbox':{'show':False}})
    assert c.option['series'][0]['lineStyle']['color']=='red'
    assert c.option['series'][0]['lineStyle']['width']==7
    assert not c.option['series'][0]['smooth']
    assert not c.option['dataZoom']
    assert not c.option['toolbox']['show']


def test_nested_display_uses_theme_interface():
    d=pl.DataFrame({'x':[1,2],'y':[2.,9.]})
    c=_engine_Lines(d,'x','y')
    board=_engine_Display(_engine_Display(c),design='editorial')
    assert board is not None
    custom=_engine_theme('team',extends='editorial',background='#eeeeee')
    assert _engine_Display(board,theme=custom) is not None
