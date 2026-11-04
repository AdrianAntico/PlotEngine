"""Enrich the existing schema with exact pinned native declaration types and literal domains."""
import json,re,sys,hashlib,copy
from pathlib import Path
import extract_echarts_option_schema as parser
root=Path(__file__).resolve().parents[1];source=Path(sys.argv[1]);text=source.read_text(encoding='utf-8')
ambient_path=Path(sys.argv[2]) if len(sys.argv)>2 else None
ambient_text=ambient_path.read_text(encoding='utf-8') if ambient_path else ''
ambient_domains={}
for ambient_name in ('CanvasLineCap','CanvasLineJoin'):
 match=re.search(r'\btype\s+'+ambient_name+r'\s*=\s*([^;]+);',ambient_text)
 if match:ambient_domains[ambient_name]=match.group(1)
original=parser.classify_type

def classify(type_src,anon_nodes,owner):
 spec=original(type_src,anon_nodes,owner);spec['native_type']=type_src.strip();return spec
parser.classify_type=classify
# Keep source offsets while hiding comments from the declaration parser.
comment_pattern=r'("(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\')|/\*.*?\*/|//[^\r\n]*'
masked=re.sub(comment_pattern,lambda m:m.group(1) if m.group(1) is not None else ''.join('\n' if c=='\n' else ' ' for c in m.group(0)),text,flags=re.S)
original_object=parser.parse_object_body
index_signatures={}

def object_body(body,anon_nodes,owner):
 node=original_object(body,anon_nodes,owner);offset=masked.find(body)
 mapped=re.search(r'\[\s*[A-Za-z_$][A-Za-z0-9_$]*\s+in\s+([^]]+)\]\s*\??\s*:\s*([^;]+)',body)
 if mapped:node['native_mapped_key']=mapped.group(1).strip();node['native_mapped_value']=mapped.group(2).strip()
 index=re.search(r'\[\s*[A-Za-z_$][A-Za-z0-9_$]*\s*:\s*(string|number)\s*\]\s*:',body)
 if index:index_signatures[owner]=index.group(1)
 if offset>=0:
  cursor=0
  for part in parser.split_top(body,';'):
   at=body.find(part,cursor);cursor=at+len(part)+1
   match=re.match(r'\s*(?:readonly\s+)?([A-Za-z_$][A-Za-z0-9_$]*)\s*\??\s*:',part)
   if not match:continue
   key=match.group(1)
   if key not in node.get('keys',{}):continue
   prefix=text[offset:offset+at+match.start(1)]
   docs=re.search(r'/\*\*((?:(?!/\*\*).)*?)\*/\s*$',prefix,flags=re.S)
   if docs:
    lines=[re.sub(r'^\s*\* ?','',line).strip() for line in docs.group(1).splitlines()]
    description=' '.join(x for x in lines if x)
    if description:node['keys'][key]['description']=description
 return node
parser.parse_object_body=object_body
raw=parser.parse_declarations(masked)
# A mapped visual configuration has canonical, finite named channels. Recover
# those formals rather than exposing an opaque inRange/outOfRange dictionary.
visual=raw.get('VisualOptionBase',{})
if '[key in BuiltinVisualProperty]' in visual.get('rhs',''):
 unit=raw.get('VisualOptionUnit',{}).get('keys',{})
 visual['keys']={}
 for key,spec in unit.items():
  scalar=spec.get('native_type')
  if not scalar:continue
  native='('+scalar+') | ('+scalar+')[] | Record<string, '+scalar+'>'
  projected=parser.classify_type(native,raw,'VisualOptionBase.'+key);projected['native_type']=native
  projected['description']='Native visual channel '+key+': a fixed value, continuous range or category-value mapping. Scalar values follow VisualOptionUnit.'
  visual['keys'][key]=projected
 visual['mapped_projection_of']='VisualOptionUnit; VisualOptionBase native mapped keys'
native_instances=set(re.findall(r'\b(?:declare\s+)?class\s+([A-Za-z_$][A-Za-z0-9_$]*)',masked))
original_declarations=copy.deepcopy(raw)
from plotengine_native_generics import NativeGenerics
generics=NativeGenerics(original_declarations)
generic_parameters={re.match(r'[A-Za-z_$][A-Za-z0-9_$]*',parameter).group(0) for decl in original_declarations.values() for parameter in decl.get('type_parameters',[])}

