"""Installed help and API vocabulary from the same Params interface metadata."""
import ast,json,re,keyword

def escape(text):
 return ''.join({'\\':'\\eqn{\\backslash}','{':'\\{','}':'\\}','%':'\\%'}.get(ch,ch) for ch in str(text))

def description(schema,native,field,constructor=None):
 kind=field['kind'];key=field['native'];pub=schema['public_api']['constructors'];rec=pub.get(constructor,{})
 spec=rec.get('properties',{}).get(key,{})
 purpose=' '.join(spec.get('description','').split()) or 'Authors the native '+key+' property.'
 if kind=='zoom':return 'Typed '+field['constructor'][0].upper()+field['constructor'][1:]+'Params child. Native mode is fixed by the constructor, not a memorized type string.'
 if kind=='collection' and key in ('ComponentsParams','NamedComponentsParams'):
  return key+'(...) groups matching typed items. Supply this argument alone. Do not mix collection and scalar settings.'
 if kind=='collection':return 'ComponentsParams(...) of additional InsideZoomParams and SliderZoomParams values, in exact argument order. Native ids remain authored; duplicate ids refuse.'
 if kind=='guide':return 'GuideParams(...) binds explicitly named supplied presentation columns to each state using the existing scientific guide compiler.'
 if kind=='params':
  n=field['constructor'][0].upper()+field['constructor'][1:]+'Params'
  cardinality='One '+n+' value'
  if field.get('array') and field['constructor']!='dataZoom':cardinality+=' or '+n+'(ComponentsParams=ComponentsParams('+n+'(...), ...)) in authored order. An empty collection explicitly retires array components'
  if field.get('record'):cardinality+=' or '+n+'(NamedComponentsParams=NamedComponentsParams(names=..., ComponentsParams=ComponentsParams('+n+'(...), ...))) for exact native record keys'
  if field['constructor']=='dataZoom':cardinality='One DataZoomParams value with InsideZoomParams and SliderZoomParams named children, plus ComponentsParams of additional InsideZoomParams or SliderZoomParams values; empty DataZoomParams() retires zoom'
  if field['constructor']=='axis':cardinality='One vectorized AxisParams value. axis selects the axis types; a scalar applies to every target and a vector assigns one value per target. Direct XAxisParams, YAxisParams, AngleAxisParams, RadiusAxisParams, SingleAxisParams and ParallelAxisParams remain chart arguments'
  purpose=cardinality+'. '+purpose+' Raw configuration dictionaries and a different Params type refuse.'
 elif kind=='js':purpose='Explicit JS(...) callback or native host expression for '+key+'. Mutually exclusive with its ordinary/Params alternative. Existing Trust authorization is required; naming grants no execution permission. Ordered/named callback assignments require an explicit multiple SeriesParams target.'
 elif kind=='display':purpose='DisplayParams(...) configures grouped-series or independent grid/tabs/sections presentation through the existing layout engine. Use DisplayBreakpointParams and DisplayAspectParams for responsive diagrams and panel proportions. Strings and anonymous configuration lists/dictionaries refuse. Standalone Display composes existing charts.'
 elif kind=='title':purpose='Simple string title. Composes with disjoint TitleParams properties; conflicting TitleParams.text refuses. None/NULL clears only when the existing scientific/source visibility contract permits it.'
 elif kind=='model':
  purpose={'data':'Prepared Polars (Python) or data.table (R) observations. Values are represented, never estimated or aggregated.', 'target':'Omission applies to every existing series; an exact id or unambiguous name selects a subset. An explicit ordered collection enables per-target assignments without recycling.', 'axis':'Zero-based native axis slot for a supplied layer.', 'index':'Zero-based position among axes of this role. Omission uses child order. An explicit index selects an existing axis. Not emitted as a native ECharts property.', 'theme':'Built-in theme name or reusable Theme value. Nocturne is the ordinary first-call default.', 'view':'Existing composition panel selector. Python accepts stable title or index/path; R supports its documented one-based selector.', 'chart':'Existing retained chart or connected live handle to update.', 'replacement':'Explicit full replacement using the existing lifecycle; distinct from a lightweight presentation edit.', 'layers':'Typed additional supplied-data layers; their observations and axis routing remain explicit.', 'aspect':'Planar Vectors only: equal (default) preserves equal physical units on both axes by fitting the plot rectangle to resolved numeric domains; auto permits independent axis scales. Explicit GridParams remains the available layout bound.', 'group':'Supplied grouping columns; group does not aggregate.', 'display':'Existing group/display arrangement, not a statistical transformation.', 'stacked':'TRUE requests the supplied stack identity on Bars or Areas. An explicit stack together with stacked refuses. Omission leaves stacking unset.'}.get(key,'Existing '+key+' model, domain, data-role or lifecycle argument; it is not renamed as configuration.')
 else:purpose+=' Ordinary value only; typed configurations and executable JS refuse in this argument.'
 if kind not in ('model','title','display'):
  if spec.get('native_type'):purpose+=' Native declaration: '+' '.join(spec['native_type'].split())+'.'
  if spec.get('value_domains'):
   closed={k:v for k,v in spec['value_domains'].items() if v is not None}
   if closed:purpose+=' Declared literal alternatives: '+json.dumps(closed,ensure_ascii=True)+'.'
  purpose+=' Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability.'
  context=spec.get('applicable_native_nodes',rec.get('applicable_native_nodes',[]))
  if context:purpose+=' Native contexts: '+', '.join(context)+'.'
 return purpose

