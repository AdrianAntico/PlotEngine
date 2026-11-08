"""Installed public API: python showcase.py NEW_OUTPUT_DIRECTORY."""
from pathlib import Path
import json
import sys
import polars as pl
import plotengine as vi

output = Path(sys.argv[1])
output.mkdir(parents=True, exist_ok=False)
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun"],
    "revenue": [42., 58., 51., 72., 68., 84.],
    "plan": [48., 54., 60., 66., 72., 78.],
})
# Illustrative prepared display values, not estimates or model output.
observations = pl.read_csv(Path(__file__).with_name("observations.csv"))
points = pl.DataFrame({
    "input": [1., 2., 3., 4., 5., 6.],
    "response": [42., 58., 51., 72., 68., 84.],
})
charts = {}

def performance(design):
    return vi.Bars(
        dt=sales,
        XVar="month",
        YVar="revenue",
        layers=[vi.layer(y="plan", name="Plan")],
        design=design,
        TitleParams=vi.TitleParams(text="Performance, in perspective"),
        y_label="Revenue",
        width=940,
        height=480,
    )

for name in vi.designs().inspect():
    charts[name] = performance(name)

# A built-in ECharts dark theme. Same supplied columns, series and dimensions.
charts["native"] = vi.Chart(
    option={
        "title": {"text": "Performance, in perspective"},
        "tooltip": {"trigger": "axis"},
        "legend": {"bottom": 12},
        "dataset": {"dimensions": sales.columns, "source": sales.to_dict(as_series=False)},
        "xAxis": {"type": "category"},
        "yAxis": {"type": "value", "name": "Revenue"},
        "series": [
            {"type": "bar", "name": "revenue", "encode": {"x": "month", "y": "revenue"}},
            {"type": "line", "name": "Plan", "encode": {"x": "month", "y": "plan"}},
        ],
    },
    controls={"theme": "dark"},
    width=940,
    height=480,
)

registry = vi.designs().register(
    name="research",
    extends="nocturne",
    colors=["#FFB454", "#67D4BF"],
    font_size=15,
)
# The inherited theme is reusable; this override affects one line only.
charts["inherited"] = vi.Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    layers=[vi.layer(y="plan", name="Plan")],
    TitleParams=vi.TitleParams(text="Performance, in perspective"),
    y_label="Revenue",
    design="research",
    registry=registry,
    width=940,
    height=480,
)
charts["targeted"] = charts["inherited"].customize(
    native=vi.options(**{
        "series[1].lineStyle.width": 6,
        "series[1].lineStyle.type": "dashed",
        "series[1].symbolSize": 10,
    }),
)
registry.export(output / "research.json")
restored_registry = vi.DesignRegistry.open(output / "research.json")
assert restored_registry.get("research") == registry.get("research")
reused = vi.Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    layers=[vi.layer(y="plan", name="Plan")],
    TitleParams=vi.TitleParams(text="Performance, in perspective"),
    y_label="Revenue",
    design="research",
    registry=restored_registry,
    width=940,
    height=480,
)
assert reused.option == charts["inherited"].option
assert "research" not in vi.designs().inspect()
assert charts["inherited"].option["dataset"] == charts["targeted"].option["dataset"]
assert charts["inherited"].option["series"][0] == charts["targeted"].option["series"][0]
assert charts["targeted"].option["series"][1]["lineStyle"]["width"] == 6

charts["default-bars"] = vi.Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    TitleParams=vi.TitleParams(text="Six values. Read them directly."),
    width=940,
    height=480,
)
charts["default-lines"] = vi.Lines(
    dt=observations,
    XVar="observation",
    YVar="load",
    TitleParams=vi.TitleParams(text="360 observations. Explore the detail."),
    width=940,
    height=480,
)
charts["default-areas"] = vi.Areas(
    dt=observations,
    XVar="observation",
    YVar="load",
    TitleParams=vi.TitleParams(text="A supplied profile, with breathing room."),
    width=940,
    height=480,
)
charts["default-scatter"] = vi.Points(
    dt=points,
    XVar="input",
    YVar="response",
    TitleParams=vi.TitleParams(text="Every point remains a supplied observation."),
    width=940,
    height=480,
)
charts["default-mixed"] = vi.Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    layers=[vi.layer(y="plan", name="Plan")],
    TitleParams=vi.TitleParams(text="Bars and a line, one shared scale."),
    width=940,
    height=480,
)
assert charts["default-bars"].option["series"][0]["label"]["show"] is True
assert not charts["default-bars"].option.get("dataZoom")
assert len(charts["default-lines"].option["dataZoom"]) == 2
assert charts["default-lines"].option["series"][0]["showSymbol"] is False
assert len(charts["default-mixed"].option["series"]) == 2

receipts = []
for name, chart in charts.items():
    chart.export(output / (name + ".html"))
    chart.save(output / (name + ".vi"))
    reopened = vi.open_chart(output / (name + ".vi"))
    assert reopened.option == chart.option
    receipts.append({"name": name, "option": chart.option})
(output / "RECEIPTS.json").write_text(json.dumps(receipts), encoding="utf-8")
print("Rendered recipes:", len(receipts))
