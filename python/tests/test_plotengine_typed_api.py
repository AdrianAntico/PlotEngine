import inspect
import polars as pl
import plotengine as pe

def supplied():
    return pl.DataFrame({'Month': ['Jan', 'Feb', 'Mar'], 'Revenue': [-0.0, 1.0000000000000002, 3.0], 'Forecast': [1.0, 2.0, 4.0], 'Volume': [5.0, 6.0, 7.0]})

def test_signatures_and_keywords():
    for fn in [pe.Lines, pe.LineStyleParams, pe.AxisParams, pe.SeriesParams, pe.BarLayer, pe.Update]:
        s = inspect.signature(fn)
        assert not any((p.kind in (p.VAR_POSITIONAL, p.VAR_KEYWORD) for p in s.parameters.values()))
    assert 'LineStyleParams' in inspect.signature(pe.Lines).parameters
    assert 'axis' in inspect.signature(pe.AxisParams).parameters
    assert 'XAxisParams' in inspect.signature(pe.Lines).parameters
    assert 'YAxisParams' in inspect.signature(pe.Lines).parameters
    assert 'AxisLabelParams' in inspect.signature(pe.XAxisParams).parameters
    assert 'AxisLabelParams' in inspect.signature(pe.YAxisParams).parameters
    assert 'global_' in inspect.signature(pe.BackgroundColorParams).parameters
    assert pe.BackgroundColorParams(global_=True).native()['global'] is True
    assert not any((n.startswith('vi_') for n in pe.__all__))

def test_multi_y_axes_series_layers_and_update(tmp_path):
    d = supplied()
    c = pe.Lines(d, x='Month', y=['Revenue', 'Forecast'], y_axis=[0, 1], TitleParams=pe.TitleParams(text='Revenue Performance', TextStyleParams=pe.TextStyleParams(fontSize=22)), LineStyleParams=pe.LineStyleParams(width=3), AxisParams=pe.AxisParams(
        axis=['y', 'y'],
        index=[0, 1],
        name=['Revenue', 'Rate'],
    ), SeriesParams=pe.SeriesParams(target='Forecast', LineStyleParams=pe.LineStyleParams(width=2, type='dashed')), layers=[pe.BarLayer(y='Volume', axis=1, id='volume', ItemStyleParams=pe.ItemStyleParams(opacity=0.65))])
    o = pe.PlotOption(c)
    assert [x['yAxisIndex'] for x in o['series']] == [0, 1, 1]
    assert o['title']['textStyle']['fontSize'] == 22
    assert o['series'][0]['lineStyle']['width'] == 3
    assert o['series'][1]['lineStyle']['width'] == 2
    assert o['series'][1]['lineStyle']['type'] == 'dashed'
    assert o['series'][2]['id'] == 'volume'
    assert o['yAxis'][1]['name'] == 'Rate'
    original = [(s['id'], s.get('encode')) for s in o['series']]
    changed = pe.Update(c, SeriesParams=pe.SeriesParams(target='Forecast', LineStyleParams=pe.LineStyleParams(width=5)))
    assert pe.PlotOption(changed)['series'][1]['lineStyle']['width'] == 5
    assert pe.PlotOption(changed)['series'][0] == o['series'][0]
    assert [(s['id'], s.get('encode')) for s in pe.PlotOption(changed)['series']] == original
    assert changed.data().equals(d)
    f = tmp_path / 'saved.pe'
    pe.Save(changed, f)
    r = pe.Open(f)
    assert pe.PlotOption(r) == pe.PlotOption(changed)
    assert r.data().equals(d)

def test_invalid_and_omission():
    import pytest
    with pytest.raises(ValueError, match='native accepted values'):
        pe.LineStyleParams(width='wide')
    with pytest.raises(ValueError):
        pe.LineStyleParams(opacity=2)
    with pytest.raises(TypeError):
        pe.AxisParams(axis='y', AxisLabelParams={'rotate': 30})
    assert pe.LineStyleParams().native() == {}
    assert pe.LineStyleParams(color=None).native() == {'color': None}

