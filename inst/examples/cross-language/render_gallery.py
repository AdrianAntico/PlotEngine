"""Build the shared-renderer gallery page.

Polars supplies the stage table. Pandas supplies the quiet-forecast
readings. The page loads the vendored ECharts scripts and calls
VisualizationIntelligence.mount. It is a demonstration of that renderer,
not a Python package.
"""

import json
import math
import sys
from pathlib import Path

import pandas as pd
import polars as pl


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


def stage_frame():
    return pl.DataFrame({"stage": list(STAGES), "value": list(STAGE_VALUES)}).select(
        ["stage", "value"]
    )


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


def dump(value):
    return json.dumps(value, ensure_ascii=False, indent=2)


def page(stages, reading, spatial):
    payload = {
        "stages": stages.to_dicts(),
        "reading": reading.to_dict(orient="records"),
        "spatial": spatial.to_dicts(),
    }
    data = dump(payload)
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>VisualizationIntelligence shared renderer</title>
<style>
  body {{ margin: 0; background: #0f172a; color: #f1f5f9; font-family: Georgia, serif; }}
  h1 {{ font-size: 22px; margin: 16px 16px 0; }}
  p.note {{ margin: 6px 16px 12px; color: #e2e8f0; max-width: 70rem; }}
  .wrap {{ display: grid; grid-template-columns: 1fr; gap: 16px; padding: 0 16px 24px; }}
  @media (min-width: 960px) {{ .wrap {{ grid-template-columns: 1fr 1fr; }} #spatial-panel {{ grid-column: 1 / -1; }} }}
  .panel {{ min-width: 0; }}
  .chart {{ width: 100%; height: 520px; }}
  #spatial {{ height: 520px; }}
  #vi-probe {{ position: absolute; left: -9999px; }}
</style>
</head>
<body>
<h1>Shared renderer</h1>
<p class="note">Polars supplies the stage totals. Pandas supplies the quiet-forecast readings. The spatial view is a supplied tetrahedron. This page loads the vendored renderer and does not start R.</p>
<div class="wrap">
  <div class="panel" id="stages-panel"><div id="stages" class="chart" role="img" aria-label="Supplied stage totals"></div></div>
  <div class="panel" id="reading-panel"><div id="reading" class="chart" role="img" aria-label="Supplied quiet forecast readings"></div></div>
  <div class="panel" id="spatial-panel"><div id="spatial" class="chart" role="img" aria-label="Supplied tetrahedron"></div></div>
</div>
<div id="motion" style="width:320px;height:240px;position:absolute;left:-9999px;top:0"></div>
<pre id="vi-probe"></pre>
<script src="../../htmlwidgets/lib/echarts-6.1.0/echarts.min.js"></script>
<script src="../../htmlwidgets/lib/echarts-gl-2.1.0/echarts-gl.min.js"></script>
<script src="../../htmlwidgets/lib/vi-live/vi-selection.js"></script>
<script src="../../htmlwidgets/lib/vi-live/vi-live.js"></script>
<script src="../../htmlwidgets/lib/vi-live/vi-player.js"></script>
<script src="../../htmlwidgets/visualizationintelligence.js"></script>
<script>
(function () {{
  var supplied = {data};
  function reportFailure(error) {{
    var text = JSON.stringify({{ ok: false, error: String(error && error.stack || error) }});
    var slot = document.getElementById("vi-probe");
    if (slot) slot.textContent = text;
    window.__viProbe = text;
  }}
  try {{
  var VI = window.VisualizationIntelligence;
  function barOption(title) {{
    return {{
      title: {{ text: title, subtext: "Supplied stage totals" }},
      tooltip: {{}},
      grid: {{}},
      xAxis: {{ type: "category", data: supplied.stages.map(function (row) {{ return row.stage; }}) }},
      yAxis: {{ type: "value", name: "Value", nameLocation: "middle", nameGap: 56 }},
      series: [{{
        type: "bar",
        name: "Value",
        selectedMode: "single",
        data: supplied.stages.map(function (row) {{
          return {{ value: row.value, name: row.stage, viKey: row.stage }};
        }})
      }}]
    }};
  }}
  function readingOption() {{
    return {{
      title: {{ text: "Quiet forecast", subtext: "Supplied readings" }},
      tooltip: {{
        valueFormatter: function (value) {{
          return VI.formatSupplied(value, {{ digits: 15, kind: "number", notation: "decimal" }});
        }}
      }},
      grid: {{}},
      xAxis: {{ type: "value", name: "x" }},
      yAxis: {{
        type: "value",
        name: "z",
        scale: true,
        axisLabel: {{
          formatter: function (value) {{
            return VI.formatSupplied(value, {{ digits: 15, kind: "number", notation: "decimal" }});
          }}
        }}
      }},
      series: [{{
        type: "line",
        name: "z",
        showSymbol: true,
        data: supplied.reading.map(function (row) {{ return [row.x, row.z]; }})
      }}]
    }};
  }}
  function spatialOption() {{
    return {{
      title: {{ text: "Supplied tetrahedron" }},
      tooltip: {{}},
      grid3D: {{
        viewControl: {{ distance: 180, alpha: 32, beta: 58 }},
        environment: "#0f172a"
      }},
      xAxis3D: {{ type: "value", name: "x", min: -0.2, max: 1.2 }},
      yAxis3D: {{ type: "value", name: "y", min: -0.2, max: 1.2 }},
      zAxis3D: {{ type: "value", name: "z", min: -0.15, max: 1.05 }},
      series: [{{
        type: "scatter3D",
        name: "Vertex",
        symbolSize: 18,
        data: supplied.spatial.map(function (row) {{
          return {{ value: [row.x, row.y, row.z], name: row.id, id: row.id }};
        }})
      }}]
    }};
  }}
  var stageSpec = {{
    mode: "dark",
    style: "scientific",
    spacing: "normal",
    labels: "auto",
    native: {{
      grid: {{ left: 84, right: 24, bottom: 108 }},
      xAxis: {{ axisLabel: {{ interval: 0, rotate: 40, hideOverlap: false }} }},
      yAxis: {{ nameLocation: "middle", nameGap: 56 }}
    }}
  }};
  var readingSpec = {{ mode: "light", style: "scientific", spacing: "normal", labels: "auto" }};
  var spatialSpec = {{ mode: "dark", style: "scientific", spacing: "roomy", labels: "auto" }};
  var stageDesign = VI.designPatch(barOption("Baseline"), stageSpec);
  var reserveDesign = VI.designPatch(barOption("Reserve case"), stageSpec);
  var readingDesign = VI.designPatch(readingOption(), readingSpec);
  var spatialDesign = VI.designPatch(spatialOption(), spatialSpec);
  VI.mount(document.getElementById("stages"), stageDesign);
  VI.mount(document.getElementById("reading"), readingDesign);
  VI.mount(document.getElementById("spatial"), spatialDesign);
  var playerSpec = {{
    id: "stage-scenarios",
    group: "stage-scenarios",
    index: 1,
    keys: ["baseline", "reserve"],
    labels: ["Baseline", "Reserve case"],
    show_controls: true,
    autoplay: false,
    loop: false,
    interval: 800,
    navigation: {{
      scenarios: ["baseline", "reserve"],
      scenario_labels: ["Baseline", "Reserve case"],
      scenario_names: [],
      scenario_keys: ["baseline", "reserve"],
      time_labels: ["t1", "t1"],
      time_keys: ["t1", "t1"],
      time_name: "time",
      positions: [[1], [2]],
      order: "scenario"
    }},
    frames: [
      {{ key: "baseline", label: "Baseline", widget: stageDesign }},
      {{ key: "reserve", label: "Reserve case", widget: reserveDesign }}
    ]
  }};
  window.VIPlayer.attach(document.getElementById("stages"), playerSpec, stageDesign, {{
    update: function (updates) {{
      updates.forEach(function (update) {{
        var el = document.getElementById(update.id);
        VI.instance(el).renderValue({{ option: update.option, controls: update.controls || {{}} }});
      }});
    }},
    emit: function () {{}},
    state: function (el) {{ return {{ batch: {{ applied: [el.id], status: "applied" }} }}; }}
  }});

  function valuesOf(option) {{
    var series = option.series && option.series[0];
    if (!series || !series.data) return [];
    return series.data.map(function (item) {{
      if (item && typeof item === "object" && !Array.isArray(item)) {{
        if (Array.isArray(item.value)) return item.value;
        return item.value;
      }}
      return item;
    }});
  }}
  function titleOf(option) {{
    var title = option && option.title;
    if (Array.isArray(title)) title = title[0];
    return title && title.text;
  }}
  function luminance(el) {{
    var canvas = el.querySelector("canvas");
    if (!canvas) return null;
    var ctx = canvas.getContext("2d");
    if (!ctx) return null;
    var band = Math.min(72, canvas.height);
    var pixels = ctx.getImageData(0, 0, canvas.width, band).data;
    var max = 0, rgb = [0, 0, 0];
    for (var i = 0; i < pixels.length; i += 4) {{
      if (pixels[i + 3] < 200) continue;
      var y = 0.2126 * pixels[i] + 0.7152 * pixels[i + 1] + 0.0722 * pixels[i + 2];
      if (y > max) {{ max = y; rgb = [pixels[i], pixels[i + 1], pixels[i + 2]]; }}
    }}
    return {{ max: max, rgb: rgb }};
  }}
  function finish() {{
    var report = {{ htmlwidgets: typeof window.HTMLWidgets !== "undefined", protocol: location.protocol }};
    try {{
      var stages = document.getElementById("stages");
      var stageChart = VI.instance(stages).getChart();
      var stageOption = stageChart.getOption();
      report.stageValues = valuesOf(stageOption);
      report.stageTitle = titleOf(stageOption);
      report.stageTheme = stages.getAttribute("data-vi-theme");
      report.background = stageDesign.option.backgroundColor;
      report.font = stageDesign.option.textStyle.fontFamily;
      window.VISelection.select(stageChart, ["Held out sample"], true, true);
      report.selection = window.VISelection.read(stageChart).keys;
      var before = stageChart.getWidth();
      stages.style.width = "280px";
      VI.instance(stages).resize();
      report.widthBefore = before;
      report.widthAfter = VI.instance(stages).getChart().getWidth();
      stages.style.width = "100%";
      VI.instance(stages).resize();
      report.luminance = luminance(stages);
      window.VIPlayer.seek(stages, 2);
      var reserved = VI.instance(stages).getChart().getOption();
      report.reserveTitle = titleOf(reserved);
      report.reserveValues = valuesOf(reserved);
      report.player = window.VIPlayer.state(stages);
      var readingChart = VI.instance(document.getElementById("reading")).getChart();
      var readingData = valuesOf(readingChart.getOption());
      report.readingEnds = [readingData[0], readingData[readingData.length - 1]];
      report.zText = [
        VI.formatSupplied(0.01207444, {{ digits: 15, kind: "number", notation: "decimal" }}),
        VI.formatSupplied(0.01207502, {{ digits: 15, kind: "number", notation: "decimal" }})
      ];
      report.money = [
        VI.formatSupplied(10.45058, {{ kind: "currency", unit: "usd", fraction: 6, digits: 6 }}),
        VI.formatSupplied(5.573526, {{ kind: "currency", unit: "usd", fraction: 6, digits: 6 }}),
        VI.formatSupplied(12, {{ kind: "currency", unit: "usd", fraction: 6, digits: 6 }})
      ];
      var spatial = VI.instance(document.getElementById("spatial"));
      var spatialOption = spatial.getChart().getOption();
      var grid = spatialOption.grid3D;
      if (Array.isArray(grid)) grid = grid[0];
      report.distance = grid && grid.viewControl && grid.viewControl.distance;
      report.suppliedDistance = spatial.getSuppliedOption().grid3D.viewControl.distance;
      report.vertices = valuesOf(spatialOption);
      var motionEl = document.getElementById("motion");
      var from = {{
        viVisualMotion: "matched-vertices",
        grid3D: {{}},
        xAxis3D: {{ type: "value" }},
        yAxis3D: {{ type: "value" }},
        zAxis3D: {{ type: "value" }},
        series: [{{ id: "motion", type: "scatter3D", data: [{{ id: "p", value: [0, 0, 0] }}, {{ id: "q", value: [1, 0, 0] }}] }}]
      }};
      var to = JSON.parse(JSON.stringify(from));
      to.series[0].data[1].value = [1, 1, 0];
      var motion = VI.mount(motionEl, {{ option: from, controls: {{ renderer: "canvas", theme: "vi-dark", update: "reset" }} }});
      motion.renderValue({{ option: to, controls: {{ renderer: "canvas", theme: "vi-dark", update: "reset" }} }});
      report.motionPhase = motionEl.__viMotionPhase;
      report.reducedMotion = !!(window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches);
      report.ok = true;
    }} catch (error) {{
      report.ok = false;
      report.error = String(error && error.stack || error);
    }}
    var text = JSON.stringify(report);
    document.getElementById("vi-probe").textContent = text;
    window.__viProbe = report;
  }}
  window.setTimeout(finish, 700);
  }} catch (error) {{
    reportFailure(error);
  }}
}})();
</script>
</body>
</html>
"""


def main():
    destination = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else Path(__file__).with_name("index.html")
    )
    html = page(stage_frame(), reading_frame(), spatial_frame())
    destination.write_text(html, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
