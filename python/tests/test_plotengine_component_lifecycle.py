import polars as pl
import pytest
import plotengine as pe

def source():
    return pl.DataFrame({'x': ['A', 'B'], 'a': [1.0000000000000002, -0.0], 'b': [3.0, 4.0]})

def test_clear_replace_and_reintroduce_components_keep_science(tmp_path):
    c = pe.Lines(source(), x='x', y=['a', 'b'], LegendParams=pe.LegendParams(ComponentsParams=pe.ComponentsParams(pe.LegendParams(id='first', data=['a']), pe.LegendParams(id='second', data=['b'], orient='vertical'))))
    before = pe.PlotOption(c)
    cleared = pe.Update(c, LegendParams=None)
    assert pe.PlotOption(cleared)['legend'] == []
    assert pe.PlotOption(cleared)['series'] == before['series']
    assert pe.PlotOption(cleared)['dataset'] == before['dataset']
    replaced = pe.Update(c, LegendParams=pe.LegendParams(ComponentsParams=pe.ComponentsParams(pe.LegendParams(id='second', right=12))), replaceMerge=['legend'])
    assert len(pe.PlotOption(replaced)['legend']) == 1
    assert pe.PlotOption(replaced)['legend'][0]['id'] == 'second'
    assert pe.PlotOption(replaced)['legend'][0]['orient'] == 'vertical'
    restored = pe.Update(cleared, LegendParams=pe.LegendParams(id='new', show=True))
    assert pe.PlotOption(restored)['legend'][0]['id'] == 'new'
    for i, chart in enumerate((cleared, replaced, restored)):
        path = tmp_path / ('case' + str(i) + '.json')
        pe.Save(chart, path)
        assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(chart)
    with pytest.raises(ValueError, match='canonical native'):
        pe.Update(c, replaceMerge=['notAComponent'])
    optional = pe.Update(c, TitleParams=None)
    assert pe.PlotOption(optional)['title'] == []
    assert pe.PlotOption(optional)['dataset'] == before['dataset']
    cleared_text = pe.Update(c, TitleParams=pe.TitleParams(text=None))
    assert pe.PlotOption(cleared_text)['title']['text'] is None
    assert pe.PlotOption(cleared_text)['dataset'] == before['dataset']

def test_world_component_retirement_domains_and_saved_frames(tmp_path):
    d = pl.DataFrame({'t': [0.0, 0.0, 1.0, 1.0], 'id': ['a', 'b', 'a', 'b'], 'x': ['A', 'B', 'A', 'B'], 'y': [-0.0, 1.0000000000000002, 2.0, 3.0]})
    first = d.filter(pl.col('t') == 0)
    w = pe.World(d, [pe.Lines(first, x='x', y='y'), pe.Points(first, x='x', y='y')], time='t', keys='id')
    changed = pe.Update(w, view=0, LegendParams=None, AxisParams=pe.AxisParams(
        axis='y',
        min=-1,
        max=4,
    ))
    assert changed.charts[1] is w.charts[1] and changed.charts[0]._frames is w.charts[0]._frames
    assert changed.charts[0]._option['legend'] == []
    axis = changed.charts[0]._option['yAxis']
    axis = axis[0] if isinstance(axis, list) else axis
    assert axis['min'] == -1 and axis['max'] == 4
    restored = pe.Update(changed, view=0, LegendParams=pe.LegendParams(show=True))
    assert pe.PlotOption(restored)[0]['legend'][0]['show'] is True
    p = tmp_path / 'world-components.json'
    pe.Save(restored, p)
    opened = pe.Open(p)
    assert pe.PlotOption(opened) == pe.PlotOption(restored)
    assert opened.charts[0]._frames['keys'] == w.charts[0]._frames['keys']
    assert opened.charts[0].data()['y'].to_list() == d['y'].to_list()

def test_live_empty_option_manager_collections_refuse_before_send():
    c = pe.Lines(source(), x='x', y='a')
    with pe.Live(c) as live:

        def unexpected(*args, **kwargs):
            raise AssertionError('must refuse before transport')
        live._send = unexpected
        for kwargs in ({'MediaParams': None}, {'OptionsParams': None}):
            with pytest.raises(ValueError, match='UPDATE_OPTION_COLLECTION'):
                pe.Update(live, **kwargs)
        for kwargs in ({'MediaParams': []}, {'OptionsParams': []}):
            with pytest.raises(TypeError, match='cardinality'):
                pe.Update(live, **kwargs)
    assert pe.PlotOption(pe.Update(c, MediaParams=pe.MediaParams(ComponentsParams=pe.ComponentsParams()))).get('media') == []
