"""Generate actual public signatures from the existing pinned ECharts authority.
No renderer, observations, or arbitrary keyword acceptance is generated here.
"""
from pathlib import Path
import json,re,keyword,hashlib
ROOT=Path(__file__).resolve().parents[1]
PATH=ROOT/'inst/schema/echarts-option-6.1.0.json'
s=json.loads(PATH.read_text(encoding='utf-8'));nodes=s['nodes'];nodes={k:v for k,v in nodes.items() if not v.get('public_projection_of')};s['nodes']=nodes
# Public projections are generated from this same authority, not a second registry.
preferred={'TitleOption':'TitleStyle','LineStyleOption':'LineStyle','ItemStyleOption':'ItemStyle','TooltipOption':'TooltipStyle','LegendComponentOption':'LegendStyle','DataZoomComponentOption':'DataZoomStyle','ToolboxComponentOption':'ToolboxStyle','GlobalTextStyleOption':'TextStyle'}
axis_names=[x for x in ['XAxisOption','YAxisOption','RadiusAxisOption','AngleAxisOption','SingleAxisOption','ParallelAxisOption'] if x in nodes]
nodes['PlotEngineAxisOption']={'keys':{k:v for n in axis_names for k,v in nodes[n]['keys'].items()},'open':False,'public_projection_of':axis_names}
preferred['PlotEngineAxisOption']='AxisStyle'
used={v:k for k,v in preferred.items()};names=dict(preferred)
for node,rec in sorted(nodes.items()):
 if not rec.get('keys') or node in names or node.startswith('PlotEngine') or any(not k.isidentifier() for k in rec['keys']):continue
 base=re.sub(r'\$([0-9]+)',r'Variant\1',node);base=re.sub(r'Option(?=Variant|$)','',base);base=''.join(x[:1].upper()+x[1:] for x in re.split(r'[^A-Za-z0-9]+',base) if x)
 name=base if base.endswith('Style') else base+'Style'
 if name in used:name=re.sub('[^A-Za-z0-9]','',node)+'Style'
 assert name not in used,(node,name)
 names[node]=name;used[name]=node
flatten={k:'textStyle.'+k for k in nodes.get('TitleTextStyleOption',{}).get('keys',{}) if k not in nodes['TitleOption']['keys']}
public={}
for node,name in names.items():
 props=dict(nodes[node]['keys']);extra={}
 if name=='TitleStyle':
  for k,path in flatten.items():props[k]=nodes['TitleTextStyleOption']['keys'][k];extra[k]=path
 public[name]={'node':node,'properties':props,'mappings':extra,'targets':(['axis','index'] if name=='AxisStyle' else [])}
# Single exported targeting object; its explicit union retains family applicability.
serieskeys={k:v for n in s['series_types'].values() for k,v in nodes[n].get('keys',{}).items()}
serieskeys.pop('series',None)
public['SeriesStyle']={'node':'PlotEngineSeriesTarget','properties':serieskeys,'mappings':{},'targets':['series']}
nodes['PlotEngineSeriesTarget']={'keys':serieskeys,'open':False,'public_projection_of':list(s['series_types'].values())}
# Nested component constructors remain typed and directly discoverable.
public['SeriesStyle']['components']={names[r]:k for k,sp in serieskeys.items() for r in sp.get('refs',[]) if r in names and nodes[r].get('keys') and k not in {'data','encode','dimensions'}}
# Preserve ordinary required names for common components.
public['SeriesStyle']['components'].update({'LineStyle':'lineStyle','ItemStyle':'itemStyle'})
s['public_api']={'version':'1.0.0','generated_by':'tools/build_plotengine_api.py','constructors':public,'python_keyword_rule':'canonical name + underscore only for Python keywords','keyword_conflicts':[{'node':n,'property':k,'python':k+'_','r':k} for n,rec in nodes.items() for k in rec.get('keys',{}) if keyword.iskeyword(k)],'title_flattening':flatten,'extensions_pending':['echarts-gl@2.1.0'],'type_authority':'echarts@6.1.0/types/dist/shared.d.ts'}
PATH.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n')
assets=ROOT/'python/src/plotengine/assets';assets.mkdir(parents=True,exist_ok=True);(assets/PATH.name).write_bytes(PATH.read_bytes())
def ann(sp):
 kinds=set(sp.get('kinds',[]));refs=sp.get('refs',[])
 for r in refs:kinds.update(nodes.get(r,{}).get('primitives',[]))
 types=[]
 for k in sorted(kinds):
  if k in {'number','string','boolean','function'}:types.append({'number':'float','string':'str','boolean':'bool','function':'Callable[..., object]'}[k])
 types.extend(names[r] for r in refs if r in names)
 if sp.get('node') in names:types.append(names[sp['node']])
 if sp.get('array') or sp.get('nested'):types.append('Sequence[object]')
 if sp.get('any') or not types:types.append('object')
 return ' | '.join(dict.fromkeys(types))+ ' | None'
