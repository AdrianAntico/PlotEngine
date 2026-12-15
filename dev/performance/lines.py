"""Full-resolution line stress independent of the grouped four-engine board."""
import argparse
import json
from pathlib import Path
import subprocess
from time import perf_counter

import plotengine as pe
import polars as pl
from playwright.sync_api import sync_playwright


def publish(n, folder, host):
    if host == "r":
        out = subprocess.check_output(["Rscript", Path(__file__).with_name("line.R"),
                                       str(n), folder], text=True)
        return float(out.split("elapsed ")[-1].strip())
    start = perf_counter()
    x = pl.int_range(0, n, eager=True)
    data = pl.DataFrame(dict(x=x, y=x % 157 + (x // 157) % 97))
    chart = pe.Lines(data, x="x", y="y", height=460, smooth=False, animation=False,
                     SeriesParams=pe.SeriesParams(showSymbol=False), LabelParams=pe.LabelParams(show=False))
    pe.Export(chart, str(folder))
    return round((perf_counter() - start) * 1000, 2)


parser = argparse.ArgumentParser()
parser.add_argument("directory", type=Path)
args = parser.parse_args()
with sync_playwright() as pw:
    for n in (10000, 100000, 1000000):
        for host in ("py", "r"):
            folder = args.directory.resolve() / f"line{n}" / host
            folder.parent.mkdir(parents=True, exist_ok=True)
            result = dict(n=n, host=host, publish=publish(n, folder, host), open=[])
            for trial in range(3):
                errors = []
                browser = pw.chromium.launch()
                result["browser"] = browser.version
                page = browser.new_page(offline=True, viewport=dict(width=1100, height=600))
                page.on("pageerror", lambda e: errors.append(str(e)))
                page.on("request", lambda r: errors.append(r.url) if r.url.startswith(("http:", "https:")) else None)
                start = perf_counter()
                page.goto((folder / "index.html").as_uri(), timeout=120000)
                page.wait_for_function("""n=>{
                    const el=document.querySelector('[_echarts_instance_]');
                    if(!window.echarts || !el) return false;
                    const c=echarts.getInstanceByDom(el), s=c?.getModel()?.getSeriesByIndex(0);
                    if(s?.getData().count()!==n) return false;
                    const data=s.getData(), y=data.mapDimension('y');
                    for (const i of [0, Math.floor(n/2), n-1]) {
                      if(+data.get(y,i)!==i%157+Math.floor(i/157)%97)throw Error('Wrong line value at '+i);
                    }
                    const list=c.getZr().storage.getDisplayList();
                    return list.some(a=>a.type==='tspan') && list.some(a=>a.type==='ec-polyline');
                }""", arg=n, timeout=120000)
                page.evaluate("new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>r(true))))")
                result["open"].append(round(1000*(perf_counter()-start), 2))
                if errors:
                    raise RuntimeError(errors)
                browser.close()
            print(result, flush=True)
            (folder.parent / f"{host}.json").write_text(json.dumps(result, indent=2))
