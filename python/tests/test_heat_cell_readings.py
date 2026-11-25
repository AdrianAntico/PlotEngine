# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Heatmap as _engine_Heatmap
from plotengine.core import open_chart as _engine_open_chart
import polars as pl


def test_heat_readings_preserve_values_overrides_and_archive(tmp_path):
    d=pl.DataFrame({'x':['a','b','c'],'y':['one']*3,'v':[1/3,1e12,None]})
    c=_engine_Heatmap(d,'x','y','v')
    supplied=c.option['series'][0]['data']
    assert 'viHeatCell' in c.option['series'][0]['label']['formatter'].javascript
    for theme in ['studio','editorial','nocturne']:
        c=c._customize(theme=theme)
        assert c.option['series'][0]['data']==supplied
    c.save(tmp_path/'heat.vi')
    reopened=_engine_open_chart(tmp_path/'heat.vi')
    assert reopened.option['series'][0]['data']==supplied
    reopened.export(tmp_path/'export')
    for text in ['Authored','{@[2]}']:
        own=c._customize(native={'series':[{'label':{'formatter':text,'show':False}}]})._customize(theme='journal')
        assert own.option['series'][0]['label']['formatter']==text
        assert own.option['series'][0]['label']['show'] is False

def test_dense_heat_policy_remains_hidden():
    d=pl.DataFrame({'x':list(range(101)),'y':[0]*101,'v':[1/3]*101})
    assert _engine_Heatmap(d,'x','y','v').option['series'][0]['label']['show'] is False

def test_a_compact_matrix_labels_every_cell_on_a_sequential_ramp():
    hours=[f'{i:02d}' for i in range(24)]
    days=['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday']
    d=pl.DataFrame({
        'x':[hour for hour in hours for _day in days],
        'y':[day for _hour in hours for day in days],
        'v':list(range(24*7)),
    })
    option=_engine_Heatmap(d,'x','y','v').option
    assert option['series'][0]['label']['show'] is True
    assert option['series'][0]['labelLayout']['hideOverlap'] is False
    ramp=option['visualMap']['inRange']['color']
    assert ramp[-1]==option['color'][0]
    assert int(ramp[0][1:3],16)<200
    assert option['xAxis']['axisLabel']['rotate']==40
    assert option['xAxis']['axisLabel']['hideOverlap'] is True
    assert option['visualMap']['calculable'] is False
    assert option['series'][0]['label']['textBorderWidth'] <= 1
    assert option['grid'].get('viCategoryAuto') is False
