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
original_declarations=copy.deepcopy(raw)
from plotengine_native_generics import NativeGenerics
generics=NativeGenerics(original_declarations)

def native_property_types(name,key,seen=()):
 if name in seen:return []
 declaration=original_declarations.get(name,{})
 own=declaration.get('keys',{}).get(key,{}).get('native_type')
 if own:return [own]
 parents=list(declaration.get('extends',[]))+list(declaration.get('union',[]))
 if declaration.get('alias'):parents.append(declaration['alias'])
 return list(dict.fromkeys(t for parent in parents for t in native_property_types(parent,key,seen+(name,))))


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
 if expr in ambient_domains:return accepted_shapes(ambient_domains[expr],seen+(expr,))
 parts=parser.split_top(expr,'|')
 if len(parts)>1:return [shape for part in parts for shape in accepted_shapes(part,seen)]
 if expr in ('undefined','null'):return [{'kind':'null'}]
 if expr in ('any','unknown','never'):return [{'unresolved':expr}]
 if expr in ('number','boolean','string'):return [{'kind':expr}]
 if re.fullmatch(r"['\"][^'\"]*['\"]",expr):return [{'literal':expr[1:-1]}]
 if expr in ('true','false'):return [{'literal':expr=='true'}]
 if re.fullmatch(r'-?\d+(?:\.\d+)?',expr):return [{'literal':float(expr)}]
 if '=>' in expr:return [{'kind':'function'}]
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
 array=re.fullmatch(r'(?:Readonly)?Array\s*<(.*)>',expr,re.S)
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
 indexed=re.fullmatch(r"([A-Za-z_$][A-Za-z0-9_$]*)\[['\"]([^'\"]+)['\"]\]",expr)
 if indexed:
  values=native_property_types(indexed.group(1),indexed.group(2))
  if values:return [shape for value in values for shape in accepted_shapes(value,seen+(expr,))]
 name=parser.base_name(expr)
 if name in raw and name not in seen:
  declared=original_declarations.get(name,raw[name])
  if not declared.get('keys'):
   inherited=declared.get('extends_expressions',declared.get('extends',[]))
   records=[parent for parent in inherited if parent.startswith('Dictionary<')]
   if records:return [shape for parent in records for shape in accepted_shapes(parent,seen+(name,))]
  rhs=raw[name].get('rhs')
  if rhs and not rhs.lstrip().startswith('{') and len(parser.split_top(rhs,'&'))==1:return accepted_shapes(rhs,seen+(name,))
  if raw[name].get('keys'):return [{'node':name}]
 return [{'unresolved':expr}]

for name in list(raw):parser.resolve(raw,name,[])
p=root/'inst/schema/echarts-option-6.1.0.json';s=json.loads(p.read_text(encoding='utf-8'));count=0;literal=0
old_projections={name for name,node in s['nodes'].items() if node.get('native_generic_instance')}
for name in old_projections:s['nodes'].pop(name)
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  if spec.get('node') in old_projections:spec.pop('node')

def materialize_generic(expr,name,owner,field,depth=0):
 if depth>8:return None
 fields=generics.properties(expr)
 if not fields:return None
 keys={}
 node={'keys':keys,'open':False,'native_generic_instance':{'owner':owner,'property':field,'source':'echarts@6.1.0/types/dist/shared.d.ts'}}
 s['nodes'][name]=node
 for key,native in fields.items():
  native=generics.expand(native)
  before=set(s['nodes'])
  projected=parser.classify_type(native,s['nodes'],name+'.'+key)
  for added in set(s['nodes'])-before:s['nodes'][added]['native_generic_instance']=node['native_generic_instance']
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
  if not native:continue
  spec['native_type']=native
  if not spec.get('node') and (' & ' in native or native.lstrip().startswith('{')):
   child=materialize_generic(native,name+'.'+key,name,key)
   if child:spec['node']=child;spec['any']=False
  spec['accepted_shapes']=accepted_shapes(native)
  if spec.get('node') in s['nodes'] and (' & ' in native or native.lstrip().startswith('{')):spec['accepted_shapes']=[{'node':spec['node']}]
  if native.lstrip().startswith('{') and spec.get('node') in s['nodes']:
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
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  if spec.get('accepted_shapes'):continue
  if spec.get('node') in s['nodes']:spec['accepted_shapes']=[{'node':spec['node']}]
  elif spec.get('refs'):
   shapes=[shape for ref in spec['refs'] for shape in accepted_shapes(ref)]
   if shapes and not any('unresolved' in shape for shape in shapes):spec['accepted_shapes']=shapes
# Closed structural shapes outrank coarse lexical classification (a callback
# within an object does not make the entire object a function).
for node in s['nodes'].values():
 for spec in node.get('keys',{}).values():
  shapes=spec.get('accepted_shapes',[])
  if not shapes or any('unresolved' in shape for shape in shapes):continue
  derived={}
  for shape in shapes:
   if 'literal' in shape:
    value=shape['literal'];kind='boolean' if type(value) is bool else 'string' if isinstance(value,str) else 'number'
    if kind not in derived:derived[kind]=[]
    if derived[kind] is not None and value not in derived[kind]:derived[kind].append(value)
   else:
    kind=shape.get('kind') or ('array' if 'array' in shape or 'tuple' in shape else 'object' if 'node' in shape or 'record' in shape else None)
    if kind and kind!='null':derived[kind]=None
  spec['value_domains']=derived
s['declaration_semantics']={'source':'echarts@6.1.0/types/dist/shared.d.ts','sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'properties_with_native_type':count,'properties_with_literal_domains':literal,'limitations':['Unknown generic/indexed types remain open','Array element domain and human semantic prose enrichment remain pending']}
if ambient_path:s['declaration_semantics']['browser_ambient_source']={'source':'microsoft/TypeScript@5.9.3/src/lib/dom.generated.d.ts','sha256':hashlib.sha256(ambient_path.read_bytes()).hexdigest(),'domains':ambient_domains}
p.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n');print('Native declared types',count,'literal-constrained properties',literal)
