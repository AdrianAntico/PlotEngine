library(PlotEngine)
marks <- jsonlite::read_json("flight.json", simplifyVector = FALSE)

labels <- marks$graphic

chart <- NativeChart(
    SeriesParams=SeriesParams(
        ComponentsParams=ComponentsParams(
            SeriesParams(
                type="scatter",
                data=marks$series1,
                symbol="rect",
                symbolSize=list(12, 18)
            ),
            SeriesParams(
                type="scatter",
                data=marks$series2,
                symbol="rect",
                symbolSize=list(12, 18)
            ),
            SeriesParams(
                type="scatter",
                data=marks$series3,
                symbol="rect",
                symbolSize=list(12, 18)
            ),
            SeriesParams(
                type="scatter",
                data=marks$series4,
                symbol="rect",
                symbolSize=list(12, 18)
            )
        )
    ),
    width=1040,
    height=512,
    theme="nocturne",
    animation=FALSE,
    backgroundColor="#071127",
    GraphicParams=GraphicParams(
        type="text",
        x=labels$x,
        y=labels$y,
        silent=TRUE,
        StyleParams=StyleParams(
            text=labels$text,
            align=labels$align,
            fill=labels$fill,
            font=labels$font,
            verticalAlign="top"
        ),
        z=100
    ),
    GridParams=GridParams(containLabel=FALSE, height=512, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=1040, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=512, min=0, show=FALSE)
)
Export(chart, "flight-r")