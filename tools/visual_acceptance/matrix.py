"""Build source-bound fixtures; never execute or edit the product gallery builder."""
import sys,runpy,json
from pathlib import Path
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
m=runpy.run_path('tools/build_readme_m6.py',run_name='reference_only');ns={'vi':vi};exec(m['PY_FIXTURES'],ns)
entries=[]
for family in m['all_families']()[:22]:
 ex=next((e for e in family['examples'] if e['level']=='minimal'),family['examples'][0]);entries.append(dict(family=family['family'],python=ex['python'],r=ex['r']))
native=Path('tools/visual_quality/native-four.py').read_text().split('for name,chart in charts.items():')[0]
native=native[native.index('charts={'):];exec(native,ns)
for name,c in ns['charts'].items():entries.append(dict(family=name,chart=c))
entries.extend([
 dict(family='ternary',python="chart=vi.Ternary(pl.DataFrame({'a':[.7,.2,.1],'b':[.2,.5,.3],'c':[.1,.3,.6]}),'a','b','c')",r="chart<-Ternary(data.table(a=c(.7,.2,.1),b=c(.2,.5,.3),c=c(.1,.3,.6)),'a','b','c')"),
 dict(family='vectors',python="chart=vi.Vectors(pl.DataFrame({'x':[0.,1.,2.],'y':[0.,1.,0.],'xe':[1.,2.,1.],'ye':[1.,0.,-1.]}),'x','y','xe','ye')",r="chart<-Vectors(data.table(x=c(0,1,2),y=c(0,1,0),xe=c(1,2,1),ye=c(1,0,-1)),'x','y','xe','ye')"),
 dict(family='surfaceviews',python="chart=vi.SurfaceViews(pl.DataFrame({'x':[0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[2.,4.,1.,3.]}),'x','y','z')",r="chart<-SurfaceViews(data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(2,4,1,3)),'x','y','z')")])
themes=list(vi.designs().inspect());results=[];plan=[]
for fi,entry in enumerate(entries):
 try:
  if 'chart' in entry:c=entry['chart']
  else:exec(entry['python'],ns);c=ns['chart']
 except Exception as error:results.append(dict(family=entry['family'],error=str(error)));continue
 for ti,name in enumerate(themes):
  row=dict(family=entry['family'],theme=name,constructor='unexecuted',browser='unexecuted',pixel='uninspected')
  try:
   styled=c.customize(theme=name);row['constructor']='passed'
   # Browser stratification: all families in three anchor themes; every theme
   # in Parallel and one rotating family. Each selected case uses all 3 widths.
   chosen=name in ['nocturne','journal','blueprint'] or entry['family']=='parallel' or fi==ti%len(entries)
   if chosen:
    key=entry['family']+'__'+name
    styled.export(out,overwrite=True);(out/'index.html').replace(out/(key+'.html'))
    plan.append(dict(key=key,family=entry['family'],theme=name,widths=[1200,768,390]))
  except Exception as error:row['constructor']='failed';row['error']=str(error)
  results.append(row)
(out/'constructor-matrix.json').write_text(json.dumps(results,indent=2));(out/'plan.json').write_text(json.dumps(plan,indent=2))
r="args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]];dir.create(out,recursive=TRUE,showWarnings=FALSE)\nlibrary(VisualizationIntelligence);library(data.table)\n"+m['R_FIXTURES']+'\ncharts<-list()\n'
for e in entries:
 if 'r' in e:r+="tryCatch({\n"+e['r']+"\ncharts[['"+e['family']+"']]<-chart\n},error=function(e)cat('CONSTRUCTOR ERROR:',conditionMessage(e),'\\n'))\n"
r+=Path('tools/visual_quality/native-four.R').read_text().split('variables<-')[1].split('for(nm in names(charts))')[0].replace("c('Quality'","variables<-c('Quality'",1).replace('charts<-list(','native_charts<-list(',1)
r+='\ncharts<-c(charts,native_charts)\nplan<-jsonlite::fromJSON(args[[3]],simplifyVector=FALSE);rows<-list()\n'
r+="for(family in names(charts))for(theme in names(vi_designs()$entries)) {\n row<-list(family=family,theme=theme,constructor='passed',browser='unexecuted',pixel='uninspected')\n tryCatch({styled<-vi_customize(charts[[family]],theme=theme);key<-paste0(family,'__',theme);chosen<-any(vapply(plan,function(x)x$key==key,logical(1)));if(chosen){if(inherits(styled,c('vi_board','vi_tabs','vi_sections')))htmltools::save_html(styled,file.path(out,paste0(key,'.html'))) else htmlwidgets::saveWidget(vi_render(styled),file.path(out,paste0(key,'.html')),selfcontained=FALSE,libdir='assets')}},error=function(e){row$constructor<<-'failed';row$error<<-conditionMessage(e)})\n rows[[length(rows)+1]]<-row\n}\njsonlite::write_json(rows,file.path(out,'constructor-matrix.json'),auto_unbox=TRUE,pretty=TRUE)\n"
(out/'matrix.R').write_text(r,encoding='utf-8')
print(json.dumps({'families':len(entries),'themes':len(themes),'constructor_cases':len(results),'browser_pages':len(plan),'failures':[r for r in results if r.get('error')]}))
