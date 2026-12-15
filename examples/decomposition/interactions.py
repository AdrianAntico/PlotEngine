"""Exercise real point clicks, table search, all scenarios and print restoration."""
from pathlib import Path
from playwright.sync_api import sync_playwright, expect
import sys
root=Path(sys.argv[1]).resolve().parent
with sync_playwright() as w:
    browser=w.chromium.launch()
    p=browser.new_page(offline=True,viewport={'width':1440,'height':960})
    errors=[]
    p.on('pageerror',lambda e:errors.append(str(e)))
    p.set_default_timeout(9000)
    p.goto(Path(sys.argv[1]).resolve().as_uri())
    chart=p.locator('#c0')
    expect(chart.locator('canvas').first).to_be_visible()
    x,y=chart.evaluate("""e=>{const c=echarts.getInstanceByDom(e);
    return c.convertToPixel({seriesIndex:0},['2012-10-29',22])}""")
    chart.click(position={'x':x,'y':y})
    expect(p.locator('main select')).to_have_value('2012-10-29')
    p.locator('nav a').nth(2).click()
    for name,key in [('margin','Home'),('budget','End'),('lift','End')]:
        p.locator('#'+name).press(key)
    expected=round((1111901-914429)*.3*.5-50000)
    expect(p.locator('#scenario b').last).to_have_text(f"${expected:,}")
    p.locator('#reset').click()
    p.locator('nav a').nth(3).click()
    for i in range(12):
        p.locator('#variable').select_option(str(i))
        assert p.evaluate("document.querySelector('h1').innerText.includes(D.names[feature])")
    p.locator('nav a').nth(4).click()
    for i in range(12):
        p.locator('#component').select_option(str(i))
        expect(p.locator('h1')).to_contain_text(f'PC {i+1} ')
    p.locator('#Month').select_option('Oct')
    p.locator('#reveal').click()
    expect(p.locator('#status')).to_contain_text('198,841 rides')
    table=p.frame_locator('iframe[data-pe-reader="TableEngine"]')
    table.get_by_placeholder('Search',exact=True).fill('2012-10-29')
    expect(p.locator('#status')).to_contain_text('1 day · 22 rides')
    p.locator('#theme').click()
    expect(p.locator('#status')).to_contain_text('1 day · 22 rides')
    p.pdf(path=root/'PCA.pdf',print_background=True)
    expect(p.locator('#status')).to_contain_text('1 day · 22 rides')
    expect(p.locator('#component')).to_have_value('11')
    assert not errors,errors
    print('PASS real click, price scenario, 12 variables, 12 PCs, table search, theme and print restoration')
    browser.close()
