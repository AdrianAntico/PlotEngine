import plotengine as pe
import polars as pl
import pytest

@pytest.mark.parametrize('theme', ['nocturne', 'editorial'])
def test_targeted_ink_survives_generated_phone_branch_and_archive(theme, tmp_path):
    data = pl.DataFrame({'x': ['A', 'B', 'C'], 'value': [-0.0, 1.0000000000000002, 2.5], 'comparison': [1.0, 2.0, 3.0]})
    chart = pe.Lines(data, x='x', y=['value', 'comparison'])
    chart = pe.Update(chart, SeriesParams=pe.SeriesParams(target='comparison', LineStyleParams=pe.LineStyleParams(width=5)))
    pe.Save(chart, tmp_path / 'before-theme.json')
    assert pe.PlotOption(pe.Open(tmp_path / 'before-theme.json')) == pe.PlotOption(chart)
    chart = pe.Update(chart, theme=theme)
    pe.Save(chart, tmp_path / 'chart.json')
    restored = pe.Open(tmp_path / 'chart.json')
    assert pe.PlotOption(restored) == pe.PlotOption(chart)
    option = pe.PlotOption(restored)
    assert option['series'][1]['lineStyle']['width'] == 5
    for branch in option.get('media', []):
        for i, part in enumerate(branch.get('option', {}).get('series', [])):
            if 'lineStyle' in part and 'width' in part['lineStyle']:
                assert part['lineStyle']['width'] == option['series'][i]['lineStyle']['width']
            assert 'data' not in part
    assert restored.data().equals(data)

def test_authored_native_media_remains_authoritative():
    data = pl.DataFrame({'x': ['A', 'B'], 'value': [1.0, 2.0], 'comparison': [2.0, 3.0]})
    chart = pe.Lines(data, x='x', y=['value', 'comparison'])
    chart = pe.Update(chart, SeriesParams=pe.SeriesParams(target='comparison', LineStyleParams=pe.LineStyleParams(width=5)), MediaParams=pe.MediaParams(ComponentsParams=pe.ComponentsParams(pe.MediaParams(QueryParams=pe.QueryParams(maxWidth=420), OptionParams=pe.OptionParams(SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(type='line', id='vi:0:1:comparison', LineStyleParams=pe.LineStyleParams(width=9)))))))))
    assert pe.PlotOption(chart)['media'][0]['option']['series'][0]['lineStyle']['width'] == 9
