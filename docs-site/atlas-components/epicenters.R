library(PlotEngine)
marks <- jsonlite::read_json("epicenters.json", simplifyVector = FALSE)

chart <- NativeChart(
    SeriesParams=SeriesParams(
        ComponentsParams=ComponentsParams(
            SeriesParams(
                type="scatter",
                data=marks$series1,
                ItemStyleParams=ItemStyleParams(
                    color="#64e5ff",
                    opacity=0.84,
                    shadowBlur=8,
                    shadowColor="#64e5ff"
                )
            ),
            SeriesParams(
                type="scatter",
                data=marks$series2,
                ItemStyleParams=ItemStyleParams(
                    color="#a07aff",
                    opacity=0.84,
                    shadowBlur=8,
                    shadowColor="#a07aff"
                )
            ),
            SeriesParams(
                type="scatter",
                data=marks$series3,
                ItemStyleParams=ItemStyleParams(
                    color="#ff5889",
                    opacity=0.84,
                    shadowBlur=8,
                    shadowColor="#ff5889"
                )
            )
        )
    ),
    width="100%",
    height=470,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GridParams=GridParams(bottom=15, left=25, right=25, top=77),
    LegendParams=LegendParams(show=FALSE),
    TitleParams=TitleParams(
        text="The Pacific Ring of Fire",
        itemGap=3,
        left=16,
        subtext="2,031 earthquakes worldwide  /  Magnitude 5 and above  /  Nov 2025 \u2013 Oct 2026",
        SubtextStyleParams=SubtextStyleParams(color="#b2c9ef", fontFamily="Arial", fontSize=15),
        TextStyleParams=TextStyleParams(color="#f0f7ff", fontFamily="Arial", fontSize=23),
        top=12
    ),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=360, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", max=80, min=-75, show=FALSE)
)
Export(chart, "epicenters-r")