py=['"""Generated explicit PlotEngine ECharts configuration constructors."""','from __future__ import annotations','from typing import Callable, Sequence','from ._configuration import Configuration, UNSET, _configuration','']
r=['# Generated from inst/schema/echarts-option-6.1.0.json. Do not hand-edit.']
exports=[];audit=[]
for name,rec in public.items():
 props=rec['properties'];targets=rec['targets'];components=rec.get('components',{});keys=targets+list(props)+[x for x in components if x not in props]
 assert len(set(keys))==len(keys),(name,keys)
 pnames=[k+'_' if keyword.iskeyword(k) else k for k in keys]
 py.append('class '+name+'(Configuration):')
 py.append('    def __init__(self, *, '+', '.join(n+': '+(ann(props[k]) if k in props else (k if k in components else 'str | int | Configuration | Sequence[Configuration] | None'))+' = UNSET' for k,n in zip(keys,pnames))+') -> None:')
 py.append('        """'+name+' native '+rec['node']+'. Omitted fields inherit; None explicitly clears.\n\n'+''.join('    '+n+': native '+rec['mappings'].get(k,k)+'. '+('Target selector, not a native option.' if k in targets else 'Accepted schema: '+json.dumps(props.get(k,{}),sort_keys=True).replace('"','\''))+'\n' for k,n in zip(keys,pnames))+'        """')
 py.append('        self._initialize('+repr(name)+', {k:v for k,v in locals().items() if k != \"self\"})\n')
 r.append(name+' <- function('+','.join('`'+k+'`=.pe_missing' for k in keys)+') .pe_configuration('+json.dumps(name)+',as.list(environment()))')
 exports.append(name)
 for k in keys:
  audit.append({'native_node':rec['node'],'native_property':rec['mappings'].get(k,components.get(k,k)),'constructor':name,'formal_R':k,'formal_Python':k+'_' if keyword.iskeyword(k) else k,'accepted_schema':props.get(k,{}),'R_signature_generated':True,'Python_signature_generated':True,'native_mapping':'generated; runtime qualification pending','documentation':'mapping/types generated; full semantic prose audit pending','automated_test':'pending','applicable_chart_families':[typ for typ,n in s['series_types'].items() if k in nodes[n].get('keys',{})]})
(ROOT/'python/src/plotengine/styles.py').write_text('\n'.join(py)+'\n__all__='+repr(exports)+'\n',encoding='utf-8',newline='\n')
(ROOT/'R/zzzz_plotengine_styles.R').write_text('\n'.join(r)+'\n',encoding='utf-8',newline='\n')
(ROOT/'inst/config/plotengine-coverage-1.0.0.json').write_text(json.dumps({'source_schema_sha256':hashlib.sha256(PATH.read_bytes()).hexdigest(),'native_nodes':len(nodes),'native_property_declarations':sum(len(n.get('keys',{})) for n in nodes.values() if not n.get('public_projection_of')),'configuration_constructors':len(exports),'properties':audit,'uncovered_extension':'echarts-gl@2.1.0 source/type expansion pending','complete':False},indent=2),encoding='utf-8',newline='\n')
# Build native help for every formal; semantic enrichment is tracked, not falsely marked complete.
helpdir=ROOT/'man';helpdir.mkdir(exist_ok=True)
for name,rec in public.items():
 keys=rec['targets']+list(rec['properties'])+[k for k in rec.get('components',{}) if k not in rec['properties']]
 rd=['\\name{'+name+'}','\\alias{'+name+'}','\\title{'+name+' native ECharts configuration}','\\description{Typed configuration for '+rec['node'].replace('_','\\_')+'. Omission inherits existing values; explicit NULL clears a value.}','\\usage{'+name+'('+', '.join('`'+k+'` = .pe_missing' for k in keys)+')}','\\arguments{']
 for k in keys:rd.append('\\item{'+k.replace('_','\\_')+'}{Native '+rec['mappings'].get(k,rec.get('components',{}).get(k,k)).replace('_','\\_')+'. Schema types: \\code{'+','.join(rec['properties'].get(k,{}).get('kinds',[]))+'}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}')
 rd+=['}','\\value{An immutable typed PlotEngine configuration value.}','\\seealso{\\code{Update}, \\code{Lines}}']
 (helpdir/(name+'.Rd')).write_text('\n'.join(rd)+'\n',encoding='utf-8',newline='\n')
print('Generated',len(exports),'configuration constructors and',len(audit),'explicit formal mappings')
