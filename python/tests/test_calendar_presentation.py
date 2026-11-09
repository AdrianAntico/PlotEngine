# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Network as _engine_Network
from plotengine.core import open_chart as _engine_open_chart
import datetime
import polars as pl



def test_date_readings_keep_domain_values_and_explicit_formatters(tmp_path):
    data = pl.DataFrame({'day': [datetime.date(2025, 12, 31), datetime.date(2026, 1, 1)], 'value': [3., 7.]})
    chart = _engine_Lines(data, 'day', 'value')
    assert chart.option['xAxis']['type'] == 'time'
    assert chart.option['useUTC'] is True
    assert chart.option['dataset'][0]['source']['day'] == ['2025-12-31', '2026-01-01']
    assert 'getUTCFullYear' in chart.option['xAxis']['axisLabel']['formatter'].javascript
    chart.save(tmp_path/'calendar.vi')
    reopened=_engine_open_chart(tmp_path/'calendar.vi')
    assert reopened.data().equals(data)
    assert reopened.option==chart.option
    own = _engine_Lines(data, 'day', 'value', native={'xAxis': {'axisLabel': {'formatter': '{value}'}}})
    assert own.option['xAxis']['axisLabel']['formatter'] == '{value}'
    # Literal strings are not inferred as dates or silently reformatted.
    literal = _engine_Lines(data.with_columns(pl.col('day').cast(pl.String)), 'day', 'value')
    assert 'formatter' not in literal.option['xAxis'].get('axisLabel', {})


def test_short_bar_labels_and_network_edge_names_preserve_native_intent():
    data=pl.DataFrame({'x':['North','East','Central','South','West'],'y':[72,93,61,84,106]})
    assert _engine_Bars(data,'x','y').option['xAxis']['axisLabel']['interval']==0
    assert _engine_Bars(data,'x','y',native={'xAxis':{'axisLabel':{'interval':2}}}).option['xAxis']['axisLabel']['interval']==2
    nodes=pl.DataFrame({'id':['a','b'],'label':['Intake','Decision'],'x':[0.,2.],'y':[1.,3.]})
    links=pl.DataFrame({'source':['a'],'target':['b']})
    chart=_engine_Network(nodes,links,x='x',y='y')
    marks=chart.option['series'][0]['data']
    assert [(n['x'],n['y']) for n in marks]==[(0.,1.),(2.,3.)]
    assert marks[1]['label']['position']=='left'
    own=_engine_Network(nodes,links,x='x',y='y',native={'series':{'label':{'position':'top'}}})
    assert 'label' not in own.option['series'][0]['data'][1]
