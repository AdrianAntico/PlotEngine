"""Run with the installed connected extra and Playwright. Build the live example and README preview."""
from pathlib import Path
import sys
import base64
import re
from html import unescape

import plotengine as pe

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'dev/tools'))
from cross_filter import panels

docs = ROOT / "docs-site/docs"

def build(output):
    target = output / "live/connected"
    display = pe.Display(panels(), kind="board", columns=2,
                         link_by=["Region", "Product"], link_aggregate="sum", link_selection="multiple",
                         titles=["01   Choose regions", "02   Choose products", "Matching records",
                                 "Orders in the selection", "Selected orders", "Dispatch plan"])
    pe.Export(display, target, overwrite=True)
    path = target / "index.html"
    # Presentation only. The exported display handles every selection and update.
    shell = """<style>
    body{background:#0e0a24;color:#deeadf;max-width:1600px;margin:auto;font-family:system-ui}
    .intro{padding:18px 14px 12px;color:#e8eeff}
    .intro span{color:#83c6ff;font:700 13px system-ui;letter-spacing:2px}
    .intro h1{font:700 clamp(24px,3vw,44px)/1.15 system-ui;letter-spacing:-.035em;margin:10px 0}
    .intro p{font:400 17px/1.45 system-ui;color:#c0c9e6;margin:6px 0}
    .vi-layout-viewport.vi-partition-body{min-height:345px!important}
    @media(max-width:800px){.vi-board{grid-template-columns:minmax(0,1fr)!important}}
    </style></head>"""
    intro = """<header class="intro"><span>PLOTENGINE &nbsp; / &nbsp; CONNECTED ANALYTICS</span>
    <h1>How many orders need dispatch?</h1>
    <p>Select North and South, then Books and Games. Try adding West. Search the table to narrow every view.</p></header>"""
    html = path.read_text("utf8").replace("<title>PlotEngine</title>", "<title>Dispatch · PlotEngine</title>")
    # Isolate compiled JS from the page copy. Sandboxed srcdoc panels
    # cannot load sibling scripts over file://, so retain them inline as data URLs.
    def encode_script(match):
        if len(match[2]) < 50000:
            return match[0]
        program = base64.b64encode(unescape(match[2]).encode("utf8")).decode("ascii")
        return match[1] + f' src=&quot;data:text/javascript;charset=utf-8;base64,{program}&quot;&gt;&lt;/script&gt;'

    html = re.sub(r"(&lt;script(?: data-[a-z]+-assets=&quot;runtime&quot;)?)&gt;(.*?)&lt;/script&gt;",
                  encode_script, html, flags=re.S)
    body = html.index(">",html.index("<body"))+1
    path.write_text(html[:body].replace("</head>", shell, 1)+intro+html[body:],
                    encoding="utf8", newline="\n")

    return path


if __name__ == "__main__":
    import tempfile
    from playwright.sync_api import sync_playwright, expect
    temp = tempfile.TemporaryDirectory()
    path = build(Path(temp.name))
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel="chrome")
        page = browser.new_page(offline=True, viewport={"width":1560,"height":1900})
        page.goto(path.as_uri())
        expect(page.get_by_text("7 matching rows",exact=True)).to_be_visible()
        for index, value in [(0,"North"),(0,"South"),(1,"Books"),(1,"Games")]:
            el = page.locator(".plotengine").nth(index)
            x,y = el.evaluate("(el,n)=>echarts.getInstanceByDom(el).convertToPixel({seriesIndex:0},[n,5])",value)
            el.click(position={"x":x,"y":y})
            expect(page.get_by_role("button",name="Remove "+("Product" if index else "Region")+" "+value)).to_be_visible()
        page.mouse.move(0,0)
        expect(page.get_by_text("4 matching rows",exact=True)).to_be_visible()
        expect(page.frame_locator('iframe[data-pe-reader="TextEngine"]').get_by_text("49 orders to dispatch",exact=True).first).to_be_visible()
        expect(page.frame_locator('iframe[data-pe-reader="DiagramEngine"]').get_by_text("Pack 49",exact=True).first).to_be_visible()
        page.wait_for_timeout(800)
        end = page.locator(".vi-partition").nth(3).bounding_box()
        page.screenshot(path=docs/"images/showcase/connected.png",clip={"x":0,"y":0,"width":1560,"height":end["y"]+end["height"]+18})
        browser.close()
