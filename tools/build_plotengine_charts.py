"""Generate chart/layer/Update signatures from the same pinned authority."""
from pathlib import Path
import json,keyword,hashlib
ROOT=Path(__file__).resolve().parents[1]
p=ROOT/'inst/schema/echarts-option-6.1.0.json';s=json.loads(p.read_text());pub=s['public_api']['constructors'];nodes=s['nodes']
by_node={v['node']:k for k,v in pub.items()}
root=nodes['EChartsOption']['keys'];root_components={};root_candidates={}
for native,sp in root.items():
 if native in ['series','dataset','xAxis','yAxis','radiusAxis','angleAxis','singleAxis','parallelAxis']:continue
 refs=sp.get('refs',[])+([sp['node']] if sp.get('node') else [])
 choices=[by_node[r] for r in refs if r in by_node]
 domains=set(sp.get('value_domains',{}))
 if choices and (sp.get('component_array') or domains=={'object'}):root_candidates[native]=choices[0]
# Ambiguous flattening retains canonical property names and typed nested values.
for native,constructor in root_candidates.items():
 if list(root_candidates.values()).count(constructor)==1:root_components[constructor]=native
# Named concrete component variants are usable directly, not hidden behind
# an untyped or union-wrapper-only root argument.
for native,base in root_candidates.items():
 for member in nodes[pub[base]['node']].get('native_union_members',[]):
  if member in by_node:root_components[by_node[member]]=native
 domains=set(pub[base]['properties'].get('type',{}).get('value_domains',{}).get('string') or [])
 if len(domains)<2:continue
 allowed=set(pub[base]['properties'])
 for name,record in pub.items():
  actual=set(record['properties'].get('type',{}).get('value_domains',{}).get('string') or [])
  if len(actual)==1 and actual<=domains and set(record['properties'])<=allowed:root_components[name]=native
