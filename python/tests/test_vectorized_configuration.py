"""Exact target vectors over the pinned native schema; never observation vectors."""
import inspect, struct, typing
import polars as pl
import pytest
import plotengine as pe
TARGETS = ['Revenue', 'Costs', 'Profit']

def chart(family=pe.Lines):
    return family(pl.DataFrame({'x': [1.0, 2.0], 'Revenue': [-0.0, 1.0000000000000002], 'Costs': [3.0, 4.0], 'Profit': [5.0, 6.0]}), x='x', y=TARGETS)

def options(c):
    return pe.PlotOption(c)['series']

def styles(c):
    return [s['lineStyle'] for s in options(c)]

def test_scalar_positional_named_and_successive_equivalence(tmp_path):
    original = chart()
    vector = pe.Update(original, SeriesParams=pe.SeriesParams(target=TARGETS, LineStyleParams=pe.LineStyleParams(width=[4, 2, 3], type={'Costs': 'dashed'}, opacity=0.8)))
    sequential = original
    for name, width in zip(TARGETS, [4, 2, 3]):
        sequential = pe.Update(sequential, SeriesParams=pe.SeriesParams(target=name, LineStyleParams=pe.LineStyleParams(width=width, opacity=0.8)))
    sequential = pe.Update(sequential, SeriesParams=pe.SeriesParams(target='Costs', LineStyleParams=pe.LineStyleParams(type='dashed')))
    assert pe.PlotOption(vector) == pe.PlotOption(sequential)
    assert [s['width'] for s in styles(vector)] == [4, 2, 3]
    assert styles(vector)[1]['type'] == 'dashed'
    assert 'type' not in styles(vector)[0]
    path = tmp_path / 'vectors.json'
    pe.Save(vector, path)
    assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(sequential)
    assert [struct.pack('>d', x) for x in vector.data()['Revenue']] == [struct.pack('>d', -0.0), struct.pack('>d', 1.0000000000000002)]

@pytest.mark.parametrize('width', [[2, 3], [2, 3, 4, 5], {'Unknown': 2}])
def test_bad_coverage_refuses_without_mutating_chart(width):
    original = chart()
    before = pe.PlotOption(original)
    with pytest.raises(ValueError):
        pe.Update(original, SeriesParams=pe.SeriesParams(target=TARGETS, LineStyleParams=pe.LineStyleParams(width=width)))
    assert before == pe.PlotOption(original)

@pytest.mark.parametrize('targets', [['Revenue', 'Revenue'], ['Revenue', 'Missing'], []])
def test_bad_targets_refuse(targets):
    with pytest.raises(ValueError):
        pe.Update(chart(), SeriesParams=pe.SeriesParams(target=targets, LineStyleParams=pe.LineStyleParams(width=2)))

def test_id_name_alias_duplicates_and_ambiguous_names_refuse():
    c = chart()
    identity = options(c)[0]['id']
    with pytest.raises(ValueError, match='Duplicate'):
        pe.Update(c, SeriesParams=pe.SeriesParams(target=['Revenue', identity], LineStyleParams=pe.LineStyleParams(width=2)))

def test_selective_omission_clearing_and_native_array_semantics():
    c = chart()
    original = styles(c)
    c = pe.Update(c, SeriesParams=pe.SeriesParams(target=TARGETS, LineStyleParams=pe.LineStyleParams(width={'Costs': 2}, type={'Revenue': 'solid', 'Profit': 'dashed'})))
    assert styles(c)[0]['width'] == original[0]['width']
    assert styles(c)[1]['width'] == 2
    c = pe.Update(c, SeriesParams=pe.SeriesParams(target=TARGETS, LineStyleParams=pe.LineStyleParams(width={'Costs': None})))
    assert styles(c)[1]['width'] is None
    assert pe.LineStyleParams(type=[4, 2]).native() == {'type': [4, 2]}
    c = pe.Update(c, SeriesParams=pe.SeriesParams(target=TARGETS, symbolSize=[8, 12]))
    assert [s['symbolSize'] for s in options(c)] == [[8, 12]] * 3
    c = pe.Update(c, SeriesParams=pe.SeriesParams(target=TARGETS, symbolSize=pe.perTarget(values=[[8, 12], [9, 13], [10, 14]])))
    assert [s['symbolSize'] for s in options(c)] == [[8, 12], [9, 13], [10, 14]]
    with pytest.raises(ValueError):
        pe.Update(c, SeriesParams=pe.SeriesParams(target='Costs', LineStyleParams=pe.LineStyleParams(width=[1, 2])))

