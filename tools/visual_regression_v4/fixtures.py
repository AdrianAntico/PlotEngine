import json,sys
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
out=Path('.qualification/v4/browser/python');out.mkdir(exist_ok=True)
d=pl.DataFrame({'id':list(range(1,13)),'x':list(range(1,13)),'temperature':[12,14,16,13,15,18,17,20,18,16,15,19],'volume':[1200,1400,1300,1700,1800,2100,1900,1600,2200,2400,1900,2500]})
for theme in ['nocturne','studio','editorial','journal']:
 for mark in ['line','bar','area']:
  c=vi.Lines(d,'x','temperature',layers=[vi.layer(y='volume',type=mark,axis=1,name='Volume')],theme=theme,secondary_label='Volume (L)',height=600)
  (out/f'axis-{theme}-{mark}.html').write_text(c.to_html(),encoding='utf-8')
d=pl.DataFrame(json.loads(Path('tools/visual_acceptance/parallel-data.json').read_text()))
c=vi.Parallel(d,d.columns[:10],group='cohort',height=650);(out/'parallel-dense.html').write_text(c.to_html(),encoding='utf-8')
c=vi.Parallel(d,d.columns[:10],height=650);(out/'parallel-comparison.html').write_text(c.to_html(),encoding='utf-8')
print(vi.__file__)