def native_property_types(name,key,seen=()):
 if name in seen:return []
 declaration=original_declarations.get(name,{})
 own=declaration.get('keys',{}).get(key,{}).get('native_type')
 if own:return [own]
 if name in native_instances:
  location=re.search(r'\bclass\s+'+re.escape(name)+r'(?:[^\{]*)\{',masked)
  if location:
   reader=parser.Parser(masked);reader.pos=location.end()-1
   body=reader.read_balanced('{','}')[1:-1]
   member=re.search(r'^\s*(?:readonly\s+)?'+re.escape(key)+r'\??\s*:\s*([^;]+);',body,re.M)
   if member:return [member.group(1).strip()]
   method=re.search(r'^\s*'+re.escape(key)+r'\??\s*\(',body,re.M)
   if method:
    mr=parser.Parser(body);mr.pos=method.end()-1;params=mr.read_balanced('(',')');mr.skip_ws()
    result=re.match(r':\s*([^;]+);',body[mr.pos:])
    if result:return [params+' => '+result.group(1)]
 parents=list(declaration.get('extends',[]))+list(declaration.get('union',[]))
 if declaration.get('alias'):parents.append(declaration['alias'])
 return list(dict.fromkeys(t for parent in parents for t in native_property_types(parent,key,seen+(name,))))


# Resolve only explicitly selected fields of pinned native classes. Whole engine
# instances and methods are not promoted to configuration constructors.
generics.property_lookup=lambda name,key:' | '.join(native_property_types(name,key)) if name in native_instances else None
def native_constant_type(name):
 match=re.search(r'\b(?:declare\s+)?const\s+'+re.escape(name)+r'\s*:\s*([^;]+);',masked)
 return match.group(1).strip() if match else None
generics.constant_type=native_constant_type

def domains(expr,seen=()):
 result={}
 def add(kind,values):
  if kind in result:result[kind]=None if result[kind] is None or values is None else list(dict.fromkeys(result[kind]+values))
  else:result[kind]=values
 for part in parser.split_top(expr.strip().rstrip(';'),'|'):
  part=parser.unwrap_parens(part.strip())
  if part in ('undefined','null','never'):continue
  if re.fullmatch(r"['\"][^'\"]*['\"]",part):add('string',[part[1:-1]])
  elif part in ('true','false'):add('boolean',[part=='true'])
  elif re.fullmatch(r'-?\d+(?:\.\d+)?',part):add('number',[float(part)])
  elif part in ('string','number','boolean'):add(part,None)
  elif part.endswith('[]') or re.match(r'(?:Readonly)?Array\s*<',part) or part.startswith('['):add('array',None)
  elif '=>' in part or part.startswith('function'):add('function',None)
  else:
   name=parser.base_name(part)
   if name in raw and name not in seen and raw[name].get('rhs'):
    for kind,values in domains(raw[name]['rhs'],seen+(name,)).items():add(kind,values)
   elif name in raw and raw[name].get('keys'):add('object',None)
   else:
    for kind in ('string','number','boolean','array','object','function'):add(kind,None)
 return result

