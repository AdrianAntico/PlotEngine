"""Local composition cost, no competitor comparison or renderer-throughput claim."""
import json,sys,time,statistics
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
d=pl.DataFrame({'x':['A','B','C','D'],'y':[1.,2.,3.,4.]})
leaf=vi.Bars(data=d,x='x',y='y',theme='nocturne')
records=[]
def sample(fn,n=5):
 values=[]
 for _ in range(n):
  start=time.perf_counter();fn();values.append(time.perf_counter()-start)
 return statistics.median(values)
for n in (4,16,64):
 w=vi.Display(*([leaf]*n),columns=4)
 timing={'charts':n,
  'construction_median_seconds':sample(lambda:vi.Display(*([leaf]*n),columns=4)),
  'retained_relayout_median_seconds':sample(lambda:w.relayout(columns=2)),
  'retained_target_edit_median_seconds':sample(lambda:w.edit_view(n-1,title='Reviewed'))}
 edit=w.edit_view(n-1,title='Reviewed')
 assert all(edit.charts[i] is w.charts[i] for i in range(n-1))
 records.append(timing)
Path(sys.argv[1]).write_text(json.dumps({'samples_per_operation':5,'scope':'warm local construction/retained edits, not native paint or peak memory','measurements':records},indent=2))
