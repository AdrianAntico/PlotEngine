"""Bounded native compiler/style benchmark; no competitive timing claim."""
from pathlib import Path
import statistics,time,tracemalloc,gc,json,sys
import polars as pl
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
n=50000;d=pl.DataFrame({'x':pl.Series(range(n),dtype=pl.Float64),'y':pl.Series(range(n),dtype=pl.Float64)})
chart=vi.Lines(d,'x','y',native={'animation':False});times=[]
for i in range(10):
    start=time.perf_counter();candidate=vi.Lines(d,'x','y',native={'animation':False});times.append(time.perf_counter()-start)
tracemalloc.start();start=time.perf_counter();shared=True
for i in range(100):
    styled=chart.customize(font_size=14+i%4);shared &= styled._option['dataset'] is chart._option['dataset']
style_seconds=time.perf_counter()-start;current,peak=tracemalloc.get_traced_memory();tracemalloc.stop()
start=time.perf_counter();chart.export(out/'large.html');export_seconds=time.perf_counter()-start
result={'rows':n,'construct_calls':10,'constructor_seconds':times,'constructor_median_seconds':statistics.median(times),'style_calls':100,'style_total_seconds':style_seconds,'style_source_identity_preserved':shared,'style_python_traced_peak_bytes':peak,'style_python_traced_current_bytes':current,'single_file_export_seconds':export_seconds,'html_bytes':(out/'large.html').stat().st_size,'python':sys.version,'polars':pl.__version__,'scope':'Single-machine individual workload timings and Python allocation tracing; no browser/GPU, comparative superiority or long-duration stability claim.'}
assert shared;(out/'benchmark.json').write_text(json.dumps(result,indent=2),encoding='utf-8');print(json.dumps(result,indent=2))
