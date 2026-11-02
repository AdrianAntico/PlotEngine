import datetime
import polars as pl
import visualization_intelligence as vi


def test_date_readings_keep_domain_values_and_explicit_formatters(tmp_path):
    data = pl.DataFrame({'day': [datetime.date(2025, 12, 31), datetime.date(2026, 1, 1)], 'value': [3., 7.]})
    chart = vi.Lines(data, 'day', 'value')
    assert chart.option['xAxis']['type'] == 'category'
    assert chart.option['dataset'][0]['source']['day'] == ['2025-12-31', '2026-01-01']
    assert 'getUTCFullYear' in chart.option['xAxis']['axisLabel']['formatter'].javascript
    chart.save(tmp_path/'calendar.vi')
    reopened=vi.open_chart(tmp_path/'calendar.vi')
    assert reopened.data().equals(data)
    assert reopened.option==chart.option
    own = vi.Lines(data, 'day', 'value', native={'xAxis': {'axisLabel': {'formatter': '{value}'}}})
    assert own.option['xAxis']['axisLabel']['formatter'] == '{value}'
    # Literal strings are not inferred as dates or silently reformatted.
    literal = vi.Lines(data.with_columns(pl.col('day').cast(pl.String)), 'day', 'value')
    assert 'formatter' not in literal.option['xAxis'].get('axisLabel', {})


def test_short_bar_labels_and_network_edge_names_preserve_native_intent():
    data=pl.DataFrame({'x':['North','East','Central','South','West'],'y':[72,93,61,84,106]})
    assert vi.Bars(data,'x','y').option['xAxis']['axisLabel']['interval']==0
    assert vi.Bars(data,'x','y',native={'xAxis':{'axisLabel':{'interval':2}}}).option['xAxis']['axisLabel']['interval']==2
    nodes=pl.DataFrame({'id':['a','b'],'label':['Intake','Decision'],'x':[0.,2.],'y':[1.,3.]})
    links=pl.DataFrame({'source':['a'],'target':['b']})
    chart=vi.Network(nodes,links,x='x',y='y')
    marks=chart.option['series'][0]['data']
    assert [(n['x'],n['y']) for n in marks]==[(0.,1.),(2.,3.)]
    assert marks[1]['label']['position']=='left'
    own=vi.Network(nodes,links,x='x',y='y',native={'series':{'label':{'position':'top'}}})
    assert 'label' not in own.option['series'][0]['data'][1]
