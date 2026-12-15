"""Exercise the connected local row model beyond the first block and verify CSV."""
import csv
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright

with sync_playwright() as playwright:
    for name in ("py", "r"):
        errors = []
        browser = playwright.chromium.launch()
        page = browser.new_page(offline=True)
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
        page.goto((Path(sys.argv[1]).resolve() / name / "index.html").as_uri())
        page.wait_for_function("plotApplication.inspect()?.count === 1000000")
        grid = next(f for f in page.frames[1:] if f.frame_element().get_attribute("data-pe-reader") == "TableEngine")
        assert grid.evaluate("TableEngineGrid.api().getGridOption('rowModelType')") == "infinite"

        def check(index, region, orders):
            grid.evaluate("i=>TableEngineGrid.api().ensureIndexVisible(i)", index)
            grid.wait_for_function("""([i,region,value])=>{
              const el=document.querySelector('.ag-row[row-index="'+i+'"]')
              return el && el.innerText.trim().split(/\\s+/).join(',')===region+','+value
            }""", arg=[index, region, orders], timeout=10000)

        check(999999, "West", 100)
        grid.locator('.ag-row[row-index="999999"] .ag-cell').first.click()
        selected = grid.evaluate("TableEngineGrid.inspect().selectedIds")
        assert len(selected) == 1
        grid.evaluate("TableEngineGrid.api().ensureIndexVisible(0)")
        check(0, "North", 1)
        assert grid.evaluate("TableEngineGrid.inspect().selectedIds") == selected
        page.evaluate("plotApplication.select('Region',['East'])")
        page.wait_for_function("plotApplication.inspect().count === 250000")
        grid.wait_for_function("TableEngineGrid.api().getDisplayedRowCount()===250000")
        check(249999, "East", 99)
        grid.get_by_text("Export CSV", exact=True).click()
        with page.expect_download() as download:
            grid.get_by_text("Filtered rows (250000)", exact=True).click()
        with download.value.path().open(encoding="utf-8-sig") as f:
            for count, row in enumerate(csv.DictReader(f), 1):
                assert row["Region"] == "East" and float(row["Orders"]) == (count - 1)*4 % 100 + 3
            assert count == 250000
        grid.get_by_placeholder("Search", exact=True).fill("99")
        page.wait_for_function("plotApplication.inspect().count===10000 && plotApplication.inspect().sums.Orders===990000")
        check(9999, "East", 99)
        grid.get_by_text("Reset view", exact=True).click()
        page.wait_for_function("plotApplication.inspect().count===1000000")
        grid.wait_for_function("TableEngineGrid.api().getDisplayedRowCount()===1000000")
        grid.evaluate("""TableEngineGrid.api().applyColumnState({state:[{colId:'Orders',sort:'desc'}]})""")
        check(0, "West", 100)
        check(999999, "North", 1)
        page.evaluate("plotApplication.appearance('dark')")
        grid.wait_for_function("getComputedStyle(document.body).backgroundColor === 'rgb(16, 29, 49)'")
        check(999999, "North", 1)
        assert not errors, errors
        print(name, "last row, region, 250000 CSV rows, search, reset, numeric sort and theme passed")
        browser.close()
