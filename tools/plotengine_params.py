"""Public Params/JS signatures projected from the existing native schema.

Only the public authoring boundary changes. Native nodes, fields and the retained
compiler remain authoritative; this module never changes a native option value.
"""
import ast,copy,hashlib,json,keyword,re
from pathlib import Path

def params_name(name):return name[0].upper()+name[1:]+'Params'

def has_function(spec):
 def walk(x):
  if isinstance(x,dict):return x.get('kind') in ('function','host_object') or any(walk(v) for v in x.values())
  return isinstance(x,list) and any(walk(v) for v in x)
 return walk(spec.get('accepted_shapes',[])) or 'function' in spec.get('kinds',[])

def has_ordinary(spec):
 def walk(x):
  if isinstance(x,dict):
   if 'node' in x:return False
   if 'literal' in x:return True
   if x.get('kind') in ('string','number','integer','boolean','date','native_value'):return True
   return any(walk(v) for v in x.values())
  return isinstance(x,list) and any(walk(v) for v in x)
 if spec.get('accepted_shapes'):return walk(spec['accepted_shapes'])
 return bool(spec.get('any') or set(spec.get('kinds',[]))&{'string','number','boolean','array'})

def spec_fields(schema,name,properties,components=(),targets=(),models=()):
 public=schema['public_api']['constructors'];out={}
 if name=='dataZoom':return {'InsideZoomParams':{'native':'inside','kind':'zoom','constructor':'insideZoom'},'SliderZoomParams':{'native':'slider','kind':'zoom','constructor':'sliderZoom'},'ComponentsParams':{'native':'components','kind':'collection'}}
 if name=='axis':
  roles=[('XAxisParams','xAxis'),('YAxisParams','yAxis'),('AngleAxisParams','angleAxis'),('RadiusAxisParams','radiusAxis'),('SingleAxisParams','singleAxis'),('ParallelAxisParams','parallelAxis'),('XAxis3DParams','xAxis3D'),('YAxis3DParams','yAxis3D'),('ZAxis3DParams','zAxis3D')]
  return {public:{'native':native,'kind':'params','constructor':native,'array':True,'record':False} for public,native in roles}
 for key in dict.fromkeys(list(targets)+list(properties)+list(components)):
  if key in models or key in targets:
   out[key]={'native':key,'kind':'model'};continue
  sp=properties.get(key,{})
  if not sp and key in components:
   native=schema['public_api']['root_components'].get(key,key)
   sp=schema['nodes']['EChartsOption']['keys'].get(native,{})
  typed=key in public and (key in components or schema['public_api']['naming']['property_nodes'].get(key))
  # axisPointer.axis is an ordinary selector string. The AxisParams constructor is the named-role container, exposed only where axis is an explicit component.
  if key=='axis' and key not in components:typed=False
  if typed:
   constructor='toolboxZoom' if name=='feature' and key=='dataZoom' else key
   # dataZoom is one named-child container. Repeated zoom modes live inside it.
   array=False if constructor=='dataZoom' else bool(sp.get('array') or sp.get('component_array') or key=='series')
   out[params_name(constructor)]={'native':key,'kind':'params','constructor':constructor,'array':array,'record':any('record' in sh for sh in sp.get('accepted_shapes',[]))}
  if key not in components and (not typed or has_ordinary(sp)):
   if not has_function(sp) or has_ordinary(sp):out[key]={'native':key,'kind':'ordinary'}
  if has_function(sp):out[key+'JS']={'native':key,'kind':'js'}
 return out

def ordinary_annotation(node,config_names):
 if node is None:return ast.Name(id='object')
 if isinstance(node,ast.Name) and node.id=='NativeValue':return ast.Name(id='OrdinaryValue')
 if isinstance(node,ast.Name) and (node.id in config_names or node.id in ('JS','Callable')):return None
 if isinstance(node,ast.BinOp) and isinstance(node.op,ast.BitOr):
  a=ordinary_annotation(node.left,config_names);b=ordinary_annotation(node.right,config_names)
  return a if a and b and ast.dump(a)==ast.dump(b) else ast.BinOp(a,ast.BitOr(),b) if a and b else a or b
 if isinstance(node,ast.Subscript):
  if isinstance(node.value,ast.Name) and node.value.id=='Callable':return None
  if isinstance(node.slice,ast.Tuple):
   children=[ordinary_annotation(v,config_names) for v in node.slice.elts]
   if any(v is None for v in children):return None
   return ast.Subscript(node.value,ast.Tuple(children,ast.Load()),ast.Load())
  child=ordinary_annotation(node.slice,config_names)
  return ast.Subscript(node.value,child,ast.Load()) if child else None
 return copy.deepcopy(node)

