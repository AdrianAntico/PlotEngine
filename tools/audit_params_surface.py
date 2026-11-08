"""Independent source/signature check of the finalized Params/JS surface.
Native runtime, scientific fidelity and browser acceptance are separate tiers.
"""
import ast,hashlib,json,keyword,re
from pathlib import Path
def check(root,write=True):
 root=Path(root);schema=json.loads((root/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'));interface=schema['public_api']['interface']
 styles=ast.parse((root/'python/src/plotengine/styles.py').read_text(encoding='utf-8'));api=ast.parse((root/'python/src/plotengine/api.py').read_text(encoding='utf-8'))
 classes={n.name:n for n in styles.body if isinstance(n,ast.ClassDef)};external={n.name:n for n in styles.body if isinstance(n,ast.FunctionDef)}
 ops={n.name:n for n in api.body if isinstance(n,ast.FunctionDef)}
 rstyles=(root/'R/zzzz_plotengine_styles.R').read_text(encoding='utf-8');rapi=(root/'R/zzzzz_plotengine_api.R').read_text(encoding='utf-8')
 exports=set(re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(),re.M));errors=[];rows=[]
 names={native:native[0].upper()+native[1:]+'Params' for native in interface['constructors']};public=set(names.values())
 def pyname(key):return key+'_' if keyword.iskeyword(key) else key
 def verify(name,fields,fn,rsource,kind):
  pyexpected={pyname(k) for k,v in fields.items() if 'Python' in v.get('hosts',['R','Python'])}
  actual={a.arg for a in fn.args.args+fn.args.kwonlyargs}-{ 'self' }
  if actual!=pyexpected:errors.append(name+' Python formals mismatch: '+str(sorted(actual^pyexpected)))
  if fn.args.vararg or fn.args.kwarg:errors.append(name+' opaque Python argument escape')
  match=re.search(r'^'+re.escape(name)+r' <- function\(([^\n]*?)\) ',rsource,re.M)
  ractual={part.split('=',1)[0].strip().strip('`') for part in match[1].split(',')} if match else set()
  if ractual!=set(fields):errors.append(name+' R formals mismatch: '+str(sorted(ractual^set(fields))))
  if name not in exports:errors.append(name+' missing R export')
  annotations={a.arg:a.annotation for a in fn.args.args+fn.args.kwonlyargs}
  for key,field in fields.items():
   if field['kind'] not in ('params','zoom') or 'Python' not in field.get('hosts',['R','Python']):continue
   if 'constructor' not in field:continue
   expected=names[field['constructor']];annotation=annotations.get(pyname(key))
   found={n.id for n in ast.walk(annotation) if isinstance(n,ast.Name) and n.id in public} if annotation else set()
   if key!=expected or found!={expected}:errors.append(name+'.'+key+' does not match its typed constructor')
   if field['kind']=='params' and not field.get('array') and annotation is not None and any(isinstance(n,ast.Name) and n.id=='ComponentsParams' for n in ast.walk(annotation)):
    errors.append(name+'.'+key+' hides a known semantic child in ComponentsParams')
  rows.append({'name':name,'kind':kind,'R_formals':len(fields),'Python_formals':len(pyexpected)})
 for native,fields in interface['constructors'].items():
  name=names[native];cls=classes.get(name)
  if cls is None:errors.append('Missing '+name);continue
  fn=next((n for n in cls.body if isinstance(n,ast.FunctionDef) and n.name=='__init__'),external.get('_init_'+name))
  if fn is None:errors.append('Missing initializer '+name);continue
  verify(name,fields,fn,rstyles,'configuration')
  needed=set(schema['public_api']['constructors'][native]['properties'])|set(schema['public_api']['constructors'][native]['targets'])
  if native not in ('dataZoom','axis') and needed-{v['native'] for v in fields.values()}:errors.append(name+' loses native fields')
 roles=['XAxisParams','YAxisParams','AngleAxisParams','RadiusAxisParams','SingleAxisParams','ParallelAxisParams','XAxis3DParams','YAxis3DParams','ZAxis3DParams']
 axis_fields=interface['constructors']['axis']
 if list(axis_fields)[:5]!=['axis','index','name','position','nameGap']:errors.append('AxisParams vector head drifted: '+str(list(axis_fields)[:5]))
 if axis_fields.get('axis',{}).get('kind')!='model':errors.append('AxisParams.axis is the vectorized target selector')
 for role in roles:
  if role in axis_fields:errors.append('AxisParams still nests '+role)
 direct={'XAxisParams':'xAxis','YAxisParams':'yAxis','AngleAxisParams':'angleAxis','RadiusAxisParams':'radiusAxis','SingleAxisParams':'singleAxis','ParallelAxisParams':'parallelAxis'}
 for name,fields in interface['operations'].items():
  if 'AxisParams' not in fields:continue
  for label,native in direct.items():
   field=fields.get(label) or {}
   if field.get('array') or field.get('kind')!='params' or field.get('constructor')!=native or field.get('native')!=native:errors.append(name+'.'+label+' is not a direct axis constructor')
 for name in ('Bars','Areas'):
  field=interface['operations'][name].get('stacked') or {}
  if field.get('kind')!='model' or field.get('native')!='stacked':errors.append(name+'.stacked did not replace the stacked constructor')
 init_text=(root/'python/src/plotengine/__init__.py').read_text(encoding='utf-8')
 for name in ('GroupedBars','StackedBars','StackedAreas','StepLines','SmoothLines'):
  if name in exports or name in init_text:errors.append(name+' remains exported')
 zoom=interface['constructors']['dataZoom']
 if list(zoom)[:2]!=['InsideZoomParams','SliderZoomParams'] or 'inside' in zoom or 'slider' in zoom:errors.append('DataZoomParams children drifted: '+str(list(zoom)))
 for kind in ('constructors','operations'):
  for name,fields in interface[kind].items():
   for label,constructor in (('AxisParams','axis'),('DataZoomParams','dataZoom')):
    field=fields.get(label)
    if field and field.get('constructor')==constructor and (field.get('array') or field.get('collection')):errors.append(kind+' '+name+'.'+label+' is a semantic container, not a ComponentsParams collection')
 for name,fields in interface['operations'].items():
  if name not in ops:errors.append('Missing '+name);continue
  verify(name,fields,ops[name],rapi,'operation')
 if set(interface['constructors']) & exports:errors.append('Retired native-name R exports remain')
 record={'contract':'Params/JS 2.0.0','scope':'Independent source/formal/type-name check only; no exhaustive runtime or browser claim.','source_schema_sha256':hashlib.sha256((root/'inst/schema/echarts-option-6.1.0.json').read_bytes()).hexdigest(),'constructors':len(classes),'operations':len(interface['operations']),'native_fields':sum(len(r['properties']) for r in schema['public_api']['constructors'].values()),'rows':rows,'errors':errors}
 if write:(root/'inst/config/plotengine-source-audit.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8',newline='\n')
 if errors:raise RuntimeError('Params surface audit: '+repr(errors[:20]))
 return record
if __name__=='__main__':
 result=check(Path(__file__).resolve().parents[1]);print({k:result[k] for k in ('constructors','operations','native_fields','errors')})
