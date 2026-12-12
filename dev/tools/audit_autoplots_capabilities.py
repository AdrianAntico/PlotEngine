"""Classify the authenticated AutoPlots reference formals against PlotEngine routes.

Reference extraction parses R without evaluating it. Schema reachability is not
native runtime verification; rows deliberately retain missing/ambiguous results.
"""
import argparse,hashlib,json,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]

def audit(extracted,reference):
 schema=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'));pub=schema['public_api']['constructors'];ops=schema['public_api']['interface']['operations']
 records=json.loads(Path(extracted).read_text(encoding='utf-8'));rows=[]
 for record in records:
  if isinstance(record['arguments'],str):record['arguments']=[record['arguments']]
 names=sorted({k for r in records for k in r['arguments']})
 upstream={'AddGLM','AggMethod','AreaMetric','CorrVarTrans','CorrVars','CostMatrixWeights','DualYVarTrans','MaxLags','MaxNAPercent','Method','Metrics','NumLevels_X','NumLevels_Y','NumberBins','PreAgg','RateDenom','RateNumer','SampleSize','TimeUnit','XVarTrans','YVarTrans','ZVarTrans'}
 roles={'dt':'data','d':'data','XVar':'x','YVar':'y','ZVar':'z','GroupVar':'group','GroupVars':'group','DualYVar':'y + y_axis','DateVar':'Calendar(date=...)','Width':'width','Height':'height','Theme':'theme','ShowSymbol':'showSymbol','Smooth':'smooth','DarkMode':'darkMode','FacetCols':'Display(columns=...)','FacetRows':'Display(layout=...)','FacetLevels':'group + display','MouseScroll':'DataZoomParams(InsideZoomParams=InsideZoomParams())','ShowLabels':'LabelParams(show=...)','TimeLine':'World(time=..., keys=...)'}
 def pname(n):return n[0].upper()+n[1:]+'Params'
 for name in names:
  native_name=name
  migrations={'title.Align':'title.textAlign','toolbox.heigth':'toolbox.height',
              'xAxis.title':'xAxis.name','yAxis.title':'yAxis.name','zAxis.title':'zAxis3D.name',
              'xAxis.values':'xAxis.data','yAxis.values':'yAxis.data','zAxis.values':'zAxis3D.data'}
  native_name=migrations.get(name,native_name).replace('visualMap.InRange.','visualMap.inRange.')
  title_parts=native_name.split('.')
  if len(title_parts)>1 and title_parts[0]=='title' and title_parts[1] not in schema['nodes']['TitleOption']['keys'] and title_parts[1] in schema['nodes']['TitleTextStyleOption']['keys']:
   native_name='title.textStyle.'+'.'.join(title_parts[1:])
  if native_name.startswith('itemStyle.emphasis.label.'):native_name=native_name.replace('itemStyle.emphasis.label.','emphasis.label.',1)
  if native_name.startswith('lineStyle.emphasis.'):native_name=native_name.replace('lineStyle.emphasis.','emphasis.lineStyle.',1)
  if native_name.startswith('emphasis.shadow'):native_name=native_name.replace('emphasis.','emphasis.itemStyle.',1)
  if native_name.startswith('breadcrumb.emphasis.') and not native_name.startswith('breadcrumb.emphasis.itemStyle.'):
   native_name=native_name.replace('breadcrumb.emphasis.','breadcrumb.emphasis.itemStyle.',1)
  origins=[{'file':r['file'],'function':r['name']} for r in records if name in r['arguments']]
  item={'reference_formal':name,'canonical_native_path':native_name,'origins':origins,'classification':6,'route':None,'verification':'unresolved; no runtime claim'}
  if name in upstream:item.update(classification=5,reason='Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs.')
  elif name in roles:item.update(classification=1,route=roles[name],reason='Explicit supplied-data role or ordinary public presentation/composition parameter.',verification='public interface route; representative runtime qualification required')
  elif name in {'e','p','...','plot_family','record','x_vars','y_vars','vars','debug','Debug','index','byvars','key','ids','n','custom_values','name','category_var','component','opts','option','params','data','digits','i','n_levels','n_series','numvars','rm_x','rm_y','serie','value_var','var','x_index','y_index'}:
   item.update(classification=5,reason='Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced.')
  elif name=='EchartsLabels':
   used=[r['name'] for r in records if name in r['arguments'] and name in r.get('body_calls',[])]
   if used:raise ValueError('Reference flag acquired implementation; review '+str(used))
   item.update(classification=5,reason='Unused reference formal: it occurs in declarations/documentation but not any declaring function body. No implemented plotting capability is inferred from a dormant argument.',verification='AST body symbol audit of every declaring function')
  elif name=='LabelValues':
   item.update(classification=5,reason='Reference preparation retains a named supplied column, but Bar never passes LabelValues to its label formatter. Supported ordinary bar labels use LabelParams(show=True, formatter="{b}: {c}"). Arbitrary extra label columns are not claimed as equivalent native encodings.',verification='Source review: preparation/assignment only; native e_bar_full receives ShowLabels, not LabelValues')
  elif name in {'grid.silent','legend.shadowBlur','legend.shadowColor','legend.shadowOffsetX','legend.shadowOffsetY'}:
   item.update(classification=5,reason='Historical helper passes this field, but it is absent from the current native GridOption/LegendOption contract. It is not treated as supported merely because an arbitrary native property can be authored; supported axis/series interaction and item/text shadow controls remain available.')
  else:
   parts=native_name.split('.');head=parts[0];path=[];at=None
   axis_roles={'xAxis':'XAxisParams','yAxis':'YAxisParams','radiusAxis':'RadiusAxisParams','angleAxis':'AngleAxisParams','singleAxis':'SingleAxisParams','parallelAxis':'ParallelAxisParams'}
   if head in axis_roles and len(parts)>1:
    role=axis_roles[head];at=head;path=[role+'(']
   elif head in pub and len(parts)>1:
    at=head;path=[pname(head)+'(']
    if head=='dataZoom':
     at=next((n for n in ('insideZoom','sliderZoom','toolboxZoom') if parts[1] in pub[n]['properties']),head)
     path=['DataZoomParams('+('InsideZoomParams=' if at=='insideZoom' else 'SliderZoomParams=' if at=='sliderZoom' else '')+pname(at)+'(']
   if at is not None:
    valid=True;exposure='axis' if head in axis_roles else head
    for field in parts[1:]:
     if field not in pub[at]['properties']:valid=False;break
     if field in pub and field!=parts[-1]:at=field;path.append(pname(field)+'(')
     else:
      variants=[k for k,v in schema['public_api']['interface']['constructors'][at].items() if v['native']==field]
      path.append(' / '.join(variants)+'=...')
    if valid:
     high=[op for op,fields in ops.items() if op not in ('NativeChart','Theme','Update') and not op.endswith('Layer') and any(f['native']==exposure and f['kind']=='params' for f in fields.values())]
     if high:item.update(classification=2,route=' / '.join(path),signature_exposure=high,reason='Nested typed configuration on ordinary constructors; enclosing native context remains authoritative.',verification='schema path and public signature; runtime combinations not implied')
   if item['classification']==6 and len(parts)==1:
    matches=[(op,k) for op,fields in ops.items() if op not in ('NativeChart','Theme','Update') and not op.endswith('Layer') for k,f in fields.items() if f['native']==name]
    if matches:item.update(classification=1,route=matches[0][1],signature_exposure=sorted({o for o,k in matches}),reason='Named ordinary constructor configuration.',verification='public signature; representative runtime qualification required')
   if item['classification']==6 and head in ('dataset','transform','encode','dimensions','nodes','links'):
    item.update(classification=4,route='NativeChart + typed supplied native data',reason='Expert-authored native data/encoding/geometry; ordinary constructors own their admitted scientific roles.',verification='expert construction boundary; no routine-usability equivalence claimed')
   if item['classification']==6:item['reason']='No defensible current public route identified by structural audit; requires source-specific review or implementation.'
  rows.append(item)
 commit=subprocess.check_output(['git','-C',str(reference),'rev-parse','HEAD'],text=True).strip()
 sources=[{'path':f,'sha256':hashlib.sha256((reference/f).read_bytes()).hexdigest()} for f in ['R/PlotFunctions_NEW.R','R/revised_echarts4r_functions.R']]
 output={'reference_repository':'AdrianAntico/AutoPlots','reference_commit':commit,'sources':sources,'functions_parsed':len(records),'distinct_formals':len(rows),'scope':'All formals in both requested files, including helper/domain arguments; runtime evidence must be attached separately.','classifications':{str(k):sum(r['classification']==k for r in rows) for k in range(1,7)},'rows':rows}
 (ROOT/'docs-site/source/docs/AUTOPLOTS-CAPABILITY-COVERAGE.json').write_text(json.dumps(output,indent=2)+'\n',encoding='utf-8',newline='\n')
 lines=['# AutoPlots to PlotEngine capability coverage','','Reference: `'+commit+'`. Both requested R files were parsed without executing their analytical code. This matrix covers **'+str(len(rows))+' distinct formals** across **'+str(len(records))+' functions**. Helper and analytical inputs are explicitly distinguished from presentation capabilities.','','This is a route/disposition audit, **not exhaustive runtime qualification**. Missing rows remain visible. Category 2 requires an ordinary-constructor Params route; expert-only reachability is not counted as equivalent routine usability.','','| Class | Meaning | Rows |','| --- | --- | --- |']
 labels={1:'Ordinary constructor/model parameter',2:'Ordinary constructor nested Params',3:'Update-only',4:'Justified expert native boundary',5:'Upstream or reference-helper responsibility',6:'Missing or not yet resolved'}
 for k,label in labels.items():lines.append('| '+str(k)+' | '+label+' | '+str(output['classifications'][str(k)])+' |')
 lines+=['','Full source/function locations and verification tiers are in the [machine-readable matrix](AUTOPLOTS-CAPABILITY-COVERAGE.json).','','<details>','<summary>All configuration and helper dispositions</summary>','','| Reference formal | Class | PlotEngine route / disposition |','| --- | --- | --- |']
 for r in rows:lines.append('| `'+r['reference_formal']+'` | '+str(r['classification'])+' | '+str(r['route'] or r['reason']).replace('|',' / ')+' |')
 lines+=['','</details>','']
 (ROOT/'docs-site/source/docs/AUTOPLOTS-CAPABILITY-COVERAGE.md').write_text('\n'.join(lines),encoding='utf-8',newline='\n')
 print(json.dumps({k:v for k,v in output.items() if k not in ('rows','sources')}))
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--extracted',type=Path,required=True);p.add_argument('--reference',type=Path,required=True);a=p.parse_args();audit(a.extracted,a.reference)
