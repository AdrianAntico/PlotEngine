from datetime import date, timedelta
from tempfile import TemporaryDirectory
from pathlib import Path
import csv
import sys
import polars as pl
import plotengine as pe
from playwright.sync_api import sync_playwright

root = Path(sys.argv[1]).resolve()
root.mkdir(exist_ok=True, parents=True)


def example(f, theme, layout=None):
    data = pl.DataFrame(
        dict(
            Month="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(),
            Sales=[
                38251.25,
                41300,
                46020.4,
                43144,
                54512,
                61101.04,
                67820,
                72345,
                60124.7,
                52816,
                65547.6,
                78360,
            ],
            Plan=[
                40000,
                42000,
                44000,
                46000,
                49000,
                52000,
                55000,
                58000,
                58000,
                58000,
                63000,
                70000,
            ],
        )
    )
    title = {
        "line": "Monthly revenue and plan · USD",
        "heatmap": "Monthly revenue by measure · USD",
        "bar": "Revenue by month · USD",
        "scatter": "Orders and wait times by shift",
        "date": "Daily sales by store · USD",
        "multi": "Revenue by channel · USD",
    }[f]
    view = pe.DataViewParams(show=True, **({"layout": layout} if layout else {}))
    kw = dict(
        theme=theme,
        width=920,
        height=510,
        TitleParams=pe.TitleParams(text=title),
        ToolboxParams=pe.ToolboxParams(
            FeatureParams=pe.FeatureParams(DataViewParams=view)
        ),
    )
    if f == "heatmap":
        cells = pl.DataFrame(
            [
                (m, k, data[k][i])
                for i, m in enumerate(data["Month"])
                for k in ["Sales", "Plan"]
            ],
            schema=["Month", "Measure", "Amount"],
            orient="row",
        )
        return pe.Heatmap(cells, x="Month", y="Measure", value="Amount", **kw)
    if f == "scatter":
        points = pl.DataFrame(
            dict(
                Orders=[18, 23, 32, 35, 42, 47, 19, 27, 32, 36, 42, 51],
                Minutes=[3.2, 4, 5, 7, 6, 8, 6, 9, 11, 10, 14, 17],
                Size=[21, 25, 40, 46, 59, 68, 28, 36, 43, 53, 63, 70],
                Shift=["Morning"] * 6 + ["Evening"] * 6,
            )
        )
        layers = [
            pe.SeriesParams(
                name=shift,
                type="scatter",
                dimensions=["Orders", "Minutes", "Size"],
                data=points.filter(pl.col("Shift") == shift)
                .select("Orders", "Minutes", "Size")
                .rows(),
            )
            for shift in ("Morning", "Evening")
        ]
        return pe.NativeChart(
            VisualMapParams=pe.VisualMapParams(
                show=False,
                dimension=2,
                min=20,
                max=70,
                InRangeParams=pe.InRangeParams(symbolSize=[6, 20]),
            ),
            SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(*layers)),
            XAxisParams=pe.XAxisParams(type="value", name="Orders"),
            YAxisParams=pe.YAxisParams(type="value", name="Minutes"),
            **kw,
        )
    if f == "date":
        frame = pl.DataFrame(
            dict(
                Date=[date(2026, 4, 1) + timedelta(days=i) for i in range(6)] * 2,
                Store=["Midtown"] * 6 + ["Airport"] * 6,
                Sales=data["Sales"],
            )
        )
        return pe.Lines(frame, x="Date", y="Sales", group="Store", **kw)
    if f == "multi":
        table = data.select(
            "Month", pl.col("Sales").alias("In store"), pl.col("Plan").alias("Online")
        ).with_columns(
            pl.Series(
                "Wholesale",
                [
                    12781,
                    9444,
                    14565,
                    17200,
                    15250,
                    17845,
                    17143,
                    19700,
                    12258,
                    11839,
                    14497,
                    17931,
                ],
            )
        )
        return pe.Lines(table, x="Month", y=["In store", "Online", "Wholesale"], **kw)
    return (pe.Lines if f == "line" else pe.Bars)(
        data, x="Month", y=["Sales", "Plan"], **kw
    )


def open_view(page, path):
    page.goto((path / "index.html").as_uri())
    page.wait_for_selector("[_echarts_instance_] canvas")
    page.evaluate("""()=>{
      const c=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
      c.getViewOfComponentModel(c.getModel().getComponent('toolbox'))._features.get('dataView').model.iconPaths.dataView.trigger('click')
    }""")
    page.wait_for_selector(".ag-row")
    page.wait_for_timeout(180)


