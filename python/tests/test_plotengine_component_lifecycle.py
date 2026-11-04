import polars as pl
import pytest
import plotengine as pe

def source():return pl.DataFrame({'x':['A','B'],'a':[1.0000000000000002,-0.],'b':[3.,4.]})

def test_clear_replace_and_reintroduce_components_keep_science(tmp_path):
 c=pe.Lines(source(),x='x',y=['a','b'],LegendStyle=[pe.LegendStyle(id='first',data=['a']),pe.LegendStyle(id='second',data=['b'],orient='vertical')])
 before=pe.PlotOption(c)
 cleared=pe.Update(c,LegendStyle=None)
 assert pe.PlotOption(cleared)['legend']==[]
 assert pe.PlotOption(cleared)['series']==before['series']
 assert pe.PlotOption(cleared)['dataset']==before['dataset']
 replaced=pe.Update(c,LegendStyle=[pe.LegendStyle(id='second',right=12)],replaceMerge=['legend'])
 assert len(pe.PlotOption(replaced)['legend'])==1
 assert pe.PlotOption(replaced)['legend'][0]['id']=='second'
 assert pe.PlotOption(replaced)['legend'][0]['orient']=='vertical'
 restored=pe.Update(cleared,LegendStyle=pe.LegendStyle(id='new',show=True))
 assert pe.PlotOption(restored)['legend'][0]['id']=='new'
 for i,chart in enumerate((cleared,replaced,restored)):
  path=tmp_path/('case'+str(i)+'.json');pe.Save(chart,path)
  assert pe.PlotOption(pe.Open(path))==pe.PlotOption(chart)
 with pytest.raises(ValueError,match='canonical native'):pe.Update(c,replaceMerge=['notAComponent'])
 optional=pe.Update(c,TitleStyle=None)
 assert pe.PlotOption(optional)['title']==[]
 assert pe.PlotOption(optional)['dataset']==before['dataset']
