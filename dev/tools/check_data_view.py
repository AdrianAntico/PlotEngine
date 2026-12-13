"""Run offline with installed PlotEngine, Polars and Playwright Chromium.
Pass an empty destination. Optionally pass a previous run's export directory.
"""

from time import perf_counter
import subprocess
from datetime import date
from tempfile import TemporaryDirectory
from pathlib import Path
import sys
import plotengine as pe
import polars as pl
from playwright.sync_api import sync_playwright

base = Path(sys.argv[1]).resolve()


def make(f, t):
    data = pl.DataFrame(
        dict(
            Month="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(),
            Sales=[38.25, 41, 46, 43, 54, 61, 67, 72, 60, 52, 65, 78],
            Plan=[40, 42, 44, 46, 49, 52, 55, 58, 58, 58, 63, 70],
        )
    )
    kw = dict(
        theme=t,
        height=510,
        width=920,
        ToolboxParams=pe.ToolboxParams(
            FeatureParams=pe.FeatureParams(
                DataViewParams=pe.DataViewParams(
                    show=True,
                    readOnly=True,
                    layout="long" if f == "heatmap" else "wide",
                )
            )
        ),
    )
    if f == "heatmap":
        d = pl.DataFrame(
            [
                (m, k, data[k][i])
                for i, m in enumerate(data["Month"])
                for k in ["Sales", "Plan"]
            ],
            schema=["Month", "Measure", "Amount"],
            orient="row",
        )
        return pe.Heatmap(d, x="Month", y="Measure", value="Amount", **kw)
    if f == "scatter":
        return pe.Points(data, x="Plan", y="Sales", **kw)
    return (pe.Lines if f == "line" else pe.Bars)(
        data, x="Month", y=["Sales", "Plan"], **kw
    )


def build(mode):
    for t in ["porcelain", "nocturne"]:
        for f in ["bar", "line", "scatter", "heatmap"]:
            p = base / mode / (f + "-" + t)
            if not p.exists():
                pe.Export(make(f, t), p)
    p = base / mode / "twenty"
    if not p.exists():
        pe.Export(
            pe.Display([make("line", "nocturne") for i in range(20)], columns=2), p
        )


def visit(browser, folder, old=False):
    page = browser.new_page(offline=True, viewport={"width": 960, "height": 550})
    errors = []
    page.on("pageerror", lambda err: errors.append(str(err)))
    page.set_default_timeout(8000)
    start = perf_counter()
    page.goto((folder / "index.html").as_uri())
    page.wait_for_function(
        "document.querySelector('[_echarts_instance_] canvas') !== null"
    )
    page.evaluate(
        """async()=>{await new Promise(requestAnimationFrame);await new Promise(requestAnimationFrame)}"""
    )
    opened = round((perf_counter() - start) * 1000)
    elapsed = page.evaluate(
        """async old=>{
        const chart=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
        const box=chart.getViewOfComponentModel(chart.getModel().getComponent('toolbox'));
        const start=performance.now();
        box._features.get('dataView').model.iconPaths.dataView.trigger('click');
        for(let i=0;i<160;i++){
          await new Promise(requestAnimationFrame);
          const content=old ? document.querySelector('textarea')?.value : document.querySelector('.ag-row')?.innerText;
          if(content && (content.includes('38.25') || (old && chart.getModel().getSeries()[0].subType==='heatmap'))){
            await new Promise(requestAnimationFrame);
            return Math.round(performance.now()-start);
          }
        }
        throw Error("Expected data missing");
    }""",
        old,
    )
    if not old:
        assert page.locator('script[src*="vi-table.js"]').count() == 1
        heat = "heatmap" in folder.name
        first = page.locator('.ag-row[row-index="0"]').first
        if heat:
            assert first.inner_text().splitlines() == ["Jan", "Sales", "38.25"]
        page.wait_for_timeout(150)
        page.screenshot(path=base / ("after-" + folder.name + ".png"))
        header = (
            page.locator(".ag-header-cell")
            .filter(has_text="Value" if heat else "Sales")
            .first
        )
        header.click()
        header.click()
        page.wait_for_function(
            "document.querySelector('.ag-row[row-index=\"0\"]')?.innerText.includes('78')"
        )
        page.get_by_text("Close", exact=True).first.click()
        page.wait_for_function("PlotEngineTable().instances()===0")
    assert not errors, errors
    page.close()
    return [
        folder.name,
        sum(p.stat().st_size for p in folder.rglob("*") if p.is_file()),
        (folder / "index.html").stat().st_size,
        opened,
        elapsed,
    ]


