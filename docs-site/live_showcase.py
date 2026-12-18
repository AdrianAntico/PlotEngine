"""Reopen the PlotEngine Gallery illustrations as actual, interactive charts.

From a checkout with PlotEngine installed:
    python docs-site/live_showcase.py surface3d my-surface
Then open my-surface/index.html. Data-backed charts use the bundled snapshots.

To rebuild the five refined thumbnails in the Gallery, use:
    python docs-site/live_showcase.py --thumbnails
This mode requires Playwright and Chromium (playwright install chromium).
"""
import argparse
from pathlib import Path
import tempfile

import plotengine as pe

import showcase
import gallery_illustrations

SYNTHETIC = {
    fn.__name__: fn for fn in showcase.FIGURES if fn is not showcase.hero
}
REFINED = {
    fn.__name__: fn for fn in (gallery_illustrations.bars, gallery_illustrations.pie,
        gallery_illustrations.candles, gallery_illustrations.planets, gallery_illustrations.yields)
}
OBSERVED = {key: REFINED[key] for key in ("planets", "yields")}
DESIGNS = SYNTHETIC | REFINED


def chart_for(slug):
    # Keep the exact authored palette and marks that made the thumbnails.
    # In particular, don't reskin these with the generic theme picker.
    size = {"width": "100%", "height": 360} if slug == "surface3d" else {"width": "100%"}
    trigger = "axis" if slug in {"lines", "bars", "candles", "yields"} else "item"
    return pe.Update(
        DESIGNS[slug](), **size,
        TooltipParams=pe.TooltipParams(trigger=trigger, confine=True),
    )


def render_thumbnails():
    with tempfile.TemporaryDirectory() as tmp, showcase.sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        for key in REFINED:
            dest = Path(tmp) / key
            pe.Export(chart_for(key), dest)
            page = browser.new_page(viewport={"width": 520, "height": 520},
                                    device_scale_factor=2, offline=True)
            errors = []
            page.on("pageerror", lambda error: errors.append(str(error)))
            page.goto((dest / "index.html").as_uri())
            chart = page.locator("[_echarts_instance_]").first
            chart.locator("canvas").first.wait_for()
            page.add_style_tag(content=".vi-spatial-reset,.vi-resize-handle {visibility:hidden}")
            chart.screenshot(path=showcase.OUT / (key + ".png"))
            if errors:
                raise RuntimeError((key, errors))
            page.close()
        browser.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("design", choices=DESIGNS, nargs="?")
    parser.add_argument("output", nargs="?")
    parser.add_argument("--thumbnails", action="store_true")
    args = parser.parse_args()
    if args.thumbnails and args.design is None:
        render_thumbnails()
    elif not args.thumbnails and args.design and args.output:
        pe.Export(chart_for(args.design), args.output)
    else:
        parser.error("Pass a design and an output folder, or use --thumbnails.")