def sample(schema,native,fields):
 if native=='dataZoom':return 'DataZoomParams(InsideZoomParams=InsideZoomParams(filterMode="none"), SliderZoomParams=SliderZoomParams(filterMode="none", bottom=38))'
 if native=='axis':return 'AxisParams(axis=c("y", "y", "x"), name=c("Revenue", "Margin", "Month"), position=c("left", "right", "bottom"), nameGap=25)'
 if native=='series':return 'SeriesParams(type="line", showSymbol=FALSE)'
 if native=='title':return 'TitleParams(text="Revenue", TextStyleParams=TextStyleParams(fontSize=24))'
 if native=='tooltip':return 'TooltipParams(formatter="{b}: {c}")'
 if native=='viewControl':return 'ViewControlParams(distance=160)'
 props=schema['public_api']['constructors'][native]['properties']
 for key in ['show','enable','fontSize','width','opacity','color','name','type']+list(fields):
  field=fields.get(key)
  if not field or field['kind']!='ordinary':continue
  spec=props.get(field['native'],{});domains=spec.get('value_domains',{});kinds=set(spec.get('kinds',[]))
  if domains.get('string'):value=json.dumps(domains['string'][0]);break
  if 'boolean' in kinds:value='TRUE';break
  if 'number' in kinds:value='16' if key=='fontSize' else '0.7' if key=='opacity' else '2' if key=='width' else '1';break
  if 'string' in kinds:value=json.dumps('#4E9EFF' if key=='color' else 'Revenue');break
 else:return native[0].upper()+native[1:]+'Params()'
 return native[0].upper()+native[1:]+'Params('+key+'='+value+')'

