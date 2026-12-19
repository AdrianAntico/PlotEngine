"""Produce the README examples from the installed library and gallery observations.

Run after build_readme.py. Browser prerequisites are the same as showcase.py.
"""

import csv
import math
from pathlib import Path
import tempfile

import os
import runpy
from showcase import OUT, ICE, BLUE, MINT, PURPLE, CORAL, GOLD, chart, curve, pe, sync_playwright

HERE = Path(__file__).resolve().parent
THEMES = ("aurora", "porcelain", "velvet", "blueprint", "ember", "nocturne")


def observations(name):
    with (HERE / "real-world-gallery/data" / (name + ".csv")).open(encoding="utf8") as f:
        return list(csv.DictReader(f))


def planets():
    rows = observations("exoplanets")
    colors = {"Transit": ICE, "Radial Velocity": CORAL}
    series = []
    for method, color in [*colors.items(), (None, PURPLE)]:
        points = [
            [math.log10(float(r["period_days"])), math.log10(float(r["radius_earth"]))]
            for r in rows
            if (r["method"] if r["method"] in colors else None) == method
        ]
        series.append(
            pe.SeriesParams(
                type="scatter",
                data=points,
                symbolSize=3.4,
                ItemStyleParams=pe.ItemStyleParams(color=color, opacity=0.65),
            )
        )
    return chart(
        series,
        height=310,
        GridParams=pe.GridParams(left=18, right=18, top=77, bottom=20),
        XAxisParams=pe.XAxisParams(type="value", show=False, scale=True),
        YAxisParams=pe.YAxisParams(type="value", show=False, scale=True),
        TitleParams=pe.TitleParams(
            text="Distant worlds",
            subtext=f"{len(rows):,} planets  /  Orbital period × radius",
            left=16,
            top=12,
            itemGap=3,
            TextStyleParams=pe.TextStyleParams(fontSize=23, color="#f0f7ff", fontFamily="Arial"),
            SubtextStyleParams=pe.SubtextStyleParams(
                fontSize=15, color="#b2c9ef", fontFamily="Arial"
            ),
        ),
    )


def yields():
    rows = observations("yields")
    months = sorted(set(r["month"] for r in rows))
    terms = list(dict.fromkeys(r["series"] for r in rows))
    series = []
    for key, color in zip(
        terms,
        [
            ICE,
            MINT,
            BLUE,
            "#676eff",
            PURPLE,
            CORAL,
            GOLD,
            "#87b2ff",
            "#815cff",
            "#de8eff",
            "#ffffff",
        ],
        strict=True,
    ):
        values = {
            r["month"]: float(r["yield_percent"])
            for r in rows
            if r["series"] == key and r["yield_percent"]
        }
        series.append(
            curve([[i, values.get(m)] for i, m in enumerate(months)], color, 1.6, 0.85, 2)
        )
    return chart(
        series,
        height=310,
        GridParams=pe.GridParams(left=20, right=20, top=85, bottom=30),
        XAxisParams=pe.XAxisParams(type="value", show=False, max=len(months) - 1),
        YAxisParams=pe.YAxisParams(type="value", show=False),
        TitleParams=pe.TitleParams(
            text="Treasury yields",
            subtext=f"{len(series)} maturities  /  {months[0][:4]}–{months[-1][:4]}",
            left=16,
            top=12,
            itemGap=3,
            TextStyleParams=pe.TextStyleParams(fontSize=23, color="#f0f7ff", fontFamily="Arial"),
            SubtextStyleParams=pe.SubtextStyleParams(
                fontSize=15, color="#b2c9ef", fontFamily="Arial"
            ),
        ),
    )


def climate():
    rows = observations("gistemp")
    cells = [
        [int(r["year"]) - 1880, 12 - int(r["month_number"]), float(r["anomaly_c"])]
        for r in rows
        if r["anomaly_c"]
    ]
    return chart(
        [pe.SeriesParams(type="heatmap", data=cells)],
        height=310,
        GridParams=pe.GridParams(left=21, right=21, top=87, bottom=30),
        XAxisParams=pe.XAxisParams(type="category", data=list(range(147)), show=False),
        YAxisParams=pe.YAxisParams(type="category", data=list(range(12)), show=False),
        VisualMapParams=pe.VisualMapParams(
            show=False,
            min=-1.48,
            max=1.48,
            InRangeParams=pe.InRangeParams(
                color=[ICE, BLUE, "#182792", "#172346", "#a32b77", CORAL, GOLD]
            ),
        ),
        TitleParams=pe.TitleParams(
            text="A warming planet",
            subtext="Monthly anomalies  /  1880–2026",
            left=16,
            top=12,
            itemGap=3,
            TextStyleParams=pe.TextStyleParams(fontSize=23, color="#f0f7ff", fontFamily="Arial"),
            SubtextStyleParams=pe.SubtextStyleParams(
                fontSize=15, color="#b2c9ef", fontFamily="Arial"
            ),
        ),
    )


