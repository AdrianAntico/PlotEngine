from pathlib import Path
import sys,math,datetime,json
import polars as pl
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
trend=pl.DataFrame({'day':[datetime.date(2026,1,1)+datetime.timedelta(days=i) for i in range(36)],'value':[round(100+1.6*i+14*math.sin(i/4),1) for i in range(36)]})
bars=pl.DataFrame({'region':['North','East','Central','South','West'],'value':[72,93,61,84,106]})
points=pl.DataFrame({'x':[round(18+74*i/79,1) for i in range(80)],'y':[round(20+.64*(18+74*i/79)+9*math.sin((i+1)*1.7),1) for i in range(80)]})
pie=pl.DataFrame({'region':['North','East','South','West'],'value':[38,27,21,14]})
charts={'lines':vi.Lines(trend,'day','value',height=560),'bars':vi.Bars(bars,'region','value',height=560),'areas':vi.Areas(trend,'day','value',height=560),'points':vi.Points(points,'x','y',height=560),'pie':vi.Pie(pie,'region','value',height=560)}
for name in ['nocturne','journal','aurora','blueprint','contrast-light']:
 if name in vi.designs().inspect():charts['areas_'+name]=vi.Areas(trend,'day','value',theme=name)
grouped=pl.concat([trend.with_columns(pl.lit('North').alias('cohort')),trend.with_columns(pl.lit('South').alias('cohort'),(pl.col('value')+12).alias('value'))])
charts['navigation_both']=vi.Lines(trend,'day','value',zoom='both',height=560)
charts['grouped']=vi.Lines(grouped,'day','value',group='cohort',height=560)
charts['faceted']=vi.Lines(grouped,'day','value',group='cohort',display={'type':'grid','columns':2})
charts['nested']=vi.Display(vi.Display(charts['grouped']),design='editorial')
charts['customized']=charts['grouped'].customize(series='North / value',line_width=5)
for name in vi.designs().inspect():
 charts['theme_'+name]=vi.Display(vi.Lines(trend,'day','value',theme=name,height=360),vi.Bars(bars,'region','value',theme=name,height=360),vi.Pie(pie,'region','value',theme=name,height=360),columns=1)
# Existing public scientific families; these fixtures contain supplied values only.
heat=pl.read_csv('inst/examples/visual-excellence-2/heatmap.csv')
counts=pl.read_csv('inst/examples/distributions-atlas/counts.csv')
forest=pl.read_csv('inst/examples/geometry-atlas/forest-sparse.csv')
surface=pl.DataFrame({'x':[x for y in range(4) for x in range(5)],'y':[y for y in range(4) for x in range(5)],'z':[((x-2)*(y-1.5))/3 for y in range(4) for x in range(5)]})
ohlc=pl.DataFrame({'day':['A','B','C','D'],'open':[8,9,7,10],'close':[9,7,10,12],'low':[7,6,6,9],'high':[10,10,11,13]})
charts.update(heatmap=vi.Heatmap(heat,'period','feature','intensity',height=560),distribution=vi.Distribution(pl.read_csv('inst/examples/distributions-atlas/density-north.csv'),'x','y',kind='density',height=560),forest=vi.Forest(forest,'label','estimate','lower','upper',height=560),surface=vi.Surface3D(surface,'x','y','z',height=560),candles=vi.Candles(ohlc,'day',height=560))
for name,chart in charts.items():
 (out/(name+'.html')).write_text(chart.to_html(),encoding='utf-8')
 if hasattr(chart,'option'):(out/(name+'.json')).write_text(json.dumps(chart.option,default=str),encoding='utf-8')
print('Rendered',len(charts),'installed Python fixtures from',vi.__file__)
