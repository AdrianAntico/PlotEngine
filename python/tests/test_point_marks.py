# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Points as _engine_Points
from plotengine.design import designs as _engine_designs
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
import struct
import polars as pl
import pytest


THEMES = ['studio', 'nocturne', 'editorial', 'aurora', 'copper', 'ink']

def table(n=6, missing=True):
    y = [None if missing and i == 2 else float(i) - 1 for i in range(n)]
    y[0] = -0.0
    return pl.DataFrame({
        'id': [f'p{i}' for i in range(n)],
        'x': [float(i) for i in range(n)],
        'y': y,
        'mass': [float(i + 1) for i in range(n)],
        'cohort': ['East', 'West', 'East', 'North'][i % 4] if False else (['East', 'West', 'East', 'North'] * ((n // 4) + 1))[:n],
        'score': [float(i) for i in range(n)],
    })

@pytest.mark.parametrize('theme', THEMES)
def test_point_defaults_keep_supplied_rows_and_follow_the_theme(theme, tmp_path):
    d = table()
    c = _engine_Points(d, 'x', 'y', theme=theme, title='Supplied points')
    series = c.option['series'][0]
    assert series['type'] == 'scatter'
    assert series['symbolSize'] == 12
    assert series['symbol'] == 'circle'
    assert series["itemStyle"]["borderWidth"] == _engine_designs().inspect(theme)["native"]["scatter"]["itemStyle"]["borderWidth"]
    assert series['itemStyle']['borderColor'] == c.option['backgroundColor']
    assert series['itemStyle']['opacity'] == 1
    assert c.height == 460
    assert series['emphasis']['scale'] == 1.45
    assert c.option['xAxis']['scale'] is True and c.option['yAxis']['scale'] is True
    assert c.option['tooltip']['axisPointer']['type'] == 'cross'
    assert series.get('connectNulls', False) is False
    assert c.data().equals(d)
    c.save(tmp_path / 'points.vi')
    q = _engine_open_chart(tmp_path / 'points.vi')
    assert q.option == c.option and q.data().equals(d)
    assert struct.pack('>d', q.data()['y'][0]) == struct.pack('>d', -0.0)
    assert q.data()['y'][2] is None

def test_dense_overlap_fades_marks_without_dropping_rows():
    d = table(60, missing=False)
    c = _engine_Points(d, 'x', 'y', theme='nocturne')
    assert c.option['series'][0]['itemStyle']['opacity'] == 0.8
    assert c.data().height == 60
    explicit = _engine_Points(d, 'x', 'y', native={'series': [{'itemStyle': {'opacity': 1}}]})
    assert explicit.option['series'][0]['itemStyle']['opacity'] == 1
    assert explicit.option['series'][0]['itemStyle']['borderWidth'] == _engine_designs().inspect('nocturne')['native']['scatter']['itemStyle']['borderWidth']

def test_supplied_color_and_size_are_scales_not_new_columns(tmp_path):
    d = table()
    before = d
    c = _engine_Points(d, 'x', 'y', color_by='score', size_by='mass', color_limits=(0, 10), size_limits=(0, 20),
                  size_range=(5, 25), color_scale=['#112233', '#abcdef'], label_by='id', theme='aurora')
    maps = {m['id']: m for m in c.option['visualMap']}
    assert maps['vi-color']['type'] == 'continuous'
    assert maps['vi-color']['min'] == 0 and maps['vi-color']['max'] == 10
    assert maps['vi-color']['inRange']['color'] == ['#112233', '#abcdef']
    assert maps['vi-color']['orient'] == 'horizontal'
    assert maps['vi-size']['show'] is False
    assert maps['vi-size']['min'] == 0 and maps['vi-size']['max'] == 20
    assert maps['vi-size']['inRange']['symbolSize'] == [5, 25]
    assert c.option['series'][0]['encode']['label'] == 'id'
    assert c.option['series'][0]['label']['show'] is True
    assert c.height == 460
    assert c.option['series'][0].get('itemStyle', {}).get('color') is None
    assert c.data().equals(before)
    c.save(tmp_path / 'bubble.vi')
    assert _engine_open_chart(tmp_path / 'bubble.vi').data().equals(before)
    native = _engine_Points(d, 'x', 'y', color_by='score', native={'visualMap': {'id': 'vi-color', 'min': -50, 'max': 500}})
    color = next(m for m in native.option['visualMap'] if m['id'] == 'vi-color')
    assert color['max'] == 500 and color['min'] == -50

def test_categories_keep_appearance_order_and_theme_edits_keep_the_domain():
    d = table()
    c = _engine_Points(d, 'x', 'y', color_by='cohort', theme='editorial')
    color = c.option['visualMap'][0]
    assert color['categories'] == ['East', 'West', 'North']
    assert color['type'] == 'piecewise'
    edited = c._customize(theme='copper')
    assert edited.option['visualMap'][0]['categories'] == ['East', 'West', 'North']
    assert edited.data().equals(d)
    assert edited.option['visualMap'][0]['inRange']['color'] != c.option['visualMap'][0]['inRange']['color']

def test_many_categories_use_a_side_key_and_narrow_labels_can_yield():
    d = pl.DataFrame({'x': list(range(12)), 'y': [float(i) for i in range(12)], 'id': [f'n{i}' for i in range(12)],
                      'name': [f'g{i}' for i in range(12)]})
    c = _engine_Points(d, 'x', 'y', color_by='name', label_by='id', theme='studio')
    assert c.option['visualMap'][0]['orient'] == 'vertical'
    assert c.option['grid']['right'] >= 136
    assert c.height == 460
    assert any(rule['query'] == {'maxWidth': 420} and rule['option']['series'][0]['label']['show'] is False for rule in c.option['media'])
    quiet = _engine_Points(d.head(3), 'x', 'y', label_by='id')
    assert quiet.option['series'][0]['label']['show'] is True
    assert not any(rule['query'] == {'maxWidth': 420} and rule['option'].get('series', [{}])[0].get('label', {}).get('show') is False for rule in quiet.option.get('media') or [])

def test_grouped_marks_refuse_a_second_encoding_and_keep_separate_series():
    d = table()
    with pytest.raises(ValueError, match='without a group'):
        _engine_Points(d, 'x', 'y', group='cohort', color_by='score')
    grouped = _engine_Points(d, 'x', 'y', group='cohort', theme='ink')
    assert len(grouped.option['series']) == 3
    assert 'visualMap' not in grouped.option
    assert grouped.option['xAxis']['scale'] is True
    bars = _engine_Bars(d.head(4), 'id', 'y', layers=[_engine_layer('mass', type='scatter', symbol_size=9)])
    assert bars.option['series'][1]['type'] == 'scatter'
    assert bars.option['series'][1]['symbolSize'] == 9
    assert 'scale' not in bars.option['yAxis']

def test_bad_channels_refuse_before_rewriting_values():
    d = table()
    with pytest.raises(ValueError, match='numeric'):
        _engine_Points(d, 'x', 'y', size_by='cohort')
    with pytest.raises(ValueError, match='size_range'):
        _engine_Points(d, 'x', 'y', size_by='mass', size_range=(10, 2))
    with pytest.raises(ValueError, match='missing columns'):
        _engine_Points(d, 'x', 'y', color_by='missing')
    kept = _engine_Points(d, 'x', 'y', symbol='diamond', native={'series': [{'symbolSize': 4}]})
    assert kept.option['series'][0]['symbol'] == 'diamond'
    assert kept.option['series'][0]['symbolSize'] == 4
    assert kept.data().equals(d)

def test_a_thin_value_band_does_not_repeat_a_zoom_id():
    d = pl.DataFrame({'x': list(range(24)), 'y': [100 + i * 0.01 for i in range(24)]})
    option = _engine_Points(d, 'x', 'y').option
    ids = [item.get('id') for item in option['dataZoom']]
    assert len(ids) == len(set(ids))
    assert 'vi-nav-y-inside' in ids
    assert 'vi-nav-y-slider' in ids
