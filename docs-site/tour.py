"""Capture the installed editor and chart. Run with PlotEngine, Playwright Chromium and Pillow."""
from io import BytesIO
from pathlib import Path
from subprocess import Popen, PIPE
import sys
import tempfile
from PIL import Image
import plotengine as pe
import polars as pl
from playwright.sync_api import sync_playwright

assets = Path(__file__).resolve().parent/'docs/images/showcase'
with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
    folder = Path(tmp)
    table = pl.DataFrame(dict(month="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(),
                              current=[42,39,48,55,61,68,74,71,63,58,52,70],
                              prior=[36,48,54,63,59,52,46,43,47,62,68,58]))
    chart = pe.Lines(table,x="month",y=["current","prior"],theme="nocturne",
                     smooth=True,height=400,TitleParams=pe.TitleParams(text="Counter takings"),
                     ToolboxParams=pe.ToolboxParams(show=False))
    pe.Save(chart,folder/'monthly.plotengine')
    browser = pw.chromium.launch()
    page = browser.new_page(viewport={'width':1100,'height':450})
    server = Popen([sys.executable,"-m","plotengine.studio","--no-browser","--port","0"], stdout=PIPE,text=True)
    try:
        page.set_viewport_size({'width':1240,'height':630})
        page.goto(server.stdout.readline().strip())
        page.locator('canvas').first.wait_for()
        page.locator('#open-file').set_input_files(folder/'monthly.plotengine')
        page.locator('canvas').first.wait_for()
        page.get_by_text("Counter takings",exact=True).first.wait_for(timeout=7000)
        page.locator('summary').first.click()
        page.wait_for_timeout(1200)
        frames, durations = [], []
        def capture(ms=100):
            page.wait_for_timeout(65)
            frames.append(Image.open(BytesIO(page.screenshot())).convert("RGB"))
            durations.append(ms)
        capture(750)
        for x in range(531, 817, 19):
            page.mouse.move(x,302)
            capture(850 if x==816 else 90)
        page.mouse.move(449,560)
        page.mouse.down()
        for x in range(449,715,19):
            page.mouse.move(x,560)
            capture()
        page.mouse.up()
        page.wait_for_timeout(300)
        zoom=page.evaluate("""()=>echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]')).getOption().dataZoom[0].start""")
        assert zoom>10,zoom
        capture(850)
        page.locator('#theme').select_option('porcelain')
        capture(550)
        page.locator('#appearance button[type=submit]').click()
        page.wait_for_timeout(1200)
        page.mouse.move(141,142)
        capture(900)
        page.mouse.move(930,340)
        page.wait_for_timeout(350)
        capture(1050)
        frames[16].save(assets/'tour.png',optimize=True)
        frames[0].save(assets/'tour.webp',save_all=True,append_images=frames[1:],
                       duration=durations,loop=0,quality=90,method=5)
        size=(assets/'tour.webp').stat().st_size
        assert size<3000000
        print(len(frames),size)
    finally:
        server.terminate()
        server.wait()
        browser.close()
