"""Run multi_region.py and multi_region.R first. Requires Chromium and Playwright."""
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

    def click(region, label=False):
        panel(0)
        x, y = chart.evaluate("""(el, [name,label]) => echarts.getInstanceByDom(el)
            .convertToPixel({seriesIndex:0},[name,label ? 0 : 10])""", [region,label])
        if label:
            y += 18
        chart.click(position={"x": x, "y": y})
        page.mouse.move(0, 0)

    regions, totals = ["North", "South", "West"], [22, 41, 38]
    verify(regions, totals, 7)
    panel(1)
    table.get_by_text("Orders", exact=True).first.click()
    click("North")
    click("South")
    verify(regions[:2], totals[:2], 5)
    panel(1)
    expect(table.get_by_text("South", exact=True)).to_have_count(3)
    expect(table.get_by_text("North", exact=True)).to_have_count(2)
    expect(table.get_by_text("West", exact=True)).to_be_hidden()
    table.get_by_text("Export CSV", exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (5)", exact=True).click()
    with download.value.path().open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.reader(stream))
        assert rows[0] == ["Region", "Store", "Orders"]
        assert sorted(rows[1:]) == [["North","Bay","10"], ["North","Lake","12"],
                                     ["South","Park","9"], ["South","Port","18"], ["South","Vale","14"]]
    click("West")
    verify(regions, totals, 7)
    page.get_by_role("button", name="Remove West").click()
    verify(regions[:2], totals[:2], 5)
    click("North")
    verify(["South"], [41], 3)
    panel(1)
    search.fill("Park")
    verify(["South"], [9], 1)
    page.get_by_role("button", name="Clear Region").click()
    panel(1)
    expect(search).to_have_value("Park")
    verify(["South"], [9], 1)
    click("West", label=True)
    verify([], [], 0)
    panel(1)
    table.get_by_text("Reset view", exact=True).click()
    verify(regions, totals, 7)
    click("North")
    page.get_by_role("button", name="Remove North").click()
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
