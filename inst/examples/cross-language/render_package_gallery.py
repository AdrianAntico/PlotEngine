"""Build the Python-package gallery page.

Polars supplies the stage frames and the tetrahedron. Pandas supplies the
quiet-forecast readings. The charts are visualization_intelligence objects.
The page loads the shared ECharts scripts and Codex's python-mount host.
"""

import math
import os
import sys
from pathlib import Path


def _ensure_package():
    candidates = []
    env = os.environ.get("VI_PYTHON_SRC")
    if env:
        candidates.append(Path(env))
    here = Path(__file__).resolve()
    candidates.append(here.parents[3] / "python" / "src")
    candidates.append(Path.cwd() / "python" / "src")
    for path in candidates:
        if (path / "visualization_intelligence" / "__init__.py").exists():
            location = str(path)
            if location not in sys.path:
                sys.path.insert(0, location)
            return
    raise SystemExit("visualization_intelligence is not on PYTHONPATH or VI_PYTHON_SRC")


_ensure_package()

import pandas as pd
import polars as pl
import visualization_intelligence as vi
from visualization_intelligence.core import dumps
from visualization_intelligence.display import chart_payload
from importlib.resources import files


STAGES = (
    "Calibration window",
    "Held out sample",
    "Quiet regime",
    "Reported total",
    "Decision point",
    "Reserve case",
)
STAGE_VALUES = (3.2, 2.8, 2.1, 4.4, 1.6, 3.9)
READING_X = (0, 250, 500, 750, 1000)
READING_Z = (0.01207444, 0.012074585, 0.01207473, 0.012074875, 0.01207502)

STAGE_NATIVE = {
    "grid": {"left": 84, "right": 28, "bottom": 108, "top": 72, "containLabel": False},
    "xAxis": {"axisLabel": {"interval": 0, "rotate": 40, "hideOverlap": False}},
    "yAxis": {"nameLocation": "middle", "nameGap": 56},
}
READING_JS = (
    "function(value){return window.VisualizationIntelligence.formatSupplied("
    "Number(value),{digits:15,kind:'number',notation:'decimal'});}"
)


def stage_frame():
    rows = []
    for label in ("Baseline", "Reserve case"):
        for stage, value in zip(STAGES, STAGE_VALUES):
            rows.append({"frame": label, "stage": stage, "value": value})
    return pl.DataFrame(rows).select(["frame", "stage", "value"])


def reading_frame():
    return pd.DataFrame({"x": list(READING_X), "z": list(READING_Z)})


def spatial_frame():
    return pl.DataFrame(
        {
            "id": ["a", "b", "c", "d"],
            "x": [0.0, 1.0, 0.5, 0.5],
            "y": [0.0, 0.0, math.sqrt(3.0) / 2.0, math.sqrt(3.0) / 6.0],
            "z": [0.0, 0.0, 0.0, math.sqrt(6.0) / 3.0],
        }
    ).select(["id", "x", "y", "z"])


def build_charts():
    vi.configure(trust=True)
    stages = vi.from_spec(
        vi.spec(
            "Bars",
            "stages",
            mapping={"XVar": "stage", "YVar": "value"},
            args={
                "title": "Supplied stages",
                "y_label": "Value",
                "height": 520,
                "legend": False,
                "design": vi.design(mode="dark", style="scientific"),
            },
            native=STAGE_NATIVE,
            interactions={"selection": {"keys": ["stage"]}},
            frames={
                "data_ref": "stages",
                "time": "frame",
                "keys": ["stage"],
                "interval": 800,
                "loop": False,
                "autoplay": False,
            },
        ),
        {"stages": stage_frame()},
    )
    reading = vi.Lines(
        reading_frame(),
        "x",
        "z",
        title="Quiet forecast",
        x_label="x",
        y_label="z",
        legend=False,
        height=520,
        design=vi.design(mode="light", style="scientific"),
        y_formatter=vi.JS(READING_JS),
        native={
            "grid": {"left": 128, "right": 28, "bottom": 56, "top": 72, "containLabel": False},
            "yAxis": {"scale": True},
        },
    )
    spatial = vi.Points3D(
        spatial_frame(),
        "x",
        "y",
        "z",
        title="Supplied tetrahedron",
        legend=False,
        design=vi.design(mode="dark", style="scientific"),
        native={
            "grid3D": {
                "viewControl": {"distance": 180, "alpha": 32, "beta": 58},
                "environment": "#0f172a",
            },
            "xAxis3D": {"min": -0.2, "max": 1.2},
            "yAxis3D": {"min": -0.2, "max": 1.2},
            "zAxis3D": {"min": -0.15, "max": 1.05},
        },
    )
    return stages, reading, spatial


