"""Build the gallery's three rotating WebGL studies.

Install PlotEngine, playwright (with Chromium) and imageio-ffmpeg, then run
python docs-site/sculptures.py. Pass --preview to render only the still.
All camera angles are rendered by ECharts GL in the exported charts.
"""
import argparse
from math import sin, cos, pi, sqrt
from pathlib import Path
from random import Random
import subprocess
import tempfile

from showcase import OUT, ICE, MINT, BLUE, CORAL, GOLD, PURPLE, chart, pe, sync_playwright


def knot():
    # A trefoil with a hollow tube around its centreline.
    for i in range(260):
        t = 2*pi*i/260
        for j in range(32):
            v = 2*pi*j/32 + t*4
            r = 2.25 + cos(3*t) + .44*cos(v)
            yield [r*cos(2*t), r*sin(2*t), 1.22*sin(3*t)+.44*sin(v), i/260]


def galaxy():
    rng = Random(145)
    for i in range(12500):
        r = 3.8 * rng.random()**1.5
        angle = 2*pi*(i%4)/4 + r*1.67 + rng.gauss(0, .2 + .33/(r+.1))
        yield [r*cos(angle), r*sin(angle), rng.gauss(0, .1 + .32/(1+r*r)), r/3.8]


def shell():
    for i in range(230):
        t = 2*pi*i/230
        for j in range(52):
            v = 2*pi*j/52
            r = 2.2 + .85*cos(v) + .45*sin(6*t+3*v)
            z = 1.15*sin(v) + .74*cos(3*t)
            yield [r*cos(t), r*sin(t), z, (z+2)/4]


def sculpture(shape, palette, size, opacity):
    return chart([pe.SeriesParams(type="scatter3D", data=list(shape()), symbolSize=size, silent=True,
                    ItemStyleParams=pe.ItemStyleParams(opacity=opacity))],
        height=330,
        XAxis3DParams=pe.XAxis3DParams(type="value", show=False, min=-4, max=4),
        YAxis3DParams=pe.YAxis3DParams(type="value", show=False, min=-4, max=4),
        ZAxis3DParams=pe.ZAxis3DParams(type="value", show=False, min=-4, max=4),
        Grid3DParams=pe.Grid3DParams(show=False, boxWidth=100, boxDepth=100, boxHeight=100,
            ViewControlParams=pe.ViewControlParams(alpha=42, beta=20, distance=152, animation=False)),
        VisualMapParams=pe.VisualMapParams(show=False, dimension=3, min=0, max=1,
            InRangeParams=pe.InRangeParams(color=palette)))


STUDIES = [
    (knot, [ICE, BLUE, "#8841ff", CORAL, GOLD, ICE], 3, .8),
    (galaxy, ["#fffddd", GOLD, CORAL, PURPLE, BLUE, ICE], 2, .74),
    (shell, ["#5331ff", BLUE, ICE, MINT, "#faffac"], 2, .8),
]


def render(root, preview):
    for spec in STUDIES:
        pe.Export(sculpture(*spec), root / spec[0].__name__)
    html = root / "index.html"
    html.write_text('<body style="background:#071127;margin:0;display:flex">' +
        ''.join(f'<iframe style="border:none" width="370" height="370" src="{f.__name__}/index.html"></iframe>'
                for f, *_ in STUDIES))
    with sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        page = browser.new_page(viewport={"width":1110, "height":370}, offline=True)
        errors = []
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        page.goto(html.as_uri())
        for frame in page.frames[1:]:
            frame.wait_for_selector("canvas")
            frame.add_style_tag(content=".vi-spatial-reset{visibility:hidden}")
        page.wait_for_timeout(1500)
        for i in range(1 if preview else 96):
            for index, frame in enumerate(page.frames[1:]):
                frame.evaluate("""([i,j]) => {
              const t = 2*Math.PI*i/96;
                const frame = window;
                const node = frame.document.querySelector('[_echarts_instance_]');
                frame.echarts.getInstanceByDom(node).setOption({grid3D:{viewControl:{
                  beta:20+360*i/96, alpha:42+22*Math.sin(t+j*2), animation:false}}});
                }""", [i,index])
            page.evaluate("""async () => {
              await new Promise(done => requestAnimationFrame(()=>requestAnimationFrame(done)));
            }""")
            page.screenshot(path=root/f"{i:03}.png", clip=dict(x=0,y=22,width=1110,height=326))
            if errors:
                raise RuntimeError(errors)
        browser.close()
    (OUT/"sculptures.png").write_bytes((root/"000.png").read_bytes())
    if not preview:
        from imageio_ffmpeg import get_ffmpeg_exe
        subprocess.run([get_ffmpeg_exe(), "-loglevel", "error", "-y", "-framerate", "16",
                        "-i", str(root/"%03d.png"), "-c:v", "libwebp_anim", "-quality", "81",
                        "-loop", "0", str(OUT/"sculptures.webp")], check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as directory:
        render(Path(directory), args.preview)
