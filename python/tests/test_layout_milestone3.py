from plotengine import ComponentsParams, DisplayAspectParams, DisplayBreakpointParams
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
import struct
import polars as pl
import pytest
from plotengine._layout import diagram
from plotengine.live import _retained_display, _flatten_charts, _layout_signature

def charts():
    d = pl.DataFrame({'id': ['a', 'b', 'c', 'd'], 'x': [-0.0, 1.0 + 2 ** (-52), 2.0, 3.0], 'y': [2.0, None, 4.0, 3.0], 'facet': ['A', 'A', 'B', 'B']})
    return (d, _engine_Lines(data=d, x='x', y='y', title='Signal'), _engine_Points(data=d, x='x', y='y', title='Relationship'))

def test_named_bento_recipe_archive_and_layout_only_edit(tmp_path):
    d, a, b = charts()
    inner = _engine_Display(first=a, second=b, columns=2)
    w = _engine_Display(main=a, support=inner, detail=b, layout=['main main support', 'main main detail'], widths=[1, 1, 1], breakpoints=ComponentsParams(DisplayBreakpointParams(900, ['main support', 'main detail'])))
    assert diagram(w._placement_args['layout'], w.ids)[0]['main'] == (1, 1, 2, 2)
    out = w._relayout(layout=['main support detail'], widths=None)
    assert out.charts[0] is a and out.charts[1] is inner
    assert w._placement_args['layout'] == ['main main support', 'main main detail']
    edit = w._edit_view(('support', 'second'), title='Changed')
    assert edit.charts[0] is a and edit.charts[2] is b and (edit.charts[1].charts[0] is a)
    assert w.charts[1].charts[1].option['title']['text'] == 'Relationship'
    path = w.save(tmp_path / 'board.vi')
    r = _engine_open_chart(path)
    assert r.to_spec() == w.to_spec()
    assert r.inspect()['ids'] == ['main', 'support', 'detail']
    assert [struct.pack('>d', x) for x in r.charts[0].data()['x']] == [struct.pack('>d', x) for x in d['x']]
    html = r.to_html()
    assert '@container' in html and 'data-vi-panel="main"' in html
    assert 'vi-layout-1' in html and 'viContainer1' in html

@pytest.mark.parametrize('kw', [{'layout': ['main side', 'main main']}, {'layout': ['main main']}, {'layout': ['main unknown']}, {'layout': ['main side', 'main']}, {'layout': ['main side'], 'widths': [1]}, {'layout': ['main side'], 'widths': [True, 1]}, {'layout': ['main side'], 'widths': [1, float('inf')]}, {'ids': ['x', 'x']}, {'ids': ['x', '<img>']}, {'gap': float('nan')}, {'row_height': 10}, {'breakpoints': {'900.5': ['main side']}}, {'breakpoints': {'900': ['main main']}}, {'columns': True}, {'columns': 0}])
def test_refuse_invalid_placement_before_data_access(kw):
    _, a, b = charts()
    with pytest.raises((_engine_VIError, ValueError), match='VI_LAYOUT|VI_DISPLAY'):
        _engine_Display(a, b, ids=['main', 'side'], **kw) if 'ids' not in kw else _engine_Display(a, b, **kw)

def test_column_weights_follow_the_default_column_count():
    _, a, b = charts()
    w = _engine_Display(a, b, ids=['main', 'side'], widths=[1, 2])
    assert list(w._placement_args['widths']) == [1, 2]

def test_caller_isolation_and_live_recipe_reconstruction():
    _, a, b = charts()
    rows = ['a a b']
    bp = {900: ['a b']}
    w = _engine_Display(a=a, b=b, layout=rows, breakpoints=bp)
    rows[0] = 'invalid'
    bp[900][0] = 'invalid'
    assert w._placement_args['layout'] == ['a a b']
    replacement = b._customize(title='Edited')
    retained = _retained_display(w, [a, replacement])
    assert retained.ids == w.ids and retained._placement_args == w._placement_args
    assert _layout_signature(retained) == _layout_signature(w)
    assert _flatten_charts(retained)[0] is a
    assert _layout_signature(w._relayout(layout=['a b'])) != _layout_signature(w)

def test_grouped_display_preserves_supplied_rows_and_bits(tmp_path):
    d, _, _ = charts()
    f = _engine_Lines(d, x='x', y='y', group='facet', display={'type': 'grid', 'columns': 2})
    assert len(f.charts) == 2 and [c.data().height for c in f.charts] == [2, 2]
    joined = pl.concat([c.data() for c in f.charts]).select(d.columns)
    assert joined.equals(d)
    r = _engine_open_chart(f.save(tmp_path / 'grouped.vi'))
    assert r.to_spec() == f.to_spec()
    assert struct.pack('>d', r.charts[0].data()['x'][0]) == struct.pack('>d', -0.0)

def test_layout_does_not_read_observations(monkeypatch):
    _, a, b = charts()

    def no_data(*a, **k):
        raise AssertionError('layout accessed observations')
    monkeypatch.setattr(a, 'data', no_data)
    w = _engine_Display(a=a, b=b, layout=['a a b'])
    assert w._relayout(layout=['a b']).charts[0] is a
    assert w._edit_view('b', title='Edited').charts[0] is a