def annotation(field,old,public):
 if field['kind']=='params':
  n=params_name(field['constructor']);value=n
  if field.get('array') and field['constructor']!='dataZoom':value+=' | ComponentsParams'
  if field.get('record'):value+=' | NamedComponentsParams'
  return ast.parse(value+' | None',mode='eval').body
 if field['kind']=='zoom':return ast.parse(params_name(field['constructor'])+' | None',mode='eval').body
 if field['kind']=='collection':return ast.parse('ComponentsParams | None',mode='eval').body
 if field['kind']=='guide':return ast.parse('GuideParams | None',mode='eval').body
 if field['kind']=='display':return ast.parse('DisplayParams | None',mode='eval').body
 if field['kind']=='title':return ast.parse('str | None',mode='eval').body
 if field['kind']=='js':return ast.parse('JS | Sequence[JS | None] | Mapping[str, JS | None] | perTarget | None',mode='eval').body
 return ordinary_annotation(old,set(public)) or ast.Name(id='object')

def mapped_arguments(args,fields,public):
 original={a.arg:(a,d) for a,d in zip(args.args,[None]*(len(args.args)-len(args.defaults))+args.defaults)}
 original.update({a.arg:(a,d) for a,d in zip(args.kwonlyargs,args.kw_defaults)})
 emitted={};pos=[];defaults=[];kw=[];kwdefaults=[]
 for name,field in fields.items():
  native=field['native'];oldname=native+'_' if keyword.iskeyword(native) else native
  old,default=original.get(oldname,(ast.arg(arg=native,annotation=ast.Name(id='object')),ast.Name(id='UNSET')))
  if field.get('role_collision'):default=ast.Name(id='UNSET')
  new=copy.deepcopy(old);new.arg=name+'_' if keyword.iskeyword(name) else name
  if field['kind']!='model':new.annotation=annotation(field,old.annotation,public)
  # Only retained model/domain arguments keep their positional calling convention.
  if field['kind']=='model' and oldname in [a.arg for a in args.args]:
   pos.append(new)
   if default is not None:defaults.append(copy.deepcopy(default))
  else:
   kw.append(new);kwdefaults.append(copy.deepcopy(default) if default is not None else None)
  emitted[name]=field
 return ast.arguments(posonlyargs=[],args=pos,vararg=None,kwonlyargs=kw,kw_defaults=kwdefaults,kwarg=None,defaults=defaults)

