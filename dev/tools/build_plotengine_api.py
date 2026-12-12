"""Generate actual public signatures from the existing pinned ECharts authority.
No renderer, observations, or arbitrary keyword acceptance is generated here.
"""
from pathlib import Path
import json,re,keyword,hashlib
ROOT=Path(__file__).resolve().parents[2]
PATH=ROOT/'inst/schema/echarts-option-6.1.0.json'
s=json.loads(PATH.read_text(encoding='utf-8'));nodes=s['nodes'];nodes={k:v for k,v in nodes.items() if not v.get('public_projection_of')};s['nodes']=nodes
from extend_plotengine_native_public import apply_supported_public_fields
apply_supported_public_fields(s,ROOT)
# Public projections are generated from this same authority, not a second registry.
preferred={'TitleOption':'TitleStyle','LineStyleOption':'LineStyle','ItemStyleOption':'ItemStyle','TooltipOption':'TooltipStyle','LegendComponentOption':'LegendStyle','DataZoomComponentOption':'DataZoomStyle','ToolboxComponentOption':'ToolboxStyle','GlobalTextStyleOption':'TextStyle'}
preferred.update({k:v for k,v in {'Grid3DOption':'Grid3DStyle','componentViewControlMixinOption.viewControl':'ViewControlStyle','componentLightMixinOption.light':'LightStyle','componentPostEffectMixinOption.postEffect':'PostEffectStyle','componentShadingMixinOption.realisticMaterial':'RealisticMaterialStyle','componentShadingMixinOption.lambertMaterial':'LambertMaterialStyle'}.items() if k in nodes})
def union_properties(node_names):
 result={}
 for n in node_names:
  for k,spec in nodes[n].get('keys',{}).items():
   if k not in result:result[k]=dict(spec);continue
   old=result[k];merged=dict(old)
   for field in ('kinds','refs','array_kinds','array_refs','nested_kinds','nested_refs'):merged[field]=list(dict.fromkeys(old.get(field,[])+spec.get(field,[])))
   for field in ('any','array','nested'):merged[field]=bool(old.get(field) or spec.get(field))
   domains={}
   for kind in sorted(set(old.get('value_domains',{}))|set(spec.get('value_domains',{}))):
    a=old.get('value_domains',{}).get(kind);b=spec.get('value_domains',{}).get(kind)
    domains[kind]=None if (kind in old.get('value_domains',{}) and a is None) or (kind in spec.get('value_domains',{}) and b is None) else list(dict.fromkeys((a or [])+(b or [])))
   merged['value_domains']=domains
   merged['native_type']=' | '.join(dict.fromkeys(v for v in (old.get('native_type'),spec.get('native_type')) if v))
   child_nodes=list(dict.fromkeys([v for v in [old.get('node'),spec.get('node')] if v]))
   merged['refs']=list(dict.fromkeys(merged.get('refs',[])+child_nodes))
   if len([n for n in merged['refs'] if nodes.get(n,{}).get('keys')])>1:merged.pop('node',None)
   if old.get('accepted_shapes') or spec.get('accepted_shapes'):
    combined=old.get('accepted_shapes',[])+spec.get('accepted_shapes',[])
    merged['accepted_shapes']=list({json.dumps(x,sort_keys=True):x for x in combined}.values())
   result[k]=merged
 return result
# Restore value types on the pre-existing native series union; keep its field set.
if 'SeriesAny' in nodes:
 combined=union_properties(s['series_types'].values())
 nodes['SeriesAny']['keys']={k:combined.get(k,v) for k,v in nodes['SeriesAny']['keys'].items()}
