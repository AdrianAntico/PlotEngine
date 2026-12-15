"""Measure repeat interactions on the same offline board, including frame churn."""
import json
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

path=Path(sys.argv[1]).resolve()
with sync_playwright() as pw:
    browser=pw.chromium.launch()
    page=browser.new_page(offline=True,viewport={"width":1440,"height":2400})
    errors=[]
    page.on("pageerror",lambda e:errors.append(str(e)))
    page.on("request",lambda r:errors.append(r.url) if r.url.startswith(("http:","https:")) else None)
    page.goto(path.as_uri())
    page.wait_for_function("live.size>0")
    page.evaluate("""()=>{
      window.ops={mounts:0,themeRemounts:0,filters:[],heap:[]}
      addEventListener('message',e=>{if(e.data?.peReader&&e.data.ready)ops.mounts++})
      document.querySelector('#Month').addEventListener('change',()=>window.start=performance.now(),true)
    }""")
    page.locator('#reveal').click()
    page.wait_for_function("app?.inspect()?.count===184")
    session=page.context.new_cdp_session(page)
    heaps=[]
    for i in range(13):
        if i:
            month,total,n=('Oct',198841,31) if i%2 else ('',1111901,184)
            page.locator('#Month').select_option(month)
            page.wait_for_function("n=>app?.inspect()?.count===n",arg=n)
            grid=page.frame_locator('iframe[data-pe-reader=TableEngine]')
            grid.get_by_text('2012-10-01' if month else '2012-07-01',exact=True).first.wait_for()
            page.frame_locator('iframe[data-pe-reader=TextEngine]').get_by_text(f'{total:,} rides on {n} days',exact=True).first.wait_for()
            page.evaluate("""()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>{
              ops.filters.push(performance.now()-window.start);r()
            })))""")
        if i%3==0:
            page.evaluate("""()=>{window.previousCharts=[...live.values()];document.getElementById('theme').click()
              ops.themeRemounts+=previousCharts.filter(c=>c.isDisposed()).length
              window.previousCharts=null
            }""")
            page.wait_for_timeout(220)
            session.send('HeapProfiler.collectGarbage')
            heaps.append(session.send('Runtime.getHeapUsage')['usedSize'])
    result=page.evaluate('ops')
    result.update(heap=heaps,errors=errors,chromium=browser.version)
    path.with_name('stress.json').write_text(json.dumps(result,indent=2))
    print(result)
    assert not errors
    browser.close()
