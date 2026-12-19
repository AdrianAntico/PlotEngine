"""Regenerate the 49 extended Gallery thumbnails.

Requires the installed PlotEngine, Playwright with Chromium, and ImageMagick.
From the checkout: python docs-site/render_gallery_designs.py
"""
import argparse
import contextlib
import io
import json
import os
from pathlib import Path
import runpy
import subprocess
import tempfile

from explorer_build import GROUPS, WORLD, dump_js
from gallery_expansion import ART, authored_chart, example_sources, world_chart, pe
from playwright.sync_api import sync_playwright

SITE = Path(__file__).resolve().parent


def render(keys, output, executable=None):
    world = {entry[0] for entry in WORLD}
    sources = example_sources()
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as path, sync_playwright() as pw:
        root = Path(path)
        play = root/"play"
        play.mkdir()
        (root/"explorer").mkdir()
        (root/"explorer/preview.js").write_bytes((SITE/"docs/explorer/preview.js").read_bytes())
        assets = pe.Assets(play/"assets")
        scripts = "".join(f'<script src="assets/{name}"></script>' for name in assets["scripts"])
        (play/"preview.html").write_text(
            '<!doctype html><meta charset="utf-8">'
            '<style>body{margin:0;background:#071127}'
            '.vi-resize-handle,.vi-spatial-reset{display:none!important}</style>'
            + scripts + '<body><script src="../explorer/preview.js"></script></body>',
            encoding="utf8")
        browser = pw.chromium.launch(executable_path=executable, args=["--enable-unsafe-swiftshader"])
        for key in keys:
            if key in world:
                original, group = world_chart(key), "Real data"
            else:
                group, = [g for g, names in GROUPS.items() if key in names.split()]
                with contextlib.redirect_stdout(io.StringIO()):
                    original = runpy.run_path(str(sources[key]))["chart"]
            chart = authored_chart(original, key, group)
            result = pe.Mount(chart)
            dump_js(play/("design"+key+".js"), {"design":json.loads(result["json"])})
            page = browser.new_page(viewport={"width":640,"height":840},
                                    device_scale_factor=1.5,offline=True)
            errors = []
            page.on("pageerror", lambda error: errors.append(str(error)))
            page.goto((play/"preview.html").as_uri()+"?chart=design"+key+"&theme=design")
            mounts = page.locator("[_echarts_instance_]")
            mounts.first.locator("canvas,svg").first.wait_for()
            # Allow WebGL to paint after mounting and let the chart resolve fonts.
            page.wait_for_timeout(550 if key in {"scene","flowgl","path3d","bar3d",
                "points3d","surfaceviews","vectors3d"} else 120)
            if errors or page.locator("[data-vi-error]").count():
                raise RuntimeError((key, errors))
            dest = root/"preview.png"
            # For linked views, use the lead panel as the cover; the full
            # interactive entry keeps every panel, and the index says so.
            mounts.first.screenshot(path=dest)
            subprocess.run(["magick",str(dest),"-strip","-resize","720x405","-quality","87",
                            str(output/(key+".webp"))], check=True)
            page.close()
        browser.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("designs", nargs="*")
    parser.add_argument("--output",type=Path, default=SITE/"docs/images/gallery-designs")
    args = parser.parse_args()
    if not set(args.designs) <= ART.keys():
        parser.error("Unknown design")
    render(args.designs or ART.keys(), args.output, os.environ.get("PLAYWRIGHT_CHROMIUM_EXECUTABLE"))