def check_groups(browser):
    """Exercise the same observations through both public exports."""
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        script = root / "groups.R"
        script.write_text(
            """library(PlotEngine)
library(data.table)
d <- data.table(day=rep(as.Date("2026-12-01")+0:1,2), store=rep(c("West","East"),each=2), sales=c(4000.1256,10,30,3))
long <- ToolboxParams(FeatureParams=FeatureParams(DataViewParams=DataViewParams(layout="long")))
Export(Lines(d,ToolboxParams=long,x="day",y="sales",group="store",theme="nocturne"),"r-group")
Export(Heatmap(ToolboxParams=long,d[,.(day=as.character(day),store,sales)],x="day", y="store",value="sales",theme="porcelain"),"r-heat")
Export(Lines(d[1:2],x="day",y="sales",theme="nocturne"),"r-line")""",
            encoding="utf8",
        )
        subprocess.run(["Rscript", str(script)], cwd=root, check=True)
        table = pl.DataFrame(
            dict(
                day=[date(2026, 12, i) for i in (1, 2)] * 2,
                store=["West", "West", "East", "East"],
                sales=[4000.1256, 10, 30, 3],
            )
        )
        pe.Export(
            pe.Lines(
                table,
                ToolboxParams=pe.ToolboxParams(
                    FeatureParams=pe.FeatureParams(
                        DataViewParams=pe.DataViewParams(layout="long")
                    )
                ),
                x="day",
                y="sales",
                group="store",
                theme="nocturne",
            ),
            root / "py-group",
        )
        for name in ["r-group", "py-group", "r-line", "r-heat"]:
            page = browser.new_page(offline=True)
            page.goto((root / name / "index.html").as_uri())
            page.wait_for_selector("[_echarts_instance_] canvas")
            page.evaluate("""()=>{
                const chart=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
                const box=chart.getViewOfComponentModel(chart.getModel().getComponent('toolbox'));
                box._features.get('dataView').model.iconPaths.dataView.trigger('click');
            }""")
            page.wait_for_selector(".ag-row")
            records = page.locator(".pe-data-view .ag-row[row-index]").all_inner_texts()
            assert len(records) == (2 if name == "r-line" else 4), records
            assert set(records[0].splitlines()) == {
                "West",
                "2026-12-01" if name == "r-heat" else "1 Dec 2026",
                "4,000.1256",
            }, records
            if name != "r-line":
                page.locator(".ag-header-cell").filter(has_text="Value").first.click()
                page.wait_for_function(
                    """()=>document.querySelector('.ag-row[row-index="0"]').innerText.split('\\n').includes('3.0000')"""
                )
                assert (
                    "East" in page.locator('.ag-row[row-index="0"]').first.inner_text()
                )
            page.close()


if __name__ == "__main__":
    build("final")
    with sync_playwright() as pw:
        b = pw.chromium.launch(ignore_default_args=["--hide-scrollbars"])
        check_groups(b)
        for path in sorted((base / "final").glob("*-*")):
            print(visit(b, path), flush=True)
        for trial in range(3):
            for key in ["line-nocturne", "twenty"]:
                roots = [base / "final"] + [Path(p).resolve() for p in sys.argv[2:]]
                for root in roots[:: (-1 if trial % 2 else 1)]:
                    print(
                        root.name,
                        visit(b, root / key, root != base / "final"),
                        flush=True,
                    )
        b.close()
