"""Run every displayed program against installed packages in fresh output directories."""

import json
import math
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from atlas_components import CACHE
from atlas_recipes import plots
from everyday import CASES


def check_daily(base, programs):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        page = browser.new_page(offline=True, viewport={"width": 1000, "height": 600})
        errors = []
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        for name in programs:
            key = name.removesuffix("-native")
            columns = CASES[key][-1]
            x, *ys = columns
            expected = [[[a, b] for a, b in zip(columns[x], columns[y])] for y in ys]
            for host in ("r", "python"):
                path = base / (name + "-" + host) / "index.html"
                page.goto(path.as_uri())
                page.wait_for_function("""()=>{const d=document.querySelector('[_echarts_instance_]');
                    return d && echarts.getInstanceByDom(d)?.getModel()?.getSeries().length}""")
                actual = page.evaluate("""()=>{
                  const chart=echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
                  return chart.getModel().getSeries().map(s=>{
                    const d=s.getData(), axis=s.coordinateSystem.getAxis('x');
                    return Array.from({length:d.count()},(_,i)=>{
                      const x=d.get(d.mapDimension('x'),i);
                      return [axis.type==='category'?axis.scale.getLabel({value:x}):x,d.get(d.mapDimension('y'),i)]
                    })
                  })
                }""")
                compare(actual, expected, name+"."+host)
                assert not errors, errors
        browser.close()



def compare(actual, expected, path):
    if isinstance(expected, list):
        assert isinstance(actual, list) and len(actual) == len(expected), path
        for i, item in enumerate(expected):
            compare(actual[i], item, f"{path}[{i}]")
    elif isinstance(expected, dict):
        for k, v in expected.items():
            if v is not None:
                compare(actual[k], v, f"{path}.{k}")
    elif isinstance(expected, (float, int)):
        assert math.isclose(actual, expected, rel_tol=1e-10, abs_tol=1e-10), (
            path,
            actual,
            expected,
        )
    else:
        assert actual == expected, (path, actual, expected)


def verify(rscript):
    with tempfile.TemporaryDirectory() as temp:
        base = Path(temp)
        source = {}
        for name, plot in plots():
            source[name] = plot.to_spec()["native"]
            if name == "card-surface3d":
                assert plot.to_spec()["family"] == "Surface3D"
                series = source[name]["series"][0]
                series["type"] = "surface"
                series["dataShape"] = [12, 16]
                series["data"] = [list(row) for row in plot.data().rows()]
                assert len(series["data"]) == 192
            for ext in ("R", "py", "json"):
                shutil.copyfile(CACHE / (name + "." + ext), base / (name + "." + ext))
        assert len(source) == 42
        daily = [key + suffix for key in CASES for suffix in ("", "-native")]
        assert len(daily) == 8
        for name in daily:
            for ext in ("R", "py"):
                shutil.copyfile(CACHE / (name + "." + ext), base / (name + "." + ext))
        assert (
            len(list(CACHE.glob("*.R"))) == len(list(CACHE.glob("*.py"))) == len(source) + len(daily)
        )
        from live_showcase import DESIGNS, chart_for
        from atlas_recipes import author
        for key in DESIGNS:
            plot = chart_for(key)
            name = "studio-" + key
            source[name] = plot.to_spec()["native"]
            for ext in ("R", "py"):
                code, inputs = author(name, plot, ext == "R")
                (base / (name + "." + ext)).write_text(code, "utf8")
                data = base / (name + ".json")
                if data.exists():
                    assert json.loads(data.read_text("utf8")) == json.loads(json.dumps(inputs))
                data.write_text(json.dumps(inputs, allow_nan=False), "utf8")
        driver = base / "verify.rscript"
        driver.write_text(
            """for(f in list.files(pattern="[.]R$")){
            source(f,encoding="UTF-8")
            jsonlite::write_json(PlotEngine::PlotOption(chart), paste0(f,".out"),
              auto_unbox=TRUE, digits=NA, null="null", force=TRUE)
        }""",
            "utf8",
        )
        subprocess.run([rscript, str(driver)], cwd=base, check=True)
        subprocess.run(
            [
                sys.executable,
                "-c",
                """from pathlib import Path
import json,runpy
for f in Path(".").glob("*.py"):
    chart=runpy.run_path(str(f))["chart"]
    Path(f.name+".out").write_text(json.dumps(chart.option, default=lambda callback: callback.javascript))
""",
            ],
            cwd=base,
            check=True,
        )
        for name, native in source.items():
            for ext, host in [("R", "r"), ("py", "python")]:
                assert (base / (name + "-" + host) / "index.html").is_file()
                result = json.loads(
                    (base / (name + "." + ext + ".out")).read_text("utf8")
                )
                if name == "card-surface3d":
                    native["series"][0]["id"] = "supplied-surface" if host == "r" else "vi:geometry"
                for key in ("series", "graphic"):
                    if key in native:
                        compare(result[key], native[key], name + "." + ext + "." + key)
        check_daily(base, daily)
        print(f"{len(source)+len(daily)} chart configurations × two installed hosts verified")


if __name__ == "__main__":
    verify(sys.argv[1] if len(sys.argv) > 1 else "Rscript")
