"""Enrich the existing schema with exact pinned native declaration types and literal domains."""
import json,re,sys,hashlib
from pathlib import Path
import extract_echarts_option_schema as parser
root=Path(__file__).resolve().parents[1];source=Path(sys.argv[1]);text=source.read_text(encoding='utf-8')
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

for name in list(raw):parser.resolve(raw,name,[])
p=root/'inst/schema/echarts-option-6.1.0.json';s=json.loads(p.read_text(encoding='utf-8'));count=0;literal=0
for name,node in s['nodes'].items():
 if node.get('extension_source') or node.get('public_projection_of'):continue
 declaration=raw.get(name,{})
 if name in index_signatures:node['native_index_signature']=index_signatures[name]
 for spec in node.get('keys',{}).values():
  for field in ('native_type','value_domains','description','array_kinds','array_refs','object_values_ref'):spec.pop(field,None)
 for key,spec in node.get('keys',{}).items():
  native=declaration.get('keys',{}).get(key,{}).get('native_type')
  if not native:continue
  spec['native_type']=native
  declared=declaration.get('keys',{}).get(key,{})
  for field in ('array_kinds','array_refs'):
   if declared.get(field):spec[field]=declared[field]
  record=re.fullmatch(r'Dictionary\s*<\s*([A-Za-z_$][A-Za-z0-9_$]*)\s*>',native)
  if record:spec['object_values_ref']=record.group(1)
  description=declaration.get('keys',{}).get(key,{}).get('description')
  if description:spec['description']=description
  spec['value_domains']=domains(native);count+=1
  if any(v is not None for v in spec['value_domains'].values()):literal+=1
s['declaration_semantics']={'source':'echarts@6.1.0/types/dist/shared.d.ts','sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'properties_with_native_type':count,'properties_with_literal_domains':literal,'limitations':['Unknown generic/indexed types remain open','Array element domain and human semantic prose enrichment remain pending']}
p.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n');print('Native declared types',count,'literal-constrained properties',literal)
