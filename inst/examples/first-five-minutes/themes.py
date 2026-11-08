"""Run from any working directory: python themes.py NEW_OUTPUT."""
from pathlib import Path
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

for name in vi.designs().inspect():
    chart = vi.Bars(
        dt=sales,
        XVar="month",
        YVar="revenue",
        layers=[vi.layer(y="plan", name="Plan")],
        TitleParams=vi.TitleParams(text="A clearer view of performance"),
        y_label="Revenue",
        design=name,
        height=480,
    )
    chart.export(output / (name + ".html"))
    chart.save(output / (name + ".vi"))

registry = vi.designs().register(
    "research",
    extends="nocturne",
    colors=["#FFB454", "#67D4BF"],
    font_size=15,
)
chart = vi.Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    layers=[vi.layer(y="plan", axis=1)],
    TitleParams=vi.TitleParams(text="Research, your way"),
    design="research",
    registry=registry,
    native=vi.options(**{
        "series[1].lineStyle.width": 4,
        "yAxis[1].name": "Plan",
    }),
)
registry.export(output / "designs.json")
chart.save(output / "research.vi")
reopened = vi.open_chart(output / "research.vi")
reopened.customize(title="Research, reopened").export(output / "research.html")
assert reopened.data().equals(sales)
print(vi.option_keys("tooltip"))
