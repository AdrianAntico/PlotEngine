"""Same supplied observations as native-four.R; no visual overrides."""
import sys,json
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
charts={
 'radar':vi.Radar(pl.DataFrame({'Quality':[82.,65.],'Reliability':[71.,92.],'Delivery':[94.,68.],'Capacity':[60.,85.],'label':['North','South']}),['Quality','Reliability','Delivery','Capacity'],{v:[0,100] for v in ['Quality','Reliability','Delivery','Capacity']},label='label'),
 'calendar':vi.Calendar(pl.DataFrame({'day':['2026-01-02','2026-01-05','2026-01-12','2026-02-03','2026-02-18','2026-03-02','2026-03-14'],'value':[12.,18.,None,31.,22.,8.,27.]}),'day','value'),
 'tree':vi.Tree(pl.DataFrame({'id':['root','n','s','a','b','c','d'],'parent':[None,'root','root','n','n','s','s'],'label':['Operations','North','South','Research','Delivery','Research','Delivery'],'value':[None,12.,-2.,4.,8.,-3.,1.]}),label='label',value='value'),
 'bar3d':vi.Bar3D(pl.DataFrame({'x':[0.,1.,2.,0.,1.,2.],'y':[0.,0.,0.,1.,1.,1.],'z':[3.,-2.,5.,4.,2.,-1.]}),'x','y','z')}
for name,chart in charts.items():
 for design in ['nocturne','journal']:
  c=chart if design=='nocturne' else chart.customize(theme=design)
  (out/f'{name}-{design}.html').write_text(c.to_html(),encoding='utf-8')
  (out/f'{name}-{design}.json').write_text(json.dumps(c.option,default=str))
print('Installed Python fixtures:',vi.__file__)