axis_names=[x for x in ['XAXisOption','YAXisOption','RadiusAxisOption','AngleAxisOption','SingleAxisOption','ParallelAxisOption','XAxis3DOption','YAxis3DOption','ZAxis3DOption'] if x in nodes]
nodes['PlotEngineAxisOption']={'keys':union_properties(axis_names),'open':False,'public_projection_of':axis_names}
preferred['PlotEngineAxisOption']='AxisStyle'
used={v:k for k,v in preferred.items()};names=dict(preferred)
for node,rec in sorted(nodes.items()):
 if rec.get('native_instance_type') or rec.get('native_callable_type') or rec.get('native_callback_input'):continue
 if not rec.get('keys') or node in names or node.startswith('PlotEngine') or any(not k.isidentifier() for k in rec['keys']):continue
 base=re.sub(r'\$([0-9]+)',r'Variant\1',node);base=re.sub(r'Option(?=Variant|$)','',base);base=''.join(x[:1].upper()+x[1:] for x in re.split(r'[^A-Za-z0-9]+',base) if x)
 name=base if base.endswith('Style') else base+'Style'
 if name in used:name=re.sub('[^A-Za-z0-9]','',node)+'Style'
 assert name not in used,(node,name)
 names[node]=name;used[name]=node
# Title typography is authored recursively through TextStyleParams. Do not
# retain flattened convenience aliases on the title component.
flatten={}
public={}
for node,name in names.items():
 props=dict(nodes[node]['keys']);extra={}
 if name=='TitleStyle':
  for k,path in flatten.items():props[k]=nodes['TitleTextStyleOption']['keys'][k];extra[k]=path
 public[name]={'node':node,'properties':props,'mappings':extra,'targets':(['axis','index'] if name=='AxisStyle' else [])}
# Single exported targeting object; its explicit union retains family applicability.
serieskeys=union_properties(s['series_types'].values())
serieskeys.pop('series',None)
public['SeriesStyle']={'node':'PlotEngineSeriesTarget','properties':serieskeys,'mappings':{},'targets':['series']}
nodes['PlotEngineSeriesTarget']={'keys':serieskeys,'open':False,'public_projection_of':list(s['series_types'].values())}
# Nested component constructors remain typed and directly discoverable.
public['SeriesStyle']['components']={names[r]:k for k,sp in serieskeys.items() for r in sp.get('refs',[]) if r in names and nodes[r].get('keys') and k not in {'data','encode','dimensions'}}
# Preserve ordinary required names for common components.
public['SeriesStyle']['components'].update({'LineStyle':'lineStyle','ItemStyle':'itemStyle'})
from plotengine_native_names import project_native_names
public,names,naming = project_native_names(s, public, union_properties)
# This extraction tool predates the finalized private public API. Refuse before
# overwriting it; schema extraction is not permission to revive retired syntax.
if s.get('public_api',{}).get('host_configuration'):
 raise SystemExit('Finalized typed API present: native extraction must be projected explicitly and pass check_configuration_consistency.py; refusing destructive legacy regeneration.')
s['public_api']={'version':'1.0.0','generated_by':'dev/tools/build_plotengine_api.py','constructors':public,'naming':naming,'python_keyword_rule':'canonical name + underscore only for Python keywords','keyword_conflicts':[{'node':n,'property':k,'python':k+'_','r':k} for n,rec in nodes.items() for k in rec.get('keys',{}) if keyword.iskeyword(k)],'title_flattening':flatten,'extensions_pending':['echarts-gl@2.1.0 full accepted-value/path audit'],'type_authority':'echarts@6.1.0/types/dist/shared.d.ts'}
PATH.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n')
assets=ROOT/'python/src/plotengine/assets';assets.mkdir(parents=True,exist_ok=True);(assets/PATH.name).write_bytes(PATH.read_bytes())
from plotengine_codegen import python_annotation
def ann(sp,key=None):
 local=dict(names)
 if key in public:
  for ref in naming['property_nodes'].get(key,[]):local[ref]=key
 result=python_annotation(sp,nodes,local)
 if key in public and naming['property_nodes'].get(key) and key not in result.replace('[',' ').replace(']',' ').replace('|',' ').split():result=key+' | '+result
 # Expand only scalar-native leaf declarations; native arrays stay atomic.
 from plotengine_native_names import target_leaf
 if target_leaf(sp):result=result+' | Sequence['+result+'] | Mapping[str, '+result+' | None]'
 return result+' | perTarget'
