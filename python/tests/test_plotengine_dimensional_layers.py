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
 styled=pe.Update(edited,SeriesParams=pe.SeriesParams(target='supplied',ItemStyleParams=pe.ItemStyleParams(borderWidth=3)))
 assert pe.PlotOption(styled)['series'][1]['itemStyle']['borderWidth']==3
 assert pe.PlotOption(styled)['dataset']==pe.PlotOption(edited)['dataset']
 with pytest.raises(ValueError,match='distinct supplied columns'):constructor(columns[:-1])


@pytest.mark.parametrize('constructor,columns,native',[(pe.CandlestickLayer,['open','close','low','high'],'candlestick'),(pe.BoxplotLayer,['low','q1','median','q3','high'],'boxplot')])
def test_grouped_dimensional_layers_keep_unique_stable_ids_and_exact_rows(constructor,columns,native,tmp_path):
 d=pl.DataFrame({'x':['A','B','A'],'g':['one','one','two'],'id':['a','b','c'],'base':[.5,.75,1.],'open':[1.,2.,3.],'close':[2.,1.,4.],'low':[-0.,1.,2.],'high':[4.,5.,6.],'q1':[1.,2.,3.],'median':[2.,3.,4.],'q3':[3.,4.,5.]})
 c=pe.Lines(d,x='x',y='base',group='g',keys='id',layers=[constructor(columns,id='supplied',name='Supplied',axis=1)])
 option=pe.PlotOption(c);ids={s['name']:s['id'] for s in option['series']}
 assert len(set(ids.values()))==4 and len(ids)==4
 for s in option['series']:
  if s['type']!=native:continue
  source=option['dataset'][s['datasetIndex']]['source'];assert s['encode']['y']==columns and s['yAxisIndex']==1
  assert s['viKeyDimension'] in source
  rows=d.filter(pl.col('g')==source['g'][0])
  for column in columns:
   assert [struct.pack('>d',x) for x in source[column]]==[struct.pack('>d',x) for x in rows[column].to_list()]
 target=next(s for s in option['series'] if s['type']==native)
 styled=pe.Update(c,SeriesParams=pe.SeriesParams(target=target['id'],ItemStyleParams=pe.ItemStyleParams(borderWidth=3)))
 assert pe.PlotOption(styled)['dataset']==option['dataset']
 assert [s['id'] for s in pe.PlotOption(styled)['series']]==[s['id'] for s in option['series']]
 reordered=pe.Update(c,data=d.reverse())
 assert {s['name']:s['id'] for s in pe.PlotOption(reordered)['series']}==ids
 path=tmp_path/(native+'-groups.json');pe.Save(styled,path)
 assert pe.PlotOption(pe.Open(path))==pe.PlotOption(styled)
