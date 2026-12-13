library(PlotEngine)

d <- data.table::data.table(
    Week = c(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12),
    Tickets = c(34, 42, 38, 55, 71, 89, 80, 58, 49, 39, 35, 28))

chart <- NativeChart(
    XAxisParams=XAxisParams(name="Week", nameLocation="middle", nameGap=32, type="value"),
    YAxisParams=YAxisParams(name="Tickets", type="value"),
    SeriesParams=SeriesParams(
        type="line",
        name="Tickets",
        data=Map(c, d$Week, d$Tickets),
        ItemStyleParams=ItemStyleParams(color="#55e6cc"),
        LineStyleParams=LineStyleParams(width=3),
        AreaStyleParams=AreaStyleParams(opacity=0.28)),
    LegendParams=LegendParams(show=FALSE),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Support backlog · open tickets at Friday close"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-work-native-r")