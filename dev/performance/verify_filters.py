"""Check linked reader events, crossing filters and aggregates outside timed trials."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright


def check(browser, root, host, n):
    errors = []
    page = browser.new_page(offline=True)
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto((root / f"volume{n}" / host / "index.html").resolve().as_uri())
    page.wait_for_function("window.plotApplication?.inspect()?.count>0")
    grid = next(f for f in page.frames[1:] if f.frame_element().get_attribute("data-pe-reader") == "TableEngine")
    page.evaluate("window.updates=[];plotApplication.subscribe(s=>updates.push(s.count));void 0")
    page.evaluate("['East','West','North'].forEach(k=>plotApplication.select('Region',[k]))")
    page.wait_for_function("plotApplication.inspect().dimensions[0].selected==='North'")
    grid.wait_for_function("document.querySelector('.ag-row[row-index=\"0\"]')?.innerText.includes('North')")
    assert page.evaluate("updates") == [n] + [n//4]*3
    grid.evaluate('''async () => {
        const g=TableEngineGrid.api();
        await g.setColumnFilterModel('Region',{filterType:'text',type:'equals',filter:'nOrTh'});
        g.onFilterChanged();
    }''')
    page.wait_for_function("plotApplication.inspect().dimensions[0].selected==='nOrTh'")
    assert page.evaluate("plotApplication.inspect().dimensions[0].keys") == ["North"]
    grid.evaluate("""async () => {
        const g=TableEngineGrid.api();
        await g.setColumnFilterModel('Orders',{filterType:'text',type:'equals',filter:'5'});
        g.onFilterChanged();
    }""")
    page.wait_for_function("n=>plotApplication.inspect().count===n", arg=n//100)
    assert page.evaluate("plotApplication.inspect().sums.Orders") == n//100*5
    page.evaluate("plotApplication.select('Region',['East'])")
    page.wait_for_function("plotApplication.inspect().count===0")
    assert page.evaluate("plotApplication.inspect().dimensions[0].keys") == []
    page.evaluate("plotApplication.select('Region',null)")
    page.wait_for_function("n=>plotApplication.inspect().count===n", arg=n//100)
    grid.get_by_text("Reset view", exact=True).click()
    page.wait_for_function("n=>plotApplication.inspect().count===n", arg=n)
    grid.wait_for_function("n=>TableEngineGrid.api().getDisplayedRowCount()===n", arg=n)
    assert page.evaluate("plotApplication.inspect().sums.Orders") == 50.5*n
    assert not errors, errors
    page.close()
    print(host, n, "rapid selects, native column filter, no matches, clear and reset passed", flush=True)


def check_metrics(browser, root):
    import polars as pl
    import plotengine as pe
    import tableengine as te

    data = pl.DataFrame({
        "Region": ["B", "A", "B", "A", "A"],
        "Value": [1., -2., 6., 0., 5.],
        "Optional": [2., None, 3., 0., 1.],
    })
    template = Path(__file__).with_name("template.html").read_text()
    cases = {"sum": ([7, 3], 5), "min": ([1, -2], 2), "max": ([6, 5], 3),
             "mean": ([3.5, 1], 2.5), "count": ([2, 3], None)}
    for method, (values, optional) in cases.items():
        chart = pe.Bars(pl.DataFrame({"Region": ["B", "A"], "Value": values}),
                        "Region", "Value", animation=False)
        board = pe.Display([chart, te.Table(data)], kind="board", link_by="Region",
                           link_aggregate=method)
        path = root / f"{method}.html"
        pe.ExportApplication(board, path, template)
        page = browser.new_page(offline=True)
        page.goto(path.as_uri())
        page.wait_for_function("window.plotApplication?.inspect()?.count===5")
        state = page.evaluate("plotApplication.inspect()")
        assert state["sums"] == {"Value": 10, "Optional": None}, state
        group = state["dimensions"][0]
        assert group["keys"] == ["B", "A"] and group["counts"] == [2, 3]
        expected = {} if method == "count" else {"Value": values, "Optional": [optional, None]}
        assert group["metrics"] == expected, state
        page.evaluate("plotApplication.select('Region',['B'])")
        page.wait_for_function("plotApplication.inspect().count===2")
        assert page.evaluate("plotApplication.inspect().sums.Optional") == 5
        if method == "sum":
            page.evaluate("plotApplication.select('Region',['A'])")
            page.wait_for_function("plotApplication.inspect().count===3")
            subset = page.evaluate("plotApplication.inspect()")
            assert subset["sums"]["Optional"] is None and subset["sums"]["Value"] == 3
            assert subset["dimensions"][0]["metrics"] == {"Value": [3], "Optional": [None]}
            page.evaluate("plotApplication.select('Region',null)")
            page.wait_for_function("plotApplication.inspect().count===5")
            restored = page.evaluate("plotApplication.inspect()")
            assert restored["dimensions"] == state["dimensions"]
            assert restored["sums"] == state["sums"]
        page.close()
        print(method, "group order, totals and null handling passed", flush=True)


if __name__ == "__main__":
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        for size in (10000, 100000):
            for name in ("py", "r"):
                check(browser, Path(sys.argv[1]), name, size)
        from tempfile import TemporaryDirectory
        with TemporaryDirectory() as directory:
            check_metrics(browser, Path(directory))
        browser.close()
