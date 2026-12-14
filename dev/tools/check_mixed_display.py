"""Run both mixed_display examples first, then run this in their output directory."""
import csv
from pathlib import Path

from playwright.sync_api import sync_playwright


def check(browser, folder):
    errors = []
    page = browser.new_page(offline=True, viewport={"width": 1440, "height": 1080})
    page.on("pageerror", lambda err: errors.append(str(err)))
    page.goto((folder / "index.html").as_uri())
    page.locator("canvas").first.wait_for()
    assert page.locator("iframe[data-pe-reader]").count() == 3
    tabs = page.locator("[role=tab]")
    if folder.name.endswith("tabs"):
        assert tabs.count() == 4
        tabs.nth(1).click()

    table = page.frame_locator('iframe[data-pe-reader="TableEngine"]')
    search = table.get_by_placeholder("Search", exact=True)
    table.get_by_text("North", exact=True).wait_for()
    search.fill("South")
    table.get_by_text("North", exact=True).wait_for(state="hidden")
    table.get_by_text("South", exact=True).wait_for()
    table.get_by_text("Export CSV", exact=True).click()
    with page.expect_download() as download:
        table.get_by_text("Filtered rows (1)", exact=True).click()
    with download.value.path().open(encoding="utf-8-sig", newline="") as stream:
        assert list(csv.reader(stream)) == [["Station", "Orders"], ["South", "41"]]

    if tabs.count():
        tabs.nth(2).click()
    note = page.frame_locator('iframe[data-pe-reader="TextEngine"]')
    note.get_by_text("South leads with 41 orders", exact=True).first.wait_for()
    if tabs.count():
        tabs.nth(3).click()
    scene = page.frame_locator('iframe[data-pe-reader="DiagramEngine"]')
    scene.locator(".react-flow__node").filter(has_text="Pack 41").click()
    assert scene.get_by_role("button", name="Focus selection").is_enabled()
    if tabs.count():
        tabs.nth(1).click()
    assert search.input_value() == "South"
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
