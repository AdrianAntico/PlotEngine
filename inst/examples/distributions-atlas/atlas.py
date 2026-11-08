"""Installed public VI. The CSVs are illustrative display fixtures, not estimates."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
counts = pl.read_csv(HERE / 'counts.csv')
curves = pl.read_csv(HERE / 'densities.csv')
boxes = pl.read_csv(HERE / 'boxes.csv')
residuals = pl.read_csv(HERE / 'residuals.csv')
calibration = pl.read_csv(HERE / 'calibration.csv')
roc = pl.read_csv(HERE / 'roc.csv')
qq = pl.read_csv(HERE / 'qq-gap.csv')
marks = pl.read_csv(HERE / 'marks.csv')


def row(name):
    return marks.filter(pl.col('name') == name).to_dicts()[0]


threshold = row('Supplied threshold')
tail = row('Supplied tail')
diagonal = row('Supplied diagonal')
INK = '#9A3412'


def x_line(name, x):
    return {
        'symbol': 'none',
        'label': {'formatter': name},
        'lineStyle': {'type': 'dashed', 'width': 1.25, 'color': INK},
        'data': [{'xAxis': x, 'name': name}],
    }


def band(name, start, end):
    return {
        'silent': True,
        'itemStyle': {'color': 'rgba(154,52,18,0.16)'},
        'label': {'show': True, 'position': 'insideTop', 'formatter': name},
        'data': [[{'name': name, 'xAxis': start}, {'xAxis': end}]],
    }


def segment(name, x0, y0, x1, y1):
    return {
        'symbol': 'none',
        'label': {'formatter': 'Diagonal', 'position': 'middle'},
        'lineStyle': {'type': 'dashed', 'width': 1.25, 'color': INK},
        'data': [[{'coord': [x0, y0], 'name': name}, {'coord': [x1, y1]}]],
    }


charts = {
    'hist-counts': vi.Distribution(
        counts, 'bin', 'count', kind='histogram', theme='nocturne', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied category counts, one missing'),
        x_label='Supplied bin', y_label='Supplied count',
    ),
    'hist-native': vi.Distribution(
        counts, 'bin', 'count', kind='histogram', theme='ink', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Native bin color'),
        x_label='Supplied bin', y_label='Supplied count',
        native={'series': [{'itemStyle': {'color': '#B4532A'}}]},
    ),
    'density-groups': vi.Distribution(
        curves, 'x', 'y', group='cohort', kind='density', theme='aurora', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Two supplied curves'),
        x_label='Supplied x', y_label='Supplied ordinate',
    ),
    'density-tail': vi.Distribution(
        curves.filter(pl.col('cohort') == 'North'), 'x', 'y', kind='density', theme='editorial',
        zoom=False, height=460, TitleParams=vi.TitleParams(text='Supplied ordinates and supplied bounds'),
        x_label='Supplied x', y_label='Supplied ordinate',
        native={'series': [{
            'markLine': x_line(threshold['name'], threshold['x0']),
            'markArea': band(tail['name'], tail['x0'], tail['x1']),
        }]},
    ),
    'boxes': vi.Boxes(
        boxes, 'label', 'lower', 'q1', 'median', 'q3', 'upper',
        theme='ink', height=460, TitleParams=vi.TitleParams(text='Supplied five-number summaries'),
    ),
    'boxes-compact': vi.Boxes(
        boxes, 'label', 'lower', 'q1', 'median', 'q3', 'upper',
        theme='nocturne', height=240, labels=False, TitleParams=vi.TitleParams(text='Compact supplied summaries'),
        native={'toolbox': {'show': False}},
    ),
    'residuals': vi.Diagnostics(
        residuals, 'fitted', 'residual', kind='residuals', theme='studio', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied residuals. The dashed line is the origin, not a fit.'),
        x_label='Supplied fitted', y_label='Supplied residual',
    ),
    'calibration': vi.Diagnostics(
        calibration, 'predicted', 'observed', kind='calibration', theme='copper', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied calibration and a supplied diagonal'),
        x_label='Supplied predicted', y_label='Supplied observed',
        native={'series': [{'markLine': segment(diagonal['name'], diagonal['x0'], diagonal['y0'], diagonal['x1'], diagonal['y1'])}]},
    ),
    'roc': vi.Diagnostics(
        roc, 'fpr', 'tpr', kind='roc', theme='editorial', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied ROC coordinates and a supplied diagonal'),
        x_label='Supplied false positive share', y_label='Supplied true positive share',
        native={'series': [{'markLine': segment(diagonal['name'], diagonal['x0'], diagonal['y0'], diagonal['x1'], diagonal['y1'])}]},
    ),
    'qq': vi.Distribution(
        qq, 'theoretical', 'observed', kind='qq', theme='copper', zoom=False, height=460,
        TitleParams=vi.TitleParams(text='Supplied quantile pairs, one missing'),
        x_label='Supplied theoretical', y_label='Supplied observed',
    ),
}


def series_data(chart):
    return [item.get('data') for item in chart.option['series']]


for stem, chart in charts.items():
    path = OUT / (stem + '.vi')
    chart.save(path)
    restored = vi.open_chart(path)
    for ref in chart.data_refs:
        assert chart.data(ref).equals(restored.data(ref)), (stem, ref)
    assert series_data(chart) == series_data(restored), stem
    restored.export(OUT / (stem + '.html'))

counts_chart = vi.open_chart(OUT / 'hist-counts.vi')
counts_series = counts_chart.option['series'][0]
assert counts_series['barCategoryGap'] == '0%'
assert counts_series['barGap'] == '0%'
assert 'barMaxWidth' not in counts_series
assert counts_series['itemStyle']['borderRadius'] == 0
assert counts_series['itemStyle']['color']['type'] == 'linear'
assert counts_chart.data().get_column('count').null_count() == 1

native = vi.open_chart(OUT / 'hist-native.vi')
assert native.option['series'][0]['itemStyle']['color'] == '#B4532A'
assert native.data().get_column('count').null_count() == 1

groups = vi.open_chart(OUT / 'density-groups.vi')
assert len(groups.option['series']) == 2
assert all(item['showSymbol'] is False for item in groups.option['series'])
assert all(item['areaStyle']['opacity'] == 0.30 for item in groups.option['series'])
assert all('endLabel' not in item for item in groups.option['series'])
assert groups.option['grid']['right'] != 120
assert groups.data().height == 22

tail_chart = vi.open_chart(OUT / 'density-tail.vi')
assert tail_chart.option['series'][0]['markLine']['data'][0]['xAxis'] == threshold['x0']
assert tail_chart.option['series'][0]['markArea']['data'][0][0]['xAxis'] == tail['x0']
assert tail_chart.option['series'][0]['markArea']['data'][0][1]['xAxis'] == tail['x1']
assert tail_chart.option['series'][0]['areaStyle']['opacity'] == 0.30

box = vi.open_chart(OUT / 'boxes.vi')
assert box.option['series'][0]['data'][0] == [12.0, 18.0, 24.0, 31.0, 40.0]
assert box.option['series'][0]['name'] == 'Supplied summary'
assert box.option['series'][0]['itemStyle']['borderWidth'] == 1.5
assert 'rgba' in box.option['series'][0]['itemStyle']['color']

compact = vi.open_chart(OUT / 'boxes-compact.vi')
assert compact.height == 240
assert compact.option['toolbox']['show'] is False
assert compact.option['series'][0]['data'] == box.option['series'][0]['data']

residual = vi.open_chart(OUT / 'residuals.vi')
assert residual.option['series'][0]['type'] == 'scatter'
assert residual.option['series'][0]['markLine']['data'][0]['yAxis'] == 0
assert residual.data().get_column('residual').null_count() == 1
assert residual.option['yAxis']['min'] == -0.48
assert residual.option['yAxis']['max'] == 0.61

cal = vi.open_chart(OUT / 'calibration.vi')
assert cal.option['series'][0]['type'] == 'line'
assert 'areaStyle' not in cal.option['series'][0]
assert cal.option['xAxis']['min'] == 0 and cal.option['xAxis']['max'] == 1
assert cal.option['yAxis']['min'] == 0 and cal.option['yAxis']['max'] == 1
assert cal.option['series'][0]['markLine']['data'][0][0]['coord'] == [0.0, 0.0]
assert cal.option['series'][0]['markLine']['data'][0][1]['coord'] == [1.0, 1.0]

roc_chart = vi.open_chart(OUT / 'roc.vi')
assert roc_chart.option['series'][0]['type'] == 'line'
assert 'areaStyle' not in roc_chart.option['series'][0]
assert roc_chart.option['xAxis']['min'] == 0 and roc_chart.option['yAxis']['max'] == 1

qq_chart = vi.open_chart(OUT / 'qq.vi')
assert qq_chart.option['series'][0]['type'] == 'scatter'
assert qq_chart.option['series'][0]['symbolSize'] == 12
assert qq_chart.option['series'][0]['itemStyle']['borderColor'] == qq_chart.option['backgroundColor']
assert qq_chart.data().get_column('observed').null_count() == 1

print('Public Python create/save/reopen/export workflows; supplied tables exact')
