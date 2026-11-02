"""Read existing example definitions without executing the README builder."""
import sys,runpy,json
from pathlib import Path
import visualization_intelligence as vi
m=runpy.run_path('tools/build_readme_m6.py',run_name='reference_only')
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
ns={'vi':vi};exec(m['PY_FIXTURES'],ns)
selected=[];seen=set()
for family in m['all_families']()[:22]:
 for ex in family['examples']:
  signature=tuple(ex['api'])
  if (ex['level']=='minimal' or ex['id'] in ['sunburst-common','points3d-common','path3d-advanced','vectors3d','sankey-advanced']) and ex['shot'] and signature not in seen:
   seen.add(signature);selected.append(ex)
selected.extend([
 dict(id='donut',family='pie',python='chart = vi.Pie(pie,"name","n",hole=40)',r='chart <- Pie(pie,"name","n",hole=40)'),
 dict(id='rose',family='pie',python='chart = vi.Pie(pie,"name","n",rose="radius")',r='chart <- Pie(pie,"name","n",rose="radius")')
])
results=[]
for ex in selected:
 try:
  exec(ex['python'],ns);chart=ns['chart'];(out/(ex['id']+'.html')).write_text(chart.to_html(),encoding='utf-8')
  results.append({'id':ex['id'],'family':ex['family'],'status':'rendered','python':ex['python'],'r':ex['r']})
 except Exception as error:results.append({'id':ex['id'],'status':'failed','error':str(error)})
(out/'manifest.json').write_text(json.dumps(results,indent=2))
r='library(VisualizationIntelligence);library(data.table)\n'+m['R_FIXTURES']+'\n'
for ex in selected:
 r+='tryCatch({\n'+ex['r']+'\nhtmlwidgets::saveWidget(vi_render(chart),file.path(out,"'+ex['id']+'.html"),selfcontained=FALSE)\n},error=function(e)cat("FAILED '+ex['id']+':",conditionMessage(e),"\\n"))\n'
(out/'render-r.R').write_text('args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]];dir.create(out,recursive=TRUE,showWarnings=FALSE)\n'+r)
print(json.dumps(results))
