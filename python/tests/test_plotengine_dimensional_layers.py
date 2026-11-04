import struct
import polars as pl
import pytest
import plotengine as pe

@pytest.mark.parametrize('constructor,columns,native',[(pe.CandlestickLayer,['open','close','low','high'],'candlestick'),(pe.BoxplotLayer,['low','q1','median','q3','high'],'boxplot')])
def test_supplied_dimensional_layers_survive_update_and_archive(constructor,columns,native,tmp_path):
 d=pl.DataFrame({'x':['A','B'],'base':[.5,.75],'open':[1.,2.],'close':[2.,1.],'low':[-0.,1.],'high':[4.,5.],'q1':[1.,2.],'median':[2.,3.],'q3':[3.,4.]})
 c=pe.Lines(d,x='x',y='base',layers=[constructor(columns,id='supplied',name='Supplied geometry',axis=1)])
 o=pe.PlotOption(c);s=o['series'][1]
 assert s['type']==native and s['id']=='supplied' and s['yAxisIndex']==1
 assert s['encode']['y']==columns
 assert all(k in o['dataset'][0]['source'] for k in columns)
 assert struct.pack('>d',o['dataset'][0]['source']['low'][0])==struct.pack('>d',-0.)
 edited=pe.Update(c,data=d.with_columns(pl.col('high')+1))
 assert pe.PlotOption(edited)['dataset'][0]['source']['high']==[5.,6.]
 assert pe.PlotOption(edited)['series'][1]['encode']['y']==columns
 path=tmp_path/(native+'.json');pe.Save(edited,path)
 assert pe.PlotOption(pe.Open(path))==pe.PlotOption(edited)
 styled=pe.Update(edited,SeriesStyle=pe.SeriesStyle(series='supplied',ItemStyle=pe.ItemStyle(borderWidth=3)))
 assert pe.PlotOption(styled)['series'][1]['itemStyle']['borderWidth']==3
 assert pe.PlotOption(styled)['dataset']==pe.PlotOption(edited)['dataset']
 with pytest.raises(ValueError,match='distinct supplied columns'):constructor(columns[:-1])
