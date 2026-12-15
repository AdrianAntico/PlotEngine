"""Diagnostic only. Measure deferred stroke cost outside the qualification timer."""
import argparse
import hashlib
import json
from pathlib import Path
from time import perf_counter
from playwright.sync_api import sync_playwright

PROBE = """mode => {
  const ctx = CanvasRenderingContext2D.prototype;
  const {beginPath, lineTo, stroke} = ctx;
  const sizes = new WeakMap();
  window.strokeTimes = [];
  ctx.beginPath = function(...args) {
    sizes.set(this, 0);
    return beginPath.apply(this, args);
  };
  ctx.lineTo = function(...args) {
    sizes.set(this, (sizes.get(this) || 0) + 1);
    return lineTo.apply(this, args);
  };
  ctx.stroke = function(...args) {
    const segments = sizes.get(this);
    if (!(segments > 5000)) return stroke.apply(this, args);
    const start = performance.now();
    this.save();
    try {
      if (mode === 'no-shadow') this.shadowColor = 'transparent';
      if (mode !== 'no-line') stroke.apply(this, args);
      const submitted = performance.now();
      if (mode === 'flush') this.getImageData(0,0,1,1);
      strokeTimes.push({segments,start,submitted,finished:performance.now()});
    } finally { this.restore(); }
  };
}"""


def trace(pw, folder, mode):
    browser = pw.chromium.launch()
    page = browser.new_page(offline=True, viewport=dict(width=1100, height=600))
    page.add_init_script("(" + PROBE + ")(" + json.dumps(mode) + ")")
    start = perf_counter()
    page.goto((folder / "index.html").as_uri(), timeout=120000)
    page.evaluate("new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>r(true))))")
    elapsed = (perf_counter() - start) * 1000
    calls = page.evaluate("strokeTimes")
    digest = hashlib.sha256(page.screenshot()).hexdigest()
    browser.close()
    if not calls:
        raise RuntimeError("No large line stroke captured")
    return dict(mode=mode, elapsed_ms=elapsed, strokes=calls, screenshot=digest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("line_directory", type=Path)
    args = parser.parse_args()
    with sync_playwright() as pw:
        for host in ("py", "r"):
            for mode in ("original", "flush", "no-shadow", "no-line"):
                print(json.dumps(dict(host=host, **trace(
                    pw, args.line_directory.resolve() / host, mode))), flush=True)
