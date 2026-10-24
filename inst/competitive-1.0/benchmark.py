"""Installed pyecharts native recipes for the shared frozen analyst tasks."""
from pathlib import Path
import ast,hashlib,json,platform,statistics,sys,time,urllib.request,os
import pyecharts
from pyecharts import options as opts
from pyecharts.charts import Bar,Line,Grid,Page,Polar
from pyecharts.commons.utils import JsCode
from pyecharts.globals import ChartType,CurrentConfig
x=[1,2,3];a=[2,4,6];b=[3,5,7];rate=[.1,.2,.3];x2=[1,3,5];a2=[10,20,30]
lower=[1,2,3];upper=[3,6,9]
precise=[1.0000000000000002,.30000000000000004,-.9999999999999999]
cb=JsCode("function(p){p=Array.isArray(p)?p[0]:p;return 'units: '+(Array.isArray(p.value)?p.value[1]:p.value);}")
recipes={
 'ordinary': 'Bar().add_xaxis(x).add_yaxis("a",a)',
 'area': 'Line().add_xaxis(x).add_yaxis("a",a,is_smooth=True,is_symbol_show=False,areastyle_opts=opts.AreaStyleOpts(opacity=.35))',
 'mixed': 'Bar().add_xaxis(x).add_yaxis("a",a).overlap(Line().add_xaxis(x).add_yaxis("b",b))',
 'multi_axis': 'Bar().add_xaxis(x).add_yaxis("a",a).extend_axis(yaxis=opts.AxisOpts(type_="value")).overlap(Line().add_xaxis(x).add_yaxis("rate",rate,yaxis_index=1))',
 'independent': 'Line().add_xaxis([]).add_yaxis("first",[opts.LineItem(value=[xx,yy]) for xx,yy in zip(x,a)]).add_yaxis("second",[opts.LineItem(value=[xx,yy]) for xx,yy in zip(x2,a2)]).set_global_opts(xaxis_opts=opts.AxisOpts(type_="value"))',
 'grouped': 'Line().add_xaxis(x).add_yaxis("North",a).add_yaxis("South",b)',
 'faceted': 'Grid().add(Line().add_xaxis(x).add_yaxis("North",a),grid_opts=opts.GridOpts(pos_right="55%"),grid_index=0).add(Line().add_xaxis(x).add_yaxis("South",b),grid_opts=opts.GridOpts(pos_left="55%"),grid_index=1)',
 'uncertainty': 'Line().add_xaxis(x).add_yaxis("lower",lower,stack="interval",is_symbol_show=False,linestyle_opts=opts.LineStyleOpts(opacity=0)).add_yaxis("supplied interval",[hi-lo for lo,hi in zip(lower,upper)],stack="interval",is_symbol_show=False,linestyle_opts=opts.LineStyleOpts(opacity=0),areastyle_opts=opts.AreaStyleOpts(opacity=.25)).add_yaxis("a",a)',
 'interactions': 'Line().add_xaxis(x).add_yaxis("a",a).set_global_opts(datazoom_opts=[opts.DataZoomOpts(type_="inside",range_start=0,range_end=100),opts.DataZoomOpts(type_="slider",range_start=0,range_end=100)])',
 'dashboard': 'Page().add(Bar().add_xaxis(x).add_yaxis("a",a),Bar().add_xaxis(x2).add_yaxis("a",a2))',
 'callbacks': 'Bar().add_xaxis(x).add_yaxis("a",a).set_global_opts(tooltip_opts=opts.TooltipOpts(formatter=cb))',
 'precision': 'Line().add_xaxis(x).add_yaxis("a",precise).set_global_opts(xaxis_opts=opts.AxisOpts(type_="value"))',
 'advanced': 'Polar().add_schema(angleaxis_opts=opts.AngleAxisOpts(data=["A","B","C"],type_="category")).add("a",a,type_=ChartType.BAR)'
}
# Preserve native category identities for discrete bar/band tasks; numeric value
# axes are explicit for continuous lines and independently sampled datasets.
for _task in ('area','grouped','interactions'):
 if '.set_global_opts(' in recipes[_task]:
  recipes[_task]=recipes[_task].replace('.set_global_opts(','.set_global_opts(xaxis_opts=opts.AxisOpts(type_="value"),',1)
 else:recipes[_task]+='.set_global_opts(xaxis_opts=opts.AxisOpts(type_="value"))'
for _task in ('mixed','multi_axis','uncertainty','faceted'):
 recipes[_task]=recipes[_task].replace('.add_xaxis(x)','.add_xaxis([str(v) for v in x])')
def main(out):
 out=Path(out);gallery=out/'gallery';gallery.mkdir(exist_ok=True);(out/'recipes').mkdir(exist_ok=True)
 assets=gallery/'assets';assets.mkdir(exist_ok=True)
 url=CurrentConfig.ONLINE_HOST+'echarts.min.js';target=assets/'echarts.min.js'
 if not target.exists():urllib.request.urlretrieve(url,target)
 CurrentConfig.ONLINE_HOST='./assets/'
 results={}
 for task,code in recipes.items():
  if os.environ.get("VI_BENCHMARK_TASKS") and task not in os.environ["VI_BENCHMARK_TASKS"].split(","):continue
  (out/'recipes'/('pyecharts-'+task+'.py')).write_text(code+'\n')
  samples=[];err=None;chart=None;warn=[]
  try:
   for i in range(6):
    start=time.perf_counter();chart=eval(code,globals());elapsed=time.perf_counter()-start
    if i:samples.append(elapsed)
   if task=='interactions':
    chart.add_js_funcs("chart_"+chart.chart_id+".on('click',function(p){window.__vi_benchmark_click=(window.__vi_benchmark_click||0)+1;});")
   # Native pyecharts JSON readback is assessed as source/options; not Python object pickle parity.
   raw=chart.dump_options() if not isinstance(chart,Page) else "["+",".join(c.dump_options() for c in chart._charts)+"]";(gallery/('pyecharts-'+task+'.json')).write_text(raw)
   chart.render(str(gallery/('pyecharts-'+task+'.html')))
  except Exception as ex:err=repr(ex)
  tree=ast.parse(code)
  results['pyecharts-'+task]={'package':'pyecharts','task':task,'constructed':err is None,'error':err,'elapsed_warm_seconds':samples,'recipe_characters':len(code),'recipe_calls':sum(isinstance(n,ast.Call) for n in ast.walk(tree)),'recipe_ast_nodes':sum(1 for _ in ast.walk(tree)),'readback_scope':'dump_options retained; functions are JS expressions so plain JSON.loads is not an object roundtrip','documentation_dependence':'official source and installed signatures consulted; no human trial'}
 (out/'PYTHON_RESULTS_6.json').write_text(json.dumps(results,indent=2))
 (out/'PYTHON_RUNTIME.json').write_text(json.dumps({'python':sys.version,'platform':platform.platform(),'pyecharts':pyecharts.__version__,'pyecharts_file':pyecharts.__file__,'asset_url':url,'asset_sha256':hashlib.sha256(target.read_bytes()).hexdigest()},indent=2))
 print(json.dumps({k:v['error'] or 'BUILT' for k,v in results.items()},indent=2))
if __name__=='__main__':main(sys.argv[1])
