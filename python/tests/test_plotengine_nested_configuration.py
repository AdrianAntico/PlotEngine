import pytest
import plotengine as pe

def test_nested_native_structural_compatibility():
    assert pe.TitleStyle(textStyle=pe.TextStyle(fontSize=20)).native()['textStyle']['fontSize']==20
    assert pe.EChartsStyle(title=[pe.TitleStyle(text='A')]).native()['title'][0]['text']=='A'
    with pytest.raises(TypeError,match='structurally compatible'):
        pe.TitleStyle(textStyle=pe.LegendStyle(data=['wrong object']))
    with pytest.raises(TypeError,match='structurally compatible'):
        pe.EChartsStyle(title=[pe.LegendStyle(data=['wrong object'])])
    # A structurally compatible narrower object stays valid; constructors are
    # not nominal aliases that prohibit native TypeScript structural typing.
    assert pe.TitleStyle(textStyle=pe.TextStyle(color='red')).native()['textStyle']=={'color':'red'}
