"""Enrich the existing GL authority with hash-bound official native option declarations.
Docs extend model defaults; no calculations, renderer or separate configuration registry.
The unversioned manual is recorded as documentation evidence, not substituted for pinned runtime source.
"""
from pathlib import Path
import json,re,sys,hashlib,tarfile
root=Path(__file__).resolve().parents[1]
evidence=Path(sys.argv[1]);schema=root/'inst/schema/echarts-option-6.1.0.json'
s=json.loads(schema.read_text(encoding='utf-8'));nodes=s['nodes']
records=json.loads((evidence/'GL-PARTS-SOURCES-COMPLETE.json').read_text(encoding='utf-8'))
# Exact GL models provide inherited axis semantics; docs enumerate their native leaves.
axis_source='package/src/component/grid3D/axis3DDefault.js'
with tarfile.open(evidence/'echarts-gl-2.1.0.tgz') as archive:
 axis_hash=hashlib.sha256(archive.extractfile(axis_source).read()).hexdigest()
for dim in 'xyz':
 name=dim.upper()+'Axis3DOption'
 nodes.setdefault(name,{'keys':{},'open':True,'extension_source':axis_source,'source_sha256':axis_hash})
 s['nodes']['EChartsOption']['keys'][dim+'Axis3D']={'any':False,'array':True,'component_array':True,'kinds':[],'refs':[name]}
 if dim+'Axis3D' not in s['axis_components']:s['axis_components'].append(dim+'Axis3D')
count=0;read=[]
for rec in records:
 raw=(evidence/'gl-option-parts'/rec['name']).read_bytes()
 assert hashlib.sha256(raw).hexdigest()==rec['sha256'],rec['name']
 text=raw.decode('utf-8');head=re.search(r'^# option-gl\.(\S+)',text,re.M)
 if not head:continue
 component=head.group(1)
 if component.startswith('series-'):node=s['series_types'].get(component[7:])
 else:
  refs=nodes['EChartsOption']['keys'].get(component,{}).get('refs',[]);node=refs[0] if refs else None
 if not node:continue
 matches=list(re.finditer(r'^#{2,}\s+([A-Za-z][A-Za-z0-9_.]*)\s*$',text,re.M))
 for i,m in enumerate(matches):
  path=m.group(1).split('.');body=text[m.end():matches[i+1].start() if i+1<len(matches) else len(text)]
  tm=re.search(r'\*\*Type\*\*:\s*`([^`]+)`',body);native_type=tm.group(1) if tm else None
  parent=node
  for part in path[:-1]:
   owner=nodes[parent]['keys'].setdefault(part,{'any':False,'array':False,'kinds':[],'refs':[]})
   refs=owner.get('refs',[]);child=owner.get('node') or (refs[0] if refs and refs[0] in nodes and nodes[refs[0]].get('keys') else None)
   if not child:
    child=parent+'.'+part;owner['node']=child;owner['any']=False
   nodes.setdefault(child,{'keys':{},'open':True,'extension_source':nodes[node].get('extension_source')})
   parent=child
  leaf=path[-1];old=nodes[parent]['keys'].get(leaf)
  spec=dict(old or {'any':True,'array':False,'kinds':[],'refs':[]})
  spec['documentation_source']=rec['url'];spec['documentation_sha256']=rec['sha256']
  if native_type:
   spec['native_type']=native_type
   kinds=[]
   for token in re.findall(r'[A-Za-z]+',native_type):
    kind={'number':'number','Number':'number','boolean':'boolean','Boolean':'boolean','string':'string','String':'string','Color':'string','Function':'function','Object':'object','Array':'array'}.get(token)
    if kind and kind not in kinds:kinds.append(kind)
   spec['kinds']=list(dict.fromkeys(spec.get('kinds',[])+[x for x in kinds if x not in ('array','object')]))
   if 'array' in kinds:spec['array']=True
   shapes=[]
   # The manual's declared type complements pinned defaults; it is never
   # substituted for the pinned engine or reported as runtime qualification.
   for token in native_type.split('|'):
    token=token.strip()
    kind={'number':'number','Number':'number','boolean':'boolean','Boolean':'boolean','string':'string','String':'string','Color':'string','Function':'function'}.get(token)
    if kind:shapes.append({'kind':kind})
    elif token=='Array':shapes.append({'array':[{'unresolved':'GL manual array element declaration'}]})
    elif token=='Object':
     child=spec.get('node') or next((r for r in spec.get('refs',[]) if r in nodes and nodes[r].get('keys')),None)
     shapes.append({'node':child} if child else {'unresolved':'GL manual open object'})
    else:shapes.append({'unresolved':token})
   if shapes:
    spec['accepted_shapes']=shapes
    spec['any']=False
    spec['type_status']='official manual type plus pinned model path; native execution tracked separately'

   if 'object' in kinds and not spec.get('node') and not spec.get('refs'):
    child=parent+'.'+leaf;nodes.setdefault(child,{'keys':{},'open':True,'extension_source':nodes[node].get('extension_source')});spec['node']=child
  prose=re.sub(r'^- \*\*.*?\*\*:.*$','',body,flags=re.M).strip()
  if prose:spec['description']=prose
  nodes[parent]['keys'][leaf]=spec;count+=1
 read.append(rec)
