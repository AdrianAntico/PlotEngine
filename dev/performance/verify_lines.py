"""Compare installed full-resolution line publications, including the zoomed view."""
import argparse
import hashlib
import json
from pathlib import Path

from playwright.sync_api import sync_playwright

CHECK = """n => {
  const el = document.querySelector('[_echarts_instance_]');
  const c = echarts.getInstanceByDom(el);
  const data = c.getModel().getSeriesByIndex(0).getData();
  const x = data.mapDimension('x'), y = data.mapDimension('y');
  if (data.count() !== n) throw Error('Incomplete dataset');
  for (let i=0; i<n; ++i) {
    if (data.get(x,i) !== i || data.get(y,i) !== i%157+Math.floor(i/157)%97)
      throw Error('Incorrect point '+i);
  }
  const line = c.getZr().storage.getDisplayList().find(v=>v.type==='ec-polyline');
  if (line.shape.points.length !== 2*n) throw Error('Incomplete plotted path');
  return {points:data.count(), coordinates:line.shape.points.length};
}"""

COLORS = """() => {
  const c = echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
  const s = c.getModel().getSeriesByIndex(0), d=s.getData();
  const visual = [];
  for (const i of [0, 38, 156, 157, 15228, Math.floor(d.count()/2), d.count()-1]) {
    const color = c.getVisual({seriesIndex:0,dataIndexInside:i}, 'color');
    const params = s.getDataParams(i);
    if (!color || color !== params.color) throw Error('Tooltip colour mismatch');
    visual.push([params.dataIndex, color, params.borderColor, params.value]);
  }
  return visual;
}"""

ZOOM = """() => {
  const c = echarts.getInstanceByDom(document.querySelector('[_echarts_instance_]'));
  const span = () => c.getModel().getComponent('xAxis').axis.scale.getExtent();
  const [lo,hi] = span();
  c.dispatchAction({type:'dataZoom',dataZoomIndex:0,start:45,end:55});
  const [a,b] = span();
  if (!(a>lo && b<hi && b>a)) throw Error('Zoom did not change the viewport');
  return [a,b];
}"""


# Detect a bounds pass leaking the same subpath into the actual stroke.
# Measure outside timed trials, without changing the canvas calls.
PATHS = """
const proto = CanvasRenderingContext2D.prototype;
const {beginPath, moveTo, lineTo, stroke} = proto;
const paths = new WeakMap();
window.largePaths = [];
proto.beginPath = function(...a) {
  paths.set(this, {moves:0, lines:0});
  return beginPath.apply(this,a);
};
proto.moveTo = function(...a) {
  if (paths.has(this)) paths.get(this).moves++;
  return moveTo.apply(this,a);
};
proto.lineTo = function(...a) {
  if (paths.has(this)) paths.get(this).lines++;
  return lineTo.apply(this,a);
};
proto.stroke = function(...a) {
  const path = paths.get(this);
  if (path?.lines > 5000) largePaths.push({...path});
  return stroke.apply(this,a);
};
"""


def inspect(browser, folder, n, candidate):
    errors = []
    page = browser.new_page(offline=True, viewport=dict(width=1100, height=600))
    page.add_init_script(PATHS)
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto((folder / "index.html").as_uri(), timeout=120000)
    result = page.evaluate(CHECK, n)
    paths = page.evaluate("largePaths")
    print(folder, paths, flush=True)
    if candidate and (len(paths) != 1 or paths[0]["moves"] != 1):
        raise RuntimeError(f"Expected one continuous canvas path, got {paths}")
    for name in ("initial", "zoomed", "resized"):
        if name == "resized":
            page.set_viewport_size(dict(width=900, height=600))
            page.wait_for_function("""() => {
              const el = document.querySelector('[_echarts_instance_]');
              return echarts.getInstanceByDom(el).getWidth() < 900;
            }""")
        if name == "zoomed":
            result["extent"] = page.evaluate(ZOOM)
        page.evaluate("new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>r(true))))")
        result[name + "_colors"] = page.evaluate(COLORS)
        result[name] = hashlib.sha256(page.screenshot(timeout=120000)).hexdigest()
    page.close()
    if errors:
        raise RuntimeError(errors)
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        for host in ("py", "r"):
            for n in (100000, 1000000):
                pair = [inspect(browser, root.resolve() / f"line{n}" / host, n, candidate)
                        for candidate, root in enumerate((args.baseline, args.candidate))]
                print(host, json.dumps(pair), flush=True)
                if pair[0] != pair[1]:
                    raise RuntimeError(f"Line fidelity mismatch for {host} at {n}")
        browser.close()
