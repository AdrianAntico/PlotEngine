"""Run mark_display.R and mark_display.py in the same directory first."""
from pathlib import Path

from playwright.sync_api import expect, sync_playwright


# Project the rendered marks into viewport coordinates, including the WebGL camera.
POSITION = """el => {
    const c=echarts.getInstanceByDom(el), series=c.getOption().series;
    const s=c.getModel().getSeriesByIndex(series[0].id==='supplied-effect-intervals'?1:
        series[3]?.id==='supplied-compositions'?3:0);
    const d=s.getData(), i=['tree','treemap','sunburst'].includes(s.subType)?2:1, l=d.getItemLayout(i);
    const r=el.getBoundingClientRect();
    let xy;
    if (s.subType==='scatter' && s.coordinateSystem.type==='cartesian2d' && !s.id.startsWith('supplied-') && !s.get('data')) {
        xy=c.convertToPixel({seriesIndex:0},[6,18]);
    } else if (s.id==='supplied-vectors') {
        const [a,b]=s.get('data')[i].coords;
        xy=s.coordinateSystem.dataToPoint(a.map((v,j)=>(v+b[j])/2));
    } else if (s.subType==='parallel') {
        const [a,b]=d.getItemGraphicEl(i).shape.points;
        xy=a.map((x,k)=>0.75*x+0.25*b[k]);
    } else if (s.subType==='radar') {
        xy=l[2];
    } else if (s.subType==='map') {
        xy=s.coordinateSystem.dataToPoint([17,5]);
    } else if (s.subType==='pie' || s.subType==='chord' || s.subType==='sunburst') {
        const a=(l.startAngle+l.endAngle)/2, radius=(l.r+l.r0)/2;
        xy=[l.cx+radius*Math.cos(a),l.cy+radius*Math.sin(a)];
    } else if (s.subType.endsWith('3D')) {
        const v=s.coordinateSystem.viewGL;
        const p=s.subType==='bar3D' ? [l[0][0],l[0][1]+l[2][1]/2,l[0][2]]:
            Array.from(d.getLayout('points').slice(3,6));
        const mul=(m,a)=>[0,1,2,3].map(j=>a.reduce((acc,x,k)=>acc+x*m.array[j+4*k],0));
        const a=mul(v.camera.projectionMatrix,mul(v.camera.viewMatrix,[...p,1]));
        const vp=v.viewport;
        xy=[vp.x+vp.width*(1+a[0]/a[3])/2,c.getHeight()-vp.y-vp.height*(1+a[1]/a[3])/2];
    } else {
        const n=d.getItemGraphicEl(i), b=n.getBoundingRect();
        xy=n.transformCoordToGlobal(b.x+b.width/2,b.y+b.height/2);
    }
    return [r.left+xy[0],r.top+xy[1]];
}"""


def check(browser, prefix):
    page = browser.new_page(offline=True, viewport={"width": 1500, "height": 1050})
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.set_default_timeout(4000)
    page.goto(Path(prefix,"index.html").resolve().as_uri())
    status = page.locator("[role=status]").first
    expect(status).to_have_text("7 matching rows")
    table = page.frame_locator('iframe[data-pe-reader="TableEngine"]')
    note = page.frame_locator('iframe[data-pe-reader="TextEngine"]')
    diagram = page.frame_locator('iframe[data-pe-reader="DiagramEngine"]')
    plots = page.locator(".plotengine")
    for index in range(29):
        el = plots.nth(index)
        el.scroll_into_view_if_needed()
        page.wait_for_timeout(650)
        position = el.evaluate(POSITION)
        print(prefix,index,position,flush=True)
        page.mouse.move(position[0]-12,position[1])
        page.mouse.move(*position,steps=8)
        page.wait_for_timeout(160)
        page.mouse.click(*position)
        expect(status).to_have_text("1 matching row")
        expect(table.get_by_text("Port",exact=True)).to_be_visible()
        expect(table.get_by_text("Lake",exact=True)).to_have_count(0)
        expect(note.get_by_text("18 orders to dispatch",exact=True).first).to_be_visible()
        expect(diagram.get_by_text("Pack 18",exact=True).first).to_be_visible()
        page.wait_for_function("""()=> {
            const chart=echarts.getInstanceByDom(document.querySelectorAll('.plotengine')[2]);
            const d=chart.getModel().getSeriesByIndex(0).getData();
            return d.count()===1 && d.getName(0)==='Port' && d.get('Orders',0)===18;
        }""")
        page.get_by_role("button", name="Clear Store").click()
        expect(status).to_have_text("7 matching rows")
        assert not errors, errors
    # Select the endpoints of the first Sankey flow (Lake and Port).
    el = plots.nth(5)
    el.scroll_into_view_if_needed()
    position = el.evaluate("""el=>{
        const c=echarts.getInstanceByDom(el), d=c.getModel().getSeriesByIndex(0).getEdgeData();
        const n=d.getItemGraphicEl(0), b=n.getBoundingRect(), r=el.getBoundingClientRect();
        const [x,y]=n.transformCoordToGlobal(b.x+b.width/2,b.y+b.height/2);
        return [r.left+x,r.top+y];
    }""")
    page.mouse.click(*position)
    expect(status).to_have_text("2 matching rows")
    expect(note.get_by_text("30 orders to dispatch",exact=True).first).to_be_visible()
    page.get_by_role("button",name="Clear Store").click()
    expect(status).to_have_text("7 matching rows")
    # Combine different chart families, then narrow the same set from the grid.
    for index in [0,1]:
        el = plots.nth(index)
        el.scroll_into_view_if_needed()
        pos = el.evaluate(POSITION if index == 0 else POSITION.replace("?2:1,", "?2:4,"))
        page.mouse.click(*pos)
        expect(status).to_have_text("1 matching row" if index == 0 else "2 matching rows")
    expect(note.get_by_text("28 orders to dispatch",exact=True).first).to_be_visible()
    search = table.get_by_placeholder("Search",exact=True)
    search.fill("Bay")
    expect(status).to_have_text("1 matching row")
    expect(diagram.get_by_text("Pack 10",exact=True).first).to_be_visible()
    expect(note.get_by_text("10 orders to dispatch",exact=True).first).to_be_visible()
    assert not errors, errors
    print(prefix,"passed",flush=True)
    page.close()


if __name__ == "__main__":
    with sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        for host in ("py","r"):
            check(browser,host)
        browser.close()
