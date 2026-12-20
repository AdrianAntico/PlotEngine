library(PlotEngine)
marks <- jsonlite::read_json("income.json", simplifyVector = FALSE)

labels <- marks$graphic

series <- lapply(marks$series, function(row) {
    if (row$type == "line") return(SeriesParams(
        type="line",
        data=row$data,
        LineStyleParams=LineStyleParams(
            color=row$lineStyle$color,
            opacity=1,
            shadowBlur=0,
            shadowColor=row$lineStyle$shadowColor,
            width=1
        ),
        showSymbol=FALSE
    ))
    SeriesParams(
        type="scatter",
        data=row$data,
        ItemStyleParams=ItemStyleParams(
            color=row$itemStyle$color,
            opacity=0.67,
            shadowBlur=4,
            shadowColor=row$itemStyle$shadowColor
        ),
        symbolSize=row$symbolSize
    )
})

chart <- NativeChart(
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(items=series)),
    width=1040,
    height=536,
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
    GridParams=GridParams(containLabel=FALSE, height=536, left=0, top=0, width=1040),
    LegendParams=LegendParams(show=FALSE),
    ToolboxParams=ToolboxParams(show=FALSE),
    XAxisParams=XAxisParams(type="value", max=1040, min=0, show=FALSE),
    YAxisParams=YAxisParams(type="value", inverse=TRUE, max=536, min=0, show=FALSE)
)
Export(chart, "income-r")