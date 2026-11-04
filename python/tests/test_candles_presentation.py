"""Candlestick presentation. Supplied OHLC stays the scientific record."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Candles as _engine_Candles
from plotengine._data import VIError as _engine_VIError
from plotengine.design import designs as _engine_designs
from datetime import date, timedelta
import polars as pl
import pytest



def ohlc(n=6, thin=False):
    days = [date(2026, 1, 2) + timedelta(days=i) for i in range(n)]
    if thin:
        open_ = [100 + i * 0.02 for i in range(n)]
        close = [v + 0.01 for v in open_]
        low = [v - 0.01 for v in open_]
        high = [v + 0.01 for v in close]
    else:
        open_ = [i + 10 for i in range(1, n + 1)]
        close = [v + (1 if i % 2 == 0 else -1) for i, v in enumerate(open_)]
        low = [min(a, b) - 1 for a, b in zip(open_, close)]
        high = [max(a, b) + 1 for a, b in zip(open_, close)]
    return pl.DataFrame({'day': days, 'open': open_, 'close': close, 'low': low, 'high': high})


def test_supplied_ohlc_order_and_gaps_stay_exact():
    chart = _engine_Candles(ohlc(2), 'day', title='Supplied OHLC')
    series = chart.option['series'][0]
    assert series['data'][0] == [11.0, 12.0, 10.0, 13.0]
    assert chart.option['aria']['decal']['show'] is False
    assert chart.option['xAxis']['data'] == ['2026-01-02', '2026-01-03']
    assert chart.option['yAxis']['scale'] is True
    assert chart.option['yAxis']['name'] == 'close'
    bad = ohlc(2).with_columns(pl.Series('low', [20.0, 9.0]))
    with pytest.raises(_engine_VIError, match='VI_OHLC'):
        _engine_Candles(bad, 'day')
    gap = ohlc(3).with_columns(pl.when(pl.int_range(pl.len()) == 1).then(None).otherwise(pl.col('close')).alias('close'))
    missing = _engine_Candles(gap, 'day')
    assert missing.option['xAxis']['data'] == ['2026-01-02', '2026-01-03', '2026-01-04']
    assert missing.option['series'][0]['data'][1] == [None, None, None, None]
    assert missing.option['series'][0]['data'][0][0] == 11.0
    skipped = pl.DataFrame({
        'day': [date(2026, 1, 2), date(2026, 1, 7)],
        'open': [11.0, 12.0], 'close': [12.0, 11.0], 'low': [10.0, 10.0], 'high': [13.0, 14.0],
    })
    assert len(_engine_Candles(skipped, 'day').option['series'][0]['data']) == 2
    dup = ohlc(2).with_columns(pl.Series('day', [date(2026, 1, 2), date(2026, 1, 2)]))
    with pytest.raises(_engine_VIError, match='one supplied OHLC row'):
        _engine_Candles(dup, 'day')


def test_theme_tokens_paint_rise_and_fall_and_explicit_color_wins():
    dt = ohlc(4)
    studio = _engine_Candles(dt, 'day', title='Supplied OHLC')
    nocturne = _engine_Candles(dt, 'day', theme='nocturne')
    ink = _engine_Candles(dt, 'day', theme='ink')
    assert studio.option['series'][0]['itemStyle']['color'] == _engine_designs().get('nocturne')['colors'][2]
    assert studio.option['series'][0]['itemStyle']['color0'] == _engine_designs().get('nocturne')['colors'][1]
    assert nocturne.option['series'][0]['itemStyle']['color'] == _engine_designs().get('nocturne')['colors'][2]
    assert nocturne.option['series'][0]['itemStyle']['color0'] == _engine_designs().get('nocturne')['colors'][1]
    assert ink.option['series'][0]['itemStyle']['color'] == '#FFFFFF'
    assert ink.option['series'][0]['itemStyle']['color0'] == '#223047'
    custom = _engine_Candles(dt, 'day', native={'series': [{'itemStyle': {'color': '#112233', 'color0': '#445566'}}]})
    assert custom.option['series'][0]['itemStyle']['color'] == '#112233'
    assert custom.option['series'][0]['itemStyle']['color0'] == '#445566'
    assert custom.option['series'][0]['data'] == studio.option['series'][0]['data']
    assert studio.option['series'][0]['barMaxWidth'] == '48%'
    assert 'close above open' in studio.option['series'][0]['tooltip']['formatter'].javascript
    assert studio.option['toolbox']['feature']['restore']['title'] == 'Reset view'
    assert studio.height == 520


def test_dense_candles_navigate_and_a_short_series_does_not_gain_a_slider():
    short = _engine_Candles(ohlc(6), 'day')
    assert not any(isinstance(z, dict) and str(z.get('id', '')).startswith('vi-adaptive-') for z in short.option.get('dataZoom') or [])
    dense = _engine_Candles(ohlc(80), 'day')
    zooms = dense.option['dataZoom']
    assert any(z.get('id') == 'vi-adaptive-slider' for z in zooms)
    assert all(z.get('filterMode') == 'none' for z in zooms)
    assert len(dense.option['series'][0]['data']) == 80
    assert dense.option['aria']['decal']['show'] is False
    assert dense.option['xAxis']['nameLocation'] == 'middle'
    assert dense.option['xAxis']['nameGap'] >= 56
    assert any(
        isinstance((branch.get('query') or {}).get('maxWidth'), (int, float))
        and branch['query']['maxWidth'] >= 1440
        and any(z.get('id') == 'vi-adaptive-slider' and z.get('show') is True for z in (branch.get('option') or {}).get('dataZoom') or [])
        for branch in dense.option.get('media') or []
    )
    quiet = _engine_Candles(ohlc(8), 'day')
    assert not any(isinstance(z, dict) and str(z.get('id', '')).startswith('vi-adaptive-') for z in quiet.option.get('dataZoom') or [])
    forced = _engine_Candles(ohlc(3), 'day', zoom='y')
    assert any(z.get('yAxisIndex') == 0 for z in forced.option['dataZoom'])
    off = _engine_Candles(ohlc(80), 'day', zoom=False)
    assert not off.option.get('dataZoom')
    locked = _engine_Candles(ohlc(12, thin=True), 'day', ylim=(90, 110))
    assert not any(isinstance(z, dict) and z.get('yAxisIndex') is not None and z.get('xAxisIndex') is None for z in locked.option.get('dataZoom') or [])
    assert locked.option['yAxis']['min'] == 90
    thin = _engine_Candles(ohlc(12, thin=True), 'day')
    assert any(isinstance(z, dict) and z.get('yAxisIndex') is not None for z in thin.option.get('dataZoom') or [])
    wide = _engine_Candles(ohlc(4), 'day', title='Wide')
    other = _engine_Candles(ohlc(4), 'day', title='Other')
    changed = wide._customize(title='Retitled')
    assert other.option['title']['text'] == 'Other'
    assert changed.option['title']['text'] == 'Retitled'
    assert changed.option['series'][0]['data'][0][0] == other.option['series'][0]['data'][0][0]