py=['"""Generated explicit PlotEngine ECharts configuration constructors."""','from __future__ import annotations','from typing import Callable, Literal, Mapping, Sequence','try:','    from typing import Never','except ImportError:  # Python 3.10: the same uninhabited type.','    from typing import NoReturn as Never','from datetime import date, datetime','from ._configuration import Configuration, NativeValue, UNSET, _configuration, perTarget','from .core import JS','']
r=['# Generated from inst/schema/echarts-option-6.1.0.json. Do not hand-edit.']
exports=[];audit=[]
for name,rec in public.items():
 props=rec['properties'];targets=rec['targets'];components=rec.get('components',{});keys=targets+list(props)+[x for x in components if x not in props]
 assert len(set(keys))==len(keys),(name,keys)
 pnames=[k+'_' if keyword.iskeyword(k) else k for k in keys]
 external=any(k.startswith('__') and not k.endswith('__') for k in pnames)
 indent='    ' if external else '        '
 if not external:py.append('class '+name+'(Configuration):')
 py.append(('def _init_'+name if external else '    def __init__')+'(self, *, '+', '.join(n+': '+(ann(props[k],k) if k in props else (k if k in components else ('Literal['+', '.join(repr(v) for v in s['axis_targets'])+']' if k=='axis' else 'int' if k=='index' else 'str | Sequence[str]' if k=='target' else 'str')))+' = UNSET' for k,n in zip(keys,pnames))+') -> None:')
 doc=name+' native '+rec['node']+'. Omitted fields inherit the native/theme value; None explicitly clears.\n\n'
 doc+='Within series(target=[...]), scalar leaves broadcast; positional values require complete coverage; named values select exact targets. Native arrays stay atomic; perTarget(values=...) disambiguates native-array or object assignments.\n\n'
 for k,n in zip(keys,pnames):
  spec=props.get(k,{})
  purpose=spec.get('description') or ('Selects the existing '+k+' target.' if k in targets else 'Controls native '+rec['mappings'].get(k,k)+'.')
  accepted=spec.get('native_type') or ', '.join(spec.get('kinds',[])) or ('Typed '+k+' configuration' if k in components else 'See explicit type annotation')
  doc+='    '+n+': '+' '.join(purpose.split())+' Accepted: '+' '.join(accepted.split())+'. Native contexts: '+', '.join(spec.get('applicable_native_nodes',rec.get('applicable_native_nodes',[])))+'.\n'
 py.append(indent+repr(doc))
 py.append(indent+'self._initialize('+repr(name)+', {k:v for k,v in locals().items() if k != \"self\"})\n')
 if external:py.append('class '+name+'(Configuration):\n    __init__ = _init_'+name+'\n')
 r.append(name+' <- function('+','.join('`'+k+'`=.pe_missing' for k in keys)+') .pe_configuration('+json.dumps(name)+',as.list(environment()))')
 exports.append(name)
 for k in keys:
  audit.append({'native_node':rec['node'],'native_property':rec['mappings'].get(k,components.get(k,k)),'constructor':name,'formal_R':k,'formal_Python':k+'_' if keyword.iskeyword(k) else k,'accepted_schema':props.get(k,{}),'R_signature_generated':True,'Python_signature_generated':True,'native_mapping':'generated; runtime qualification pending','documentation':'mapping/types generated; full semantic prose audit pending','automated_test':'pending','applicable_chart_families':[typ for typ,n in s['series_types'].items() if k in nodes[n].get('keys',{})]})
