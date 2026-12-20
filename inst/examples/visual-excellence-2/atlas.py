"""Areas and heatmaps on the current public API.

The CSVs are illustrative display fixtures. Missing alpha at step 47 stays
missing. Stacked charts use only the complete beta and gamma columns. The
compact card's 100, 98.44 and -1.56% figures are supplied, not calculated.
"""
from pathlib import Path
import sys
import polars as pl
import plotengine as pe

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
d = pl.read_csv(HERE / "area.csv")
m = pl.read_csv(HERE / "heatmap.csv")
if d["alpha"].null_count() != 1 or m["intensity"].null_count() != 2:
    raise SystemExit("supplied gaps were not read")

charts = {
    "area-gradient": pe.Areas(
        data=d,
        x="step",
        y="alpha",
        theme="nocturne",
        TitleParams=pe.TitleParams(text="A luminous supplied signal"),
        YAxisParams=pe.YAxisParams(name="Supplied display units"),
        AreaStyleParams=pe.AreaStyleParams(
            opacity=0.9,
            ColorParams=pe.ColorParams(
                type="linear", x=0, y=0, x2=0, y2=1,
                ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(
                    pe.ColorStopsParams(offset=0, color="#7DD3FC"),
                    pe.ColorStopsParams(offset=1, color="#0B1B2B"),
                )),
            ),
        ),
    ),
    "area-overlap": pe.Areas(
        data=d,
        x="step",
        y=["alpha", "beta", "gamma"],
        theme="aurora",
        TitleParams=pe.TitleParams(text="Three supplied signals"),
        AreaStyleParams=pe.AreaStyleParams(opacity=0.55),
        LegendParams=pe.LegendParams(show=True),
    ),
    "area-stack": pe.Areas(
        data=d,
        x="step",
        y=["beta", "gamma"],
        stacked=True,
        theme="copper",
        TitleParams=pe.TitleParams(text="Supplied composition"),
        AreaStyleParams=pe.AreaStyleParams(opacity=0.8),
        LegendParams=pe.LegendParams(show=True),
    ),
    "area-share": pe.Areas(
        data=d,
        x="step",
        y=["share_a", "share_b", "share_c"],
        stacked=True,
        theme="editorial",
        TitleParams=pe.TitleParams(text="Supplied composition (%)"),
        YAxisParams=pe.YAxisParams(name="Supplied share", min=0, max=100),
        AreaStyleParams=pe.AreaStyleParams(opacity=0.85),
        LegendParams=pe.LegendParams(show=True, top=56, left="center"),
        GridParams=pe.GridParams(top=108, bottom=48),
        DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(show=False)),
    ),
    "area-signed": pe.Areas(
        data=d,
        x="step",
        y="net",
        theme="studio",
        TitleParams=pe.TitleParams(text="Values on both sides of zero"),
        MarkLineParams=pe.MarkLineParams(
            silent=True,
            symbol="none",
            DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.DataParams(yAxis=0, name="Zero"))),
            LineStyleParams=pe.LineStyleParams(type="dashed", color="#7D8794", width=1),
            LabelParams=pe.LabelParams(show=False),
        ),
    ),
    "area-mixed": pe.Areas(
        data=d,
        x="step",
        y="alpha",
        theme="nocturne",
        TitleParams=pe.TitleParams(text="A supplied reference, not a forecast"),
        layers=[
            pe.LineLayer(
                "reference",
                name="Supplied reference",
                LineStyleParams=pe.LineStyleParams(type="dashed", color="#FFB454"),
            )
        ],
    ),
}
for name, theme in (
    ("heat-intensity", "nocturne"),
    ("heat-editorial", "editorial"),
    ("heat-copper", "copper"),
):
    charts[name] = pe.Heatmap(
        data=m,
        x="period",
        y="feature",
        value="intensity",
        domain=(-1, 1),
        theme=theme,
        height=540,
        TitleParams=pe.TitleParams(text="Supplied temporal matrix"),
        LegendParams=pe.LegendParams(show=False),
    )
