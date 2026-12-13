library(PlotEngine)

d <- data.table::data.table(
    Orders = c(18, 21, 23, 24, 29, 32, 35, 37, 38, 42, 42, 45, 49, 53, 56, 61),
    Minutes = c(3, 4, 3, 5, 6, 5, 7, 8, 6, 6, 14, 9, 10, 9, 12, 13))

chart <- NativeChart(
    XAxisParams=XAxisParams(name="Orders", nameLocation="middle", nameGap=32, type="value"),
    YAxisParams=YAxisParams(name="Minutes", type="value"),
    SeriesParams=SeriesParams(
        type="scatter",
        name="Minutes",
        data=Map(c, d$Orders, d$Minutes),
        ItemStyleParams=ItemStyleParams(color="#55e6cc"),
        symbolSize=16),
    LegendParams=LegendParams(show=FALSE),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Lunch orders and average wait · 16 shifts"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-queue-native-r")