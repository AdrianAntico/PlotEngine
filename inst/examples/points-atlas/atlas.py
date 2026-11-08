"""Installed public VI. The CSVs are illustrative display fixtures."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
d = pl.read_csv(HERE / 'observations.csv')
labels = pl.read_csv(HERE / 'labels.csv')
reference = pl.read_csv(HERE / 'reference.csv')
level = reference['level'][0]
name = reference['name'][0]

charts = {
    'point-cloud': vi.Points(
        data=d, x='x', y='y', theme='nocturne', zoom=False,
        TitleParams=vi.TitleParams(text='Supplied points, one missing y'),
    ),
    'point-groups': vi.Points(
        data=d, x='x', y='y', group='cohort', theme='editorial', zoom=False,
        TitleParams=vi.TitleParams(text='Supplied cohorts'),
    ),
    'point-bubble': vi.Points(
        data=d, x='x', y='y', color_by='score', size_by='mass',
        color_limits=(0, 10), size_limits=(0, 16), theme='aurora', zoom=False,
        TitleParams=vi.TitleParams(text='Supplied score and mass'),
    ),
    'point-labels': vi.Points(
        data=labels, x='x', y='y', label_by='id', theme='copper', zoom=False,
        TitleParams=vi.TitleParams(text='Twelve supplied labels'),
    ),
    'point-cohort': vi.Points(
        data=d, x='x', y='y', color_by='cohort', theme='studio', zoom=False,
        TitleParams=vi.TitleParams(text='Supplied cohort colors'),
    ),
    'point-reference': vi.Points(
        data=d, x='x', y='y', theme='editorial', zoom=False,
        TitleParams=vi.TitleParams(text='A supplied level, not a fitted line'),
        native={'series': [{'markLine': {
            'symbol': 'none',
            'lineStyle': {'type': 'dashed'},
            'data': [{'yAxis': level, 'name': name}],
        }}]},
    ),
    'point-select': vi.Points(
        data=labels, x='x', y='y', keys='id', selection='single', theme='studio',
        labels=False, zoom=False, TitleParams=vi.TitleParams(text='Select a supplied point'),
    ),
    'point-symbol': vi.Points(
        data=labels, x='x', y='y', theme='ink', zoom=False,
        TitleParams=vi.TitleParams(text='Native symbol and size'),
        native={'series': [{'symbol': 'diamond', 'symbolSize': 16}]},
    ),
}


def maps(option):
    vm = option.get('visualMap')
    if isinstance(vm, dict):
        return [vm]
    return list(vm or [])


for stem, chart in charts.items():
    path = OUT / (stem + '.vi')
    chart.save(path)
    restored = vi.open_chart(path)
    for ref in chart.data_refs:
        assert chart.data(ref).equals(restored.data(ref)), (stem, ref)
    restored.export(OUT / (stem + '.html'))
    option = restored.option
    series = option['series']
    assert all(item.get('connectNulls') is not True for item in series), stem
    assert all(item['type'] == 'scatter' for item in series), stem

cloud = vi.open_chart(OUT / 'point-cloud.vi')
assert cloud.data().height == 60
assert cloud.data().get_column('y').null_count() == 1
assert cloud.option['series'][0]['symbolSize'] == 12
assert cloud.option['series'][0]['itemStyle']['opacity'] == 0.8
assert cloud.option['series'][0]['itemStyle']['borderColor'] == cloud.option['backgroundColor']
assert cloud.option['xAxis']['scale'] is True and cloud.option['yAxis']['scale'] is True
assert not maps(cloud.option)

groups = vi.open_chart(OUT / 'point-groups.vi')
assert len(groups.option['series']) == 3
assert not maps(groups.option)
assert groups.option['xAxis']['scale'] is True

bubble = vi.open_chart(OUT / 'point-bubble.vi')
assert bubble.data().get_column('y').null_count() == 1
assert bubble.data().get_column('mass').null_count() == 1
found = {item.get('id'): item for item in maps(bubble.option)}
assert found['vi-color']['min'] == 0 and found['vi-color']['max'] == 10
assert found['vi-color']['orient'] == 'horizontal'
assert found['vi-size']['show'] is False
assert found['vi-size']['min'] == 0 and found['vi-size']['max'] == 16
assert 'color' not in (bubble.option['series'][0].get('itemStyle') or {})

named = vi.open_chart(OUT / 'point-labels.vi')
assert named.height == 460
assert named.option['series'][0]['label']['show'] is True
assert named.option['series'][0]['itemStyle']['opacity'] == 1
assert any(rule.get('query', {}).get('maxWidth') == 420 for rule in named.option.get('media') or [])

cohort = vi.open_chart(OUT / 'point-cohort.vi')
assert maps(cohort.option)[0]['categories'] == ['East', 'West', 'North']

ref = vi.open_chart(OUT / 'point-reference.vi')
assert ref.option['series'][0]['markLine']['data'][0]['yAxis'] == level
assert ref.data().get_column('y').null_count() == 1

symbol = vi.open_chart(OUT / 'point-symbol.vi')
assert symbol.option['series'][0]['symbol'] == 'diamond'
assert symbol.option['series'][0]['symbolSize'] == 16

print('Public Python create/save/reopen/export workflows; supplied tables exact')
