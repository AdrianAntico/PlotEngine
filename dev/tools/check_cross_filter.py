"""Run cross_filter.py and cross_filter.R first. Requires Chromium and Playwright."""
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
    table = page.frame_locator('iframe[data-pe-reader="TableEngine"]')
    search = table.get_by_placeholder("Search", exact=True)
    note = page.frame_locator('iframe[data-pe-reader="TextEngine"]')
    scene = page.frame_locator('iframe[data-pe-reader="DiagramEngine"]')

    def panel(index):
        if tabs.count():
            assert tabs.count() == 6
            tabs.nth(index).click()

    def verify(keys, orders, rows):
        panel(3)
        page.wait_for_function("""([keys,orders]) => {
            const chart = echarts.getInstanceByDom(document.querySelectorAll('.plotengine')[2]);
            if (!chart) return false;
            const series = chart.getModel().getSeriesByIndex(0).getData();
            return series.count() === keys.length && keys.every((k,i) =>
                series.getName(i) === k && series.get('Orders',i) === orders[i]);
        }""", arg=[keys, orders])
        panel(4)
        expect(note.get_by_text(f"{sum(orders)} orders to dispatch", exact=True).first).to_be_visible()
        panel(5)
        expect(scene.get_by_text(f"Pack {sum(orders)}", exact=True).first).to_be_visible()
        expect(scene.get_by_text(f"Batches: {rows}", exact=True).first).to_be_visible()

    def selector(index, totals):
        panel(index)
        page.wait_for_function("""([i,expected]) => {
            const el = document.querySelectorAll('.plotengine')[i];
            const chart = echarts.getInstanceByDom(el);
            if (!chart) return false;
            const data = chart.getModel().getSeriesByIndex(0).getData();
            const labels = i ? ['Books','Games','Music'] : ['North','South','West'];
            return data.count() === labels.length && labels.every((name,j) =>
                data.getName(j) === name && data.get('Orders',j) === expected[j]);
        }""", arg=[index, totals])

    def click(index, value, label=False):
        panel(index)
        chart = page.locator(".plotengine").nth(index)
        page.wait_for_function("""i => {
            const el = document.querySelectorAll('.plotengine')[i];
            const instance = echarts.getInstanceByDom(el);
            return el.clientWidth > 0 && instance && instance.getWidth() === el.clientWidth
                   && instance.getHeight() === el.clientHeight;
        }""", arg=index)
        x, y = chart.evaluate("""(el, [name,label]) => echarts.getInstanceByDom(el)
            .convertToPixel({seriesIndex:0},[name,label ? 0 : 5])""", [value, label])
        if label:
            y += 18
        chart.click(position={"x": x, "y": y})
        page.mouse.move(0, 0)
        field = "Product" if index else "Region"
        expect(page.get_by_role("button", name=f"Remove {field} {value}")).to_be_visible()

    regions = ["North", "South", "West"]
    verify(regions, [22, 41, 38], 7)
    click(0, "North")
    click(0, "South")
    verify(regions[:2], [22, 41], 5)
    selector(0, [22, 41, 38])
    selector(1, [30, 19, 14])
    click(1, "Books")
    selector(0, [12, 18, 0])
    click(1, "Games")
    verify(regions[:2], [22, 27], 4)
    selector(0, [22, 27, 23])
    selector(1, [30, 19, 14])
    panel(4)
    expect(note.get_by_text("Products: Games, Books.", exact=False).first).to_be_visible()
    panel(2)
    expect(table.get_by_text("West", exact=True)).to_be_hidden()
    expect(table.get_by_text("Music", exact=True)).to_be_hidden()
    table.get_by_text("Export CSV", exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (4)", exact=True).click()
    with download.value.path().open(encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.reader(stream))
        assert rows[0] == ["Region", "Product", "Orders"]
        assert sorted(rows[1:]) == [["North","Books","12"], ["North","Games","10"],
                                     ["South","Books","18"], ["South","Games","9"]]
    page.get_by_role("button", name="Clear Region").click()
    verify(regions, [22, 27, 23], 5)
    page.get_by_role("button", name="Remove Product Games").click()
    verify(regions[:2], [12, 18], 2)
    selector(0, [12, 18, 0])
    selector(1, [30, 42, 29])
    click(0, "West", label=True)
    verify([], [], 0)
    selector(0, [12, 18, 0])
    selector(1, [0, 23, 15])
    page.get_by_role("button", name="Clear Product").click()
    verify(["West"], [38], 2)
    panel(2)
    table.get_by_text("Reset view", exact=True).click()
    verify(regions, [22, 41, 38], 7)
    panel(2)
    search.fill("Games")
    selector(0, [10, 9, 23])
    selector(1, [0, 42, 0])
    verify(regions, [10, 9, 23], 3)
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
