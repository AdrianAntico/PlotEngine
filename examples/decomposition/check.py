"""Offline end-to-end acceptance. Run after build.py. Writes evidence beside the HTML."""
import csv, json, sys, time, statistics
from pathlib import Path
from playwright.sync_api import sync_playwright,expect

root=Path(sys.argv[1]).resolve().parent
source=list(csv.DictReader(Path(__file__).with_name('day.csv').open()))
rows=source[547:]
def now():return time.perf_counter()
def ms(t):return round((now()-t)*1000)
def summary(seq):
    return dict(median=statistics.median(seq),minimum=min(seq),maximum=max(seq),p95=sorted(seq)[int(.95*len(seq))])

with sync_playwright() as pw:
    t=now()
    browser=pw.chromium.launch()
    results={'launch':ms(t),'open':[],'tables':[],'visits':[]}
    errors=[]
    def open_page():
        p=browser.new_page(offline=True,viewport={'width':1440,'height':950})
        p.set_default_timeout(16000)
        p.on('pageerror',lambda e:errors.append(str(e)[:240]))
        p.on('request',lambda r:errors.append(r.url) if r.url.startswith(('http:','https:')) else None)
        t=now()
        p.goto(Path(sys.argv[1]).resolve().as_uri())
        p.wait_for_function("live.size && [...live.values()][0].getOption().series[0].data.length===184")
        expect(p.locator('.cards b').first).to_have_text('1,111,901')
        p.evaluate("()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))")
        results['open'].append(ms(t))
        return p
    for _ in range(2):
        open_page().close()
    p=open_page()
    p.screenshot(path=root/'Executive.png')
    t=now()
    p.locator('.flag button').click()
    expect(p.locator('main')).to_contain_text('2012-10-29')
    expect(p.locator('.cards b').last).to_have_text('22')
    assert p.evaluate('Math.abs(worst().Estimate-D.base[0]-seq(12).reduce((a,j)=>a+eff(worst(),j),0))<0.001')
    p.locator('#Day').select_option('Workday')
    p.locator('#Month').select_option('Oct')
    filtered=[r for r in rows if r['mnth']=='10' and r['workingday']=='1']
    total=sum(int(r['cnt']) for r in filtered)
    p.locator('nav a').nth(2).click()
    p.locator('#lift').press('End')
    expect(p.locator('#scenario b').nth(1)).to_have_text(f"{sum(int(r['casual']) for r in filtered)*.3:,.0f}")
    p.locator('nav a').nth(3).click()
    p.locator('#variable').select_option("1")
    expect(p.locator('h1')).to_contain_text('Humidity')
    p.locator('#reveal').click()
    expect(p.locator('#status')).to_contain_text(f'{total:,} rides')
    def frame(kind):return p.frame_locator('iframe[data-pe-reader="'+kind+'Engine"]')
    table=frame('Table')
    table.get_by_text('Export CSV',exact=True).click()
    with p.expect_download() as dl:
        table.get_by_text(f'Filtered rows ({len(filtered)})',exact=True).click()
    with dl.value.path().open(encoding='utf-8-sig') as f:
        received=list(csv.DictReader(f))
    assert sorted((r['Date'],int(r['Actual'])) for r in received)==sorted((r['dteday'],int(r['cnt'])) for r in filtered)
    results['investigation']=ms(t)
    p.locator('#theme').click()
    expect(p.locator('#status')).to_contain_text(f'{total:,} rides')
    p.locator('#reveal').click()
    p.locator('#reset').click()
    p.locator('#Month').select_option('Aug')
    p.locator('#Weather').select_option('Rain / snow')
    expect(p.locator('h1')).to_have_text("No days match.")
    p.locator('#reset').click()
    p.locator('nav a').nth(4).click()
    p.locator('#component').select_option('1')
    expect(p.locator('h1')).to_contain_text('PC 2')
    p.screenshot(path=root/'PCA.png')
    p.locator('#theme').click()
    print('Tasks',results,flush=True)
    t=now()
    count=0
    for i in range(7):
        start=now()
        p.locator('nav a').nth(i).click()
        p.wait_for_function('i=>page===i',arg=i)
        for c in p.locator('main .chart').all():
            c.scroll_into_view_if_needed()
            expect(c.locator('canvas').first).to_be_visible()
            assert c.evaluate("e=>live.get(e).getOption().series[0].data.length>0")
            count+=1
        results['visits'].append(ms(start))
    assert count==33
    results['charts']=count
    for i in range(30):
        start=now()
        p.locator('#board').select_option(str(i))
        expect(p.locator('#status')).to_contain_text('1,111,901 rides')
        grid=frame('Table')
        p.locator('#host iframe[data-pe-reader=TableEngine]').scroll_into_view_if_needed()
        expect(grid.get_by_text("2012-07-01",exact=True).first).to_be_visible()
        expect(grid.locator('.ag-header')).to_contain_text(['Effect','Score','Member','FitMember','VsMean','Absolute','Humidity','CasualPct'][0 if i<12 else 1 if i<24 else i-22])
        expect(frame('Text').locator('body')).to_contain_text('1,111,901')
        expect(frame('Diagram').locator('.react-flow__node')).to_have_count(3)
        assert p.locator('#host .plotengine').count()==3
        assert p.evaluate("Array.from(document.querySelectorAll('#host .plotengine')).every(e=>echarts.getInstanceByDom(e).getOption().series.length>0)")
        results['tables'].append(ms(start))
        if i%5==0: print('Evidence view',i,results['tables'][-1],flush=True)
        if i==10:
            p.locator('#host iframe[data-pe-reader=DiagramEngine]').scroll_into_view_if_needed()
            p.wait_for_timeout(500)
            p.screenshot(path=root/'Evidence.png')
    results['traversal']=ms(t)
    p.locator('#reveal').click()
    p.set_viewport_size({'width':390,'height':840})
    for i in range(7):
        p.locator('nav a').nth(i).click()
        p.wait_for_function('i=>page===i',arg=i)
        p.wait_for_function('document.documentElement.scrollWidth<=innerWidth')
    results['table_summary']=summary(results['tables'])
    results['errors']=errors
    (root/'results.json').write_text(json.dumps(results,indent=2))
    print(results,flush=True)
    assert not errors,errors[:2]
    browser.close()
