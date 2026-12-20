library(PlotEngine)
marks <- jsonlite::read_json("spread.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- lapply(marks$series, function(row) {
    SeriesParams(
        type="line",
        data=row$data,
        LineStyleParams=LineStyleParams(
            color=row$lineStyle$color,
            opacity=row$lineStyle$opacity,
            shadowBlur=0,
            shadowColor=row$lineStyle$shadowColor,
            width=row$lineStyle$width
        ),
        showSymbol=FALSE
    )
})

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(items=series)),
    width=510,
    height=445,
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
    GridParams=GridParams(containLabel=FALSE, height=445, left=0, top=0, width=510),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=510, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=445, min=0, show=FALSE)
)
Export(chart, "spread-r")