root_components.update({'TitleStyle':'title','LegendStyle':'legend','TooltipStyle':'tooltip','ToolboxStyle':'toolbox','DataZoomStyle':'dataZoom','TextStyle':'textStyle'})
core={'Lines':'line','Bars':'bar','Areas':'line','Points':'scatter'}
# Supplied mathematical role contracts are separate from canonical native properties.
families={
 'Network':('graph',{'relationships':None,'id':'id','label':'label','source':'source','target':'target','x':None,'y':None,'value':None,'relationship_id':None}),
 'Scene':('custom',{'relationships':None,'groups':None,'annotations':None,'relationship_id':None,'layout':None}),
 'Chord':('custom',{'relationships':None,'id':'id','label':'label','source':'source','target':'target','value':'value'}),
 'Transitions':('graph',{'transitions':None,'id':'id','label':'label','source':'source','target':'target','value':None,'x':None,'y':None,'focus':None,'holding':None,'populations':None,'columns':2,'relationship_id':None}),
 'SurfaceViews':('heatmap',{'x':None,'y':None,'z':None,'x_values':None,'y_values':None,'at_x':None,'at_y':None,'domain':None,'columns':2}),
 'Heatmap':('heatmap',{'x':None,'y':None,'value':None,'domain':None}),
 'Candles':('candlestick',{'x':None,'open':'open','close':'close','low':'low','high':'high'}),
 'Pie':('pie',{'label':None,'value':None}),
 'Sankey':('sankey',{'source':'source','target':'target','value':'value'}),
 'Tree':('tree',{'id':'id','parent':'parent','label':None,'value':None}),
 'Treemap':('treemap',{'roots':None,'label':None,'additive':True}),
 'Sunburst':('sunburst',{'roots':None,'label':None,'additive':True}),
 'Parallel':('parallel',{'variables':None,'id':None}),
 'Funnel':('funnel',{'label':None,'value':None}),
 'Gauge':('gauge',{'value':None,'label':None,'min':None,'max':None,'columns':3}),
 'Histogram':('bar',{'lower':None,'upper':None,'count':None,'closure':'unspecified'}),
 'Boxes':('boxplot',{'label':None,'lower':None,'q1':None,'median':None,'q3':None,'upper':None,'id':None,'outliers':None,'outlier_id':None,'outlier_value':'value'}),
 'Diagnostics':('scatter',{'x':None,'y':None,'kind':'residuals'}),
 'Distribution':('line',{'x':None,'y':None,'kind':'density'}),
 'Calendar':('heatmap',{'date':None,'value':None,'date_range':None,'domain':None}),
 'Radar':('radar',{'variables':None,'bounds':None,'label':None}),
 'Forest':('custom',{'label':None,'estimate':None,'lower':None,'upper':None,'reference':None}),
 'Vectors':('custom',{'x':None,'y':None,'xend':None,'yend':None,'id':None}),
 'Ternary':('scatter',{'a':None,'b':None,'c':None,'id':None,'labels':None,'metadata':None}),
 'Surface3D':('surface',{'x':None,'y':None,'z':None}),
 'Points3D':('scatter3D',{'x':None,'y':None,'z':None}),
 'Path3D':('line3D',{'x':None,'y':None,'z':None,'path':None,'order':None}),
 'Bar3D':('bar3D',{'x':None,'y':None,'z':None,'id':None}),
 'Vectors3D':('lines3D',{'x':None,'y':None,'z':None,'xend':None,'yend':None,'zend':None,'id':None}),
}
def surface(kind,include_root=True):
 keys=nodes.get(s['series_types'].get(kind,''),{}).get('keys',{});components=dict(root_components) if include_root else {};native_props={}
 for k,sp in keys.items():
  if k in ('data','id','name','type','encode','dimensions','datasetIndex','datasetId','xAxisIndex','yAxisIndex'):continue
  refs=sp.get('refs',[])+([sp['node']] if sp.get('node') else [])
  choices=[by_node[r] for r in refs if r in by_node]
  if choices and k not in ('color','symbol','symbolSize','symbolRotate','symbolOffset','labelLayout'):
   components.setdefault('ItemStyle' if k=='itemStyle' else 'LineStyle' if k=='lineStyle' else choices[0],k)
  else:native_props[k]=sp
 if include_root:
  for k,sp in root.items():
   if k not in root_components.values() and k not in ['series','dataset','xAxis','yAxis','radiusAxis','angleAxis','singleAxis','parallelAxis']:native_props.setdefault(k,sp)
 return components,native_props
surfaces={family:{'native':kind,'components':surface(kind)[0],'properties':surface(kind)[1]} for family,kind in core.items()}
for family,(kind,roles) in families.items():surfaces[family]={'native':kind,'roles':roles,'components':surface(kind)[0],'properties':surface(kind)[1],'extension_pending':kind not in s['series_types']}
# Composite families expose the union of native children actually emitted by
# their maintained engines; SurfaceViews is supplied cells plus exact line cuts.
for family,kinds in {'SurfaceViews':['heatmap','line'],'Scene':['custom','graph']}.items():
 surfaces[family]['native_types']=kinds
 for kind in kinds:
  comps,props=surface(kind)
  surfaces[family]['components'].update(comps)
  surfaces[family]['properties'].update(props)