def accepted_shapes(expr,seen=()):
 expr=parser.unwrap_parens(expr.strip().rstrip(';'))
 if expr=='SeriesOption':return [{'node':node} for node in dict.fromkeys(s['series_types'].values())]
 # Return unions belong to the callable, not to its accepted argument value.
 if expr.startswith('('):
  reader=parser.Parser(expr);reader.read_balanced('(',')');reader.skip_ws()
  if reader.startswith('=>'):return [{'kind':'function'}]
 if expr in ambient_domains:return accepted_shapes(ambient_domains[expr],seen+(expr,))
 parts=parser.split_top(expr,'|')
 if len(parts)>1:return [shape for part in parts for shape in accepted_shapes(part,seen)]
 if expr in ('undefined','null'):return [{'kind':'null'}]
 if expr in native_instances:return [{'kind':'host_object','native_type':expr,'transport':'explicit trusted JS expression constructing the native instance'}]
 if 'function' in raw.get(expr,{}).get('alias_spec',{}).get('kinds',[]):return [{'kind':'function'}]
 if re.fullmatch(r'[A-Za-z_$][A-Za-z0-9_$]*',expr) and expr in s['nodes'] and s['nodes'][expr].get('keys'):
  rhs=original_declarations.get(expr,{}).get('rhs','')
  if not rhs or rhs.lstrip().startswith('{') or len(parser.split_top(rhs,'&'))>1:return [{'node':expr}]
 indexed_constant=re.fullmatch(r'\(?typeof\s+([A-Za-z_$][A-Za-z0-9_$]*)\)?\[number\]',expr)
 if indexed_constant:
  match=re.search(r'\bdeclare\s+const\s+'+re.escape(indexed_constant.group(1))+r'\s*:\s*(?:readonly\s*)?\[([^]]+)\]',masked)
  if match:return [{'literal':v} for v in re.findall(r"['\"]([^'\"]+)['\"]",match.group(1))]
 keyof=re.fullmatch(r'keyof\s+(.+)',expr,re.S)
 if keyof:
  target=parser.unwrap_parens(keyof.group(1));declaration=raw.get(target,{})
  if declaration.get('open'):return [{'kind':'string'},{'kind':'number'}]
  fields=generics.properties(target)
  if fields:return [{'literal':key} for key in fields]
  if '[' in target:
   values=generics.expand(target)
   if '[key: string]' in values or '[key: number]' in values or values in ('Dictionary<any>','Record<string, any>'):return [{'kind':'string'},{'kind':'number'}]
 alias=generics.alias(expr)
 if alias!=expr and alias not in seen:return accepted_shapes(alias,seen+(expr,))
 if expr=='never':return [{'never':True}]
 if expr=='Date':return [{'kind':'date'}]
 if expr in ('HTMLImageElement','HTMLCanvasElement','HTMLElement','HTMLDivElement','SVGElement','HTMLVideoElement','Node','EChartsInstance'):return [{'kind':'host_object','native_type':expr,'transport':'explicit trusted JS expression; never an unevaluated string or portable data-only object'}]
 if expr in ('any','unknown'):return [{'kind':'native_value','declaration':expr}]
 if expr in generic_parameters and expr not in raw:return [{'kind':'native_value','declaration':'unbound generic '+expr+' inferred from supplied portable value'}]
 expanded=generics.expand(expr)
 if expanded!=expr and expanded not in seen:return accepted_shapes(expanded,seen+(expr,))
 intersections=parser.split_top(expr,'&')
 if len(intersections)>1:return [{'intersection':[accepted_shapes(part,seen+(expr,)) for part in intersections]}]
 partial=re.fullmatch(r'(?:Partial|Required|Readonly)<(.*)>',expr,re.S)
 if partial:return accepted_shapes(partial.group(1),seen+(expr,))
 if expr in ('number','boolean','string'):return [{'kind':expr}]
 if re.fullmatch(r"['\"][^'\"]*['\"]",expr):return [{'literal':expr[1:-1]}]
 if expr in ('true','false'):return [{'literal':expr=='true'}]
 if re.fullmatch(r'-?\d+(?:\.\d+)?',expr):return [{'literal':float(expr)}]
 if expr.startswith('('):
  reader=parser.Parser(expr);reader.read_balanced('(',')');reader.skip_ws()
  if reader.startswith('=>'):return [{'kind':'function'}]
 record=re.fullmatch(r'(?:Dictionary|Record<string,)\s*<\s*(.*)>',expr,re.S)
 if expr.startswith('Dictionary<') and expr.endswith('>'):return [{'record':accepted_shapes(expr[len('Dictionary<'):-1],seen)}]
 record=re.fullmatch(r'Record\s*<\s*string\s*,(.*)>',expr,re.S)
 if record:return [{'record':accepted_shapes(record.group(1),seen)}]
 constant=re.fullmatch(r'typeof\s+([A-Za-z_$][A-Za-z0-9_$]*)',expr)
 if constant:
  declaration=re.search(r'\bdeclare\s+const\s+'+re.escape(constant.group(1))+r'\s*:\s*([^;]+);',masked)
  if declaration:return accepted_shapes(declaration.group(1),seen+(expr,))
 keys=re.fullmatch(r'keyof\s+typeof\s+([A-Za-z_$][A-Za-z0-9_$]*)',expr)
 if keys:
  declaration=re.search(r'\bdeclare\s+const\s+'+re.escape(keys.group(1))+r'\s*:\s*(\{)',masked)
  if declaration:
   reader=parser.Parser(masked);reader.pos=declaration.start(1)
   body=reader.read_balanced('{','}')[1:-1]
   names=[m.group(1) for part in parser.split_top(body,';') if (m:=re.match(r'\s*(?:readonly\s+)?([A-Za-z_$][A-Za-z0-9_$]*)\s*(?:\(|\??\s*:)',part))]
   if names:return [{'literal':name} for name in dict.fromkeys(names)]
 if expr.endswith('[]'):return [{'array':accepted_shapes(expr[:-2],seen)}]
 array=re.fullmatch(r'(?:(?:Readonly)?Array|ArrayLike)\s*<(.*)>',expr,re.S)
 if array:return [{'array':accepted_shapes(array.group(1),seen)}]
 if expr.startswith('[') and expr.endswith(']'):
  fields=[]
  for part in parser.split_top(expr[1:-1],','):
   part=part.strip();optional=part.endswith('?');rest=part.startswith('...')
   if rest:part=part[3:].strip()
   # Native labeled tuple elements use `label?: type`.
   label=re.match(r'^[A-Za-z_$][A-Za-z0-9_$]*(\?)?\s*:\s*(.*)$',part,re.S)
   if label:optional=bool(label.group(1));part=label.group(2)
   elif optional:part=part[:-1]
   fields.append({'shapes':accepted_shapes(part,seen),'optional':optional,'rest':rest})
  return [{'tuple':fields}]
 chained=re.fullmatch(r"(.+\[['\"][^'\"]+['\"]\])\[['\"]([^'\"]+)['\"]\]",expr)
 if chained:
  base=generics.expand(chained.group(1))
  values=native_property_types(base,chained.group(2))
  if values:return [shape for value in values for shape in accepted_shapes(value,seen+(expr,))]
 indexed=re.fullmatch(r"([A-Za-z_$][A-Za-z0-9_$]*)\[['\"]([^'\"]+)['\"]\]",expr)
 if indexed:
  values=native_property_types(indexed.group(1),indexed.group(2))
  if values:return [shape for value in values for shape in accepted_shapes(value,seen+(expr,))]
 if expr.startswith('{') and expr.endswith('}'):
  fields=generics.properties(expr)
  signature=tuple(sorted((key,canonical_type(value)) for key,value in fields.items()))
  if signature in inline_nodes:return [{'node':inline_nodes[signature]}]
  for candidate,node in s['nodes'].items():
   if fields and set(node.get('keys',{}))==set(fields) and all(' '.join(node['keys'][key].get('native_type','').split())==' '.join(value.split()) for key,value in fields.items()):
    return [{'node':candidate}]
 if expr.startswith('{') and expr.endswith('}'):
  mapped=re.search(r'\[\s*[A-Za-z_$][A-Za-z0-9_$]*\s+in\s+([^]]+)\]\s*\??\s*:\s*([^;]+)',expr)
  if mapped:
   keys=accepted_shapes(mapped.group(1),seen+(expr,))
   if keys and all(isinstance(k.get('literal'),str) for k in keys):return [{'record':accepted_shapes(mapped.group(2),seen+(expr,)),'keys':[k['literal'] for k in keys]}]
 indexed_generic=re.fullmatch(r'([A-Za-z_$][A-Za-z0-9_$]*)\[\(?([A-Za-z_$][A-Za-z0-9_$]*)\)?\]',expr)
 if indexed_generic:
  fields=generics.properties(indexed_generic.group(1))
  if fields:
   keys=accepted_shapes(indexed_generic.group(2),seen+(expr,))
   names=[k['literal'] for k in keys if isinstance(k.get('literal'),str)]
   values=[value for key,value in fields.items() if not names or key in names]
   return [shape for value in values for shape in accepted_shapes(value,seen+(expr,))]
 name=parser.base_name(expr)
 if name in raw and name not in seen:
  declared=original_declarations.get(name,raw[name])
  dictionary=re.search(r'\[\s*[A-Za-z_$][A-Za-z0-9_$]*\s*:\s*string\s*\]\s*:\s*([^;]+)',declared.get('rhs',''))
  if not dictionary:
   location=re.search(r'interface\s+'+re.escape(name)+r'\s*\{\s*\[\s*[A-Za-z_$][A-Za-z0-9_$]*\s*:\s*string\s*\]\s*:\s*([^;]+)',masked)
   if location:dictionary=location
  if dictionary:return [{'record':accepted_shapes(dictionary.group(1),seen+(name,))}]
  if not declared.get('keys'):
   inherited=declared.get('extends_expressions',declared.get('extends',[]))
   records=[parent for parent in inherited if parent.startswith('Dictionary<')]
   if records:return [shape for parent in records for shape in accepted_shapes(parent,seen+(name,))]
  if 'function' in raw[name].get('alias_spec',{}).get('kinds',[]):return [{'kind':'function'}]
  rhs=raw[name].get('rhs')
  if rhs and not rhs.lstrip().startswith('{') and len(parser.split_top(rhs,'&'))==1:return accepted_shapes(rhs,seen+(name,))
  if raw[name].get('keys'):return [{'node':name}]
 return [{'unresolved':expr}]

