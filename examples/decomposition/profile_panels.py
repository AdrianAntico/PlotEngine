"""Profile all boards with browser frame polling and independent data checks."""
import json, sys, statistics, csv
from pathlib import Path
from playwright.sync_api import sync_playwright
path=Path(sys.argv[1]).resolve()
source=json.loads(path.read_text(encoding="utf8").split('<script id="data" type="application/json">')[1].split('</script>')[0])
if 'pool' not in source:
    import gzip,base64
    packed=path.read_text(encoding='utf8').split('<script id="bundle" type="application/octet-stream">')[1].split('</script>')[0]
    source['pool']=json.loads(gzip.decompress(base64.b64decode(packed)))[1]
def records(i):
    for parts in source['boards'][i][2]:
        line=next(source['pool'][k] for k in parts if source['pool'][k].startswith(
            ('</script><div data-te-mount>', '</script><div data-de-mount>', '<script type="application/json" id="te-grid-payload">')))
        yield json.loads(line.split('<script type="application/json" ')[1].split('>',1)[1].split('</script>')[0])
with sync_playwright() as pw:
    b=pw.chromium.launch()
    p=b.new_page(offline=True,viewport={'width':1440,'height':950})
    errors=[]
    p.on('pageerror',lambda e:errors.append(str(e)))
    p.goto(path.as_uri())
    p.wait_for_function("D.pool && live.size")
    p.locator('nav a').last.click()
    p.wait_for_function("page===6")
    p.evaluate("""()=>{
    window.trace=[]
    document.addEventListener('change',e=>{
      if(e.target.id==='board')trace.push({index:+e.target.value,start:performance.now()})
    },true)
    addEventListener('message',e=>{
      const f=[...document.querySelectorAll('#host iframe')].find(f=>e.source===f.contentWindow)
      if(f && trace.length && e.data?.peReader){
        const t=trace.at(-1)
        if(e.data.ready)t[f.dataset.peReader]=performance.now()-t.start
        if(e.data.dimensions)t.data=performance.now()-t.start
      }
    },true)
    }""")
    for i in range(30):
        narrative,diagram,spec=records(i)
        p.locator('#board').select_option(str(i))
        p.wait_for_function("""()=>document.querySelector('#status').innerText.includes('1,111,901 rides')""")
        p.locator('#host iframe[data-pe-reader=TableEngine]').scroll_into_view_if_needed()
        frames={f.frame_element().get_attribute('data-pe-reader'):f for f in p.frames[1:]}
        grid=frames['TableEngine']
        if i==0:
            p.evaluate("window.firstCharts=[...document.querySelectorAll('#host .plotengine')].map(el=>echarts.getInstanceByDom(el))")
            original=frames
        assert original==frames
        assert p.evaluate("firstCharts.length===3 && firstCharts.every((c,j)=>!c.isDisposed() && echarts.getInstanceByDom(document.querySelectorAll('#host .plotengine')[j])===c)")
        assert grid.evaluate("TableEngineGrid.instances()===1")
        replaced=grid.evaluate("()=>{const api=TableEngineGrid.api(),same=window.lastGrid===api;window.lastGrid=api;return !same}")
        assert replaced==(i==0 or i==12 or i>=24),i
        grid.wait_for_function("""()=>document.querySelector('.ag-row[row-index="0"]')?.innerText.includes("2012-07-01")""")
        frames['TextEngine'].wait_for_function("""()=>document.body.innerText.includes('1,111,901')""")
        frames['DiagramEngine'].wait_for_function("""()=>document.querySelectorAll('.react-flow__node').length===3""")
        frames['DiagramEngine'].wait_for_function("""labels=>labels.every(l=>[...document.querySelectorAll('.react-flow__node')].some(n=>n.textContent.includes(l)))""",arg=[n['label'] for n in diagram['nodes']])
        frames['TextEngine'].wait_for_function("""s=>document.body.innerText.includes(s)""",arg=narrative['content']['content'][1]['content'][0]['text'])
        p.evaluate("()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>{trace.at(-1).verified=performance.now()-trace.at(-1).start;r()})))")
        if i in (0,1,12,24):print(p.evaluate("trace.at(-1)"),flush=True)
        expected=p.evaluate("""i=>D.boards[i][1].charts.map(c=>c.value.option.dataset[0].source)""",i)
        actual=p.evaluate("""()=>Array.from(document.querySelectorAll('#host .plotengine'),e=>echarts.getInstanceByDom(e).getOption().dataset[0].source)""")
        for a,e in zip(actual,expected,strict=True):
            for k,v in e.items():
                assert all(x==y or abs(x-y)<1e-7 for x,y in zip(v,a[k],strict=True)), (i,k,v,a[k])
        data=grid.evaluate("""()=>JSON.parse(document.getElementById('te-grid-payload').textContent)""")
        col=data['columns'][2]['id']
        assert grid.locator(f'.ag-row[row-index="0"] [col-id="{col}"]').first.inner_text()==data['text'][col][0]
        assert data==spec
        assert p.evaluate("""i=>D.boards[i][1].charts.every(({value:{option:o}},j)=>{
          const el=document.querySelectorAll('#host .plotengine')[j]
          const current=echarts.getInstanceByDom(el).getOption()
          return current.series.length===1 && current.series[0].name===o.series[0].name &&
             current.series[0].encode.y===o.series[0].encode.y &&
             current.yAxis[0].name===o.yAxis[0].name && el.getAttribute('aria-label').startsWith(o.title.text) && current.title[0].text===o.title.text
        })""",i),i
        if i in (1,12,13,24,25,26,27,28,29):
            grid.get_by_placeholder('Search',exact=True).fill('2012-10-29')
            p.wait_for_function("document.querySelector('#status').innerText.includes('1 day ')")
            grid.get_by_text('Export CSV',exact=True).click()
            with p.expect_download() as dl:
                grid.get_by_text('Filtered rows (1)',exact=True).click()
            with dl.value.path().open(encoding='utf-8-sig') as f:
                row,=csv.DictReader(f)
            j=data['text']['Date'].index('2012-10-29')
            assert row['Date']=='2012-10-29' and row[col]==spec['sort'][col][j],(row,col,spec['sort'][col][j])
    rows=p.evaluate('trace')
    assert sum('TableEngine' in t for t in rows)==1
    p.locator('#Month').select_option('Oct')
    p.wait_for_function("document.querySelector('#status').innerText.includes('198,841 rides')")
    for i in [24,12,0,29]:
        p.locator('#board').select_option(str(i))
        p.wait_for_function("document.querySelector('#status').innerText.includes('198,841 rides')")
        grid=next(f for f in p.frames[1:] if f.frame_element().get_attribute('data-pe-reader')=='TableEngine')
        assert grid.evaluate("TableEngineGrid.api().getDisplayedRowCount()")==31
    bar=p.locator('#host .plotengine').first
    point=bar.evaluate("""el=>{
        const c=echarts.getInstanceByDom(el),d=c.getOption().dataset[0].source
        const [x,y]=c.convertToPixel({seriesIndex:0},['Workday',d.CasualPct[d.Day.indexOf('Workday')]/2])
        return {x,y}
    }""")
    bar.click(position=point)
    p.wait_for_function("document.querySelector('#status').innerText.includes('22 days')")
    assert grid.evaluate("TableEngineGrid.api().getDisplayedRowCount()")==22
    assert not errors,errors
    path.with_name('profile.json').write_text(json.dumps(rows,indent=2))
    print(sum(t['verified'] for t in rows),statistics.median(t['verified'] for t in rows))
    b.close()