charts["heat-diverging"] = pe.Heatmap(
    data=m,
    x="period",
    y="feature",
    value="intensity",
    domain=(-1, 1),
    theme="nocturne",
    height=540,
    TitleParams=pe.TitleParams(text="Signed supplied values"),
    VisualMapParams=pe.VisualMapParams(
        min=-1,
        max=1,
        orient="horizontal",
        left="center",
        bottom=8,
        InRangeParams=pe.InRangeParams(color=["#3182bd", "#F8FAFC", "#ef6a55"]),
    ),
    ItemStyleParams=pe.ItemStyleParams(borderWidth=1, borderColor="#18283D"),
    LabelParams=pe.LabelParams(show=False),
    LegendParams=pe.LegendParams(show=False),
)
charts["heat-order"] = pe.Heatmap(
    data=m.sort("feature", descending=True),
    x="period",
    y="feature",
    value="intensity",
    domain=(-1, 1),
    theme="aurora",
    height=540,
    TitleParams=pe.TitleParams(text="Explicit supplied row order"),
    LabelParams=pe.LabelParams(show=False),
    LegendParams=pe.LegendParams(show=False),
)
charts["heat-annotated"] = pe.Heatmap(
    data=m.filter(pl.col("period").is_in(["Jan", "Feb", "Mar", "Apr"])),
    x="period",
    y="feature",
    value="intensity",
    domain=(-1, 1),
    theme="editorial",
    height=540,
    TitleParams=pe.TitleParams(text="Readable supplied cell values"),
    VisualMapParams=pe.VisualMapParams(
        min=-1,
        max=1,
        orient="horizontal",
        left="center",
        bottom=8,
        InRangeParams=pe.InRangeParams(color=["#3182bd", "#F8FAFC", "#ef6a55"]),
    ),
    LabelParams=pe.LabelParams(show=True),
    LegendParams=pe.LegendParams(show=False),
)
card = pl.DataFrame({
    "step": list(range(12)),
    "value": [100.0, 100.4, 100.1, 99.8, 100.2, 99.9, 99.6, 99.8, 99.2, 99.0, 98.7, 98.44],
})
charts["area-compact-card"] = pe.Areas(
    data=card,
    x="step",
    y="value",
    theme="nocturne",
    height=250,
    color="#E65C70",
    backgroundColor="#191D22",
    TitleParams=pe.TitleParams(text="Illustrative asset", subtext="98.44 • supplied display value"),
    SeriesParams=pe.SeriesParams(showSymbol=False),
    AreaStyleParams=pe.AreaStyleParams(opacity=0.35),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    DataZoomParams=pe.DataZoomParams(),
    XAxisParams=pe.XAxisParams(show=False, SplitLineParams=pe.SplitLineParams(show=False)),
    YAxisParams=pe.YAxisParams(show=False, min=97, max=102, SplitLineParams=pe.SplitLineParams(show=False)),
    GridParams=pe.GridParams(top=90, bottom=18, left=16, right=16),
    MarkLineParams=pe.MarkLineParams(
        silent=True,
        symbol="none",
        DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.DataParams(yAxis=100, name=None))),
        LineStyleParams=pe.LineStyleParams(type="dashed", color="#7D8794", width=1),
        LabelParams=pe.LabelParams(show=False),
    ),
    GraphicParams=pe.GraphicParams(
        type="text",
        right=22,
        top=22,
        StyleParams=pe.StyleParams(text="\u22121.56%", fill="#E65C70", font="600 18px sans-serif"),
    ),
)

share = charts["area-share"].option["yAxis"]
share = share[0] if isinstance(share, list) else share
if share["min"] != 0 or share["max"] != 100:
    raise SystemExit("share axis lost the supplied 0-100 frame")
if [series.get("stack") for series in charts["area-stack"].option["series"]] != ["supplied", "supplied"]:
    raise SystemExit("stack id was not applied to both complete components")
if charts["area-signed"].option["series"][0]["markLine"]["data"] != [{"name": "Zero", "yAxis": 0}]:
    raise SystemExit("zero guide moved")
if charts["area-mixed"].option["series"][1]["name"] != "Supplied reference":
    raise SystemExit("reference layer was not kept")
if charts["area-compact-card"].data()["value"][-1] != 98.44:
    raise SystemExit("compact card changed the supplied last value")
scale = charts["heat-diverging"].option["visualMap"]
scale = scale[0] if isinstance(scale, list) else scale
if scale["min"] != -1 or scale["max"] != 1:
    raise SystemExit("heatmap domain was not kept")
gap = charts["area-gradient"].data().filter(pl.col("step") == 47)
if gap.height != 1 or gap["alpha"].null_count() != 1:
    raise SystemExit("the step-47 gap was filled or reordered")

for name, chart in charts.items():
    pe.Export(chart, OUT / name, overwrite=True)
    archive = OUT / f"{name}.vi"
    pe.Save(chart, archive, overwrite=True)
    opened = pe.Open(archive)
    if opened.option != chart.option or not opened.data().equals(chart.data()):
        raise SystemExit("save/open changed " + name)
print("Public charts", len(charts), "save/open exact; fixtures not measured or estimated")