layerfamilies={'LineLayer':'line','BarLayer':'bar','AreaLayer':'line','ScatterLayer':'scatter','EffectScatterLayer':'effectScatter','CandlestickLayer':'candlestick','BoxplotLayer':'boxplot'}
for name,kind in layerfamilies.items():surfaces[name]={'native':kind,'components':surface(kind,False)[0],'properties':surface(kind,False)[1]}
s['public_api']['family_roles']={k:v[1] for k,v in families.items()};s['public_api']['charts']=surfaces;s['public_api']['root_components']=root_components
p.write_text(json.dumps(s,separators=(',',':'),sort_keys=True)+'\n',encoding='utf-8',newline='\n');(ROOT/'python/src/plotengine/assets'/p.name).write_bytes(p.read_bytes())
inventory=ROOT/'inst/config/plotengine-coverage-1.0.0.json'
coverage=json.loads(inventory.read_text(encoding='utf-8'));coverage['source_schema_sha256']=hashlib.sha256(p.read_bytes()).hexdigest();inventory.write_text(json.dumps(coverage,indent=2),encoding='utf-8',newline='\n')
py=['"""Generated explicit PlotEngine chart, layer and Update signatures."""','from __future__ import annotations','from typing import Callable, Literal, Mapping, Sequence','try:','    from typing import Never','except ImportError:  # Python 3.10: the same uninhabited type.','    from typing import NoReturn as Never','from datetime import date, datetime','from .styles import *','from .core import JS','from ._configuration import NativeValue, UNSET','from ._api_runtime import _construct, _construct_family, _layer, _update, _native_chart, _theme','']
r=['# Generated public chart, layer and update signatures.']
r_formals={}
exports=[];all_components={'AxisStyle':'axis','SeriesStyle':'series'};all_props={}
from plotengine_codegen import python_annotation
def annotation(sp):return python_annotation(sp,nodes,by_node)
def component_annotation(name):
 native=root_components.get(name)
 multiple=name in ('AxisStyle','SeriesStyle') or (native is not None and (root[native].get('array') or root[native].get('component_array')))
 variants=[other for other,path in root_components.items() if native is not None and path==native]
 choices=' | '.join(variants) if variants else name
 return choices+(' | Sequence['+choices+']' if multiple else '')+' | None'

for family,rec in surfaces.items():
 layer=family.endswith('Layer');components=rec['components'];props=rec['properties']
 default_height='640' if family in ('Forest','Ternary','Vectors','SurfaceViews','Surface3D','Points3D','Path3D','Bar3D','Vectors3D') else '460'
 all_components.update(components);all_props.update(props)
 base=['y','axis','id','name'] if layer else ['data']+list(rec['roles'])+['group','display','keys','selection_group','theme','width','height'] if 'roles' in rec else ['data','x','y','y_axis','group','display','keys','selection_group','layers','theme','width','height']
 params=[];rp=[]
 for k in base:
  default='UNSET';ann='object'
  if k in ('data','display'):default='None'
  elif k in ['x','y','id','name','group','keys','selection_group']:ann='str | Sequence[str] | None'
  elif k in ['axis','y_axis']:ann='int | Sequence[int]';default='0'
  elif k=='layers':ann='Sequence[object]';default='()'
  elif k=='theme':ann='str | object';default="'nocturne'"
  elif k=='width':ann='str | int';default="'100%'"
  elif k=='height':ann='str | int';default=default_height
  if k in rec.get('roles',{}):
   value=rec['roles'][k];default=repr(value);ann='object' if k in ('relationships','groups','annotations','transitions','holding','populations','outliers','metadata') else 'int' if k=='columns' else 'Sequence[float] | None' if k=='domain' else 'bool' if isinstance(value,bool) else 'str | Sequence[str] | float | None'
  if family=='Scene' and k=='layout':ann="Literal['supplied', 'layered', 'none', 'force', 'circular'] | None"
  params.append(k+': '+ann+' = '+default)
  rd='NULL' if default=='None' else '0L' if default=='0' else 'list()' if k=='layers' else json.dumps('nocturne') if k=='theme' else json.dumps('100%') if k=='width' else default_height if k=='height' else '.pe_missing';rd=('TRUE' if value is True else 'FALSE' if value is False else 'NULL' if value is None else json.dumps(value)) if k in rec.get('roles',{}) else rd;rp.append('`'+k+'`='+rd)
 if not layer:components=dict(components,AxisStyle='axis',SeriesStyle='series')
 for k in components:
  if k not in base:params.append(k+': '+component_annotation(k)+' = UNSET');rp.append('`'+k+'`=.pe_missing')
 for k in props:
  if k not in base and k not in components:
   pk=k+'_' if keyword.iskeyword(k) else k;params.append(pk+': '+annotation(props[k])+' = UNSET');rp.append('`'+k+'`=.pe_missing')
 py.append('def '+family+'(\n    '+',\n    '.join(params[:3])+',\n    *,\n    '+',\n    '.join(params[3:])+'\n):\n    """'+('Construct an additional typed '+rec['native']+' series.' if layer else 'Construct a new '+family+' chart from supplied observations. Configuration is typed; Update edits existing charts.')+'"""\n    return '+('_layer' if layer else '_construct_family' if 'roles' in rec else '_construct')+'('+repr(family)+', locals())\n')
 r.append(family+' <- function('+','.join(rp)+') '+('.pe_layer' if layer else '.pe_construct_family' if 'roles' in rec else '.pe_construct')+'('+json.dumps(family)+',as.list(environment()))')
 r_formals[family]=rp
 exports.append(family)