def captures(browser, mode):
    page = browser.new_page(
        offline=True,
        viewport={"width": 960, "height": 550},
        permissions=["clipboard-read", "clipboard-write"],
    )
    page.set_default_timeout(4500)
    failures = []
    page.on("pageerror", lambda e: failures.append(str(e)))
    for family in ["line", "bar", "heatmap", "scatter", "date", "multi"]:
        for theme in ["nocturne", "porcelain"]:
            name = f"{mode}-{family}-{theme}"
            dest = root / name
            if not dest.exists():
                pe.Export(example(family, theme), dest)
            open_view(page, dest)
            page.screenshot(path=root / (name + ".png"))
            print(
                name,
                page.locator('.ag-row[row-index="0"]').first.inner_text().splitlines(),
                flush=True,
            )
            if mode == "after":
                assert_view(page, family, theme)
    assert not failures, failures
    page.close()


def assert_view(page, family, theme):
    view = page.locator(".pe-data-view")
    assert view.get_attribute("data-theme") == theme
    assert view.get_attribute("data-rows") == ("6" if family == "date" else "12")
    headers = view.locator(".ag-header-cell").all_inner_texts()
    cells = view.locator('.ag-row[row-index="0"]').first.inner_text().splitlines()
    if family in ("line", "bar", "heatmap"):
        assert headers == ["Month", "Sales", "Plan"], headers
        assert cells == ["Jan", "38,251.25", "40,000.00"], cells
        assert "41,300.00" in view.inner_text()
    elif family == "date":
        assert headers == ["Date", "Midtown", "Airport"], headers
        assert cells == ["1 Apr 2026", "38,251.25", "67,820.00"], cells
    elif family == "scatter":
        assert headers == ["Orders", "Minutes", "Size", "Group"], headers
        assert cells == ["18", "3.2", "21", "Morning"], cells
    else:
        assert headers == ["Month", "In store", "Online", "Wholesale"], headers
    assert view.locator(".ag-cell.te-number").first.evaluate(
        "e=>getComputedStyle(e).textAlign==='right'"
    )
    assert view.locator(".ag-body-vertical-scroll-viewport").evaluate("""e=>{
        const s=getComputedStyle(e);
        return s.scrollbarColor!=='auto' && (e.scrollHeight>e.clientHeight && e.offsetWidth>0)
    }""") == (family != "date")
    assert view.locator(".ag-body-horizontal-scroll-viewport").evaluate(
        "e=>e.clientHeight===0"
    )
    if family == "line":
        page.locator(".te-search").fill("Feb")
        page.wait_for_function("document.querySelectorAll('.ag-row').length===1")
        page.locator(".te-copy").click()
        page.wait_for_function(
            "document.querySelector('.te-copy').innerText==='Copied'"
        )
        assert "Feb\\t41,300.00\\t42,000.00".replace("\\t", "\t") in page.evaluate(
            "navigator.clipboard.readText()"
        )
        page.locator(".te-export").click()
        with page.expect_download() as event:
            page.locator(".te-export-filtered").click()
        with event.value.path().open(encoding="utf-8-sig", newline="") as csvfile:
            saved = list(csv.reader(csvfile))
        assert (
            saved[0] == headers
            and saved[1][0] == "Feb"
            and list(map(float, saved[1][1:])) == [41300, 42000]
            and len(saved) == 2
        ), saved


def themes(browser):
    import json

    catalog = json.loads(
        (
            Path(__file__).resolve().parents[2] / "inst/designs/theme-catalog.json"
        ).read_bytes()
    )
    assert len(catalog) == 32
    page = browser.new_page(offline=True, viewport={"width": 960, "height": 550})
    for theme, info in catalog.items():
        path = root / ("theme-" + theme)
        if not path.exists():
            pe.Export(example("bar", theme), path)
        open_view(page, path)
        host = page.locator(".pe-data-view")
        assert host.get_attribute("data-theme") == theme, theme
        dark = {
            "nocturne",
            "aurora",
            "copper",
            "blueprint",
            "observatory",
            "contrast-dark",
            "signal",
            "silence",
            "slate",
            "velvet",
            "ember",
            "circuit",
        }
        assert host.get_attribute("data-dark") == str(theme in dark).lower(), theme
        assert host.evaluate("""e=>{
            const css=getComputedStyle(e);
            return ['--te-border','--te-font','--te-muted','--te-foreground','--te-surface'].every(k=>css.getPropertyValue(k).trim()) &&
                getComputedStyle(e.querySelector('.ag-body-vertical-scroll-viewport')).scrollbarColor!=='auto'
        }"""), theme
    page.close()
    print("32 theme mappings passed")


