"""Extend the existing authority from exact pinned GL model defaults.
Defaults are a source-backed lower bound, not a complete accepted-value type declaration.
The inventory keeps missing semantic/native-path qualification explicit.
"""
import json,re,tarfile,hashlib,sys
from pathlib import Path
from extract_echarts_option_schema import split_top

def strip_comments(text):
 return re.sub(r'("(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`(?:\\.|[^`\\])*`)|/\*.*?\*/|//[^\r\n]*',lambda m:m.group(1) or "",text,flags=re.S)
root=Path(__file__).resolve().parents[2]
archive=Path(sys.argv[1]);t=tarfile.open(archive,'r:gz');schema=root/'inst/schema/echarts-option-6.1.0.json';s=json.loads(schema.read_text(encoding='utf-8'));nodes=s['nodes']

def obj(text,start):
 depth=0;quote=None;escape=False
 for i in range(start,len(text)):
  c=text[i]
  if quote:
   if escape:escape=False
   elif c=='\\':escape=True
   elif c==quote:quote=None
   continue
  if c in "\"'`":quote=c
  elif c=='{':depth+=1
  elif c=='}':
   depth-=1
   if not depth:return text[start+1:i]
 raise ValueError('Unbalanced native object')

def build(body,name,source):
 keys={}
 for part in split_top(body,','):
  pair=split_top(part,':')
  if len(pair)<2:continue
  k=pair[0].strip().strip("\"'");v=':'.join(pair[1:]).strip()
  if not re.fullmatch(r'[A-Za-z_$][A-Za-z0-9_$]*',k):continue
  spec={'any':True,'array':False,'kinds':[],'refs':[],'source':source,'type_status':'native default observed; accepted union not exhaustively declared'}
  if v.startswith('{'):
   child=name+'.'+k;build(obj(v,0),child,source);spec.update(any=False,node=child)
  elif v.startswith('['):spec['array']=True
  elif v.startswith(("'",'"')):spec['kinds']=['string']
  elif v in ('true','false'):spec['kinds']=['boolean']
  elif re.fullmatch(r'-?[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?',v):spec['kinds']=['number']
  elif v.startswith('function'):spec['kinds']=['function']
  keys[k]=spec
 nodes[name]={'keys':keys,'open':True,'extension_source':source}
 return keys

sources={}
for member in t.getnames():
 if not member.startswith('package/src/') or not member.endswith('.js'):continue
 if not (member.endswith('Series.js') or member.endswith('Model.js') or '/component/common/' in member):continue
 raw=t.extractfile(member).read();text=strip_comments(raw.decode('utf-8'));m=re.search(r'defaultOption\s*:\s*\{',text)
 if not m:continue
 stem=Path(member).stem;name=stem.replace('Model','').replace('Series','Series')+'Option'
 try:keys=build(obj(text,m.end()-1),name,member)
 except ValueError as exc:raise ValueError(member+": "+str(exc)) from exc
 sources[stem]={'node':name,'path':member,'sha256':hashlib.sha256(raw).hexdigest(),'text':text}
# GL explicitly merges these native default mixins into model prototypes.
for stem,rec in sources.items():
 for mixin in ('componentShadingMixin','componentViewControlMixin','componentLightMixin','componentPostEffectMixin'):
  if stem!=mixin and mixin in rec['text'] and mixin in sources:
   inherited=nodes[sources[mixin]['node']]['keys'];nodes[rec['node']]['keys']={**inherited,**nodes[rec['node']]['keys']}
 if stem.endswith('Series'):
  kind=stem[:-6];kind=kind[0].lower()+kind[1:]
  s['series_types'][kind]=rec['node']
  common=nodes.get('SeriesOption',{}).get('keys',{})
  nodes[rec['node']]['keys']={**common,**nodes[rec['node']]['keys']}
 elif stem in ('Grid3DModel','Geo3DModel','GlobeModel','Mapbox3DModel','Maptalks3DModel'):
  key=stem[:-5];key=key[0].lower()+key[1:]
  nodes['EChartsOption']['keys'][key]={'any':False,'array':True,'component_array':True,'kinds':[],'refs':[rec['node']]}
s['extensions']={'echarts-gl':{'version':'2.1.0','archive_sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'basis':'native model defaultOption and declared prototype mixins','coverage_complete':False,'limitations':['No upstream TypeScript declarations in package','Accepted unions, source get paths, axis defaults and inherited base series semantics require further expansion'],'models':[{k:v for k,v in rec.items() if k!='text'} for rec in sources.values()]}}
schema.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n')
print('GL source-backed model nodes',len(sources),'total authority nodes',len(nodes),'coverage remains explicitly incomplete')
