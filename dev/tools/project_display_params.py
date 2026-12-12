"""Project typed host display parameters without changing native ECharts schema nodes."""
import json,hashlib,re

def project(root):
 path=root/'inst/schema/echarts-option-6.1.0.json'
 schema=json.loads(path.read_text(encoding='utf-8'));operations=schema['public_api']['interface']['operations'];names=[]
 for name,fields in operations.items():
  if 'display' not in fields and 'DisplayParams' not in fields:continue
  names.append(name);new={}
  for k,v in fields.items():
   if k in ('display','DisplayParams'):new['DisplayParams']={'native':'display','kind':'display'}
   else:new[k]=v
  operations[name]=new
 path.write_text(json.dumps(schema,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n')
 (root/'python/src/plotengine/assets'/path.name).write_bytes(path.read_bytes())
 p=root/'python/src/plotengine/api.py';s=p.read_text(encoding='utf-8')
 s=s.replace('display: object=None','DisplayParams: DisplayParams | None=None')
 if 'from .display_params import DisplayParams' not in s:s=s.replace('from .styles import *','from .styles import *\nfrom .display_params import DisplayParams')
 s=s.replace('display controls grouping','DisplayParams controls grouping')
 p.write_text(s,encoding='utf-8',newline='\n')
 p=root/'R/zzzzz_plotengine_api.R';s=p.read_text(encoding='utf-8').replace('`display`=NULL','`DisplayParams`=NULL');p.write_text(s,encoding='utf-8',newline='\n')
 coverage=root/'inst/config/plotengine-coverage-1.0.0.json';c=json.loads(coverage.read_text(encoding='utf-8'));c['source_schema_sha256']=hashlib.sha256(path.read_bytes()).hexdigest();coverage.write_text(json.dumps(c,indent=2)+'\n',encoding='utf-8',newline='\n')
 return sorted(names)
if __name__=='__main__':
 from pathlib import Path
 print(project(Path(__file__).resolve().parents[2]))