# Resolve important manual unions from exact pinned runtime consumers.
with tarfile.open(evidence/'echarts-gl-2.1.0.tgz') as archive:
 orbit_path='package/src/util/OrbitControl.js';orbit=archive.extractfile(orbit_path).read()
 material_path='package/src/util/graphicGL.js';material=archive.extractfile(material_path).read()
 camera_source={'path':orbit_path,'sha256':hashlib.sha256(orbit).hexdigest()}
 material_source={'path':material_path,'sha256':hashlib.sha256(material).hexdigest()}
 orbit_text=orbit.decode('utf-8');material_text=material.decode('utf-8')
 projection=re.findall(r"projection !== '([^']+)'",orbit_text)
 assert projection==['perspective','orthographic','isometric']
 assert "this.autoRotateDirection !== 'cw' && this.autoRotateDirection !== 'ccw'" in orbit_text
 assert "typeof uvRepeat === 'number'" in material_text
 number={'kind':'number'}
 pair={'tuple':[{'shapes':[number],'optional':False,'rest':False} for _ in range(2)]}
 center={'tuple':[{'shapes':[number],'optional':False,'rest':False} for _ in range(3)]}
 for name,node in nodes.items():
  keys=node.get('keys',{})
  if name.endswith('.viewControl'):
   corrections={'projection':[{'literal':v} for v in projection],
    'autoRotateDirection':[{'literal':'cw'},{'literal':'ccw'}],
    'panMouseButton':[{'literal':v} for v in ['left','middle','right']],
    'rotateMouseButton':[{'literal':v} for v in ['left','middle','right']],
    'rotateSensitivity':[number,pair],'panSensitivity':[number,pair],'center':[center]}
   for key,shapes in corrections.items():
    if key not in keys:continue
    keys[key]['accepted_shapes']=shapes;keys[key]['any']=False
    keys[key]['semantic_source']=camera_source
    keys[key]['type_status']='pinned OrbitControl consumer and official manual; native execution tracked separately'
  if name.endswith(('Material','MaterialStyle')):
   for key in ['textureTiling','textureOffset']:
    if key in keys:
     keys[key]['accepted_shapes']=[number,pair];keys[key]['any']=False
     keys[key]['semantic_source']=material_source
     keys[key]['type_status']='pinned graphicGL scalar-or-vector consumer; native execution tracked separately'
s['extensions']['echarts-gl']['manual_enrichment']={'sources':read,'property_declarations':count,'axis_source':{'path':axis_source,'sha256':axis_hash},'limitations':['Official manual is not a pinned 2.1.0 declaration file; source defaults remain pinned.','Open/default-only properties are not falsely marked exhaustively typed.','Native-path execution and chart-specific qualification remain separately tracked.']}
schema.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n')
print('Official GL declarations',count,'documents',len(read))
