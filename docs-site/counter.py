"""Counter takings from the README. Run python docs-site/counter.py from a checkout."""

import plotengine as pe
import polars as pl

sales = pl.DataFrame(
    {
        "month": "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(),
        "prior": [36, 48, 54, 63, 59, 52, 46, 43, 47, 62, 68, 58],
        "current": [42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70],
    }
)


def comparison(frame):
    data = frame.with_columns(change=pl.col("current") - pl.col("prior"))
    total = data["current"].sum()
    prior = data["prior"].sum()
    lead = data["change"].sum()
    # This example describes the supplied twelve-month illustration.
    best = data.sort("change", descending=True, maintain_order=True).head(2)
    months = " and ".join(best["month"])
    cyan, violet, coral, mint = "#54e7ff", "#bc9aff", "#ff708f", "#55f4bf"
    group = pe.ComponentsParams

    def text(size, color):
        return pe.TextStyleParams(
            fontSize=size, color=color, fontWeight="bold", textShadowBlur=0
        )

    def heading(title, subtitle, top, left="5%", size=28, color="#f2f7ff"):
        return pe.TitleParams(
            text=title,
            subtext=subtitle,
            left=left,
            top=top,
            itemGap=9,
            TextStyleParams=text(size, color),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=16, color="#bdcee8"),
        )

    def months_axis():
        return pe.XAxisParams(
            type="category",
            data=data["month"].to_list(),
            AxisTickParams=pe.AxisTickParams(show=False),
            AxisLineParams=pe.AxisLineParams(show=False),
            AxisLabelParams=pe.AxisLabelParams(
                margin=13, fontSize=15, fontWeight="bold", color="#c8dbf6"
            ),
        )

    def line(field, title, color):
        return pe.SeriesParams(
            type="line",
            name=title,
            data=data[field].to_list(),
            symbol="circle",
            symbolSize=9,
            smooth=0.28,
            ItemStyleParams=pe.ItemStyleParams(
                color=color, borderWidth=2, borderColor="#081327"
            ),
            LineStyleParams=pe.LineStyleParams(
                color=color, width=3.5, shadowBlur=9, shadowColor=color + "62"
            ),
            AreaStyleParams=pe.AreaStyleParams(color=color, opacity=0.04),
        )

    bars = [
        dict(
            value=v,
            itemStyle=dict(
                color=mint if v >= 0 else coral,
                borderRadius=[5, 5, 0, 0] if v >= 0 else [0, 0, 5, 5],
            ),
            label=dict(
                position="top" if v >= 0 else "bottom",
                formatter=f"{v:+d}",
                color=mint if v >= 0 else coral,
            ),
        )
        for v in data["change"]
    ]
    return pe.NativeChart(
        height=590,
        backgroundColor="#061328",
        animation=False,
        TitleParams=group(
            heading(
                "Counter takings",
                f"{months} added {best['change'].sum()} of the {lead} extra units",
                12,
            ),
            heading(
                f"{total:,} vs {prior:,}",
                f"{lead:+d} for the year   /   {lead / prior:+.1%}",
                12,
                "64%",
                27,
                mint,
            ),
            heading(
                "Monthly change  /  units above or below last year",
                "",
                544,
                size=16,
                color="#b7cde8",
            ),
        ),
        LegendParams=pe.LegendParams(
            top=90,
            left="5%",
            data=["This year", "Last year"],
            TextStyleParams=pe.TextStyleParams(
                color="#ecf6ff", fontSize=16, fontWeight="bold"
            ),
        ),
        ToolboxParams=pe.ToolboxParams(show=False),
        TooltipParams=pe.TooltipParams(trigger="axis"),
        GridParams=pe.GridParams(
            top=133, height=394, left="7%", right="4%", containLabel=False
        ),
        XAxisParams=months_axis(),
        YAxisParams=pe.YAxisParams(
            type="value",
            min=-40,
            max=80,
            interval=20,
            AxisLabelParams=pe.AxisLabelParams(fontSize=14, color="#adc5e6"),
            SplitLineParams=pe.SplitLineParams(
                LineStyleParams=pe.LineStyleParams(color="#263b59")
            ),
        ),
        SeriesParams=group(
            line("current", "This year", cyan),
            line("prior", "Last year", violet),
            pe.SeriesParams(
                type="bar",
                name="Change",
                data=bars,
                barWidth="57%",
                LabelParams=pe.LabelParams(show=True, fontSize=16, fontWeight="bold"),
            ),
        ),
    )


if __name__ == "__main__":
    pe.Export(comparison(sales), "counter-comparison")
