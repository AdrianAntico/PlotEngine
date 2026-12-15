"""Cold open, two-way scrolling and repeated route changes, offline."""
import json
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright

path = Path(sys.argv[1]).resolve()
with sync_playwright() as pw:
    browser = pw.chromium.launch()
    page = browser.new_page(offline=True, viewport={"width": 1440, "height": 950})
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(path.as_uri())
    page.wait_for_function("live.size > 0")
    session = page.context.new_cdp_session(page)
    page.evaluate("""()=>{
      window.cost={created:live.size,disposed:0,options:live.size};
      const chart=live.values().next().value;
      for(const [obj,k,field] of [[echarts,'init','created'],[Object.getPrototypeOf(chart),'dispose','disposed'],
                                  [Object.getPrototypeOf(chart),'setOption','options']]){
        const fn=obj[k]; obj[k]=function(...args){cost[field]++;return fn.apply(this,args)}
      }
    }""")
    trials = []
    for lap in range(4):
        result = page.evaluate("""async()=>{
          const frame=()=>new Promise(r=>requestAnimationFrame(r));
          const start=performance.now(), before={...cost};
          let visits=0, maxLive=0, maxParked=0, maxBytes=0;
          for(const i of [1,3,4,3,1,0,2,5,6,0]){
            const changed=new Promise(r=>addEventListener('hashchange',r,{once:true}));
            nav.children[i].click();
            await changed;
            const keys=Array.from(main.querySelectorAll('.chart'),el=>el.id);
            for(const key of [...keys,...keys.slice(0,-1).reverse()]){
              const el=()=>document.getElementById(key);
              el().scrollIntoView({block:'center'});
              for(let n=0;!live.has(el());n++){
                if(n>100)throw Error('Missing '+i+' '+key);
                await frame()
              }
              await frame();
              const c=live.get(el()), spec=plots[+key.slice(1)], opt=c.getOption();
              if(c.isDisposed()||!el().querySelector('canvas')||
                 opt.series.length!==Object.keys(spec.series).length ||
                 Object.entries(spec.series).some(([name,ys],j)=>{
                   const s=opt.series[j];
                   return name!==s.name || ys.length!==s.data.length || ys.some((v,k)=>
                     spec.kind==='scatter'?s.data[k][0]!==spec.x[k]||s.data[k][1]!==v:s.data[k]!==v)
                 }))throw Error('Stale series '+i+' '+key);
              visits++;
              maxLive=Math.max(maxLive,cost.created-cost.disposed);
              if(typeof lifecycle!=='undefined'){
                const {parked,bytes}=lifecycle.inspect();
                maxParked=Math.max(maxParked,parked);maxBytes=Math.max(maxBytes,bytes)
              }
            }
          }
          return {ms:performance.now()-start,visits,maxLive,maxParked,maxBytes,
                  ...Object.fromEntries(Object.keys(cost).map(k=>[k,cost[k]-before[k]]))}
        }""")
        session.send('HeapProfiler.collectGarbage')
        result['heap'] = session.send('Runtime.getHeapUsage')['usedSize']
        print(result, flush=True)
        trials.append(result)
    if "--baseline" not in sys.argv[2:]:
        assert page.evaluate("typeof lifecycle!=='undefined'")
        assert all(t["maxParked"] <= 32 and t["maxBytes"] <= 24*1024**2 for t in trials)
        assert all(t["visits"] == 86 and t["maxLive"] <= 40 for t in trials)
        assert all(t["created"] == t["disposed"] == t["options"] == 0 for t in trials[1:])
        assert trials[-1]["heap"] - trials[1]["heap"] < 2*1024**2
        page.evaluate("""()=>{
          const test=(ok,message)=>{if(!ok)throw Error(message)};
          const host=document.createElement('div');
          host.style.cssText='width:320px;height:180px';
          document.body.append(host);
          const cache=PlotEngine.application.chartCache({maxIdle:1,maxCanvasBytes:1024*1024});
          let calls=0, clicks=0;
          function options(){
            return {animation:false,xAxis:{},yAxis:{},series:[{type:'scatter',data:[[1,++calls]]}]}
          }
          const a=cache.show(host,'a','1',options,()=>clicks--);
          cache.release(host);
          host.style.width='260px';
          const again=cache.show(host,'a','1',options,()=>clicks++);
          again.trigger('click',{dataIndex:0});
          test(again===a && clicks===1 && calls===1 && a.getWidth()===260,'resize or stale listener');
          cache.show(host,'a','2',options);
          test(a.getOption().series[0].data[0][1]===2,'stale revision');
          cache.release(host);
          const b=cache.show(host,'b','1',options);
          cache.release(host);
          test(a.isDisposed() && !b.isDisposed(),'count limit');
          cache.dispose();
          test(b.isDisposed() && !cache.inspect().bytes,'teardown');
          const tiny=PlotEngine.application.chartCache({maxCanvasBytes:1});
          const big=tiny.show(host,'a','1',options);
          tiny.release(host);
          test(big.isDisposed() && !tiny.has('a'),'pixel limit');
          host.remove();
        }""")
        page.locator('#Month').select_option('Oct')
        page.wait_for_function("live.get(document.getElementById('c0'))?.getOption().series[0].data.length===31")
        page.locator('nav a').nth(4).click()
        page.locator('#component').select_option('2')
        page.locator('#theme').click()
        page.set_viewport_size({"width":390,"height":840})
        page.locator('nav a').first.click()
        page.wait_for_function("""()=>{
          const el=document.getElementById('c0'), c=live.get(el);
          if(page!==0 || !c || c.getWidth()!==el.clientWidth)return false;
          const o=c.getOption();
          return o.color[0]===colors()[0] && o.series[0].data.length===31 &&
            o.series[0].data.every((v,i)=>v===rows[i].Actual)
        }""")
        chart=page.locator('#c0')
        x,y=chart.evaluate("""el=>{
          const c=echarts.getInstanceByDom(el.firstElementChild)
          return c.convertToPixel({seriesIndex:0},[rows[3].Date,rows[3].Actual])
        }""")
        chart.click(position={'x':x,'y':y})
        page.wait_for_function("page===1 && day==='2012-10-04'")
    assert not errors, errors
    path.with_name("lifecycle.json").write_text(json.dumps(trials,indent=2))
    browser.close()
