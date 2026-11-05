import pytest
import plotengine as pe

def test_nested_native_structural_compatibility():
    assert pe.title(textStyle=pe.textStyle(fontSize=20)).native()['textStyle']['fontSize']==20
    assert pe.option(title=[pe.title(text='A')]).native()['title'][0]['text']=='A'
    with pytest.raises(TypeError,match='unexpected keyword|structurally compatible'):
        pe.title(textStyle=pe.textStyle(data=['wrong object']))
    with pytest.raises(TypeError,match='unexpected keyword|structurally compatible'):
        pe.option(title=[pe.title(data=['wrong object'])])
    # A structurally compatible narrower object stays valid; constructors are
    # not nominal aliases that prohibit native TypeScript structural typing.
    assert pe.title(textStyle=pe.textStyle(color='red')).native()['textStyle']=={'color':'red'}