def emit_help(root,schema):
 interface=schema['public_api']['interface'];pub=schema['public_api']['constructors'];r=[];index=[]
 # Persisted JSON sorts object keys; emitted signatures retain the intentional
 # argument order. Derive help/formals from that emitted API, so regeneration
 # from disk does not alphabetically regroup Params and ordinary alternatives.
 for filename,kind in [('styles.py','constructors'),('api.py','operations')]:
  tree=ast.parse((root/'python/src/plotengine'/filename).read_text(encoding='utf-8'))
  for node in tree.body:
   if kind=='constructors' and isinstance(node,ast.ClassDef):
    name=node.name;fn=next((n for n in node.body if isinstance(n,ast.FunctionDef) and n.name=='__init__'),None)
   elif isinstance(node,ast.FunctionDef):name=node.name.removeprefix('_init_');fn=node
   else:continue
   native=next((n for n in interface[kind] if (n[0].upper()+n[1:]+'Params' if kind=='constructors' else n)==name),None)
   if native is None or fn is None:continue
   fields=interface[kind][native];keys=[a.arg for a in fn.args.posonlyargs+fn.args.args+fn.args.kwonlyargs if a.arg!='self']
   keys=[k[:-1] if k.endswith('_') and k[:-1] in fields else k for k in keys]
   interface[kind][native]={k:fields[k] for k in keys if k in fields}|{k:v for k,v in fields.items() if k not in keys}
 for native,fields in interface['constructors'].items():
  name=native[0].upper()+native[1:]+'Params';rec=pub[native];example=sample(schema,native,fields)
  intro=name+' authors native '+native+' configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.'
  if native=='series':intro+=' An omitted target configures every existing series; explicit targets select exact ids or unambiguous names. Per-target assignments require an explicit multiple target.'
  comments=["#' "+name+' typed configuration',"#'", "#' "+intro]
  lines=['\\encoding{UTF-8}','\\name{'+name+'}','\\alias{'+name+'}','\\title{'+name+' typed configuration}','\\description{'+escape(intro)+'}','\\usage{'+name+'('+', '.join('`'+k+'` = .pe_missing' for k in fields)+')}','\\arguments{']
  for key,field in fields.items():
   text=description(schema,native,field,native)
   comments.append("#' @param "+key+' '+text)
   lines.append('\\item{'+escape(key)+'}{'+escape(text)+'}')
  detail='Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.'
  comments+= ["#' @details "+detail,"#' @return An immutable typed configuration value.","#' @seealso [Update()], [Lines()]", "#' @examples", "#' "+example,"#' @export"]
  r.extend(comments+[name+' <- function('+','.join('`'+k+'`=.pe_missing' for k in fields)+') .pe_configuration('+json.dumps(native)+',.pe_public_values('+json.dumps('config:'+native)+',.pe_supplied_values(environment(),match.call())))',''])
  lines+=['}','\\details{'+escape(detail)+'}','\\value{An immutable typed configuration value.}','\\examples{'+example+'}','\\seealso{\\code{Update}, \\code{Lines}}']
  (root/'man'/f'{name}.Rd').write_text('\n'.join(lines)+'\n',encoding='utf-8',newline='\n')
  old=root/'man'/f'{native}.Rd'
  if old.exists() and 'Typed configuration for ' in old.read_text(encoding='utf-8'):old.unlink()
  index.append((name,rec.get('native_paths',[]),len(fields)))
 r=[('DataZoomParams <- function(`InsideZoomParams`=.pe_missing,`SliderZoomParams`=.pe_missing,`ComponentsParams`=.pe_missing) .pe_zoom_configuration(InsideZoomParams,SliderZoomParams,ComponentsParams)' if line.startswith('DataZoomParams <-') else line) for line in r]
 (root/'R/zzzz_plotengine_styles.R').write_text('\n'.join(r),encoding='utf-8',newline='\n')
 # The final R formals, including R-only session integration, are the help authority.
 source=(root/'R/zzzzz_plotengine_api.R').read_text(encoding='utf-8')
 for name,fields in interface['operations'].items():
  line=next(v for v in source.splitlines() if v.startswith(name+' <- function('));usage=line.split(' <- function(',1)[1].split(') ',1)[0].replace('%',r'\%')
  lines=['\\encoding{UTF-8}','\\name{'+name+'}','\\alias{'+name+'}','\\title{'+name+' supplied-data operation}','\\description{'+escape('Explicit supplied-data '+name+' operation. Ordinary values stay simple; typed configuration uses matching Params constructors and callbacks use JS-suffixed arguments. No statistical estimation or implicit scientific transformation is performed.')+'}','\\usage{'+name+'('+usage+')}','\\arguments{']
  for key,field in fields.items():lines.append('\\item{'+escape(key)+'}{'+escape(description(schema,name,field))+'}')
  lines+=['}','\\details{Omitted arguments preserve retained/default values; explicit NULL clears where the scientific contract permits it. Typed component collections retain native order and applicability. Configuration does not replace admitted observations, identities or native geometry. Use explicit data/replacement operations for scientific input changes. See the executable README examples for every supported family, layers, composition, themes and persistence.}','\\value{A retained chart, typed layer/theme value, or existing live receipt appropriate to this operation.}','\\seealso{\\code{TitleParams}, \\code{SeriesParams}, \\code{AxisParams}}']
  (root/'man'/f'{name}.Rd').write_text('\n'.join(lines)+'\n',encoding='utf-8',newline='\n')
 doc=['# Typed configuration vocabulary','','Every parameter ending in **Params** accepts its identically named constructor, including when wrapping a collection. Ordinary values keep descriptive names. JavaScript-capable arguments end in **JS** and require existing Trust authorization. No generic discovery API or opaque dictionary escape hatch is required.','','Use installed R help (`?TitleParams`, `formals(Lines)`) or Python help/signatures (`help(pe.TitleParams)`, `inspect.signature(pe.Lines)`). The native schema remains authoritative for applicability, unions, clearing, targeting and geometry.','','## Common configuration families','','- Grouped display: DisplayParams, DisplayBreakpointParams, DisplayAspectParams (host layout, not native ECharts options).','- Titles/typography: TitleParams, TextStyleParams, SubtextStyleParams.','- Legend/toolbox/tooltip: LegendParams, ToolboxParams, TooltipParams, FeatureParams.','- Axes/navigation: AxisParams, AxisLabelParams, AxisLineParams, GridParams, DataZoomParams, BrushParams.','- Series/layers/annotations: SeriesParams, LineStyleParams, AreaStyleParams, ItemStyleParams, LabelParams, MarkLineParams, MarkPointParams, MarkAreaParams.','- Conditional color: VisualMapParams, InRangeParams, OutOfRangeParams, ColorParams.','- 3D: Grid3DParams, ViewControlParams, LightParams, PostEffectParams, RealisticMaterialParams, LambertMaterialParams, WireframeParams.','','See [DisplayParams and its two typed nested records](DISPLAY-PARAMS.md) for the three host layout constructors.','','## Full installed vocabulary','','<details>','<summary>All '+str(len(index))+' native typed constructors, native contexts and installed help</summary>','','| Constructor | Explicit parameters | Native authoring positions |','| --- | --- | --- |']
 for name,paths,count in index:doc.append('| ['+name+'](../../../man/'+name+'.Rd) | '+str(count)+' | '+', '.join(paths[:8])+(' (and other declared contexts)' if len(paths)>8 else '')+' |')
 doc+=['','</details>','','## Supplied label columns','','`LabelParams(formatter="{@caption}", show=True)` (Python) or `LabelParams(formatter="{@caption}", show=TRUE)` (R) uses an existing supplied caption column at construction. Named references transport that column without estimating values; positional references retain the supplied column order. A sparse Update may reference only already transported dimensions. Use an explicit replacement chart to introduce another dimension. Native mark annotations keep their own supplied data contract.','','## Ordinary arguments, typed settings and JavaScript','','`Lines(data=DT, x="Month", y="Revenue", TitleParams=TitleParams(text="Revenue", subtext="Monthly", TextStyleParams=TextStyleParams(fontSize=24)))` keeps the chart construction at the top level and the heading in `TitleParams`. Visibility and text come first inside that helper.','','`TooltipParams(formatter="{b}: {c}")` is an ordinary native template. `TooltipParams(formatterJS=JS(...))` is an executable callback and still requires Trust. The two alternatives are mutually exclusive.','','`color` and `ColorParams` are the mutually exclusive arms of one native `color` value: an ordinary palette string or sequence, or a typed gradient, pattern, or image. `backgroundColor` and `BackgroundColorParams` are the same split for the chart background. A series mark color stays on `ItemStyleParams` and is independent of both.','','Native construction uses `NativeChart(SeriesParams=SeriesParams(...), AxisParams=...)`. Domain models such as data, themes, layers and Display layouts are not mechanically renamed.','','The capability checks distinguish signature/schema reachability from actual runtime verification.']
 (root/'docs-site/source/docs/PARAMS-REFERENCE.md').write_text('\n'.join(doc)+'\n',encoding='utf-8',newline='\n')
 # Match Python init/class and operation documentation to every explicit public argument.
 for filename,kind in [('styles.py','constructors'),('api.py','operations')]:
  path=root/'python/src/plotengine'/filename;tree=ast.parse(path.read_text(encoding='utf-8'))
  for node in tree.body:
   if kind=='constructors' and isinstance(node,ast.ClassDef):
    native=next((n for n in pub if n[0].upper()+n[1:]+'Params'==node.name),None)
    if native is None or native=='dataZoom':continue
    fields=interface[kind][native];doc=node.name+' typed native '+native+' configuration.\n\n'+ '\n'.join((k+'_' if keyword.iskeyword(k) else k)+': '+description(schema,native,v,native) for k,v in fields.items())+'\n\nOmission inherits; None clears. See Params reference for targeting, native cardinality and retained Update behavior.'
    node.body[0]=ast.Expr(ast.Constant(doc))
    for child in node.body:
     if isinstance(child,ast.FunctionDef) and child.name=='__init__':
      if ast.get_docstring(child):child.body[0]=ast.Expr(ast.Constant(doc))
      else:child.body.insert(0,ast.Expr(ast.Constant(doc)))
   elif kind=='operations' and isinstance(node,ast.FunctionDef) and node.name in interface[kind]:
    doc=node.name+' supplied-data operation.\n\n'+'\n'.join((k+'_' if keyword.iskeyword(k) else k)+': '+description(schema,node.name,v) for k,v in interface[kind][node.name].items() if (k+'_' if keyword.iskeyword(k) else k) in {a.arg for a in node.args.args+node.args.kwonlyargs})
    node.body[0]=ast.Expr(ast.Constant(doc))
  path.write_text(ast.unparse(ast.fix_missing_locations(tree))+'\n',encoding='utf-8',newline='\n')

 # Keep the existing native-path audit, with exported names accurately bound.
 audit_path=root/'inst/config/plotengine-naming-audit.json'
 audit=json.loads(audit_path.read_text(encoding='utf-8'))
 def public_name(n):return n[0].upper()+n[1:]+'Params' if n in pub else n
 for row in audit.get('pairs',[]):
  row['owner']=public_name(row['owner'])
  for host in ('R','Python'):
   row['constructor_'+host]=public_name(row['constructor_'+host])
   row['parameter_'+host]=row['constructor_'+host]
 for row in audit.get('operation_pairs',[]):
  row['constructor']=public_name(row['constructor']);row['parameter']=row['constructor']
 for row in audit.get('native_fields',[]):row['constructor']=public_name(row['constructor'])
 for row in audit.get('property_applicability',[]):
  native=next((n for n in pub if public_name(n)==row['constructor']),row['constructor'])
  key=row.get('native_parameter',row.get('parameter'))
  row['constructor']=public_name(native);row['native_parameter']=key
  row['public_arguments']={k:v['kind'] for k,v in interface['constructors'].get(native,{}).items() if v['native']==key}
 audit['contract']='Typed parameter = PascalCase Params constructor recursively; ordinary fields retain native names; callbacks use JS-suffixed arguments.'
 audit['verification']='Native/schema/signature projection. Installed examples and native-browser behavior require separate evidence.'
 audit_path.write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8',newline='\n')
 native_doc=['# Configuration names and native applicability','','Typed configuration uses matching **PascalCase Params** parameters and constructors in R and Python. Ordinary values retain descriptive names; JS-capable inputs use explicit JS-suffixed arguments and the existing Trust boundary.','','```r','Update(chart, Grid3DParams = Grid3DParams(','  ViewControlParams = ViewControlParams(alpha = 32, beta = 35, distance = 260)', '))','```','','```python','pe.Update(chart, Grid3DParams=pe.Grid3DParams(','    ViewControlParams=pe.ViewControlParams(alpha=32, beta=35, distance=260)', '))','```','','A shared constructor exposes applicable native fields. Its enclosing native component or series validates the authored fields and values. Incompatible use refuses before admission. `SeriesParams(type="line", ...)` validates its native family; `SeriesParams(target=...)` addresses exact stable identities.','','Omission inherits; `NULL`/`None` clears where the scientific contract permits. Native arrays retain order. The Python reserved-keyword rule is deterministic: `global_` maps to R/native `global`; other ordinary names are unchanged. Titles are authored with `TitleParams(text=...)`, which also carries typography and local explanation.','','[Full Params help and public vocabulary](PARAMS-REFERENCE.md) / [Machine-readable native applicability audit](../../../inst/config/public-configuration-audit.json). These structural audits do not imply exhaustive native-runtime qualification.','','<details>','<summary>All exported typed constructors and their canonical native contexts</summary>','','| Typed constructor / parameter | Native contexts | Native paths |','| --- | --- | --- |']
 for n,rec in pub.items():native_doc.append('| `'+public_name(n)+'` | '+', '.join('`'+x+'`' for x in rec.get('applicable_native_nodes',[]))+' | '+', '.join('`'+x+'`' for x in rec.get('native_paths',[]))+' |')
 native_doc+=['','</details>','']
 (root/'docs-site/source/docs/NATIVE-NAME-CONFIGURATION.md').write_text('\n'.join(native_doc),encoding='utf-8',newline='\n')

 coverage_path=root/'inst/config/plotengine-coverage-1.0.0.json'
 coverage=json.loads(coverage_path.read_text(encoding='utf-8'))
 for row in coverage.get('properties',[]):
  native=row.get('native_constructor',row['constructor'])
  key=row.get('native_formal',row['formal_R'])
  fields=interface['constructors'].get(native,{})
  choices={k:v['kind'] for k,v in fields.items() if v['native']==key}
  if not choices and native=='dataZoom':
   choices={child+':'+k:v['kind'] for child in ('insideZoom','sliderZoom','toolboxZoom') for k,v in interface['constructors'][child].items() if v['native']==key}
   if key=='type':choices={'InsideZoomParams / SliderZoomParams':'fixed native mode discriminator'}
  if not choices:raise ValueError('No public boundary for '+native+'.'+str(key))
  preferred=next((k for k,v in choices.items() if v=='params'),next(iter(choices)))
  row.update(native_constructor=native,native_formal=key,constructor=native[0].upper()+native[1:]+'Params',
    formal_R=preferred,formal_Python=preferred+'_' if keyword.iskeyword(preferred) else preferred,
    public_arguments_R=choices,public_arguments_Python={(k+'_' if keyword.iskeyword(k) else k):v for k,v in choices.items()},
    native_mapping='Public Params/JS boundary normalizes to the canonical native field; enclosing native context remains authoritative.',
    documentation='Generated explicit argument documentation; installed/runtime evidence tracked separately.')
 for row in coverage.get('properties',[]):
  if row.get('native_constructor')!='dataZoom':continue
  key=row['native_formal'];routes=[{'constructor':child[0].upper()+child[1:]+'Params','parameter':arg,'native':key} for child in ('insideZoom','sliderZoom','toolboxZoom') for arg,f in interface['constructors'][child].items() if f['native']==key]
  if key=='type':routes=[{'constructor':'DataZoomParams','parameter':'inside','native':'inside mode discriminator'},{'constructor':'DataZoomParams','parameter':'slider','native':'slider mode discriminator'}]
  if not routes:raise ValueError('No specialized zoom route for '+key)
  row.update(current_public_routes=routes,constructor=routes[0]['constructor'],formal_R=routes[0]['parameter'],formal_Python=routes[0]['parameter'],public_arguments_R={r['parameter']:'typed/native field' for r in routes},public_arguments_Python={r['parameter']:'typed/native field' for r in routes})
 coverage['public_interface']='Params/JS 2.0.0; source/native mapping is separate from runtime qualification'
 coverage_path.write_text(json.dumps(coverage,indent=2)+'\n',encoding='utf-8',newline='\n')
