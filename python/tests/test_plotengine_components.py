import inspect
import pytest
import polars as pl
import plotengine as pe

def source():
    return pl.DataFrame({'x': ['A', 'B'], 'a': [1.0, 2.0], 'b': [3.0, 4.0]})

def test_typed_root_collections_preserve_native_instances_and_tables(tmp_path):
    c = pe.Lines(source(), x='x', y=['a', 'b'], TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(id='heading', text='Main'), pe.TitleParams(id='note', text='Supplied observations', top=32))), LegendParams=pe.LegendParams(ComponentsParams=pe.ComponentsParams(pe.LegendParams(id='first', data=['a']), pe.LegendParams(id='second', data=['b'], bottom=8))))
    o = pe.PlotOption(c)
    assert [t['id'] for t in o['title']] == ['heading', 'note']
    assert [l['id'] for l in o['legend']] == ['first', 'second']
    changed = pe.Update(c, TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(id='note', text='Revised note'))))
    assert pe.PlotOption(changed)['title'][0] == o['title'][0]
    assert pe.PlotOption(changed)['title'][1]['text'] == 'Revised note'
    assert pe.PlotOption(changed)['dataset'] == o['dataset']
    added = pe.Update(changed, TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(id='third', text='Extra note'))))
    assert [t['id'] for t in pe.PlotOption(added)['title']] == ['heading', 'note', 'third']
    assert pe.PlotOption(added)['title'][:2] == pe.PlotOption(changed)['title']
    pe.Save(changed, tmp_path / 'multiple.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'multiple.json')) == pe.PlotOption(changed)

def test_native_hierarchy_stays_canonical_when_constructor_names_collide(tmp_path):
    assert 'BaseOptionParams' in inspect.signature(pe.Lines).parameters
    assert 'OptionsParams' in inspect.signature(pe.Lines).parameters
    assert 'option' not in inspect.signature(pe.Lines).parameters
    c = pe.Lines(source(), x='x', y='a', BaseOptionParams=pe.BaseOptionParams(animation=False), OptionsParams=pe.OptionsParams(ComponentsParams=pe.ComponentsParams(pe.OptionsParams(TitleParams=pe.TitleParams(text='First state')))), MediaParams=pe.MediaParams(QueryParams=pe.QueryParams(maxWidth=420), OptionParams=pe.OptionParams(TitleParams=pe.TitleParams(text='Narrow heading'))))
    o = pe.PlotOption(c)
    assert o['baseOption']['animation'] is False
    assert o['options'][0]['title']['text'] == 'First state'
    assert o['media'][0]['query']['maxWidth'] == 420
    assert o['media'][0]['option']['title']['text'] == 'Narrow heading'
    pe.Save(c, tmp_path / 'responsive.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'responsive.json')) == o

def test_nested_native_configuration_remains_typed_and_scientifically_bounded():
    with pytest.raises(TypeError, match='matching BaseOptionParams'):
        pe.Lines(source(), x='x', y='a', BaseOptionParams={'title': {'text': 'Opaque'}})
    with pytest.raises(TypeError, match='TextStyleParams'):
        pe.Lines(source(), x='x', y='a', TextStyleParams=[pe.TextStyleParams(fontSize=18)])
    with pytest.raises(Exception, match='mapping/data changed'):
        pe.Lines(source(), x='x', y='a', OptionsParams=pe.OptionsParams(ComponentsParams=pe.ComponentsParams(pe.OptionsParams(SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(type='line', data=[99.0, 100.0])))))))
