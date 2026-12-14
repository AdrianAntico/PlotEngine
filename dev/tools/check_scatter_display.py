"""Run scatter_display.py and scatter_display.R first. Requires Chromium and Playwright."""
import csv
from pathlib import Path

from playwright.sync_api import expect, sync_playwright


def check(browser, folder):
    errors = []
    page = browser.new_page(offline=True, viewport={"width": 1440, "height": 1080})
    page.on("pageerror", lambda err: errors.append(str(err)))
    page.set_default_timeout(5000)
    page.goto((folder / "index.html").as_uri())
    assert page.locator("iframe[data-pe-link]").count() == 3
    tabs = page.locator("[role=tab]")
    chart = page.locator(".plotengine").first
    table = page.frame_locator('iframe[data-pe-reader="TableEngine"]')
    search = table.get_by_placeholder("Search", exact=True)
    note = page.frame_locator('iframe[data-pe-reader="TextEngine"]')
    scene = page.frame_locator('iframe[data-pe-reader="DiagramEngine"]')

    def panel(index):
        if tabs.count():
            assert tabs.count() == 5
            tabs.nth(index).click()

    def verify(keys, orders, rows):
        panel(2)
        page.wait_for_function("""([keys,orders]) => {
            const chart = echarts.getInstanceByDom(document.querySelectorAll('.plotengine')[1]);
            if (!chart) return false;
            const series = chart.getModel().getSeriesByIndex(0).getData();
            return series.count() === keys.length && keys.every((k,i) =>
                series.getName(i) === k && series.get('Orders',i) === orders[i]);
        }""", arg=[keys, orders])
        panel(3)
        expect(note.get_by_text(f"{sum(orders)} orders to dispatch", exact=True).first).to_be_visible()
        panel(4)
        expect(scene.get_by_text(f"Pack {sum(orders)}", exact=True).first).to_be_visible()
        expect(scene.get_by_text(f"Stops: {rows}", exact=True).first).to_be_visible()

    def brush(start, end):
        panel(0)
        chart.scroll_into_view_if_needed()
        a, b = chart.evaluate("""(el, points) => {
            const c = echarts.getInstanceByDom(el);
            c.dispatchAction({type:'takeGlobalCursor',key:'brush',
              brushOption:{brushType:'rect',brushMode:'single'}});
            const r = el.getBoundingClientRect();
            return points.map(pt => {
                const [x,y] = c.convertToPixel({seriesIndex:0},pt);
                return [x+r.left,y+r.top];
            });
        }""", [start,end])
        page.mouse.move(*a)
        page.mouse.down()
        page.mouse.move(*b, steps=10)
        page.mouse.up()

    keys = ["Lake","Port","Hill","Park","Bay","Cove","Vale"]
    totals = [12,18,23,9,10,15,14]
    verify(keys,totals,7)
    brush([5,19],[9,9])
    expect(page.get_by_text("2 matching rows", exact=True)).to_have_count(1)
    verify(["Port","Bay"],[18,10],2)
    panel(1)
    table.get_by_text("Export CSV", exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (2)", exact=True).click()
    with download.value.path().open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.DictReader(stream))
        assert sorted((r["Store"],r["Orders"]) for r in rows) == [("Bay","10"),("Port","18")]
    brush([5,16],[9,12])
    expect(page.get_by_text("No matching rows",exact=True)).to_have_count(1)
    verify([],[],0)
    page.get_by_role("button", name="Clear Store").click()
    verify(keys,totals,7)
    assert not errors, errors
    page.close()
    print(folder.name, "passed", flush=True)


if __name__ == "__main__":
    with sync_playwright() as pw:
        chromium = pw.chromium.launch()
        for prefix in ("py", "r"):
            for layout in ("board", "tabs", "sections"):
                check(chromium, Path.cwd() / (prefix + layout))
        chromium.close()
