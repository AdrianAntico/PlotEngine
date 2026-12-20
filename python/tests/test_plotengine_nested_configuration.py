import pytest
import plotengine as pe

def test_nested_native_structural_compatibility():
    assert pe.TitleParams(TextStyleParams=pe.TextStyleParams(fontSize=20)).native()['textStyle']['fontSize'] == 20
    assert pe.OptionParams(TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(text='A')))).native()['title'][0]['text'] == 'A'
    with pytest.raises(TypeError, match='unexpected keyword|structurally compatible'):
        pe.TitleParams(TextStyleParams=pe.TextStyleParams(data=['wrong object']))
    with pytest.raises(TypeError, match='unexpected keyword|structurally compatible'):
        pe.OptionParams(TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(pe.TitleParams(data=['wrong object']))))
    assert pe.TitleParams(TextStyleParams=pe.TextStyleParams(color='red')).native()['textStyle'] == {'color': 'red'}