for name in list(raw):parser.resolve(raw,name,[])
p=root/'inst/schema/echarts-option-6.1.0.json';s=json.loads(p.read_text(encoding='utf-8'));count=0;literal=0
# The predecessor reachability pass omitted array_refs. Recover only source
# declarations actually referenced by existing configuration nodes.
def referenced_nodes(spec):
 refs=list(spec.get('refs',[]))+list(spec.get('array_refs',[]))+([spec['node']] if spec.get('node') else [])
 def walk(shapes):
  for shape in shapes:
   if shape.get('node'):refs.append(shape['node'])
   for key in ('array','record'):walk(shape.get(key,[]))
   for field in shape.get('tuple',[]):walk(field['shapes'])
   for group in shape.get('intersection',[]):walk(group)
 walk(spec.get('accepted_shapes',[]))
 return refs
pending=[ref for node in s['nodes'].values() for spec in node.get('keys',{}).values() for ref in referenced_nodes(spec)]
pending.append('VisualOptionBase') if raw.get('VisualOptionBase',{}).get('keys') else None
checked=set()
while pending:
 name=pending.pop()
 if name in checked:continue
 checked.add(name)
 if name not in s['nodes'] and name in raw and raw[name].get('keys'):
  s['nodes'][name]=copy.deepcopy(raw[name]);s['nodes'][name]['recovered_array_reference']=True
  pending.extend(ref for spec in raw[name]['keys'].values() for ref in referenced_nodes(spec))
