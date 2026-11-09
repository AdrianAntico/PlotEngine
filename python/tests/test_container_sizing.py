"""Container sizing: omitted dimensions, explicit capture, and host ownership."""
import polars as pl
import plotengine as pe


def _matrix(n=100):
    return pl.DataFrame({
        'x': [f'C{x}' for y in range(n) for x in range(n)],
        'y': [f'R{y}' for y in range(n) for x in range(n)],
        'value': [float(y * n + x) for y in range(n) for x in range(n)],
    })


def test_omitted_heatmap_keeps_every_cell_and_fills_a_host():
    data = _matrix()
    chart = pe.Heatmap(data, x='x', y='y', value='value')
    assert chart.height is None and chart.width == '100%'
    assert len(chart._option['series'][0]['data']) == 10000
    assert chart._datasets['data'].equals(data)
    page = chart.to_html()
    assert 'class="vi-resize-host"' in page
    assert 'height:100%' in page and 'height:None' not in page
    assert 'height:460px' in page
    hosted = chart.to_html(host=True)
    assert 'data-vi-sizing="host"' in hosted and 'class="vi-resize-host"' not in hosted
    explicit = pe.Heatmap(data, x='x', y='y', value='value', height=520)
    assert explicit.height == 520
    assert len(explicit._option['series'][0]['data']) == 10000


def test_standalone_capture_round_trips_through_save(tmp_path):
    data = pl.DataFrame({'x': [1, 2, 3], 'y': [4.0, 5.0, 6.0]})
    chart = pe.Lines(data, x='x', y='y')
    sized = chart.capture_size({'version': 1, 'hosts': [{'id': 'host-0', 'width': 640, 'height': 280}], 'boards': []})
    assert (sized.width, sized.height) == (640, 280)
    assert chart.height == 460
    assert sized._datasets['data'].equals(data)
    pe.Save(sized, tmp_path / 'chart.json')
    opened = pe.Open(tmp_path / 'chart.json')
    assert (opened.width, opened.height) == (640, 280)
    assert opened.data().equals(data)


def test_display_capture_stores_tracks_without_a_named_diagram():
    data = pl.DataFrame({'x': [1, 2], 'y': [1.0, 2.0]})
    left, right = pe.Lines(data, x='x', y='y'), pe.Bars(data, x='x', y='y')
    board = pe.Display([left, right], columns=2, titles=['One', 'Two'])
    page = board.to_html()
    assert 'class="vi-resize-host"' not in page and 'data-vi-panel="view_1"' in page
    assert 'vi-partition-header' in page
    sized = board.capture_size({'version': 1, 'hosts': [], 'boards': [{
        'id': 'board-0', 'widths': [1.25, 0.75],
        'panels': [{'id': 'view_1', 'width': 420, 'height': 300}, {'id': 'view_2', 'width': 260, 'height': 360}],
    }]})
    assert sized._placement_args['widths'] == [1.25, 0.75]
    assert [chart.height for chart in sized.charts] == [300, 360]
    assert left.height == 460 and right.height == 460
    nested = pe.Display([sized, pe.Lines(data, x='x', y='y')], columns=1, titles=['Board', 'Line'])
    again = nested.capture_size({'version': 1, 'hosts': [], 'boards': [
        {'id': 'outer', 'widths': [1], 'panels': [{'id': 'view_1', 'width': 500, 'height': 400}, {'id': 'view_2', 'width': 500, 'height': 220}]},
        {'id': 'inner', 'widths': [1.5, 0.5], 'panels': [{'id': 'view_1', 'width': 320, 'height': 240}, {'id': 'view_2', 'width': 180, 'height': 200}]},
    ]})
    assert again.charts[0]._placement_args['widths'] == [1.5, 0.5]
    assert again.charts[0].charts[0].height == 240
    assert again.charts[1].height == 220
