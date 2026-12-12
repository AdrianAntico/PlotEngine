from pathlib import Path
import json,statistics
from playwright.sync_api import sync_playwright
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('before',type=Path)
parser.add_argument('after',type=Path)
args=parser.parse_args()
rows=[]; job=json.loads((args.before/'bike-1.json').read_text())
with sync_playwright() as pw:
 for rep in range(3):
  for build,h in ([(args.after,'r'),(args.before,'python'),(args.after,'python'),(args.before,'r')][::1 if rep%2==0 else -1]):
   b=pw.chromium.launch(channel='chrome');p=b.new_page(offline=True,viewport={'width':1440,'height':900})
   p.goto(Path(f'{build}/bike-1-{h}.html').resolve().as_uri())
   p.wait_for_function("document.querySelector('#predictions-card [data-ri-mounted]')");p.wait_for_timeout(750)
   p.evaluate("""()=>{window.cost={};for(const k of ['state','update']){const f=PlotEngine[k];PlotEngine[k]=function(...args){let t=performance.now();try{return f.apply(this,args)}finally{(cost[k]??=[]).push(performance.now()-t)}}}
    window.chartMeasure=echarts.getInstanceByDom(document.querySelector('#predictions-card [_echarts_instance_]'));const nativeSet=chartMeasure.setOption;chartMeasure.setOption=function(...args){(cost.paints??=[]).push(Object.keys(args[0]));return nativeSet.apply(this,args)};chartMeasure.dispatchAction({type:'dataZoom',start:15,end:75});}""")
   for i in range(6):
    model=['baseline','tuned_random_forest'][i%2]
    r=p.evaluate("""async name=>{await new Promise(requestAnimationFrame);window.cost={};let t=performance.now();document.querySelector('#predictions-card [data-variant="'+name+'"]').click();let elapsed=performance.now()-t, measured=JSON.parse(JSON.stringify(cost));await new Promise(f=>requestAnimationFrame(()=>requestAnimationFrame(f)));let opt=chartMeasure.getOption();return {handler:elapsed,paints:measured.paints,state:measured.state,update:measured.update,zoom:opt.dataZoom.map(z=>[z.start,z.end]),data:[chartMeasure.getModel().getSeriesByIndex(0).getRawData().get('Prediction',2)]}}""",model)
    assert [15,75] in r['zoom'],r
    ref=job['predictions'][model][2]['Prediction'];assert str(ref) in str(r['data']) or any(abs(float(v)-ref)<1e-7 for v in (r['data'].values() if isinstance(r['data'],dict) else r['data']) if isinstance(v,(float,int))),(r,ref)
    rows.append(dict(host=h,build='after' if build==args.after else 'before',process=rep,model=model,**r))
   b.close()
Path('model-switch-runs.json').write_text(json.dumps(rows,indent=2))
for h in ['r','python']:
 a=[x for x in rows if x['host']==h];print(h,len(a),[(k,round(statistics.median(sum(x[k]) if isinstance(x[k],list) else x[k] for x in a),2)) for k in ['state','update','handler']])
