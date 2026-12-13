"""Run with installed PlotEngine, Polars, Plotly, pyecharts, Playwright Chromium,
Rscript, data.table, PlotEngine, jsonlite, htmlwidgets and echarts4r.
Usage: python dev/tools/line_benchmark.py NEW_DIRECTORY
"""
import json
import platform
import shutil
import subprocess
import sys
import time
from pathlib import Path
import plotly
import plotly.graph_objects as go
import plotengine as pe
import polars as pl
import pyecharts
from pyecharts.charts import Line
from pyecharts import options as opts
from playwright.sync_api import sync_playwright

root = Path(sys.argv[1]).resolve()
root.mkdir(parents=True)
output = {}
with sync_playwright() as pw:
    browser = pw.chromium.launch()
    output["environment"] = dict(platform=platform.system(), python=platform.python_version(),
        browser=browser.version, plotly=plotly.__version__, pyecharts=pyecharts.__version__,
        polars=pl.__version__, plotengine=pe.__version__, cpu=platform.processor())
    for n in [10000,100000,1000000]:
        print(n,flush=True)
        path = root / str(n)
        path.mkdir()
        x = list(range(n))
        y = [(i%157 + (i//157)%97) for i in x]
        df = pl.DataFrame(dict(x=x,y=y))
        df.write_csv(path/'input.csv')
        out = path/'python'
        chart = pe.Lines(df,x='x',y='y',height=460,animation=False,smooth=False,
            SeriesParams=pe.SeriesParams(showSymbol=False),LabelParams=pe.LabelParams(show=False))
        pe.Export(chart,str(out))
        for key in ['plotly','pyecharts']:
            (path/key).mkdir()
        go.Figure(go.Scattergl(x=x,y=y,mode='lines')).update_layout(height=460).write_html(
            path/'plotly/index.html',include_plotlyjs=True)
        shutil.copy(next(out.rglob('echarts.min.js')),path/'pyecharts/echarts.min.js')
        line = Line(init_opts=opts.InitOpts(width='100%',height='460px',js_host='./',
            animation_opts=opts.AnimationOpts(animation=False)))
        line.add_xaxis(x).add_yaxis('y',y,is_symbol_show=False,label_opts=opts.LabelOpts(is_show=False))
        line.set_global_opts(xaxis_opts=opts.AxisOpts(type_='value'))
        line.render(str(path/'pyecharts/index.html'))
        subprocess.run(['Rscript',str(Path(__file__).with_suffix('.R').resolve())],cwd=path,check=True)
        output["R"]=json.loads((path/'versions.json').read_text())
        libs=['python','r','plotly','echarts4r','pyecharts']
        results=output[str(n)]={}
        for k in libs:
            results[k]=dict(bytes=sum(f.stat().st_size for f in (path/k).rglob('*') if f.is_file()),ms=[])
        for trial in range(3):
            for k in libs[trial:]+libs[:trial]:
                p=browser.new_page(viewport=dict(width=1100,height=600),offline=True)
                errors=[]
                p.on('pageerror',lambda exc: errors.append(str(exc)))
                start=time.perf_counter()
                p.goto((path/k/'index.html').as_uri(),timeout=120000)
                p.wait_for_function("""n=>{
                    const d=document.querySelector('.js-plotly-plot');
                    if(d) return d._fullLayout && d.data[0].y.length===n && d.querySelector('.xtick') && d.querySelector('canvas');
                    const e=document.querySelector('[_echarts_instance_]');
                    if(!e || !window.echarts) return false;
                    const c=echarts.getInstanceByDom(e), s=c?.getModel()?.getSeriesByIndex(0);
                    return s?.getData().count()===n && c.getZr().storage.getDisplayList().some(a=>a.type==='tspan');
                }""",arg=n,timeout=120000)
                p.evaluate("new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>r(true))))")
                ms=round((time.perf_counter()-start)*1000)
                print(k,ms,errors[:1],flush=True)
                assert not errors
                if not trial:p.screenshot(path=path/(k+'.png'))
                p.close()
                results[k]['ms'].append(ms)
                (root/'results.json').write_text(json.dumps(output,indent=2)+'\n')
    browser.close()