def overflow(browser):
    page = browser.new_page(offline=True, viewport={"width": 960, "height": 550})
    path = root / "wide"
    data = pl.DataFrame(
        {"Day": ["Mon", "Tue"], **{f"Branch {i}": [i, 2 * i] for i in range(10)}}
    )
    if not path.exists():
        pe.Export(
            pe.Lines(
                data,
                x="Day",
                y=data.columns[1:],
                width=920,
                height=510,
                theme="nocturne",
            ),
            path,
        )
    open_view(page, path)
    count = page.locator(".pe-data-count")
    assert count.inner_text().endswith("2 rows")
    assert count.evaluate("""e=>{
        const box=e.getBoundingClientRect(), title=e.parentElement;
        return title.scrollWidth <= title.clientWidth && box.right <= title.getBoundingClientRect().right
            && e.previousElementSibling.scrollWidth > e.previousElementSibling.clientWidth
    }""")
    page.screenshot(path=root / "after-overflow-nocturne.png")
    track = page.locator(".pe-data-view .ag-body-horizontal-scroll-viewport")
    assert track.count() == 1 and page.locator(".pe-data-view .te-hscroll").count() == 0
    assert track.evaluate(
        "e=>e.clientHeight>0 && e.scrollWidth>e.clientWidth && getComputedStyle(e).scrollbarColor!=='auto'"
    )
    track.evaluate("e=>e.scrollLeft=e.scrollWidth")
    page.wait_for_timeout(150)
    assert "Branch 9" in page.locator(".ag-header-cell").all_inner_texts()
    page.close()


def parity(browser):
    from subprocess import run

    with TemporaryDirectory() as temp:
        output = Path(temp)
        r = output / "parity.R"
        r.write_text(
            """library(PlotEngine)
library(data.table)
d <- data.table(Date=rep(as.Date("2026-04-01")+0:1,2),
                Store=rep(c("West","East"),each=2), Sales=c(1000.5,2,11.25,8))
for (layout in c("wide","long")) {
  view <- ToolboxParams(FeatureParams=FeatureParams(DataViewParams=DataViewParams(layout=layout)))
  Export(Lines(d,x="Date",y="Sales",group="Store",ToolboxParams=view),paste0("r-",layout))
}
""",
            encoding="utf8",
        )
        run(["Rscript", str(r)], check=True, cwd=output)
        d = pl.DataFrame(
            dict(
                Date=[date(2026, 4, 1), date(2026, 4, 2)] * 2,
                Store=["West", "West", "East", "East"],
                Sales=[1000.5, 2, 11.25, 8],
            )
        )
        for layout in ["wide", "long"]:
            view = pe.ToolboxParams(
                FeatureParams=pe.FeatureParams(
                    DataViewParams=pe.DataViewParams(layout=layout)
                )
            )
            pe.Export(
                pe.Lines(d, x="Date", y="Sales", group="Store", ToolboxParams=view),
                output / ("py-" + layout),
            )
            expected = (
                [["1 Apr 2026", "1,000.50", "11.25"], ["2 Apr 2026", "2.00", "8.00"]]
                if layout == "wide"
                else [
                    ["1 Apr 2026", "West", "1,000.50"],
                    ["2 Apr 2026", "West", "2.00"],
                    ["1 Apr 2026", "East", "11.25"],
                    ["2 Apr 2026", "East", "8.00"],
                ]
            )
            for host in ["py", "r"]:
                page = browser.new_page(offline=True)
                open_view(page, output / (host + "-" + layout))
                rows = [
                    s.splitlines()
                    for s in page.locator(".ag-row[row-index]").all_inner_texts()
                ]
                assert rows == expected, (host, layout, rows)
                page.close()
    print("Installed R and Python wide and long exports agree")


with sync_playwright() as pw:
    browser = pw.chromium.launch(ignore_default_args=["--hide-scrollbars"])
    captures(browser, sys.argv[2])
    if sys.argv[2] == "after":
        parity(browser)
        overflow(browser)
        themes(browser)
    browser.close()