def test_nested_native_configuration_and_explicit_callback_security():
    import plotengine as pe
    import polars as pl
    import pytest
    padding = [1, 2, 3, 4]
    style = pe.TitleParams(padding=padding)
    padding[0] = 99
    assert style.native()['padding'] == [1, 2, 3, 4]
    native = style.native()
    native['padding'][0] = 7
    assert style.native()['padding'][0] == 1
    assert pe.ColorParams(global_=True).native()['global'] is True
    with pytest.raises(Exception, match='CALLBACK'):
        pe.JS('function(p){return p.name;}')
    with pe.Trust(True):
        callback = pe.JS('function(p){return p.name;}')
        chart = pe.Lines(pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0]}), x='x', y='y', TooltipParams=pe.TooltipParams(formatterJS=callback))
        assert pe.PlotOption(chart)['tooltip']['formatter'] == callback
    with pytest.raises(Exception, match='CALLBACK'):
        pe.JS('function(p){return p.name;}')
    scene = pe.Surface3D(pl.DataFrame({'x': [0.0, 0.0, 1.0, 1.0], 'y': [0.0, 1.0, 0.0, 1.0], 'z': [1.0, 2.0, 3.0, 4.0]}), x='x', y='y', z='z', Grid3DParams=pe.Grid3DParams(ViewControlParams=pe.ViewControlParams(distance=210, alpha=25)))
    assert pe.PlotOption(scene)['grid3D']['viewControl']['distance'] == 210

def test_public_group_composition_world_and_targeted_updates(tmp_path):
    import plotengine as pe
    import polars as pl
    from plotengine.experience import Composition
    d = pl.DataFrame({'x': ['Jan', 'Feb', 'Jan', 'Feb'], 'y': [1.0, 2.0, 3.0, 4.0], 'g': ['A', 'A', 'B', 'B']})
    grid = pe.Lines(d, x='x', y='y', group='g', DisplayParams=pe.DisplayParams(type='grid'), LineStyleParams=pe.LineStyleParams(width=4))
    assert isinstance(grid, Composition) and len(grid.charts) == 2
    assert all((pe.PlotOption(c)['series'][0]['lineStyle']['width'] == 4 for c in grid.charts))
    nested = pe.Display({'groups': grid, 'single': pe.Bars(d.filter(pl.col('g') == 'A'), x='x', y='y')})
    changed = pe.Update(nested, view=('groups', 1), TitleParams=pe.TitleParams(text='B only'))
    assert changed.charts[1] is nested.charts[1]
    assert changed.charts[0].charts[0] is nested.charts[0].charts[0]
    assert pe.PlotOption(changed.charts[0].charts[1])['title']['text'] == 'B only'
    pe.Save(changed, tmp_path / 'composition.json')
    reopened = pe.Open(tmp_path / 'composition.json')
    assert pe.PlotOption(reopened.charts[0].charts[1]) == pe.PlotOption(changed.charts[0].charts[1])
    supplied = pl.DataFrame({'state': [0, 0, 1, 1], 'id': ['a', 'b', 'a', 'b'], 'x': [1.0, 2.0, 1.0, 2.0], 'y': [-0.0, 2.0, 1.0000000000000002, 3.0]})
    world = pe.World(supplied, [pe.Lines(supplied, x='x', y='y')], time='state', keys='id')
    assert len(world.charts[0]._frames['frames']) == 2
    styled = pe.Update(world, view=0, LineStyleParams=pe.LineStyleParams(width=6))
    assert styled.charts[0]._frames is world.charts[0]._frames
    assert styled.charts[0]._frame_ops
    pe.Save(styled, tmp_path / 'world.json')
    assert len(pe.Open(tmp_path / 'world.json').charts[0]._frames['frames']) == 2

