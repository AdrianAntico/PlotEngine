"""Offline acceptance on the five Python publications and the R dispatch board."""
from pathlib import Path
import csv
import sys
from playwright.sync_api import sync_playwright, expect

root = Path(sys.argv[1]).resolve()
cases = [
    ('dispatch', 7, 'Region', 'North', 2),
    ('flights', '22.2%', 'Hour', '07:00', '8.6%'),
    ('campaign', '117', 'Channel', 'Cellular', '149'),
    ('inventory', '16,522', 'Item', '47566', '2,670'),
    ('yields', '47 bp', 'Year', '2023', '-63.3 bp'),
    ('models', '0.15248', 'Airport', 'EWR', '0.17024')]


def check_frames(page):
    # Browsers suspend animation frames in offscreen sandboxed readers.
    page.locator('iframe[data-pe-reader="DiagramEngine"]').scroll_into_view_if_needed()
    diagram=page.locator('iframe[data-pe-reader="DiagramEngine"]').element_handle().content_frame()
    diagram.wait_for_function("""()=>{
        const box=document.querySelector('.de-canvas')?.getBoundingClientRect();
        const nodes=[...document.querySelectorAll('.react-flow__node')];
        const reader=document.querySelector('.de-reader');
        return box && nodes.length===3 && reader.clientHeight===innerHeight &&
            getComputedStyle(reader).borderRadius==='0px' && nodes.every(n=>{
                const r=n.getBoundingClientRect();
                return r.width>0 && r.top>=box.top-1 && r.bottom<=box.bottom+1 &&
                    r.left>=box.left-1 && r.right<=box.right+1;
            });
    }""")
    page.locator('iframe[data-pe-reader="TableEngine"]').scroll_into_view_if_needed()
    table=page.locator('iframe[data-pe-reader="TableEngine"]').element_handle().content_frame()
    table.wait_for_function("""()=>document.documentElement.scrollHeight<=innerHeight+1 &&
        document.querySelector('.te-grid').clientHeight>=100""")


def investigate(page):
    def select(index,name):
        chart=page.locator('.plotengine').nth(index)
        x,y=chart.evaluate("""(el,key)=>{const c=echarts.getInstanceByDom(el);
         const series=c.getModel().getSeriesByIndex(0).getData();
         const i=series.indexOfName(key);
         return c.convertToPixel({seriesIndex:0},[key,series.get('Late',i)/2])}""",name)
        chart.click(position={'x':x,'y':y})
        page.mouse.move(1,1)
    page.locator('#choice').select_option('19:00')
    expect(page.locator('#rate')).to_have_text('35.6%')
    select(1,'JFK')
    page.wait_for_function("plotApplication.inspect().dimensions[1].selected.length===1")
    select(1,'EWR')
    page.wait_for_function("plotApplication.inspect().dimensions[1].selected.length===2")
    select(2,'Jul')
    expect(page.locator('#count')).to_contain_text('681 late out of 1,253')
    table=page.frame_locator('[data-pe-reader="TableEngine"]')
    table.get_by_text("Export CSV",exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (2)",exact=True).click()
    with download.value.path().open(encoding="utf-8-sig") as f:
        result=list(csv.DictReader(f))
    with (Path(__file__).resolve().parents[2]/'docs-site/field-data/flights.csv').open() as f:
        rows=[r for r in csv.DictReader(f) if r['airport'] in ('JFK','EWR')
              and int(r['hour'])==19 and int(r['month'])==7]
    assert sorted((r['Airport'],r['Month'],r['Hour'],int(r['Flights']),int(r['Late'])) for r in result)==sorted(
        (r['airport'],'Jul','19:00',int(r['departures']),int(r['delayed'])) for r in rows),result
    search=table.get_by_placeholder("Search",exact=True)
    search.fill("JFK")
    page.wait_for_function("plotApplication.inspect().count===1")
    search.fill("no-records-match")
    expect(page.locator('#delta')).to_have_text('No matches')
    page.get_by_text("Reset all",exact=True).click()
    expect(page.locator('#rate')).to_have_text('22.2%')


with sync_playwright() as pw:
    browser=pw.chromium.launch()
    for name,initial,key,field,selected in cases:
        page=browser.new_page(viewport={'width':1440,'height':1000},offline=True)
        page.set_default_timeout(12000)
        errors=[]
        page.on('pageerror',lambda e: (errors.append(str(e)),print(str(e)[:170],flush=True)))
        page.on('request',lambda r:errors.append(r.url) if r.url.startswith(('http:','https:')) else None)
        page.goto((root/(name+'.html')).as_uri(),timeout=30000)
        page.evaluate("async()=>{await plotApplication.ready}")
        page.evaluate("""()=>{window.changes=0;window.stopListening=plotApplication.subscribe(s=>{
            changes++;s.count=-1});plotApplication.update(0,{backgroundColor:'#101d31'})}""")
        assert page.evaluate('plotApplication.inspect().count>0')
        check_frames(page)
        if name=='dispatch':
            assert page.evaluate('plotApplication.inspect().count')==initial
            page.get_by_role('button',name='North',exact=True).click()
            page.wait_for_function('plotApplication.inspect().count===2 && plotApplication.inspect().sums.Orders===22')
        else:
            expect(page.locator('#rate')).to_have_text(initial)
            page.locator('#choice').select_option(field)
            expect(page.locator('#rate')).to_have_text(selected)
        state=page.evaluate('plotApplication.inspect()')
        assert page.evaluate('changes>=2')
        page.evaluate('stopListening()')
        for mode in ('light','dark'):
            if name=='dispatch':
                page.evaluate('m=>plotApplication.appearance(m)',mode)
            else:
                page.locator('#theme').click()
            assert len(page.frames)>=4
            for f in page.frames[1:4]:
                f.wait_for_function("m=>document.body.style.background.includes(m==='light'?'255':'16')",arg=mode)
            table=page.frame_locator('[data-pe-reader="TableEngine"]')
            expect(table.locator('.te-search')).to_have_css('background-color',
                'rgb(255, 255, 255)' if mode=='light' else 'rgb(16, 29, 49)')
            check_frames(page)
            assert state==page.evaluate('plotApplication.inspect()')
        if name!='dispatch':
            page.get_by_role("button",name="Records",exact=True).click()
            expect(page.locator('#records')).to_be_in_viewport()
        if name=='flights':
            investigate(page)
        if name in ('yields','campaign','inventory'):
            page.locator('#slider').press('End')
            expect(page.locator('#rate')).not_to_have_text(selected)
        page.evaluate("key=>plotApplication.select(key,[])",key)
        page.wait_for_function("plotApplication.inspect().count===0")
        page.evaluate("key=>plotApplication.select(key,null)",key)
        page.wait_for_function("plotApplication.inspect().count>0")
        page.set_viewport_size({"width":390,"height":860})
        page.wait_for_function("""()=>[...document.querySelectorAll('.plotengine')].every(el=>
            el.clientWidth>0&&el.clientWidth<390&&echarts.getInstanceByDom(el)?.getWidth()===el.clientWidth)""")
        check_frames(page)
        assert page.evaluate('document.documentElement.scrollWidth<=innerWidth'),name
        page.evaluate('plotApplication.dispose();plotApplication.dispose()')
        assert page.locator('[data-pe-application] > *').count()==0
        assert not errors,errors
        print(name,'PASS',flush=True)
        page.close()
    browser.close()
