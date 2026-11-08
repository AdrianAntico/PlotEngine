from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine import World as _public_World
from plotengine.core import open_chart as _engine_open_chart
import polars as pl
import pytest

def supplied():
    return pl.DataFrame(dict(t=[0, 2], id=['A', 'A'], x=[0.1, 0.2], y=[1.0, 2.0], heading=['First', 'Then'], text=['Observe the state.', 'Reverse to compare.'], lo=[-1.0, -2.0], hi=[1.0, 2.0]))

def test_supplied_guide_rewinds_and_persists(tmp_path):
    d = supplied()
    w = _engine_Points(d, 'x', 'y')._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y').GuideParams(heading='heading', text='text', xlim=['lo', 'hi']))
    assert 'First' in w._option['title']['subtext']
    v = w._evolve(index=2)
    assert 'Then' in v._option['title']['subtext']
    a = v._option['xAxis']
    a = a[0] if isinstance(a, list) else a
    assert a['min'] == -2.0 and a['max'] == 2.0
    path = tmp_path / 'guide.vi'
    v.save(path)
    o = _engine_open_chart(path)
    assert 'Then' in o._option['title']['subtext']
    assert 'First' in o._evolve(index=1)._option['title']['subtext']
    assert o.data().equals(d)

def test_world_and_changed_guide_recompile():
    d = supplied()
    w = _public_World(d, _engine_Points(d, 'x', 'y'), time='t', keys='id', GuideParams=GuideParams(text='text'), height=560)
    assert w.charts[0].height == 560
    assert 'Observe' in w.charts[0]._option['title']['subtext']
    c = w.charts[0]._evolve(GuideParams=w.charts[0].GuideParams(heading='heading'))
    assert 'First' in c._option['title']['subtext'] and 'Observe' not in c._option['title']['subtext']

@pytest.mark.parametrize('guide', [{'bad': 'text'}, {'text': ['text']}, {'xlim': ['lo']}, {'text': 'missing'}])
def test_bad_guide_refuses(guide):
    with pytest.raises(ValueError):
        _engine_Points(supplied(), 'x', 'y')._evolve(time='t', keys='id', guide=guide)

def test_world_evolve_data_reuses_existing_update_and_preserves_position(tmp_path):
    d = supplied()
    w = _public_World(d, [_engine_Points(d, 'x', 'y'), _engine_Lines(d, 'x', 'y')], time='t', keys='id', GuideParams=GuideParams(text='text'), index=2)
    path = tmp_path / 'world.vi'
    w.save(path)
    o = _engine_open_chart(path)
    modified = d.with_columns(pl.lit('Edited explanation only').alias('text'))
    v = o._evolve(modified, interval=750)
    for c in v.charts:
        assert c._frames['index'] == 2 and c._frames['interval'] == 750
        assert 'Edited explanation only' in c._option['title']['subtext']
        assert c.data().select('t', 'id', 'x', 'y').equals(d.select('t', 'id', 'x', 'y'))
    assert o.charts[0].data().equals(d)

def test_world_dimensions_survive_archive_data_refs_and_live_layout(tmp_path):
    from plotengine.live import _layout_signature
    d = supplied()
    w = _public_World(d, [_engine_Points(d, 'x', 'y'), _engine_Lines(d, 'x', 'y')], time='t', keys='id', GuideParams=GuideParams(text='text'), height=700)
    p = tmp_path / 'sized.vi'
    w.save(p)
    o = _engine_open_chart(p)
    assert [c.height for c in o.charts] == [700, 700]
    assert _layout_signature(o) == _layout_signature(w)
    v = o._replace_data(data_refs={r: o.data(r).with_columns(pl.lit('Revised').alias('text')) for r in o.data_refs})
    assert _layout_signature(v) == _layout_signature(w)
    assert all((c.height == 700 for c in v.charts))

def test_supplied_point_annotation_reverses_and_keeps_native_marks(tmp_path):
    d = supplied().with_columns(pl.Series('note', ['Supplied {c} state', 'Another exact state']))
    w = _engine_Points(d, 'x', 'y', native={'series': [{'markPoint': {'data': [{'name': 'Existing', 'coord': [0, 0]}]}}]})._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y', native={'series': [{'markPoint': {'data': [{'name': 'Existing', 'coord': [0, 0]}]}}]}).GuideParams(point=['x', 'y', 'note']))

    def marks(c):
        return c._option['series'][0]['markPoint']['data']
    assert marks(w)[0]['name'] == 'Existing' and marks(w)[1]['coord'] == [0.1, 1.0]
    assert marks(w)[1]['name'] == 'Supplied {c} state' and marks(w)[1]['label']['formatter'] == '{b}'
    v = w._evolve(index=2)
    assert marks(v)[1]['coord'] == [0.2, 2.0] and len(marks(v)) == 2
    p = tmp_path / 'point.vi'
    v.save(p)
    o = _engine_open_chart(p)
    assert marks(o._evolve(index=1)) == marks(w) and o.data().equals(d)
    assert marks(w)[1]['name'] == 'Supplied {c} state'

