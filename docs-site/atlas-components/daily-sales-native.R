library(PlotEngine)

d <- data.table::data.table(
    Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
    Sales = c(38, 41, 46, 43, 54, 61, 67, 72, 60, 52, 65, 78),
    Plan = c(40, 42, 44, 46, 49, 52, 55, 58, 58, 58, 63, 70))

chart <- NativeChart(
    XAxisParams=XAxisParams(name="Month", nameLocation="middle", nameGap=32, type="category", data=d$Month),
    YAxisParams=YAxisParams(name="USD thousands", type="value"),
    SeriesParams=SeriesParams(ComponentsParams=ComponentsParams(
    SeriesParams(
        type="line",
        name="Sales",
        data=d$Sales,
        ItemStyleParams=ItemStyleParams(color="#55e6cc"),
        LineStyleParams=LineStyleParams(width=3)),
    SeriesParams(
        type="line",
        name="Plan",
        data=d$Plan,
        ItemStyleParams=ItemStyleParams(color="#bf9bff"),
        LineStyleParams=LineStyleParams(width=3, type="dashed")))),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Monthly sales and plan · USD thousands"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-sales-native-r")