@pytest.mark.parametrize('family', [pe.Lines, pe.Areas, pe.Bars, pe.Points])
def test_nested_properties_and_native_family_applicability(family):
    c = chart(family)
    c = pe.Update(c, SeriesParams=pe.SeriesParams(target=TARGETS, ItemStyleParams=pe.ItemStyleParams(opacity=[0.3, 0.5, 0.8]), LabelParams=pe.LabelParams(show=[True, False, True]), EmphasisParams=pe.EmphasisParams(ItemStyleParams=pe.ItemStyleParams(opacity={'Costs': 0.9}))))
    s = options(c)
    assert [v['itemStyle']['opacity'] for v in s] == [0.3, 0.5, 0.8]
    assert [v['label']['show'] for v in s] == [True, False, True]
    assert s[1]['emphasis']['itemStyle']['opacity'] == 0.9
    with pytest.raises(ValueError, match='not applicable'):
        pe.Update(chart(), SeriesParams=pe.SeriesParams(target=TARGETS, LineStyleParams=pe.LineStyleParams(curveness=[0.1, 0.2, 0.3])))

def test_stable_style_binding_survives_reordered_replacement(tmp_path):
    d = pl.DataFrame({'x': [1, 2, 1, 2, 1, 2], 'g': ['a', 'a', 'b', 'b', 'c', 'c'], 'y': [-0.0, 1.0000000000000002, 3.0, 4.0, 5.0, 6.0]})
    c = pe.Lines(d, x='x', y='y', group='g')
    targets = [s['name'] for s in options(c)]
    c = pe.Update(c, SeriesParams=pe.SeriesParams(target=targets, LineStyleParams=pe.LineStyleParams(width=[4, 2, 3])))
    before = {s['id']: (s['name'], s['lineStyle']['width']) for s in options(c)}
    c = pe.Update(c, data=d.reverse())
    assert [s['name'] for s in options(c)] == list(reversed(targets))
    assert {s['id']: (s['name'], s['lineStyle']['width']) for s in options(c)} == before
    file = tmp_path / 'reorder.json'
    pe.Save(c, file)
    assert {s['id']: (s['name'], s['lineStyle']['width']) for s in options(pe.Open(file))} == before

def test_explicit_discoverable_signatures_and_array_refusals():
    assert typing.get_type_hints(pe.perTarget.__init__)['return'] is type(None)
    assert 'target' in inspect.signature(pe.SeriesParams).parameters
    assert 'Sequence[str]' in str(inspect.signature(pe.SeriesParams).parameters['target'])
    assert 'width' in inspect.signature(pe.LineStyleParams).parameters
    assert 'perTarget' in str(inspect.signature(pe.SeriesParams).parameters['symbolSize'])
    with pytest.raises((TypeError, ValueError)):
        pe.LineStyleParams(width=[1, float('inf')])
    with pytest.raises((TypeError, ValueError)):
        pe.perTarget(values={})
    with pytest.raises(ValueError):
        pe.LineStyleParams(width=[2, 3]).native()
    assert pe.SeriesParams(type='line', data=[1, 2, 3]).native()['data'] == [1, 2, 3]