@pytest.mark.parametrize('point', [['x'], ['x', 'y'], ['x', 'y', 'missing']])
def test_point_role_shape_refuses(point):
    with pytest.raises(ValueError, match='VI_GUIDE|VI_MAPPING'):
        _engine_Points(supplied(), 'x', 'y')._evolve(time='t', keys='id', GuideParams=_engine_Points(supplied(), 'x', 'y').GuideParams(point=point))

@pytest.mark.parametrize('x,y,note', [(None, 1.0, 'partial'), (float('inf'), 1.0, 'infinite'), (0.1, 1.0, 2)])
def test_point_transport_structure_refuses(x, y, note):
    d = pl.DataFrame(dict(t=[0], id=['A'], x=[0.1], y=[1.0], ax=[x], ay=[y], note=[note]))
    with pytest.raises(ValueError, match='VI_GUIDE'):
        _engine_Points(d, 'x', 'y')._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y').GuideParams(point=['ax', 'ay', 'note']))

def test_missing_point_cue_preserves_scientific_dataset():
    d = supplied().with_columns(pl.lit(None, dtype=pl.Float64).alias('ax'), pl.lit(None, dtype=pl.Float64).alias('ay'), pl.lit(None, dtype=pl.String).alias('note'))
    w = _engine_Points(d, 'x', 'y')._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y').GuideParams(point=['ax', 'ay', 'note']))
    assert 'markPoint' not in w._option['series'][0] and w.data().equals(d)

def test_point_style_keeps_explicit_native_presentation_and_scientific_signed_zero():
    import math
    d = pl.DataFrame(dict(t=[0], id=['A'], x=[-0.0], y=[1.0000000000000002], note=['Literal {c}']))
    w = _engine_Points(d, 'x', 'y', native={'series': [{'markPoint': {'label': {'color': '#001122', 'fontSize': 15}, 'symbolSize': 13}}]})._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y', native={'series': [{'markPoint': {'label': {'color': '#001122', 'fontSize': 15}, 'symbolSize': 13}}]}).GuideParams(point=['x', 'y', 'note']))
    point = w._option['series'][0]['markPoint']['data'][0]
    assert point['label']['color'] == '#001122' and point['label']['fontSize'] == 15 and (point['symbolSize'] == 13)
    assert math.copysign(1, point['coord'][0]) == -1 and point['coord'][1].hex() == d['y'][0].hex()

def test_edge_cues_use_declared_viewport_and_preserve_native_choice():
    d = pl.DataFrame(dict(t=[0, 1, 2], id=['a', 'a', 'a'], x=[-1.0, 1.0, 0.0], y=[0.0, 0.0, 1.0], note=['left', 'right', 'upper'], lo=[-1.2] * 3, hi=[1.2] * 3))
    c = _engine_Points(d, 'x', 'y')._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y').GuideParams(point=['x', 'y', 'note'], xlim=['lo', 'hi'], ylim=['lo', 'hi']))
    assert [c._evolve(index=i)._option['series'][0]['markPoint']['data'][-1]['label']['position'] for i in (1, 2, 3)] == ['right', 'left', 'bottom']
    explicit = _engine_Points(d, 'x', 'y', native={'series': [{'markPoint': {'label': {'position': 'top'}}}]})._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y', native={'series': [{'markPoint': {'label': {'position': 'top'}}}]}).GuideParams(point=['x', 'y', 'note'], xlim=['lo', 'hi']))
    assert explicit._option['series'][0]['markPoint']['data'][-1]['label']['position'] == 'top'
    assert c.data().equals(d)

def test_guide_caption_resizes_without_overriding_authored_measure(tmp_path):
    d = supplied()
    base = _engine_Points(d, 'x', 'y', width='100%')
    w = base._evolve(time='t', keys='id', GuideParams=base.GuideParams(text='text'))
    assert 'width' not in w.option['title']['subtextStyle']
    assert all(('title' not in m.get('option', {}) for m in w.option.get('media', [])))
    p = tmp_path / 'responsive.vi'
    w._evolve(index=2).save(p)
    o = _engine_open_chart(p)
    assert o.data().equals(d)
    assert o.option == w._evolve(index=2).option
    assert o._evolve(index=1).option['title']['subtext'] == w.option['title']['subtext']
    measured = base._customize(native={'title': {'subtextStyle': {'width': 180}}})._evolve(time='t', keys='id', GuideParams=base._customize(native={'title': {'subtextStyle': {'width': 180}}}).GuideParams(text='text'))
    assert measured.option['title']['subtextStyle']['width'] == 180
    measured.save(tmp_path / 'measured.vi')
    assert _engine_open_chart(tmp_path / 'measured.vi').option['title']['subtextStyle']['width'] == 180
    assert measured.data().equals(d) and base.data().equals(d)
