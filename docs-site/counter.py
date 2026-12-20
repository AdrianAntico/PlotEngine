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
        TitleParams=pe.TitleParams(ComponentsParams=pe.ComponentsParams(
            pe.TitleParams(
                text="Counter takings",
                subtext=f"{months} added {best['change'].sum()} of the {lead} extra units",
                left="5%",
                top=12,
                itemGap=9,
                TextStyleParams=pe.TextStyleParams(
                    fontSize=28, color="#f2f7ff", fontWeight="bold", textShadowBlur=0
                ),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=16, color="#bdcee8"),
            ),
            pe.TitleParams(
                text=f"{prior:,} → {total:,}",
                subtext=f"{lead:+d} for the year   /   {lead / prior:+.1%}",
                left="64%",
                top=12,
                itemGap=9,
                TextStyleParams=pe.TextStyleParams(
                    fontSize=27, color=mint, fontWeight="bold", textShadowBlur=0
                ),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=16, color="#bdcee8"),
            ),
            pe.TitleParams(
                text="Monthly change  /  units above or below last year",
                subtext="",
                left="5%",
                top=544,
                itemGap=9,
                TextStyleParams=pe.TextStyleParams(
                    fontSize=16, color="#b7cde8", fontWeight="bold", textShadowBlur=0
                ),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=16, color="#bdcee8"),
            ),
        )),
        LegendParams=pe.LegendParams(
            top=90,
            left="5%",
            data=["This year", "Last year"],
            TextStyleParams=pe.TextStyleParams(color="#ecf6ff", fontSize=16, fontWeight="bold"),
        ),
        ToolboxParams=pe.ToolboxParams(show=False),
        TooltipParams=pe.TooltipParams(trigger="axis"),
        GridParams=pe.GridParams(top=133, height=394, left="7%", right="4%", containLabel=False),
        XAxisParams=pe.XAxisParams(
            type="category",
            data=data["month"].to_list(),
            AxisTickParams=pe.AxisTickParams(show=False),
            AxisLineParams=pe.AxisLineParams(show=False),
            AxisLabelParams=pe.AxisLabelParams(
                margin=13, fontSize=15, fontWeight="bold", color="#c8dbf6"
            ),
        ),
        YAxisParams=pe.YAxisParams(
            type="value",
            min=-40,
            max=80,
            interval=20,
            AxisLabelParams=pe.AxisLabelParams(fontSize=14, color="#adc5e6"),
            SplitLineParams=pe.SplitLineParams(LineStyleParams=pe.LineStyleParams(color="#263b59")),
        ),
        SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
            pe.SeriesParams(
                type="line",
                name="This year",
                data=data["current"].to_list(),
                symbol="circle",
                symbolSize=9,
                smooth=0.28,
                ItemStyleParams=pe.ItemStyleParams(
                    color=cyan, borderWidth=2, borderColor="#081327"
                ),
                LineStyleParams=pe.LineStyleParams(
                    color=cyan, width=3.5, shadowBlur=9, shadowColor=cyan + "62"
                ),
                AreaStyleParams=pe.AreaStyleParams(color=cyan, opacity=0.04),
            ),
            pe.SeriesParams(
                type="line",
                name="Last year",
                data=data["prior"].to_list(),
                symbol="circle",
                symbolSize=9,
                smooth=0.28,
                ItemStyleParams=pe.ItemStyleParams(
                    color=violet, borderWidth=2, borderColor="#081327"
                ),
                LineStyleParams=pe.LineStyleParams(
                    color=violet, width=3.5, shadowBlur=9, shadowColor=violet + "62"
                ),
                AreaStyleParams=pe.AreaStyleParams(color=violet, opacity=0.04),
            ),
            pe.SeriesParams(
                type="bar",
                name="Change",
                data=bars,
                barWidth="57%",
                LabelParams=pe.LabelParams(show=True, fontSize=16, fontWeight="bold"),
            ),
        )),
    )


if __name__ == "__main__":
    pe.Export(comparison(sales), "counter-comparison")