def test_constructor_stack_mixed_layers_and_native_3d(tmp_path):
    d = pl.DataFrame({'x': [1.0, 2.0], 'Revenue': [-0.0, 1.0000000000000002], 'Costs': [3.0, 4.0], 'Profit': [5.0, 6.0]})
    stacked = pe.Bars(d, x='x', y=TARGETS, SeriesParams=pe.SeriesParams(stack='supplied', target=TARGETS, ItemStyleParams=pe.ItemStyleParams(opacity=[0.3, 0.5, 0.8])))
    assert [s['stack'] for s in options(stacked)] == ['supplied'] * 3
    assert [s['itemStyle']['opacity'] for s in options(stacked)] == [0.3, 0.5, 0.8]
    mixed = pe.Lines(d, x='x', y='Revenue', layers=[pe.BarLayer(y='Costs'), pe.AreaLayer(y='Profit')], SeriesParams=pe.SeriesParams(target=TARGETS, ItemStyleParams=pe.ItemStyleParams(opacity=[0.3, 0.5, 0.8])))
    assert [s['itemStyle']['opacity'] for s in options(mixed)] == [0.3, 0.5, 0.8]
    with pytest.raises(ValueError, match='not applicable'):
        pe.Update(mixed, SeriesParams=pe.SeriesParams(target=TARGETS, LineStyleParams=pe.LineStyleParams(width=[4, 2, 3])))
    rows = [[-0.0, 1.0, 1.0000000000000002], [1.0, 2.0, 3.0]]
    gl = pe.NativeChart(SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(type='scatter3D', id='a', name='A', data=rows), pe.SeriesParams(type='scatter3D', id='b', name='B', data=rows))), Grid3DParams=pe.Grid3DParams(), XAxis3DParams=pe.XAxis3DParams(type='value'), YAxis3DParams=pe.YAxis3DParams(type='value'), ZAxis3DParams=pe.ZAxis3DParams(type='value'))
    changed = pe.Update(gl, SeriesParams=pe.SeriesParams(target=['A', 'B'], symbolSize=pe.perTarget(values=[8, 12]), ItemStyleParams=pe.ItemStyleParams(opacity=[0.4, 0.8])))
    assert [s['symbolSize'] for s in options(changed)] == [8, 12]
    assert [struct.pack('>d', v) for s in options(changed) for r in s['data'] for v in r] == [struct.pack('>d', v) for s in options(gl) for r in s['data'] for v in r]
    path = tmp_path / 'gl.json'
    pe.Save(changed, path)
    assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(changed)


def test_native_series_columns_use_aligned_values_without_splitting_data(tmp_path):
    def lines(width):
        return pe.NativeChart(
            SeriesParams=pe.SeriesParams(
                type="line", id=["line1", "line2", "line3"],
                data=pe.perTarget(values=[[1, 2], [3, 4], [5, 6]]),
                LineStyleParams=pe.LineStyleParams(width=width)),
            XAxisParams=pe.XAxisParams(type="category", data=["Jan", "Feb"]),
            YAxisParams=pe.YAxisParams(type="value"))
    vector = lines([1, 2, 3])
    assert [(s["id"], s["data"], s["lineStyle"]["width"]) for s in options(vector)] == [
        ("line1", [1, 2], 1), ("line2", [3, 4], 2), ("line3", [5, 6], 3)]
    path = tmp_path / "columns.json"
    pe.Save(vector, path)
    assert pe.PlotOption(pe.Open(path)) == pe.PlotOption(vector)
    with pytest.raises(ValueError, match="equal lengths"):
        lines([1, 2])
    assert pe.MarkLineParams(DataParams=pe.DataParams(yAxis=400)).native()["data"] == [{"yAxis": 400}]
    stops = pe.ColorParams(type="linear", ColorStopsParams=pe.ColorStopsParams(
        offset=[0, 1], color=["red", "blue"])).native()["colorStops"]
    assert stops == [{"offset": 0, "color": "red"}, {"offset": 1, "color": "blue"}]
