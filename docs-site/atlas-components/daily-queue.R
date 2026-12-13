library(PlotEngine)

d <- data.table::data.table(
    Orders = c(18, 21, 23, 24, 29, 32, 35, 37, 38, 42, 42, 45, 49, 53, 56, 61),
    Minutes = c(3, 4, 3, 5, 6, 5, 7, 8, 6, 6, 14, 9, 10, 9, 12, 13))

chart <- Points(
    d, x="Orders", y="Minutes",
    LegendParams=LegendParams(show=FALSE),
    SeriesParams=SeriesParams(symbolSize=13),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Lunch orders and average wait · 16 shifts"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-queue-r")