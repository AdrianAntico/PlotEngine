from pathlib import Path
import sys,math,datetime,json
import polars as pl
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
trend=pl.DataFrame({'day':[datetime.date(2026,1,1)+datetime.timedelta(days=i) for i in range(36)],'value':[round(100+1.6*i+14*math.sin(i/4),1) for i in range(36)]})
bars=pl.DataFrame({'region':['North','East','Central','South','West'],'value':[72,93,61,84,106]})
points=pl.DataFrame({'x':[round(18+74*i/79,1) for i in range(80)],'y':[round(20+.64*(18+74*i/79)+9*math.sin((i+1)*1.7),1) for i in range(80)]})
pie=pl.DataFrame({'region':['North','East','South','West'],'value':[38,27,21,14]})
charts={'lines':vi.Lines(trend,'day','value'),'bars':vi.Bars(bars,'region','value'),'areas':vi.Areas(trend,'day','value'),'points':vi.Points(points,'x','y'),'pie':vi.Pie(pie,'region','value')}
for name in ['nocturne','journal','aurora','blueprint','contrast-light']:
 if name in vi.designs().inspect():charts['areas_'+name]=vi.Areas(trend,'day','value',theme=name)
for name,chart in charts.items():
 (out/(name+'.html')).write_text(chart.to_html(),encoding='utf-8')
 (out/(name+'.json')).write_text(json.dumps(chart.option),encoding='utf-8')
print('Rendered',len(charts),'installed Python fixtures from',vi.__file__)