def epicenters():
    rows = observations("earthquakes")
    series = []
    for lo, hi, color in [(0, 70, ICE), (70, 300, PURPLE), (300, 800, CORAL)]:
        points = []
        for r in rows:
            if lo <= float(r["depth"]) < hi:
                points.append(
                    dict(
                        value=[(float(r["longitude"]) + 30) % 360, float(r["latitude"])],
                        symbolSize=3 + 6 * (float(r["mag"]) - 5),
                    )
                )
        series.append(
            pe.SeriesParams(
                type="scatter",
                data=points,
                ItemStyleParams=pe.ItemStyleParams(
                    color=color, opacity=0.84, shadowBlur=8, shadowColor=color
                ),
            )
        )
    return chart(
        series,
        height=470,
        GridParams=pe.GridParams(left=25, right=25, top=77, bottom=15),
        XAxisParams=pe.XAxisParams(type="value", min=0, max=360, show=False),
        YAxisParams=pe.YAxisParams(type="value", min=-75, max=80, show=False),
        TitleParams=pe.TitleParams(
            text="The Pacific Ring of Fire",
            subtext=f"{len(rows):,} earthquakes worldwide  /  Magnitude 5 and above  /  Nov 2025 – Oct 2026",
            left=16,
            top=12,
            itemGap=3,
            TextStyleParams=pe.TextStyleParams(fontSize=23, color="#f0f7ff", fontFamily="Arial"),
            SubtextStyleParams=pe.SubtextStyleParams(
                fontSize=15, color="#b2c9ef", fontFamily="Arial"
            ),
        ),
    )


def sample(theme):
    radii = [10 + 5 * math.sin(i * math.pi / 4) + 3 * math.cos(i * math.pi / 3) for i in range(24)]
    return pe.NativeChart(
        theme=theme,
        height=258,
        animation=False,
        TitleParams=pe.TitleParams(
            text=theme, left=12, top=12, TextStyleParams=pe.TextStyleParams(fontSize=24)
        ),
        ToolboxParams=pe.ToolboxParams(show=False),
        LegendParams=pe.LegendParams(show=False),
        SeriesParams=pe.SeriesParams(
            type="pie",
            data=radii,
            roseType="area",
            center=["61%", "50%"],
            radius=["19%", "92%"],
            padAngle=2,
            LabelParams=pe.LabelParams(show=False),
        ),
    )


def render():
    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        browser = pw.chromium.launch()
        root = Path(tmp)
        example = (
            (HERE.parent / "README.md")
            .read_text("utf8")
            .rsplit("```python\n", 1)[1]
            .split("```")[0]
        )
        script = root / "quickstart.py"
        script.write_text(example, encoding="utf8")
        original = Path.cwd()
        try:
            os.chdir(root)
            runpy.run_path(str(script))
        finally:
            os.chdir(original)
        from counter import comparison, sales

        figures = {
            "counter-comparison": comparison(sales),
            "counter": None,
            "epicenters": epicenters(),
            "planets": planets(),
            "yields": yields(),
            "climate": climate(),
        }
        figures.update({theme: sample(theme) for theme in THEMES})
        for name, figure in figures.items():
            folder = root / name
            if figure is None:
                folder = root / "counter-report"
            else:
                pe.Export(figure, folder)
            page = browser.new_page(
                viewport={
                    "width": (
                        1000 if name in ("counter", "counter-comparison", "epicenters") else 442
                    ),
                    "height": 690 if name == "counter-comparison" else 620,
                },
                device_scale_factor=2,
            )
            errors = []
            page.on("pageerror", lambda exc: errors.append(str(exc)))
            page.goto((folder / "index.html").as_uri())
            page.wait_for_selector("canvas")
            page.wait_for_timeout(1300 if name in THEMES or name == "counter" else 350)
            if errors:
                raise RuntimeError(errors)
            bounds = page.locator(".plotengine").first.bounding_box()
            path = root if name in THEMES else OUT
            page.screenshot(
                path=path / (name + ".png"),
                clip=dict(
                    x=bounds["x"] + 1,
                    y=bounds["y"] + 1,
                    width=bounds["width"] - 2,
                    height=bounds["height"] - 2,
                ),
            )
            page.close()
        sheet = root / "sheet.html"
        sheet.write_text(
            '<body style="margin:0;background:#071127;display:grid;grid-template-columns:repeat(3,1fr);gap:6px">'
            + "".join(f'<img width="400" src="{t}.png">' for t in THEMES)
        )
        page = browser.new_page(viewport={"width": 1212, "height": 300}, device_scale_factor=2)
        page.goto(sheet.as_uri())
        page.screenshot(path=OUT / "themes.png", full_page=True)
        browser.close()


if __name__ == "__main__":
    render()