(ROOT/'python/src/plotengine/styles.py').write_text('\n'.join(py)+'\n__all__='+repr(exports+['perTarget'])+'\n',encoding='utf-8',newline='\n')
(ROOT/'R/zzzz_plotengine_styles.R').write_text('\n'.join(r)+'\n',encoding='utf-8',newline='\n')
(ROOT/'inst/config/plotengine-coverage-1.0.0.json').write_text(json.dumps({'source_schema_sha256':hashlib.sha256(PATH.read_bytes()).hexdigest(),'native_nodes':len(nodes),'native_property_declarations':sum(len(n.get('keys',{})) for n in nodes.values() if not n.get('public_projection_of')),'configuration_constructors':len(exports),'properties':audit,'uncovered_extension':'GL defaults/manual declarations are present; exhaustive accepted unions and native execution remain pending','declaration_dispositions':{'CallbackDataParams':'Engine-supplied callback input with non-authorable $vars; not a configuration constructor','TooltipPositionCallbackParams':'Engine-supplied callback input with non-authorable $vars; not a configuration constructor','SeriesOption':'Common base properties inherited into native series constructors and SeriesStyle target union'},'complete':False},indent=2),encoding='utf-8',newline='\n')
# Build native help for every formal; semantic enrichment is tracked, not falsely marked complete.
helpdir=ROOT/'man';helpdir.mkdir(exist_ok=True)
# Remove only this generator's obsolete help, never lifecycle or historical docs.
for old_help in (ROOT/'man').glob('*.Rd'):
 if old_help.stem not in public and '\\description{Typed configuration for ' in old_help.read_text(encoding='utf-8'):
  assert old_help.resolve().parent==(ROOT/'man').resolve()
  old_help.unlink()
for name,rec in public.items():
 keys=rec['targets']+list(rec['properties'])+[k for k in rec.get('components',{}) if k not in rec['properties']]
 rd=['\\name{'+name+'}','\\alias{'+name+'}','\\title{'+name+' native ECharts configuration}','\\description{Typed configuration for '+rec['node'].replace('_','\\_')+'. Omission inherits existing values; explicit NULL clears a value.}','\\usage{'+name+'('+', '.join('`'+k+'` = .pe_missing' for k in keys)+')}','\\arguments{']
 def rd_escape(text):return ''.join({'\\':'\\eqn{\\backslash}','{':'\\{','}':'\\}','%':'\\%'}.get(ch,ch) for ch in str(text))
 for k in keys:
  spec=rec['properties'].get(k,{})
  purpose=spec.get('description') or ('Selects the '+k+' target.' if k in rec['targets'] else 'Controls the native '+re.sub(r'([a-z])([A-Z])',r'\1 \2',k).lower()+' setting of '+rec['node']+'.')
  accepted=spec.get('native_type') or ', '.join(spec.get('kinds',[])) or 'Typed nested option, target selector, or native open value as declared.'
  domains=spec.get('value_domains',{});closed={kind:values for kind,values in domains.items() if values is not None}
  detail=purpose+' Native path: '+rec['mappings'].get(k,rec.get('components',{}).get(k,k))+'. Native declaration: '+accepted+'.'
  if closed:detail+=' Literal alternatives: '+json.dumps(closed,ensure_ascii=False)+'. Other declared type alternatives remain available.'
  detail+=' Applicable native nodes: '+', '.join(spec.get('applicable_native_nodes',rec.get('applicable_native_nodes',[])))+'.'
  detail+=' Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.'
  rd.append('\\item{'+rd_escape(k)+'}{'+rd_escape(detail)+'}')
 rd+=['}','\\value{An immutable typed PlotEngine configuration value.}','\\seealso{\\code{Update}, \\code{Lines}}']
 (helpdir/(name+'.Rd')).write_text('\n'.join(line.rstrip() for line in '\n'.join(rd).splitlines())+'\n',encoding='utf-8',newline='\n')
print('Generated',len(exports),'configuration constructors and',len(audit),'explicit formal mappings')