def test_named_layout_live_target_uses_existing_data_free_protocol():
    from concurrent.futures import ThreadPoolExecutor
    from test_live_ordering import command, ack
    _, a, b = charts()
    w = _engine_Display(main=a, support=_engine_Display(first=a, second=b))
    with w.serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        before = dict(live._templates)
        request = pool.submit(live._customize, view=('support', 'second'), title='Edited')
        packet = command(live)
        assert packet['op'] == 'style' and packet['index'] == 2
        assert 'dataset' not in packet and 'charts' not in packet and ('chart' not in packet)
        ack(live, packet)
        request.result(timeout=3)
        assert live._templates[0] is before[0] and live._templates[1] is before[1]
        assert live.snapshot()._placement_args == w._placement_args

def test_aspect_viewport_uses_existing_native_chart_without_axis_edits():
    _, a, b = charts()
    w = _engine_Display(main=a, detail=b, aspects=ComponentsParams(DisplayAspectParams('detail', 1)))
    assert w.charts[1] is b and w._placement_args['aspects'] == {'detail': 1}
    assert 'aspect-ratio:1' in w.to_html()
    with pytest.raises(_engine_VIError, match='VI_LAYOUT'):
        _engine_Display(main=a, aspects=ComponentsParams(DisplayAspectParams('absent', 1)))
    with pytest.raises(ValueError, match='DisplayAspectParams.ratio must be positive and finite'):
        _engine_Display(main=a, aspects=ComponentsParams(DisplayAspectParams('main', True)))

def test_live_relayout_uses_css_only_and_retains_on_ack(tmp_path):
    from concurrent.futures import ThreadPoolExecutor
    from test_live_ordering import command, ack
    _, a, b = charts()
    w = _engine_Display(main=a, support=_engine_Display(first=a, second=b))
    with w.serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        request = pool.submit(live._relayout, view='support', columns=1)
        packet = command(live)
        assert packet['op'] == 'layout' and packet['placement']['id'] == 'vi-layout-1'
        assert packet['placement']['panels'] == ['first', 'second']
        assert 'dataset' not in packet and 'chart' not in packet and ('option' not in packet)
        assert live.chart is w
        ack(live, packet)
        request.result(timeout=3)
        snapshot = live.snapshot()
        assert snapshot.charts[1].columns == 1
        assert snapshot.charts[0] is a and snapshot.charts[1].charts[1] is b
        assert _engine_open_chart(snapshot.save(tmp_path / 'relayout.vi')).to_spec() == snapshot.to_spec()
        request = pool.submit(live._relayout, aspects=ComponentsParams(DisplayAspectParams('main', 1)))
        packet = command(live)
        assert packet['op'] == 'layout'
        ack(live, packet)
        request.result(timeout=3)
        assert live.snapshot()._placement_args['aspects'] == {'main': 1}
        with pytest.raises(_engine_VIError, match='VI_LAYOUT'):
            live._relayout(view='main', columns=2)

def test_live_relayout_late_receipt_retains_and_failed_receipt_refuses_capture():
    from test_live_ordering import command, ack
    _, a, b = charts()
    w = _engine_Display(main=a, side=b)
    with w.serve() as live:
        with pytest.raises(TimeoutError):
            live._relayout(columns=1, timeout=0)
        packet = command(live)
        assert live.chart is w
        ack(live, packet)
        assert live.snapshot().columns == 1
        with pytest.raises(TimeoutError):
            live._relayout(columns=2, timeout=0)
        packet = command(live)
        import urllib.request, json
        url = live.url + 'ack'
        urllib.request.urlopen(urllib.request.Request(url, json.dumps(dict(sequence=packet['sequence'], ok=False, error='native timeout')).encode(), {'Content-Type': 'application/json'})).read()
        with pytest.raises(_engine_VIError, match='VI_LAYOUT_CONTEXT'):
            live.snapshot()

def test_captured_selection_restore_keeps_complete_layout(tmp_path):
    from plotengine.core import _restore_archive_view_state
    _, a, b = charts()
    a._selection_keys = ('supplied-unit',)
    w = _engine_Display(main=a, support=_engine_Display(first=a, second=b, columns=1), layout=['main main support'], row_height=180, breakpoints=ComponentsParams(DisplayBreakpointParams(900, ['main support'])))
    r = _engine_open_chart(w.save(tmp_path / 'selected-layout.vi'))
    assert r.to_spec() == w.to_spec()
    assert r.charts[0]._selection_keys == ('supplied-unit',)
    assert r.charts[1].charts[0]._selection_keys == ('supplied-unit',)
    assert r.charts[1].ids == ['first', 'second']
    edited = w._replace_data(data_refs={'view_0_primary': a.data()}) if 'view_0_primary' in w.data_refs else w._replace_data(data_refs={next(iter(w.data_refs)): a.data()})
    assert edited.to_spec()['args'] == w.to_spec()['args']
    assert edited.charts[1].to_spec()['args'] == w.charts[1].to_spec()['args']