def test_native_literal_contracts_and_portable_typed_theme(tmp_path):
    import plotengine as pe
    import polars as pl
    import pytest
    with pytest.raises(ValueError, match='accepted values'):
        pe.LegendParams(orient='diagonal')
    assert pe.LegendParams(orient='vertical').native()['orient'] == 'vertical'
    assert pe.AxisParams(axis='x', position='top').native()['xAxis']['position'] == 'top'
    assert pe.AxisParams(axis='y', position='left').native()['yAxis']['position'] == 'left'
    base = pe.Theme('nocturne')
    custom = pe.Theme('custom', extends=base, LineStyleParams=pe.LineStyleParams(width=7), TitleParams=pe.TitleParams(TextStyleParams=pe.TextStyleParams(fontSize=24)))
    pe.Save(custom, tmp_path / 'custom-theme.json')
    reopened = pe.Open(tmp_path / 'custom-theme.json')
    assert reopened.inspect() == custom.inspect()
    chart = pe.Lines(pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0]}), x='x', y='y', theme=reopened)
    assert pe.PlotOption(chart)['series'][0]['lineStyle']['width'] == 7
    assert base.inspect()['native']['line']['lineStyle']['width'] == 2

def test_additional_native_effect_scatter_layer(tmp_path):
    import plotengine as pe
    import polars as pl
    chart = pe.Lines(pl.DataFrame({'x': [1.0, 2.0], 'a': [3.0, 4.0], 'b': [5.0, 6.0]}), x='x', y='a', layers=[pe.EffectScatterLayer(y='b', axis=1, id='events')])
    assert pe.PlotOption(chart)['series'][1]['type'] == 'effectScatter'
    assert pe.PlotOption(chart)['series'][1]['yAxisIndex'] == 1
    pe.Save(chart, tmp_path / 'effects.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'effects.json'))['series'][1]['type'] == 'effectScatter'

def test_typed_presentation_cannot_override_supplied_science_or_identity():
    import plotengine as pe
    import polars as pl
    import pytest
    chart = pe.Lines(pl.DataFrame({'x': [1.0, 2.0], 'a': [3.0, 4.0]}), x='x', y='a')
    before = pe.PlotOption(chart)
    for config in [pe.SeriesParams(target='a', data=[99.0, 100.0]), pe.SeriesParams(target='a', id='replacement')]:
        with pytest.raises(Exception, match='mapping/data changed'):
            pe.Update(chart, SeriesParams=config)
    assert pe.PlotOption(chart) == before

def test_native_typed_series_and_explicit_data_update(tmp_path):
    c = pe.NativeChart(SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(type='line', data=[1.0, 2.0, 3.0]))), XAxisParams=pe.XAxisParams(type='category', data=['A', 'B', 'C']),
    YAxisParams=pe.YAxisParams(type='value'))
    assert pe.PlotOption(c)['series'][0]['type'] == 'line'
    assert pe.PlotOption(c)['series'][0]['data'] == [1.0, 2.0, 3.0]
    pe.Save(c, tmp_path / 'native.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'native.json')) == pe.PlotOption(c)
    a = pe.Lines(pl.DataFrame({'x': [1.0, 2.0], 'y': [3.0, 4.0]}), x='x', y='y')
    b = pe.Update(a, data=pl.DataFrame({'x': [1.0, 2.0], 'y': [5.0, 6.0]}), TitleParams=pe.TitleParams(text='Replacement'))
    assert b.data().get_column('y').to_list() == [5.0, 6.0]
    assert a.data().get_column('y').to_list() == [3.0, 4.0]
    assert pe.PlotOption(b)['title']['text'] == 'Replacement'
    replacement = pe.Bars(pl.DataFrame({'x': [1.0, 2.0], 'y': [7.0, 8.0]}), x='x', y='y')
    assert pe.PlotOption(pe.Update(a, replacement=replacement))['series'][0]['type'] == 'bar'

def test_all_native_keyword_conflicts_have_exact_deterministic_formals():
    import keyword
    from plotengine._configuration import SCHEMA
    conflicts = []
    for name, rec in SCHEMA['public_api']['constructors'].items():
        constructor = getattr(pe, name[0].upper() + name[1:] + 'Params')
        parameters = inspect.signature(constructor).parameters
        assert all((p.kind not in (p.VAR_KEYWORD, p.VAR_POSITIONAL) for p in parameters.values()))
        for native in rec['properties']:
            if name=='dataZoom':
                assert native=='type' or any(native in SCHEMA['public_api']['constructors'][n]['properties'] for n in ('insideZoom','sliderZoom','toolboxZoom'))
                continue
            if name=='axis':
                roles=('xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis','xAxis3D','yAxis3D','zAxis3D')
                assert any(native in SCHEMA['public_api']['constructors'][role]['properties'] for role in roles), (name, native)
                continue
            public = native + '_' if keyword.iskeyword(native) else native
            assert any((v['native'] == native and (k + '_' if keyword.iskeyword(k) else k) in parameters for k, v in SCHEMA['public_api']['interface']['constructors'][name].items())), (name, native)
            if keyword.iskeyword(native):
                conflicts.append((name, native, public))
    assert conflicts and all((native == 'global' and public == 'global_' for _, native, public in conflicts))
    for name, native, public in conflicts:
        assert getattr(pe, name[0].upper() + name[1:] + 'Params')(**{public: True}).native()[native] is True

def test_native_stacking_at_construction_and_3d_axis_configuration(tmp_path):
    import pytest
    d = pl.DataFrame({'x': ['A', 'B'], 'a': [1.0, 2.0], 'b': [3.0, 4.0]})
    c = pe.Areas(d, x='x', y=['a', 'b'], SeriesParams=pe.SeriesParams(stack='total'))
    assert [s['stack'] for s in pe.PlotOption(c)['series']] == ['total', 'total']
    with pytest.raises(Exception, match='mapping/data changed'):
        pe.Update(c, SeriesParams=pe.SeriesParams(stack='other'))
    g = pl.DataFrame({'month': ['Jan', 'Feb'], 'region': ['Harbor', 'Market'], 'amount': [18.0, 16.0]})
    grouped = pe.Areas(g, x='month', y='amount', group='region', SeriesParams=pe.SeriesParams(stack='total'))
    assert [(s['stack'], s.get('stackStrategy')) for s in pe.PlotOption(grouped)['series']] == [('total', None), ('total', None)]
    signed = pe.Bars(g, x='month', y='amount', group='region', stacked=True)
    assert [(s['stack'], s.get('stackStrategy')) for s in pe.PlotOption(signed)['series']] == [('supplied', None), ('supplied', None)]
    pe.Save(c, tmp_path / 'stack.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'stack.json')) == pe.PlotOption(c)
    d = pl.DataFrame({'x': [0.0, 0.0, 1.0, 1.0], 'y': [0.0, 1.0, 0.0, 1.0], 'z': [1.0, 2.0, 3.0, 4.0]})
    c = pe.Surface3D(d, x='x', y='y', z='z', AxisParams=pe.AxisParams(
        axis='z3D',
        name='Supplied height',
        nameGap=24,
    ), Grid3DParams=pe.Grid3DParams(ViewControlParams=pe.ViewControlParams(distance=210)))
    z = pe.PlotOption(c)['zAxis3D']
    z = z[0] if isinstance(z, list) else z
    assert z['name'] == 'Supplied height' and z['nameGap'] == 24
    pe.Save(c, tmp_path / '3d.json')
    assert pe.PlotOption(pe.Open(tmp_path / '3d.json')) == pe.PlotOption(c)

def test_multi_axis_identity_survives_same_caption_recompile_and_reopen(tmp_path):
    d = pl.DataFrame({'x': ['A', 'B'], 'a': [1.0, 2.0], 'b': [3.0, 4.0], 'c': [5.0, 6.0]})
    chart = pe.Lines(d, x='x', y=['a', 'b'], y_axis=[0, 1], layers=[pe.BarLayer(y='c', axis=1)])
    styled = pe.Update(chart, SeriesParams=pe.SeriesParams(target='b', LineStyleParams=pe.LineStyleParams(width=5)))
    changed = pe.Update(styled, data=d.with_columns(pl.Series('b', [7.0, 8.0])))
    for current in [chart, styled, changed]:
        axes = pe.PlotOption(current)['yAxis']
        assert len(axes) == 2
        assert [x['id'] for x in axes] == ['pe-y-0', 'pe-y-1']
        assert [s['yAxisIndex'] for s in pe.PlotOption(current)['series']] == [0, 1, 1]
    pe.Save(changed, tmp_path / 'axes.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'axes.json')) == pe.PlotOption(changed)

def test_update_uses_same_typed_theme_vocabulary_without_data_replacement(tmp_path):
    a = pe.Lines(supplied(), x='Month', y=['Revenue', 'Forecast'], LineStyleParams=pe.LineStyleParams(width=4))
    theme = pe.Theme('publication', extends='studio', TitleParams=pe.TitleParams(TextStyleParams=pe.TextStyleParams(fontSize=23)))
    b = pe.Update(a, theme=theme, SeriesParams=pe.SeriesParams(target='Forecast', LineStyleParams=pe.LineStyleParams(width=6)))
    assert b.data().equals(a.data())
    assert pe.PlotOption(a)['backgroundColor'] != pe.PlotOption(b)['backgroundColor']
    assert pe.PlotOption(b)['series'][0]['lineStyle']['width'] == 4
    assert pe.PlotOption(b)['series'][1]['lineStyle']['width'] == 6
    from plotengine.core import presentation_patch
    patch = presentation_patch(a._option, b._option)
    assert 'dataset' not in patch
    assert all(('data' not in s and 'encode' not in s for s in patch.get('series', [])))
    pe.Save(b, tmp_path / 'theme-update.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'theme-update.json')) == pe.PlotOption(b)

def test_nested_series_applicability_does_not_silently_ignore_foreign_states():
    import pytest
    c = pe.Lines(supplied(), x='Month', y='Revenue', layers=[pe.BarLayer(y='Volume', id='volume')])
    before = pe.PlotOption(c)
    state = pe.EmphasisParams(LineStyleParams=pe.LineStyleParams(width=5))
    with pytest.raises(ValueError, match='nested properties not applicable'):
        pe.Update(c, SeriesParams=pe.SeriesParams(target='volume', EmphasisParams=state))
    updated = pe.Update(c, SeriesParams=pe.SeriesParams(target='Revenue', EmphasisParams=state))
    after = pe.PlotOption(updated)
    assert after['series'][0]['emphasis']['lineStyle']['width'] == 5
    assert after['series'][1] == before['series'][1]
    assert after['dataset'] == before['dataset']
    assert pe.PlotOption(c) == before

def test_generated_typing_imports_preserve_the_declared_python310_floor():
    import ast, builtins, typing
    from importlib.resources import files
    for filename in ('styles.py', 'api.py'):
        text = files('plotengine').joinpath(filename).read_text(encoding='utf-8')
        tree = ast.parse(text, feature_version=(3, 10))
        imports = []
        for node in tree.body:
            if isinstance(node, ast.ImportFrom) and node.module in ('__future__', 'typing'):
                imports.append(node)
            elif isinstance(node, ast.Try) and any((isinstance(n, ast.ImportFrom) and n.module == 'typing' for n in node.body)):
                imports.append(node)
        actual = builtins.__import__

        def python310(name, globals=None, locals=None, fromlist=(), level=0):
            if name == 'typing' and 'Never' in fromlist:
                raise ImportError('simulated Python 3.10 typing')
            return actual(name, globals, locals, fromlist, level)
        scope = {'__builtins__': dict(vars(builtins), __import__=python310)}
        exec(compile(ast.Module(body=imports, type_ignores=[]), '<python310-typing-probe>', 'exec'), scope)
        assert scope['Never'] is typing.NoReturn

def test_grouped_multiple_measures_keep_independent_axes_and_exact_data(tmp_path):
    import plotengine as pe
    import polars as pl
    d = pl.DataFrame({'x': ['a', 'b', 'a', 'b'], 'y': [-0.0, 1.0 + 2 ** (-52), 3.0, 4.0], 'z': [10.0, 20.0, 30.0, 40.0], 'g': ['A', 'A', 'B', 'B']})
    for display in (None, 'single'):
        chart = pe.Lines(d, x='x', y=['y', 'z'], y_axis=[0, 1], group='g', DisplayParams=pe.DisplayParams(type=display) if display else None)
        option = pe.PlotOption(chart)
        assert len(option['series']) == 4 and len(option['yAxis']) == 2
        assert [s['yAxisIndex'] for s in option['series']] == [0, 1, 0, 1]
        assert chart.data().equals(d)
        path = tmp_path / ('group-' + str(display) + '.json')
        pe.Save(chart, path)
        assert pe.PlotOption(pe.Open(path)) == option