params=['chart: object','data: object = UNSET','replacement: object = UNSET','theme: str | object = UNSET','view: str | int | Sequence[int] | None = None','timeout: float = 10.0','replaceMerge: str | Sequence[str] | None = UNSET']
layout_fields=['columns','widths','breakpoints','gap','min_column','row_height','aspects']
layout_annotations={'columns':'int | None','widths':'Sequence[float] | None','breakpoints':'Mapping[str | int, Sequence[str]] | None','gap':'float','min_column':'int','row_height':'int','aspects':'Mapping[str, float] | None'}
params.extend(k+': '+layout_annotations[k]+' = UNSET' for k in layout_fields)
for k in all_components:params.append(k+': '+component_annotation(k)+' = UNSET')
for k in all_props:
 if k not in all_components and k not in layout_fields:params.append((k+'_' if keyword.iskeyword(k) else k)+': '+annotation(all_props[k])+' = UNSET')
py.append('def Update(\n    '+params[0]+',\n    *,\n    '+',\n    '.join(params[1:])+'\n):\n    """Incrementally update an existing chart with the construction vocabulary. Omitted values are unchanged; None clears. No unchanged datasets are sent."""\n    return _update(chart, locals())\n')
r.append('Update <- function(chart,data=.pe_missing,replacement=.pe_missing,theme=.pe_missing,view=NULL,timeout=10,replaceMerge=.pe_missing,session=NULL,'+','.join(k+'=.pe_missing' for k in layout_fields)+','+','.join('`'+k+'`=.pe_missing' for k in list(all_components)+[x for x in all_props if x not in all_components and x not in layout_fields])+') .pe_update(chart,as.list(environment()))')
native_components=dict(all_components)
if 'DatasetStyle' in pub:native_components['DatasetStyle']='dataset'
native_params=['series: Sequence[object]',"theme: str | object = 'nocturne'","width: str | int = '100%'",'height: str | int = 460','metadata: object = None',"renderer: str = 'canvas'"]
for k in native_components:native_params.append(k+': '+component_annotation(k)+' = UNSET')
for k in all_props:
 if k not in native_components and k not in ('series','theme','width','height','metadata','renderer'):native_params.append((k+'_' if keyword.iskeyword(k) else k)+': '+annotation(all_props[k])+' = UNSET')
py.append('def NativeChart(\n    '+native_params[0]+',\n    *,\n    '+',\n    '.join(native_params[1:])+'\n):\n    """Create an expert native chart from typed native series and explicit typed options, never an opaque option dictionary."""\n    return _native_chart(locals())\n')
native_r=['series','theme="nocturne"','width="100%"','height=460','metadata=list()','renderer="canvas"']+['`'+k+'`=.pe_missing' for k in native_components]+['`'+k+'`=.pe_missing' for k in all_props if k not in native_components and k not in ('series','theme','width','height','metadata','renderer')]
r.append('NativeChart <- function('+','.join(native_r)+') .pe_native_chart(as.list(environment()))')
r_formals['NativeChart']=native_r
exports.append('NativeChart')
theme_params=["name: str = 'nocturne'",'extends: object = None']
for k in all_components:theme_params.append(k+': '+component_annotation(k)+' = UNSET')
for k in all_props:
 if k not in all_components and k not in ('name','extends'):theme_params.append((k+'_' if keyword.iskeyword(k) else k)+': '+annotation(all_props[k])+' = UNSET')