old_projections={name for name,node in s['nodes'].items() if node.get('native_generic_instance') or node.get('native_inline_declaration')}
for name in old_projections:s['nodes'].pop(name)
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  if spec.get('node') in old_projections:spec.pop('node')
inline_nodes={}
for mapped_name,declaration in list(raw.items()):
 if not declaration.get('native_mapped_key') and declaration.get('rhs','').lstrip().startswith('{'):
  match=re.search(r'\[\s*[A-Za-z_$][A-Za-z0-9_$]*\s+in\s+([^]]+)\]\s*\??\s*:\s*([^;]+)',declaration['rhs'])
  if match:declaration['native_mapped_key']=match.group(1).strip();declaration['native_mapped_value']=match.group(2).strip()
 if not declaration.get('native_mapped_key') or declaration.get('keys'):continue
 keys=accepted_shapes(declaration['native_mapped_key'])
 if keys and all(isinstance(shape.get('literal'),str) and shape['literal'].isidentifier() for shape in keys):
  declaration['keys']={shape['literal']:parser.classify_type(declaration['native_mapped_value'],{},mapped_name+'.'+shape['literal']) for shape in keys}
  original_declarations[mapped_name]=copy.deepcopy(declaration)
  s['nodes'].setdefault(mapped_name,copy.deepcopy(declaration))['keys']=copy.deepcopy(declaration['keys'])
