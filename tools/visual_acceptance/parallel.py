"""Deterministic illustrative observations, shared byte-for-byte with R/AutoPlots."""
import sys,json,math
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
names=['North temperature','Coastal pressure','Archive flow','Response time','Sensor amplitude','Annual volume','East humidity','West voltage','Sample duration','Process energy']
source={n:[round(20+8*math.sin(i*.17+j*.8)+6*math.cos(i*.07+j),6)*(100000 if j==5 else .0001 if j==4 else 1) for i in range(640)] for j,n in enumerate(names)}
source.update(id=list(range(640)),cohort=['North' if i%2 else 'South' for i in range(640)])
Path('tools/visual_acceptance/parallel-data.json').write_text(json.dumps(source,separators=(',',':')))
d=pl.DataFrame(source)
for n in [6,10]:
 for grouped in [False,True]:
  kw={'group':'cohort'} if grouped else {}
  c=vi.Parallel(d,names[:n],id='id',height=600,**kw)
  (out/f'parallel-{n}-{int(grouped)}.html').write_text(c.to_html(),encoding='utf-8')
  c.save(out/f'parallel-{n}-{int(grouped)}.vi',overwrite=True)
  reopened=vi.open_chart(out/f'parallel-{n}-{int(grouped)}.vi')
  assert c.option['dataset']==reopened.option['dataset']
  reopened.export(out/f'export-{n}-{int(grouped)}.html',overwrite=True)
for mode in ['grid','tabs','sections']:
 c=vi.Parallel(d,names[:6],group='cohort',display=mode,height=500)
 (out/f'{mode}.html').write_text(c.to_html(),encoding='utf-8')
c=vi.Display(vi.Parallel(d,names[:6],height=500),vi.Tabs(vi.Parallel(d,names[:10],height=500),vi.Lines(d,'id',names[0])),columns=1)
(out/'nested.html').write_text(c.to_html(),encoding='utf-8')
print(vi.__file__)
