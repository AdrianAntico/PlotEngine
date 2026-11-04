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
# Bind the manual's open Array leaves to their native roles. This is a
# portable-value/shape contract, not proof of every GL rendering effect.
with tarfile.open(evidence/'echarts-gl-2.1.0.tgz') as archive:
 surface_path='package/src/chart/surface/SurfaceView.js';surface_bytes=archive.extractfile(surface_path).read()
 assert b"seriesModel.get('dataShape')" in surface_bytes and b'dataShape[0]' in surface_bytes and b'dataShape[1]' in surface_bytes
 shape_source={'path':surface_path,'sha256':hashlib.sha256(surface_bytes).hexdigest()}
 positive={'kind':'integer','minimum':1}
 data_shape={'tuple':[{'shapes':[positive],'optional':False,'rest':False} for _ in range(2)]}
 for name,node in nodes.items():
  for key,spec in node.get('keys',{}).items():
   if key=='dataShape' and spec.get('source')=='package/src/chart/surface/SurfaceSeries.js':
    spec['accepted_shapes']=[data_shape];spec['any']=False;spec['semantic_source']=shape_source;spec['native_type']='[number, number] (positive integer rows, columns)'
    spec['type_status']='pinned SurfaceView row/column geometry contract; native effect qualification separate'
   if 'GL manual array element declaration' not in str(spec.get('accepted_shapes',[])):continue
   child=spec.get('node')
   if child in nodes and nodes[child].get('keys'):
    replacement=[{'node':child}]
    if key in ('data','value','nodes'):replacement.append({'kind':'native_value','declaration':'native supplied data'})
   elif key in ('edgeWeight','nodeWeight','symbolSize'):replacement=[number]
   elif key=='color':replacement=[{'kind':'string'}]
   elif key in ('coords',):replacement=[{'array':[{'kind':'native_value','declaration':'native supplied coordinates'}]}]
   elif key in ('data','value','nodes','edges','links'):replacement=[{'kind':'native_value','declaration':'native supplied data'}]
   else:continue
   spec['accepted_shapes']=[{'array':replacement} if 'array' in shape and 'GL manual array element declaration' in str(shape) else shape for shape in spec['accepted_shapes']]
   spec['type_status']='native manual array role with finite portable values/typed elements; native effect qualification separate'
 for name,node in nodes.items():
  for key in ('targetCoord','gravityCenter'):
   spec=node.get('keys',{}).get(key)
   if spec and 'GL manual array element declaration' in str(spec.get('accepted_shapes',[])):
    spec['accepted_shapes']=[pair];spec['any']=False
  if name=='Mapbox3DOption' and 'center' in node['keys']:
   node['keys']['center']['accepted_shapes']=[pair];node['keys']['center']['any']=False
# Source-consumer repair for fields without an upstream declaration.
with tarfile.open(evidence/'echarts-gl-2.1.0.tgz') as archive:
 material=archive.extractfile('package/src/util/graphicGL.js').read()
 assert all(("shading === '"+kind+"'").encode() in material for kind in ('realistic','lambert','color','hatching'))
 texture=archive.extractfile('package/src/chart/flowGL/VectorFieldParticleSurface.js').read()
 assert b"setTextureImage('colorTexture', colorTextureImg" in texture
 for name,node in nodes.items():
  for key,spec in node.get('keys',{}).items():
   path=spec.get('source')
   if key in ('progressive','progressiveThreshold') and path:
    body=archive.extractfile(path).read()
    if re.search(rb'\b'+key.encode()+rb'\s*:\s*[0-9]+e[0-9]+',body):
     spec.update(accepted_shapes=[{'kind':'number'}],any=False,native_type='number',semantic_source={'path':path,'sha256':hashlib.sha256(body).hexdigest()})
   if key=='shading' and path=='package/src/component/common/componentShadingMixin.js':
    spec.update(accepted_shapes=[{'literal':kind} for kind in ('color','lambert','realistic','hatching')],any=False,native_type="'color' | 'lambert' | 'realistic' | 'hatching'",semantic_source={'path':'package/src/util/graphicGL.js','sha256':hashlib.sha256(material).hexdigest()})
   if key=='colorTexture' and path=='package/src/chart/flowGL/FlowGLSeries.js':
    spec.update(accepted_shapes=[{'kind':'string'},{'kind':'host_object','native_type':'HTMLImageElement','transport':'explicit trusted JS expression'},{'kind':'host_object','native_type':'HTMLCanvasElement','transport':'explicit trusted JS expression'}],any=False,native_type='string | HTMLImageElement | HTMLCanvasElement',semantic_source={'path':'package/src/chart/flowGL/VectorFieldParticleSurface.js','sha256':hashlib.sha256(texture).hexdigest()})
   if name=='Maptalks3DOption' and key=='center':
    spec.update(accepted_shapes=[pair],any=False,native_type='[number, number]',type_status='native model [0,0] and setCenter consumer; browser geometry qualification separate')

# These two upstream defaults have no source consumer. They are not working
# public configuration capabilities and must not survive as misleading knobs.
with tarfile.open(evidence/'echarts-gl-2.1.0.tgz') as archive:
 gl_sources={member.name:archive.extractfile(member).read().decode('utf-8') for member in archive.getmembers() if member.name.startswith('package/src/') and member.name.endswith('.js')}
 for node_name,key in [('GraphGLSeriesOption','center'),('GraphGLSeriesOption.forceAtlas2','initLayout')]:
  node=nodes[node_name]
  source_path='package/src/chart/graphGL/GraphGLSeries.js'
  declarations=[path for path,body in gl_sources.items() if re.search(r'\b'+key+r'\s*:\s*null',body) and '/graphGL/' in path]
  readers=[path for path,body in gl_sources.items() if '/graphGL/' in path and re.search(r"(?:get|getModel|option)\s*(?:\(\s*['\"](?:forceAtlas2\.)?"+key+r"['\"]|\.\s*"+key+r"\b|\[\s*['\"]"+key+r"['\"]\s*\])",body)]
  assert declarations==[source_path] and not readers,(key,declarations,readers)
  if key in node.get('keys',{}):node['keys'].pop(key)
  node.setdefault('native_inert_defaults',{})[key]={'source':source_path,'sha256':hashlib.sha256(gl_sources[source_path].encode()).hexdigest(),'consumer_search':'all pinned package/src/chart/graphGL JS files; get/getModel/option access','consumers':readers,'public_disposition':'removed nonfunctional upstream default; not a public configuration capability'}

s['extensions']['echarts-gl']['manual_enrichment']={'sources':read,'property_declarations':count,'axis_source':{'path':axis_source,'sha256':axis_hash},'limitations':['Official manual is not a pinned 2.1.0 declaration file; source defaults remain pinned.','Open/default-only properties are not falsely marked exhaustively typed.','Native-path execution and chart-specific qualification remain separately tracked.']}
schema.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n')
print('Official GL declarations',count,'documents',len(read))
