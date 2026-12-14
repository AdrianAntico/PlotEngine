"""Run linked_mixed_display.py and linked_mixed_display.R first. Requires Chromium and Playwright."""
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

    def verify(keys, orders):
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
        expect(scene.get_by_text(f"Stops: {len(keys)}", exact=True).first).to_be_visible()

    def click_south():
        panel(0)
        page.wait_for_timeout(400)  # finish the bar animation before pointer hit testing
        x, y = chart.evaluate("""el => echarts.getInstanceByDom(el)
            .convertToPixel({seriesIndex:0},['South',20])""")
        chart.click(position={"x": x, "y": y})
        page.mouse.move(0, 0)

    stations = ["North", "South", "East", "West", "Central", "Airport"]
    orders = [22, 41, 35, 17, 33, 24]
    verify(stations, orders)
    scene.locator(".react-flow__node").filter(has_text="Pack 172").click()
    expect(scene.get_by_role("button", name="Focus selection")).to_be_enabled()
    panel(1)
    table.get_by_text("Orders", exact=True).first.click()
    search.fill("th")
    verify(["North", "South"], [22, 41])
    click_south()
    panel(1)
    expect(search).to_have_value("th")
    expect(table.get_by_text("North", exact=True)).to_be_hidden()
    expect(table.get_by_text("South", exact=True)).to_be_visible()
    table.get_by_text("Export CSV", exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (1)", exact=True).click()
    with download.value.path().open(encoding="utf-8-sig", newline="") as stream:
        assert list(csv.reader(stream)) == [["Station", "Orders"], ["South", "41"]]
    verify(["South"], [41])
    click_south()
    verify(["North", "South"], [22, 41])
    panel(1)
    search.fill("missing station")
    verify([], [])
    panel(1)
    search.fill("")
    verify(stations, orders)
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
