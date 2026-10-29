"""Execute every documented Python card against an installed VI package.
Usage: python run.py NEW_OUTPUT [case_id ...]
Fixture tables are illustrative supplied geometry, never scientific estimates.
"""
from pathlib import Path
import json,sys,time,traceback,hashlib
import polars as pl
import visualization_intelligence as vi

def numbers(x):
 if type(x) in (int,float):return [x]
 if isinstance(x,dict):return [n for v in x.values()for n in numbers(v)]
 if isinstance(x,(tuple,list)):return [n for v in x for n in numbers(v)]
 return []

def run(out,selected=()):
 here=Path(__file__).parent;out=Path(out);out.mkdir(parents=True,exist_ok=False)
 raw=json.loads((here/'fixtures.json').read_text());native=json.loads((here/'native.json').read_text())
 env={k:pl.DataFrame(v)for k,v in raw.items()};env.update(vi=vi,native=native)
 cases=json.loads((here/'cases.json').read_text())['cases'];receipts=[]
 for case in cases:
  if not case['python']or selected and case['id']not in selected:continue
  target=out/case['id'];target.mkdir();start=time.perf_counter()
  try:
   chart=eval(case['python'],env);chart.save(target/'chart.vi');chart.export(target/'chart.html')
   reopened=vi.open_chart(target/'chart.vi')
   assert sorted(reopened.data_refs)==sorted(chart.data_refs)
   for ref in chart.data_refs:assert reopened.data(ref).equals(chart.data(ref))
   option=chart.option
   assert numbers(reopened.option)==numbers(option)
   (target/'option.json').write_text(json.dumps(option,default=str,indent=2))
   rec=dict(id=case['id'],status='PASS',seconds=time.perf_counter()-start,code=case['python'],retained_data_equal=True,option_numbers_equal=True)
  except Exception as exc:
   rec=dict(id=case['id'],status='FAIL',seconds=time.perf_counter()-start,error=str(exc),traceback=traceback.format_exc(),code=case['python'])
  (target/'receipt.json').write_text(json.dumps(rec,indent=2));receipts.append(rec);print(case['id'],rec['status'],flush=True)
 (out/'RECEIPTS.json').write_text(json.dumps(receipts,indent=2));return not any(r['status']=='FAIL'for r in receipts)
if __name__=='__main__':raise SystemExit(0 if run(sys.argv[1],sys.argv[2:])else 1)
