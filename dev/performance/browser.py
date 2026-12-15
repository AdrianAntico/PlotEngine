"""Offline chromium, actual chart and reader assertions, fresh browser per trial."""
from pathlib import Path
import json,sys,time,statistics,csv
from playwright.sync_api import sync_playwright

root=Path(sys.argv[1]).resolve()
mode=sys.argv[2]
trial=int(sys.argv[3])
n=int(sys.argv[4])
path=root/'index.html'
errors=[]
def ms(start):
    return round(1000*(time.perf_counter()-start),1)
with sync_playwright() as pw:
    t=time.perf_counter()
    browser=pw.chromium.launch()
    out=dict(launch=ms(t),browser=browser.version,mode=mode,trial=trial,n=n)
    p=browser.new_page(offline=True,viewport={"width":1440,"height":1200})
    p.set_default_timeout(90000)
    p.on("pageerror",lambda e:errors.append(str(e)[:180]))
    p.on("request",lambda r:errors.append(r.url) if r.url.startswith(('http:','https:')) else None)
    session=p.context.new_cdp_session(p)
    def heap():
        session.send("HeapProfiler.collectGarbage")
        return session.send("Runtime.getHeapUsage")["usedSize"]
    t=time.perf_counter()
    p.goto(path.as_uri())
    p.wait_for_function("window.plotApplication?.inspect()?.count>0")
    frames={f.frame_element().get_attribute('data-pe-reader'):f for f in p.frames[1:]}
    grid=frames["TableEngine"]
    def verify(region=None):
        k=['North','South','East','West'].index(region) if region else 0
        count=n//4 if region else n
        sums=[(49+i)*n//4 for i in range(4)]
        amount=sums[k] if region else sum(sums)
        p.wait_for_function("""([count,sums,amount])=>{
          const s=plotApplication.inspect(),el=document.querySelector('.plotengine')
          if(s.count!==count || s.sums.Orders!==amount || !el.querySelector('canvas'))return false;
          const c=echarts.getInstanceByDom(el)
          return JSON.stringify(c.getOption().dataset[0].source.Orders)===JSON.stringify(sums)
        }""",arg=[count,[amount] if region else sums,amount])
        grid.wait_for_function("""([n,name])=>TableEngineGrid.api().getDisplayedRowCount()===n &&
            document.querySelector('.ag-row[row-index="0"]')?.innerText.includes(name)""",arg=[count,region or 'North'])
        frames['TextEngine'].wait_for_function("s=>document.body.innerText.includes(s)",arg=f'Orders {amount:,} on {count} rows')
        frames['DiagramEngine'].wait_for_function("s=>Array.from(document.querySelectorAll('.react-flow__node')).some(e=>e.innerText.includes(s))",arg=f'Pack {count}')
        p.evaluate("()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(done)))")
    verify()
    out['open']=ms(t)
    out['heap']=[heap()]
    def action(key):
        t=time.perf_counter()
        p.evaluate("key=>plotApplication.select('Region',key?[key]:null)",key)
        verify(key)
        return ms(t)
    out['filters']=[action('North'),action('West'),action(None)]
    if mode=='volume':
        out['heap'].append(heap())
        if n==10000:
            action("East")
            grid.get_by_text('Export CSV',exact=True).click()
            with p.expect_download() as dl:
                grid.get_by_text('Filtered rows (2500)',exact=True).click()
            with dl.value.path().open(encoding="utf-8-sig") as fh:
                records=list(csv.DictReader(fh))
            assert [(r['Region'],float(r['Orders'])) for r in records]==[('East',i%100+1) for i in range(2,n,4)]
            out['csv']=len(records)
    if mode in ('cache','direct'):
        # Use the same mounted options and reader scripts, changing chart ownership alone.
        records=(root/'charts.json').read_text(encoding="utf8")
        assert len(json.loads(records))==int(root.parent.name[6:])
        p.evaluate("""([raw,mode])=>{
          const models=JSON.parse(raw).map(r=>r.charts[0].value)
          const panel=document.createElement('section')
          panel.style='display:grid;grid-template-columns:repeat(5,1fr);width:1400px'
          document.body.prepend(panel)
          const slots=Array.from({length:10},()=>{const e=document.createElement('div');e.style='height:240px;min-width:0';panel.append(e);return e})
          const cache=PlotEngine.application.chartCache({maxIdle:20})
          let previous=[],builds=0
          window.showBatch=async start=>{
            const begin=performance.now()
            for(const [i,c] of previous.entries())mode==='cache'?cache.release(slots[i]):c.dispose()
            previous=slots.map((e,i)=>{
              const j=start+i
              const option=()=>{builds++;const v=models[j];return (window.VIPython||window.VIR).revive(structuredClone(v),v.evals).option}
              if(mode==='cache')return cache.show(e,String(j),'1',option)
              const surface=document.createElement('div');surface.style='height:100%;width:100%';e.replaceChildren(surface)
              const c=echarts.init(surface,null,{renderer:'canvas'});c.setOption(option(),{notMerge:true});return c
            })
            await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))
            for(const [i,c] of previous.entries()){
              const a=c.getOption().dataset[0].source.Orders
              if(!c.getDom().querySelector('canvas')||a.length!==4||a.some((v,k)=>v!==start+i+k+1) ||
                 c.getModel().getSeriesByIndex(0).getData().count()!==4)throw Error('Stale bars')
            }
            const {bytes,parked}=cache.inspect()
            if(bytes>16777216||parked>20)throw Error('Cache overflow')
            return {ms:performance.now()-begin,builds,bytes,parked}
          }
        }""",[records,mode])
        batches=int(root.parent.name[6:])//10
        out['batches']=[]
        # Forward, back one, return. Every unique chart reaches a rendered frame.
        for i in range(batches):
            for j in ([0] if i==0 else [i,i-1,i]):
                out['batches'].append(p.evaluate("i=>showBatch(i)",j*10))
            if i in (3,batches//2,batches-1):out['heap'].append(heap())
        out['traversal']=round(sum(x['ms'] for x in out['batches']),1)
    if mode=='long':
        out['appearance']=[]
        for i in range(100):
            out['filters'].append(action(['North','South','East','West'][i%4]))
            dark=i%2==0
            t=time.perf_counter()
            p.evaluate("m=>plotApplication.appearance(m)",'dark' if dark else 'light')
            for f in frames.values():
                f.wait_for_function("s=>getComputedStyle(document.body).backgroundColor===s",arg='rgb(16, 29, 49)' if dark else 'rgb(255, 255, 255)')
            verify(['North','South','East','West'][i%4])
            out['appearance'].append(ms(t))
            if i%10==9:out['heap'].append(heap())
    assert not errors,errors
    out.update(errors=errors)
    (root/f"{mode}-{trial}.json").write_text(json.dumps(out,indent=2))
    print(root,mode,out['open'],out.get('traversal'),max(out['filters']),out['heap'],flush=True)
    browser.close()