generics.cache.clear()
def canonical_type(value):return re.sub(r"[\s()]", "",value)
def recover_inline(native,owner):
 cursor=0
 while cursor<len(native):
  at=native.find('{',cursor)
  if at<0:break
  reader=parser.Parser(native);reader.pos=at
  expr=reader.read_balanced('{','}')
  cursor=reader.pos
  fields=generics.properties(expr)
  if not fields:continue
  signature=tuple(sorted((key,canonical_type(value)) for key,value in fields.items()))
  existing=next((name for name,node in s['nodes'].items() if set(node.get('keys',{}))==set(fields) and all(canonical_type(node['keys'][key].get('native_type',''))==canonical_type(value) for key,value in fields.items())),None)
  if not existing:
   existing=owner if owner not in s['nodes'] else owner+'.item'
   record=original_object(expr[1:-1],{},existing)
   record['native_inline_declaration']=expr
   s['nodes'][existing]=record;raw[existing]=copy.deepcopy(record);original_declarations[existing]=copy.deepcopy(record)
  inline_nodes[signature]=existing
for native_name,node in list(s['nodes'].items()):
 for invalid in [key for key in node.get('keys',{}) if not key.isidentifier()]:
  node.setdefault('unrepresentable_python_identifiers',{})[invalid]=node['keys'].pop(invalid)
 if native_name in original_declarations and not node.get('extension_source'):
  for key,native in generics.properties(native_name).items():
   if key.isidentifier() and key not in node.get('keys',{}):node.setdefault('keys',{})[key]=parser.classify_type(native,{},native_name+'.'+key)
  for key,spec in list(node.get('keys',{}).items()):
   native=original_declarations.get(native_name,{}).get('keys',{}).get(key,{}).get('native_type') or spec.get('native_type','')
   if native:recover_inline(native,native_name+'.'+key)



def materialize_generic(expr,name,owner,field,depth=0):
 if depth>8:return None
 fields=generics.properties(expr)
 if not fields:return None
 keys={}
 # Only a top-level `any` intersection has TypeScript's open semantics.
 # Dictionary<any> and nested members are not top-level any arms.
 any_arm=any(parser.unwrap_parens(arm.strip())=='any' for arm in parser.split_top(expr,'&'))
 node={'keys':keys,'open':any_arm,'native_generic_instance':{'owner':owner,'property':field,'source':'echarts@6.1.0/types/dist/shared.d.ts'}}
 s['nodes'][name]=node
 for key,native in fields.items():
  native=generics.expand(native)
  anonymous={}
  projected=parser.classify_type(native,anonymous,name+'.'+key)
  for added,record in anonymous.items():
   record['native_generic_instance']=node['native_generic_instance'];s['nodes'][added]=record
  if (' & ' in native or native.lstrip().startswith('{')) and generics.properties(native):
   child=materialize_generic(native,name+'.'+key,owner,field,depth+1)
   if child:projected['node']=child;projected['any']=False
  projected['native_type']=native
  projected['accepted_shapes']=[{'node':projected['node']}] if projected.get('node') else accepted_shapes(native)
  projected['value_domains']=domains(native)
  keys[key]=projected
 return name