py.append('def Theme(\n    '+theme_params[0]+',\n    *,\n    '+',\n    '.join(theme_params[1:])+'\n):\n    """Inspect or derive a portable immutable theme with canonical typed native configuration. No global registration."""\n    return _theme(locals())\n')
r.append('Theme <- function(name="nocturne",extends=NULL,'+','.join('`'+k+'`=.pe_missing' for k in list(all_components)+[x for x in all_props if x not in all_components and x not in ('name','extends')])+') .pe_theme(as.list(environment()))')
exports.append('Theme')
exports.append('Update');(ROOT/'python/src/plotengine/api.py').write_text('\n'.join(py)+'\n__all__='+repr(exports)+'\n',encoding='utf-8',newline='\n');(ROOT/'R/zzzzz_plotengine_api.R').write_text('\n'.join(r)+'\n',encoding='utf-8',newline='\n')
print('Generated',len(core)+len(families),'chart constructors,',len(layerfamilies),'typed layers, and one explicit Update')

# Public exports are derived from actual generated signatures, preserving imports/S3 registrations.
namespace=ROOT/'NAMESPACE'
lines=[line for line in namespace.read_text(encoding='utf-8').splitlines() if not line.startswith('export(')]
public_names=list(pub)+exports+['Save','Open','Export','PlotOption','Live','State','Output','Render','Display','Panel','JS','Trust','World','Play','Pause','Step','Rewind','Seek','Snapshot','DataOnlyOption']
namespace.write_text('\n'.join(lines+[f'export({name})' for name in dict.fromkeys(public_names)])+'\n',encoding='utf-8',newline='\n')
coverage=ROOT/'inst/config/plotengine-coverage-1.0.0.json'
import hashlib
inventory=json.loads(coverage.read_text(encoding='utf-8'));inventory['source_schema_sha256']=hashlib.sha256(p.read_bytes()).hexdigest();inventory['chart_constructors']=len(surfaces)-len(layerfamilies);inventory['typed_layer_constructors']=list(layerfamilies);inventory['native_layer_dimensions']={'CandlestickLayer':['open','close','lowest','highest'],'BoxplotLayer':['minimum','Q1','median','Q3','maximum']}
inventory['uncovered_extension']='GL source-backed defaults added; accepted unions, axes, inherited semantics and complete native get-path audit pending'
coverage.write_text(json.dumps(inventory,indent=2)+'\n',encoding='utf-8',newline='\n')

