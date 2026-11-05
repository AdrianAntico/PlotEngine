import gc,json,time,tracemalloc,statistics,sys
from pathlib import Path
import plotengine as p,polars as pl
E=Path(sys.argv[1]).resolve();E.mkdir(parents=True,exist_ok=True)
T=['Series '+str(i+1) for i in range(24)]
D=pl.DataFrame({'x':[1.,2.,3.],**{name:[float(i),float(i+1),float(i+2)]for i,name in enumerate(T)}})
W=[float(1+i%5)for i in range(len(T))]
def create():return p.Lines(D,x='x',y=T)
def vector(c):return p.Update(c,series=p.series(target=T,lineStyle=p.lineStyle(width=W)))
def successive(c):
 for name,width in zip(T,W):c=p.Update(c,series=p.series(target=name,lineStyle=p.lineStyle(width=width)))
 return c
c=create();assert p.PlotOption(vector(c))==p.PlotOption(successive(c))
results={}
for name,fn in [('construction',create),('retained_vector',lambda:vector(c)),('retained_successive',lambda:successive(c))]:
 times=[]
 for i in range(5):
  gc.collect();start=time.perf_counter();value=fn();times.append(time.perf_counter()-start)
 gc.collect();tracemalloc.start();value=fn();current,peak=tracemalloc.get_traced_memory();tracemalloc.stop()
 results[name]={'samples_seconds':times,'median_seconds':statistics.median(times),'peak_python_traced_allocation_bytes':peak,'retained_python_traced_bytes':current}
results.update(series=24,rows=3,supplied_values=72,vector_successive_exact_native_equal=True,scope='Five ordered workstation samples. Tracemalloc is Python allocation, not process RSS or browser/GPU memory. No general performance claim.')
(E/'CONFIGURATION-PERFORMANCE-PYTHON.json').write_text(json.dumps(results,indent=2)+'\n')
print(json.dumps(results))