for name,node in list(s['nodes'].items()):
 if node.get('extension_source') or node.get('public_projection_of'):continue
 declaration=raw.get(name,{})
 if name in native_instances:node['native_instance_type']=True
 if 'function' in declaration.get('alias_spec',{}).get('kinds',[]):node['native_callable_type']=True
 if declaration.get('method_parameters'):
  node['method_parameters']=declaration['method_parameters']
  # A method parameter is not a property of its enclosing option object.
  for method,params in declaration['method_parameters'].items():
   for parameter in params:
    if parameter not in declaration.get('keys',{}):node.get('keys',{}).pop(parameter,None)
  for method in declaration['method_parameters']:
   if method not in node['keys']:node['keys'][method]=copy.deepcopy(declaration['keys'][method])
 members=original_declarations.get(name,{}).get('union',[])
 if members:node['native_union_members']=members
 if name in index_signatures:node['native_index_signature']=index_signatures[name]
 for spec in node.get('keys',{}).values():
  for field in ('native_type','value_domains','description','array_kinds','array_refs','object_values_ref'):spec.pop(field,None)
 for key,spec in node.get('keys',{}).items():
  native=declaration.get('keys',{}).get(key,{}).get('native_type')
  if not native:
   alternatives=native_property_types(name,key)
   if alternatives:native=' | '.join('('+part+')' for part in alternatives)
  concrete=generics.properties(name).get(key)
  if concrete:native=generics.expand(concrete)
  if native and '.' in name:
   owner=name.split('.')[0]
   native=generics.expand(generics.substitute(native,generics.bindings(owner)))
  if not native:continue
  spec['native_type']=native
  if not spec.get('node') and (' & ' in native or native.lstrip().startswith('{')):
   child=materialize_generic(native,name+'.'+key,name,key)
   if child:spec['node']=child;spec['any']=False
  spec['accepted_shapes']=accepted_shapes(native)
  mapped_node=raw.get(spec.get('node'),{})
  if mapped_node.get('native_mapped_key'):
   keys=accepted_shapes(mapped_node['native_mapped_key'])
   if keys and all(isinstance(k.get('literal'),str) for k in keys):spec['accepted_shapes']=[{'record':accepted_shapes(mapped_node['native_mapped_value']),'keys':[k['literal'] for k in keys]}]
  if not any('record' in shape for shape in spec['accepted_shapes']) and spec.get('node') in s['nodes'] and (' & ' in native or native.lstrip().startswith('{')):spec['accepted_shapes']=[{'node':spec['node']}]
  if not any('record' in shape for shape in spec['accepted_shapes']) and native.lstrip().startswith('{') and spec.get('node') in s['nodes']:
   spec['accepted_shapes']=[{'array':[{'node':spec['node']}]}] if native.rstrip().endswith('[]') else [{'node':spec['node']}]
  if not any('unresolved' in shape for shape in spec['accepted_shapes']):spec['any']=False
  declared=declaration.get('keys',{}).get(key,{})
  for field in ('array_kinds','array_refs'):
   if declared.get(field):spec[field]=declared[field]
  record=re.fullmatch(r'Dictionary\s*<\s*([A-Za-z_$][A-Za-z0-9_$]*)\s*>',native)
  if record:spec['object_values_ref']=record.group(1)
  description=declaration.get('keys',{}).get(key,{}).get('description')
  if description:spec['description']=description
  spec['value_domains']=domains(native);count+=1
  if any(v is not None for v in spec['value_domains'].values()):literal+=1
for name,node in s['nodes'].items():
 if node.get('extension_source') and name.endswith('textStyle'):
  for key,spec in list(node.get('keys',{}).items()):
   base=s['nodes'].get('TextCommonOption',{}).get('keys',{}).get(key)
   if base and spec.get('source') and not spec.get('documentation_source'):
    inherited=copy.deepcopy(base);inherited['native_default_source']=spec['source'];inherited['type_status']='shared native text style contract; GL effect qualification tracked separately'
    node['keys'][key]=inherited
for node in s['nodes'].values():
 if node.get('extension_source') and node.get('extension_source','').endswith('Series.js'):
  for key,spec in list(node.get('keys',{}).items()):
   if not spec.get('source') and not spec.get('documentation_source') and key in s['nodes'].get('SeriesOption',{}).get('keys',{}):
    inherited=copy.deepcopy(s['nodes']['SeriesOption']['keys'][key]);inherited['inherited_from']='echarts@6.1.0 SeriesOption'
    node['keys'][key]=inherited
