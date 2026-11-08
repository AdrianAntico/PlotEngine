"""Installed public VI. The CSVs are illustrative relationship fixtures, not estimated metrics."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)


def read_nodes(name, extra=()):
    schema = {'id': pl.Utf8, 'label': pl.Utf8}
    for column in extra:
        schema[column] = pl.Float64
    return pl.read_csv(HERE / name, schema_overrides=schema)


def read_links(name, weight):
    return pl.read_csv(HERE / name, schema_overrides={'source': pl.Utf8, 'target': pl.Utf8, weight: pl.Float64})


nodes = read_nodes('network-nodes.csv')
links = read_links('network-links.csv', 'flow')
placed_nodes = read_nodes('placed-nodes.csv', ('x', 'y'))
placed_links = read_links('placed-links.csv', 'flow')
long_nodes = read_nodes('long-nodes.csv', ('x', 'y'))
long_links = read_links('long-links.csv', 'flow')
flows = read_links('flows.csv', 'value')
stages = read_links('stages.csv', 'value')
charts = {
    'network-circular': vi.Network(nodes, links, label='label', value='flow', layout='circular', theme='studio', height=560, TitleParams=vi.TitleParams(text='Supplied directed links')),
    'network-placed': vi.Network(placed_nodes, placed_links, label='label', x='x', y='y', value='flow', theme='nocturne', height=560, TitleParams=vi.TitleParams(text='Supplied coordinates')),
    'network-long': vi.Network(long_nodes, long_links, label='label', x='x', y='y', value='flow', theme='copper', height=560, TitleParams=vi.TitleParams(text='Supplied long labels')),
    'sankey-flows': vi.Sankey(flows, 'source', 'target', 'value', theme='editorial', height=560, TitleParams=vi.TitleParams(text='Supplied flows, including a zero')),
    'sankey-stages': vi.Sankey(stages, 'source', 'target', 'value', theme='aurora', height=560, TitleParams=vi.TitleParams(text='Supplied flows across stages')),
    'sankey-native': vi.Sankey(
        flows, 'source', 'target', 'value', theme='ink', height=560, TitleParams=vi.TitleParams(text='Native node color'),
        native={'series': [{'itemStyle': {'color': '#112233'}}]},
    ),
}


def link_values(chart):
    return [link.get('value') for link in chart.option['series'][0]['links']]


for stem, chart in charts.items():
    path = OUT / (stem + '.vi')
    chart.save(path)
    restored = vi.open_chart(path)
    assert link_values(chart) == link_values(restored), stem
    restored.export(OUT / (stem + '.html'))

circular = vi.open_chart(OUT / 'network-circular.vi')
assert link_values(circular) == [7.25, 2.0, 0.0, 4.0, 3.0, 1.0]
series = circular.option['series'][0]
assert series['layout'] == 'circular'
assert series['circular']['rotateLabel'] is True
assert series['edgeSymbol'] == ['none', 'arrow']
assert series['edgeLabel']['formatter'] == '{c}'
assert series['selectedMode'] == 'multiple'
assert series['links'][2]['tooltip']['formatter'] == 'alpha -> beta: 0.0'
assert circular.option['aria']['decal']['show'] is False
placed = vi.open_chart(OUT / 'network-placed.vi')
assert placed.option['series'][0]['layout'] == 'none'
assert placed.option['series'][0]['data'][3]['x'] == 1040
assert placed.option['series'][0]['links'][3]['value'] == 0.0
flows_chart = vi.open_chart(OUT / 'sankey-flows.vi')
assert [node['name'] for node in flows_chart.option['series'][0]['data']] == ['Methods', 'Field', 'Archive', 'Hold', 'Report']
assert link_values(flows_chart) == [12.0, 9.0, 7.0, 4.0, 0.0]
assert flows_chart.option['series'][0]['nodeAlign'] == 'left'
assert flows_chart.option['series'][0]['lineStyle']['color'] == 'source'
assert flows_chart.option['series'][0]['data'][0]['itemStyle']['color'] != flows_chart.option['series'][0]['data'][1]['itemStyle']['color']
assert flows_chart.option['series'][0]['links'][4]['tooltip']['formatter'] == 'Hold -> Report: 0.0'
tip = flows_chart.option['tooltip']['formatter'].javascript
assert "dataType==='edge'" in tip and 'd.name' in tip and 'sum' not in tip
stages_chart = vi.open_chart(OUT / 'sankey-stages.vi')
assert stages_chart.option['series'][0]['links'][8]['value'] == 0.0
native = vi.open_chart(OUT / 'sankey-native.vi')
assert native.option['series'][0]['itemStyle']['color'] == '#112233'
assert 'color' not in native.option['series'][0]['data'][0].get('itemStyle', {})
assert link_values(native) == [12.0, 9.0, 7.0, 4.0, 0.0]
print('Public Python network and sankey create/save/reopen/export; supplied endpoints and weights exact')
