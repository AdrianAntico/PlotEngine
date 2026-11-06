import pytest
import polars as pl
import plotengine as pe

@pytest.mark.parametrize('kind',['board','tabs','sections'])
def test_display_modes_keep_targeted_edit_and_archive(kind,tmp_path):
 d=pl.DataFrame({'x':['A','B'],'y':[1.0000000000000002,-0.]})
 a=pe.Lines(d,x='x',y='y');b=pe.Bars(d,x='x',y='y')
 c=pe.Display({'primary':a,'secondary':b},kind=kind)
 assert c.kind==kind and c.ids==['primary','secondary']
 edited=pe.Update(c,view='primary',TitleParams=pe.TitleParams(text='Edited'))
 assert pe.PlotOption(edited.charts[0])['title']['text']=='Edited'
 assert edited.charts[1] is b
 path=tmp_path/(kind+'.json');pe.Save(edited,path);opened=pe.Open(path)
 assert opened.kind==kind and opened.ids==c.ids
 assert pe.PlotOption(opened.charts[0])==pe.PlotOption(edited.charts[0])
 assert pe.PlotOption(opened.charts[1])==pe.PlotOption(b)
 with pytest.raises(ValueError,match='Grid placement'):pe.Display([a,b],kind='tabs',layout=['a b'])