callables={name for name,decl in raw.items() if 'function' in decl.get('alias_spec',{}).get('kinds',[])}
for name,node in s['nodes'].items():
 if name in ('CallbackDataParams','TooltipPositionCallbackParams') or any(name==callback or name.startswith(callback+'.') for callback in callables):node['native_callback_input']=True
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  if spec.get('native_type')=='Date':spec['accepted_shapes']=[{'kind':'date'}]
  if spec.get('accepted_shapes'):continue
  if spec.get('native_type'):
   spec['accepted_shapes']=accepted_shapes(spec['native_type'])
  elif spec.get('component_array') and spec.get('refs') and all(ref in s['nodes'] for ref in spec['refs']):
   elements=[{'node':ref} for ref in spec['refs']]
   spec['accepted_shapes']=elements+[{'array':elements}]
  elif spec.get('source') and spec.get('type_status','').startswith('native default observed') and spec.get('kinds'):
   spec['accepted_shapes']=[{'kind':kind} for kind in spec['kinds']]
   spec['type_status']='PlotEngine scalar contract from pinned native default; native accepted union/effect requires runtime qualification'
  if spec.get('accepted_shapes'):continue
  if spec.get('node') in s['nodes']:spec['accepted_shapes']=[{'node':spec['node']}]
  elif spec.get('refs'):
   shapes=[shape for ref in spec['refs'] for shape in accepted_shapes(ref)]
   if shapes and not any('unresolved' in shape for shape in shapes):spec['accepted_shapes']=shapes
def resolve_host_arms(shapes):
 result=[]
 for shape in shapes:
  if shape.get('unresolved'):
   replacement=accepted_shapes(shape['unresolved'])
   if replacement!=[shape]:result.extend(replacement);continue
  shape=copy.deepcopy(shape)
  for key in ('array','record'):
   if key in shape:shape[key]=resolve_host_arms(shape[key])
  for field in shape.get('tuple',[]):field['shapes']=resolve_host_arms(field['shapes'])
  if 'intersection' in shape:shape['intersection']=[resolve_host_arms(g) for g in shape['intersection']]
  result.append(shape)
 return result
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  if spec.get('accepted_shapes'):spec['accepted_shapes']=resolve_host_arms(spec['accepted_shapes'])
# Registered native series are the finite installed registry, including GL.
series_nodes=[{'node':node} for node in dict.fromkeys(s['series_types'].values())]
s['nodes']['EChartsOption']['keys']['series']['accepted_shapes']=series_nodes+[{'array':series_nodes}]
s['nodes']['EChartsOption']['keys']['series']['any']=False
# Closed structural shapes outrank coarse lexical classification (a callback
# within an object does not make the entire object a function).
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  shapes=spec.get('accepted_shapes',[])
  if not shapes or any('unresolved' in shape for shape in shapes):continue
  derived={}
  def domain_shapes(items):
   for shape in items:
    if 'intersection' in shape:
     for group in shape['intersection']:yield from domain_shapes(group)
    else:yield shape
  for shape in domain_shapes(shapes):
   if shape.get('kind')=='native_value':
    for kind in ('number','string','boolean','object','array','date','function'):derived[kind]=None
    continue
   if 'literal' in shape:
    value=shape['literal'];kind='boolean' if type(value) is bool else 'string' if isinstance(value,str) else 'number'
    if kind not in derived:derived[kind]=[]
    if derived[kind] is not None and value not in derived[kind]:derived[kind].append(value)
   else:
    kind=('function' if shape.get('kind')=='host_object' else shape.get('kind')) or ('array' if 'array' in shape or 'tuple' in shape else 'object' if 'node' in shape or 'record' in shape else None)
    if kind and kind!='null':derived[kind]=None
  spec['value_domains']=derived
s['declaration_semantics']={'source':'echarts@6.1.0/types/dist/shared.d.ts','sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'properties_with_native_type':count,'properties_with_literal_domains':literal,'limitations':['Unknown generic/indexed types remain open','Array element domain and human semantic prose enrichment remain pending']}
if ambient_path:s['declaration_semantics']['browser_ambient_source']={'source':'microsoft/TypeScript@5.9.3/src/lib/dom.generated.d.ts','sha256':hashlib.sha256(ambient_path.read_bytes()).hexdigest(),'domains':ambient_domains}
p.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n');print('Native declared types',count,'literal-constrained properties',literal)
