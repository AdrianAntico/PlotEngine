"""Run region_display.py and region_display.R first. Requires Chromium and Playwright."""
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
            assert tabs.count() == 4
            tabs.nth(index).click()

    def verify(keys, orders, rows):
        panel(0)
        page.wait_for_function("""([keys,orders]) => {
            const chart = echarts.getInstanceByDom(document.querySelector('.plotengine'));
            if (!chart) return false;
            const series = chart.getModel().getSeriesByIndex(0).getData();
            return series.count() === keys.length && keys.every((k,i) =>
                series.getName(i) === k && series.get('Orders',i) === orders[i]);
        }""", arg=[keys, orders])
        panel(2)
        expect(note.get_by_text(f"{sum(orders)} orders to dispatch", exact=True).first).to_be_visible()
        panel(3)
        expect(scene.get_by_text(f"Pack {sum(orders)}", exact=True).first).to_be_visible()
        expect(scene.get_by_text(f"Stops: {rows}", exact=True).first).to_be_visible()

    def click_south():
        panel(0)
        page.wait_for_timeout(400)  # finish the bar animation before pointer hit testing
        x, y = chart.evaluate("""el => echarts.getInstanceByDom(el)
            .convertToPixel({seriesIndex:0},['South',20])""")
        chart.click(position={"x": x, "y": y})
        page.mouse.move(0, 0)

    regions, totals = ["North", "South", "West"], [22, 41, 38]
    verify(regions, totals, 7)
    panel(1)
    table.get_by_text("Orders", exact=True).first.click()
    click_south()
    panel(1)
    expect(table.get_by_text("South", exact=True)).to_have_count(3)
    expect(table.get_by_text("North", exact=True)).to_be_hidden()
    table.get_by_text("Export CSV", exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (3)", exact=True).click()
    with download.value.path().open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.reader(stream))
        assert rows[0] == ["Region", "Store", "Orders"]
        assert sorted(rows[1:]) == [["South","Park","9"], ["South","Port","18"], ["South","Vale","14"]]
    verify(["South"], [41], 3)
    panel(1)
    search.fill("Park")
    verify(["South"], [9], 1)
    panel(1)
    search.fill("")
    verify(["South"], [41], 3)
    click_south()
    verify(regions, totals, 7)
    panel(1)
    search.fill("no matches")
    verify([], [], 0)
    panel(1)
    search.fill("")
    verify(regions, totals, 7)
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