def page_html():
    charts = build_charts()
    titles = ("Supplied stages", "Quiet forecast", "Supplied tetrahedron")
    labels = (
        "Supplied stage totals from the Python package",
        "Supplied quiet forecast readings",
        "Supplied tetrahedron vertices",
    )
    records = []
    sections = []
    for index, (chart, title, label) in enumerate(zip(charts, titles, labels)):
        ident = "vi-python-%d" % index
        records.append({"id": ident, "value": chart_payload(chart)})
        sections.append(
            '<section class="panel" id="%s-panel"><h2>%s</h2>'
            '<div class="visualizationintelligence" id="%s" '
            'style="width:100%%;height:520px;min-width:0" role="img" aria-label="%s"></div></section>'
            % (ident, title, ident, label)
        )
    payload = dumps({"charts": records, "live": None}, host_trust=True)
    mount = (
        files("visualization_intelligence")
        .joinpath("assets/python-mount.js")
        .read_text(encoding="utf-8")
        .replace("</script", "<\\/script")
    )
    scripts = "\n".join(
        [
            "<script>%s</script>" % mount,
            '<script src="../../../htmlwidgets/lib/echarts-6.1.0/echarts.min.js"></script>',
            '<script src="../../../htmlwidgets/lib/echarts-gl-2.1.0/echarts-gl.min.js"></script>',
            '<script src="../../../htmlwidgets/lib/vi-live/vi-selection.js"></script>',
            '<script src="../../../htmlwidgets/lib/vi-live/vi-live.js"></script>',
            '<script src="../../../htmlwidgets/lib/vi-live/vi-player.js"></script>',
            '<script src="../../../htmlwidgets/visualizationintelligence.js"></script>',
        ]
    )
    return (
        "<!doctype html>\n<html lang=\"en\">\n<head>\n"
        "<meta charset=\"utf-8\">\n"
        "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n"
        "<title>VisualizationIntelligence Python package</title>\n"
        "<style>\n"
        "body{margin:0;background:#0f172a;color:#f1f5f9;font:13px/1.45 Georgia,serif}\n"
        "h1,h2,p{margin:0}h1{padding:20px 16px 0;font-size:22px}p.note{padding:8px 16px 0;max-width:70ch;color:#e2e8f0}\n"
        ".panel{padding:8px 16px 20px}h2{padding:12px 0;font-size:16px;font-weight:600}\n"
        "</style>\n"
        + scripts
        + "\n</head>\n<body>\n"
        "<h1>Python package</h1>\n"
        "<p class=\"note\">Polars supplies the stage frames and the tetrahedron. "
        "Pandas supplies the quiet-forecast readings. "
        "visualization_intelligence.Bars, Lines, and Points3D build the charts. "
        "This page loads the shared renderer and does not start R.</p>\n"
        + "\n".join(sections)
        + '\n<pre id="vi-probe"></pre>\n'
        '<script type="application/json" id="vi-python-data">'
        + payload
        + "</script>\n<script>\n"
        + PROBE
        + "\n</script>\n</body>\n</html>\n"
    )