def migrate(root, *, constructors=True):
 root=Path(root);path=root/'inst/schema/echarts-option-6.1.0.json';s=json.loads(path.read_text(encoding='utf-8'));pub=s['public_api']['constructors']
 if s['public_api'].get('host_configuration'):
  # Preserve the finalized explicit surface; this legacy syntax migration must
  # never recreate list/dict authoring or opaque mode selectors.
  from audit_params_surface import check
  check(root,write=False)
  from plotengine_params_help import emit_help
  emit_help(root,s)
  return s

 interface={'version':'2.0.0','rule':'Typed configuration parameters match PascalCase Params constructors; JavaScript values use explicit JS arguments.','constructors':{},'operations':{}}
 styles_path=root/'python/src/plotengine/styles.py';tree=ast.parse(styles_path.read_text(encoding='utf-8'))
 class_nodes={n.name:n for n in tree.body if isinstance(n,ast.ClassDef)}
 newclasses=[];r=['# Generated explicit Params constructors; native fields are normalized once.']
 for name,rec in pub.items():
  fields=spec_fields(s,name,rec['properties'],rec.get('components',{}),rec.get('targets',[]))
  interface['constructors'][name]=fields
  if not constructors:
   if params_name(name) not in class_nodes:raise ValueError("Missing finalized Params constructor: "+params_name(name))
   continue
  old=class_nodes[name];init=next((n for n in old.body if isinstance(n,ast.FunctionDef) and n.name=='__init__'),None)
  if init is None:
   init=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='_init_'+name)
  init=copy.deepcopy(init);init.name='__init__';selfarg=copy.deepcopy(init.args.args[0])
  oldargs=copy.deepcopy(init.args);oldargs.args=[]
  init.args=mapped_arguments(oldargs,fields,pub);init.args.args=[selfarg]
  doc=ast.get_docstring(init) or ''
  # Update documented parameter names, retaining native context prose.
  for key in sorted(fields,key=len,reverse=True):
   native=fields[key]['native']
   if key!=native:doc=re.sub(r'(?m)^(    )'+re.escape(native)+r':',r'\1'+key+':',doc)
  doc=params_name(name)+' typed native configuration.\n\n'+doc+'\nParams arguments accept their matching typed constructor; JS arguments accept JS(...) and retain trust requirements. Ordinary and JS alternatives are mutually exclusive. Omitted fields inherit; None clears. Context and native union validation remain authoritative.'
  init.body[0]=ast.Expr(ast.Constant(doc))
  init.body[-1]=ast.parse('self._initialize('+repr(name)+', _public_values('+repr('config:'+name)+', {k:v for k,v in locals().items() if k != "self"}))').body[0]
  if any(k.startswith('__') and not k.endswith('__') for k in fields):
   init.name='_init_'+params_name(name);newclasses.append(init)
   body=[ast.Expr(ast.Constant(doc)),ast.Assign(targets=[ast.Name(id='__init__',ctx=ast.Store())],value=ast.Name(id=init.name))]
  else:body=[ast.Expr(ast.Constant(doc)),init]
  newclasses.append(ast.ClassDef(name=params_name(name),bases=[ast.Name(id='Configuration')],keywords=[],body=body,decorator_list=[]))
  r.append(params_name(name)+' <- function('+','.join('`'+k+'`=.pe_missing' for k in fields)+') .pe_configuration('+json.dumps(name)+',.pe_public_values('+json.dumps('config:'+name)+',.pe_supplied_values(environment(),match.call())))')
 if constructors:
  imports=[n for n in tree.body if isinstance(n,(ast.Import,ast.ImportFrom,ast.Try))]
  imports.append(ast.parse('from ._public_parameters import _public_values').body[0])
  imports.append(ast.parse('from ._configuration import OrdinaryValue').body[0])
  newtree=ast.Module(body=imports+newclasses+[ast.Assign(targets=[ast.Name(id='__all__',ctx=ast.Store())],value=ast.Constant(value='PLACEHOLDER'))],type_ignores=[])
  code=ast.unparse(ast.fix_missing_locations(newtree)).replace("'PLACEHOLDER'",repr([params_name(n) for n in pub]+['perTarget']))
  styles_path.write_text(code+'\n',encoding='utf-8',newline='\n');(root/'R/zzzz_plotengine_styles.R').write_text('\n'.join(r)+'\n',encoding='utf-8',newline='\n')
 # Chart operations preserve their model/data/layer formals; only presentation fields change.
 api_path=root/'python/src/plotengine/api.py';api=ast.parse(api_path.read_text(encoding='utf-8'))
 rsource=(root/'R/zzzzz_plotengine_api.R').read_text(encoding='utf-8');newr=[]
 for fn in [n for n in api.body if isinstance(n,ast.FunctionDef)]:
  for arg in fn.args.args+fn.args.kwonlyargs:
   if arg.arg=='DisplayParams':arg.arg='display';arg.annotation=ast.Name(id='object')
 rsource=rsource.replace('`DisplayParams`=NULL','`display`=NULL')
 for fn in [n for n in api.body if isinstance(n,ast.FunctionDef)]:
  name=fn.name
  if name in s['public_api']['charts']:
   rec=s['public_api']['charts'][name];props=rec['properties'];comps=dict(rec['components'])
   if not name.endswith('Layer'):comps.update(axis='axis',series='series')
  else:
   comps={};props={}
   for rec in s['public_api']['charts'].values():comps.update(rec['components']);props.update(rec['properties'])
   comps.update(axis='axis',series='series')
   if name=='NativeChart':comps['dataset']='dataset'
  oldkeys=[a.arg for a in fn.args.args+fn.args.kwonlyargs]
  models=[k for k in oldkeys if k not in comps and k not in props]
  if name in s['public_api']['charts']:models+=list(s['public_api']['charts'][name].get('roles',{}))
  if name.endswith('Layer'):models+=['y','axis','id','name']
  else:models+=['data','x','y','theme','group','display','keys','selection_group','layers','width','height','y_axis']
  models+=['chart','view','timeout','replacement','replaceMerge','columns','widths','breakpoints','gap','min_column','row_height','aspects','name','extends','metadata','renderer']
  # Role columns remain ordinary even when the native property has a configuration projection.
  fields={}
  oldspec={a.arg:a for a in fn.args.args+fn.args.kwonlyargs}
  allfields=spec_fields(s,name,props,comps,models=models)
  for key in oldkeys:
   native=key[:-1] if key.endswith('_') and keyword.iskeyword(key[:-1]) else key
   if native in models:fields[native]={'native':native,'kind':'model'}
   else:
    for k,f in allfields.items():
     if f['native']==native:fields[k]=f
  if name in s['public_api']['charts']:
   rec=s['public_api']['charts'][name]
   for key in rec.get('roles',{}):
    if key in pub and (key in rec['components'] or key in rec['properties'] and s['public_api']['naming']['property_nodes'].get(key)):
     fields[params_name(key)]={'native':key,'kind':'params','constructor':key,'array':False,'record':False,'role_collision':True}
  if not name.endswith('Layer'):
   fields['title']={'native':'title','kind':'title'}
  interface['operations'][name]=fields
  fn.args=mapped_arguments(fn.args,fields,pub)
  doc=ast.get_docstring(fn) or ''
  doc+='\n\nPresentation uses matching Params constructors, explicit JS callback arguments and ordinary scalar values. title is a string shortcut; TitleParams composes disjoint properties and conflicting text refuses. None clears, omission inherits. Runtime applicability, series targeting and scientific contracts are unchanged.'
  fn.body[0]=ast.Expr(ast.Constant(doc))
  call=fn.body[-1].value
  for i,arg in enumerate(call.args):
   if isinstance(arg,ast.Call) and isinstance(arg.func,ast.Name) and arg.func.id=='locals':call.args[i]=ast.parse('_public_values('+repr('operation:'+name)+', locals())',mode='eval').body
  # R original operation defaults include host-specific session fields.
  line=next(v for v in rsource.splitlines() if v.startswith(name+' <- function('));formal,body=line.split(') ',1);raw=formal.split('function(',1)[1]
  rparts=[];depth=0;start=0;quoted=False
  for i,ch in enumerate(raw):
   if ch=='"':quoted=not quoted
   if not quoted:
    if ch=='(':depth+=1
    elif ch==')':depth-=1
    elif ch==',' and depth==0:rparts.append(raw[start:i]);start=i+1
  rparts.append(raw[start:]);rdefaults={part.split('=',1)[0].strip('`'):part.split('=',1)[1] if '=' in part else None for part in rparts}
  rfields=dict(fields)
  for k in rdefaults:
   if k not in oldkeys and k not in rfields:rfields[k]={'native':k,'kind':'model','hosts':['R']}
  interface['operations'][name]=rfields
  formals=[]
  for key,field in rfields.items():
   default='.pe_missing' if field.get('role_collision') else rdefaults.get(field['native'],'.pe_missing')
   formals.append('`'+key+'`'+('='+default if default is not None else ''))
  body=body.replace('as.list(environment())','.pe_public_values('+json.dumps('operation:'+name)+',as.list(environment()))')
  if name in ('Theme','Update'):
   defaults=[key for key,field in rfields.items() if not field.get('role_collision') and rdefaults.get(field['native'],'.pe_missing')!='.pe_missing']
   supplied='.pe_supplied_values(environment(),match.call(),c('+','.join(map(json.dumps,defaults))+'))'
   body=body.replace('as.list(environment())',supplied)
  newr.append(name+' <- function('+','.join(formals)+') '+body)
 api.body.insert(0,ast.parse('from ._public_parameters import _public_values').body[0])
 api.body.insert(0,ast.parse('from ._configuration import OrdinaryValue, perTarget').body[0])
 # Future annotations must remain the first non-docstring statement.
 api.body.sort(key=lambda n:0 if isinstance(n,ast.ImportFrom) and n.module=='__future__' else 1)
 api_path.write_text(ast.unparse(ast.fix_missing_locations(api))+'\n',encoding='utf-8',newline='\n');(root/'R/zzzzz_plotengine_api.R').write_text('# Generated Params-facing operations.\n'+'\n'.join(newr)+'\n',encoding='utf-8',newline='\n')
 s['public_api']['interface']=interface
 path.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n');(root/'python/src/plotengine/assets'/path.name).write_bytes(path.read_bytes())
 ns=root/'NAMESPACE';text=ns.read_text(encoding='utf-8')
 for name in pub:text=text.replace('export('+name+')','export('+params_name(name)+')')
 ns.write_text(text,encoding='utf-8',newline='\n')
 coverage=root/'inst/config/plotengine-coverage-1.0.0.json';c=json.loads(coverage.read_text(encoding='utf-8'));c['source_schema_sha256']=hashlib.sha256(path.read_bytes()).hexdigest();c['public_interface']='Params/JS 2.0.0; runtime verification pending';coverage.write_text(json.dumps(c,indent=2)+'\n',encoding='utf-8',newline='\n')
 from project_display_params import project
 project(root)
 s=json.loads(path.read_text(encoding='utf-8'))
 from plotengine_params_help import emit_help
 emit_help(root,s)
 print('Projected',len(pub),'Params constructors and',len(interface['operations']),'explicit operations')