# Installed help follows actual function formals rather than predecessor signatures.
role_help={'groups':'Supplied Scene group table or records: id, optional label/parent/pad/fill/stroke, and an optional complete x/y/width/height box. Parents must exist and be acyclic. Absent boxes enclose members; this is display geometry only.','annotations':'Supplied Scene annotation table or records: distinct id, literal text, finite x/y, and optional color. No scientific values are estimated.','relationships':'Supplied directed relationship table; source and target identify existing supplied nodes. Scene also accepts stable relationship id, literal label, width, color and straight/orthogonal/feedback route columns.','relationship_id':'Optional supplied persistent relationship identity column. Missing or duplicate identities refuse; no analytical relationship is inferred.','data':'Supplied data.table/data.frame observations. In Update this explicitly replaces the retained primary table through its existing compiler; omission leaves observations unchanged. No analytical fitting or implicit aggregation.','x':'Supplied X column.','y':'One or more supplied Y columns, or the family-specific supplied Y role.','y_axis':'Native zero-based axis indexes, one per Y column.','axis':'Native zero-based value-axis index for this additional series.','group':'One supplied group column.','display':'single, grid, tabs or sections. Partitioning requires an explicit group column.','keys':'Supplied persistent identity columns.','selection_group':'Explicit linked-selection group; unrelated identities are never inferred.','layers':'Ordered list of typed layer constructors.','theme':'Built-in theme name or immutable value from Theme.','width':'Existing host width, in pixels or a supported CSS measure.','height':'Existing host height, in pixels or a supported CSS measure.','chart':'Existing retained chart, composition or live handle. Constructors never update existing charts.','view':'Stable panel selector or nested selector path. R uses one-based indices. Omit for shared retained composition styling.','timeout':'Python live deadline; R sends are asynchronous and State reports browser completion.','replaceMerge':'Canonical ECharts component names to replace instead of merging. Omitted sibling instances of those components retire; supplied matching ids retain their properties. Explicit NULL or an empty component collection retires all instances. Scientific data/mapping changes still require explicit replacement.','replacement':'Explicit newly constructed retained replacement. Uses the existing structural update lifecycle; never an automatic styling fallback.','name':'Literal name or stable target identity according to this constructor.','id':'Optional authored stable component identifier.','extends':'Existing theme name or immutable Theme value. No global registration is performed.'}
r_formals['Update']=['chart','data=.pe_missing','replacement=.pe_missing','theme=.pe_missing','view=NULL','timeout=10','replaceMerge=.pe_missing']+['`'+k+'`=.pe_missing' for k in list(all_components)+[x for x in all_props if x not in all_components]]
r_formals['Theme']=['name="nocturne"','extends=NULL']+['`'+k+'`=.pe_missing' for k in list(all_components)+[x for x in all_props if x not in all_components and x not in ('name','extends')]]
for name,formals in r_formals.items():
 description=('Create a new '+name+' representation from exact supplied observations.' if name not in ('Update','Theme') else 'Modify existing retained/live configuration without silently replacing supplied observations.' if name=='Update' else 'Inspect or derive a portable immutable theme using the same typed native configuration vocabulary.')
 rd=['\\name{'+name+'}','\\alias{'+name+'}','\\title{'+name+'}','\\description{'+description+'}','\\usage{'+name+'(\n  '+',\n  '.join(formals).replace('%',r'\%')+'\n)}','\\arguments{']
 for formal in formals:
  key=formal.split('=')[0].strip('`')
  desc=role_help.get(key,'Typed '+key+' configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.' if key in all_components else 'Canonical native '+key+' property; accepted declaration and applicability come from the pinned ECharts authority.' if key in all_props else 'Explicit supplied-data role for this chart family; values are retained, never estimated.')
  if key=='layout' and name=='Scene':desc='Scene: omitted chooses supplied Cartesian centers when complete, otherwise deterministic layered display placement; supplied/none preserve every center; layered uses supplied edges only for display. Explicit force/circular use native graph placement and refuse Scene group boxes and annotations. Display uses its existing named layout specification.'
  if key=='id' and key in surfaces.get(name,{}).get('roles',{}):desc='Supplied persistent observation/node identity column; values remain source-owned and are never generated from analytical results.'
  if key=='label' and key in surfaces.get(name,{}).get('roles',{}):desc='Supplied human-readable label column. Labels do not replace persistent identities.'
  if key=='y' and name in ('CandlestickLayer','BoxplotLayer'):desc='Ordered supplied column names: '+('open, close, lowest, highest.' if name=='CandlestickLayer' else 'minimum, Q1, median, Q3, maximum.')+' No quartiles, bounds or values are calculated.'
  rd.append('\\item{'+key.replace('_','\\_')+'}{'+desc+'}')
 rd+=['}','\\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}','\\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}','\\seealso{\\code{TitleStyle}, \\code{LineStyle}, \\code{AxisStyle}, \\code{SeriesStyle}}']
 (ROOT/'man'/(name+'.Rd')).write_text('\n'.join(rd)+'\n',encoding='utf-8',newline='\n')