PROBE = r"""
(function () {
  function luminance(el) {
    var canvas = el.querySelector("canvas");
    if (!canvas) return null;
    var ctx = canvas.getContext("2d");
    if (!ctx) return null;
    var band = Math.min(72, canvas.height);
    var pixels = ctx.getImageData(0, 0, canvas.width, band).data;
    var max = 0, rgb = [0, 0, 0];
    for (var i = 0; i < pixels.length; i += 4) {
      if (pixels[i + 3] < 200) continue;
      var y = 0.2126 * pixels[i] + 0.7152 * pixels[i + 1] + 0.0722 * pixels[i + 2];
      if (y > max) { max = y; rgb = [pixels[i], pixels[i + 1], pixels[i + 2]]; }
    }
    return { max: max, rgb: rgb, w: canvas.width, h: canvas.height };
  }
  function column(option, name) {
    var dataset = option && option.dataset;
    if (Array.isArray(dataset)) dataset = dataset[0];
    var source = dataset && dataset.source;
    if (!source) return [];
    if (Array.isArray(source)) {
      return source.map(function (row) { return row[name]; });
    }
    return source[name] || [];
  }
  setTimeout(function () {
    var report = { htmlwidgets: typeof window.HTMLWidgets !== "undefined", protocol: location.protocol };
    try {
      var VI = window.VisualizationIntelligence;
      var stage = document.getElementById("vi-python-0");
      var stageChart = VI.instance(stage).getChart();
      var stageOption = stageChart.getOption();
      report.stageValues = column(stageOption, "value");
      report.stageNames = column(stageOption, "stage");
      report.stageTheme = stage.getAttribute("data-vi-theme");
      report.background = stageOption.backgroundColor;
      var face = stageOption.textStyle;
      if (Array.isArray(face)) face = face[0];
      report.font = face && face.fontFamily;
      var keys = column(stageOption, ".vi_selection_key");
      var held = report.stageNames.indexOf("Held out sample");
      report.heldValue = report.stageValues[held];
      window.VISelection.select(stageChart, [keys[held]], true, true);
      report.selection = window.VISelection.read(stageChart).keys;
      var before = stageChart.getWidth();
      stage.style.width = "280px";
      VI.instance(stage).resize();
      report.widthBefore = before;
      report.widthAfter = VI.instance(stage).getChart().getWidth();
      stage.style.width = "100%";
      VI.instance(stage).resize();
      report.luminance = luminance(stage);
      report.player = window.VIPlayer.state(stage);
      VI.seek(stage, 2);
      var reserved = VI.instance(stage).getChart().getOption();
      report.reserveValues = column(reserved, "value");
      report.reserveLabel = window.VIPlayer.state(stage).label;
      var reading = VI.instance(document.getElementById("vi-python-1")).getChart().getOption();
      report.readingZ = column(reading, "z");
      report.zText = [
        VI.formatSupplied(0.01207444, { digits: 15, kind: "number", notation: "decimal" }),
        VI.formatSupplied(0.01207502, { digits: 15, kind: "number", notation: "decimal" })
      ];
      var spatial = VI.instance(document.getElementById("vi-python-2"));
      var spatialOption = spatial.getChart().getOption();
      var grid = spatialOption.grid3D;
      if (Array.isArray(grid)) grid = grid[0];
      report.distance = grid && grid.viewControl && grid.viewControl.distance;
      report.vertices = spatialOption.series[0].data;
      report.symbolSize = spatialOption.series[0].symbolSize;
      report.ok = report.stageValues.length === 6 && report.reserveValues.length === 6;
    } catch (error) {
      report.ok = false;
      report.error = String(error && error.stack || error);
    }
    var text = JSON.stringify(report);
    var slot = document.getElementById("vi-probe");
    if (slot) slot.textContent = text;
    window.__viProbe = text;
  }, 900);
})();
"""


def main():
    dest = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent / "package" / "index.html"
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(page_html(), encoding="utf-8", newline="\n")
    return dest


if __name__ == "__main__":
    print(main())
