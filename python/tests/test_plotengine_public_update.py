import plotengine as pe
import polars as pl

def test_no_legacy_customization_and_single_update_layout(tmp_path):
    d = pl.DataFrame({'x': [1.0, 2.0], 'y': [2.0, 3.0]})
    a = pe.Lines(d, x='x', y='y')
    for name in ('customize', 'update', 'evolve', 'navigate'):
        assert not hasattr(a, name)
    board = pe.Display({'main': a, 'side': a}, columns=2)
    for name in ('customize', 'update', 'edit_view', 'relayout'):
        assert not hasattr(board, name)
    edited = pe.Update(board, columns=1, gap=12, layout=['main', 'side'])
    assert edited.columns == 1 and edited.charts[0] is a and (edited.charts[1] is a)
    assert edited._placement_args['gap'] == 12
    pe.Save(edited, tmp_path / 'board.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'board.json')) == pe.PlotOption(edited)
    supplied = pe.Update(a, data=d.with_columns(pl.col('y') + 1))
    assert supplied.data()['y'].to_list() == [3.0, 4.0]
    funnel = pe.Funnel(pl.DataFrame({'label': ['A', 'B'], 'value': [2.0, 1.0]}), label='label', value='value')
    assert pe.PlotOption(pe.Update(funnel, gap=7))['series'][0]['gap'] == 7

def test_live_aspect_payload_retains_leaf_objects_and_requires_stable_panel_ids():
    d = pl.DataFrame({'x': ['A', 'B'], 'y': [-0.0, 1.0000000000000002]})
    a = pe.Lines(d, x='x', y='y')
    board = pe.Display({'main': a, 'side': a}, columns=2)
    with pe.Live(board) as live:
        live._send = lambda op, **payload: dict(op=op, **payload)
        message = pe.Update(live, aspects=pe.ComponentsParams(pe.DisplayAspectParams('main', 1)))
        assert message['op'] == 'layout' and message['placement']['aspects'] == {'main': 1}
        original, edited = message['_layout_update']
        assert original is board and edited.charts[0] is a and (edited.charts[1] is a)
        assert 'dataset' not in message['placement'] and 'series' not in message['placement']
        clear = pe.Update(live, aspects=pe.ComponentsParams())
        assert clear['placement']['aspects'] == {}
