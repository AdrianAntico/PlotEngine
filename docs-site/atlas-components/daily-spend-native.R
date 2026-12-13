library(PlotEngine)

d <- data.table::data.table(
    Category = c("Rent", "Food", "Travel", "Utilities", "Health", "Other"),
    Dollars = c(1560, 530, 315, 235, 190, 150))

chart <- NativeChart(
    XAxisParams=XAxisParams(name="Category", nameLocation="middle", nameGap=32, type="category", data=d$Category),
    YAxisParams=YAxisParams(name="Dollars", type="value"),
    SeriesParams=SeriesParams(
        type="bar",
        name="Dollars",
        data=d$Dollars,
        ItemStyleParams=ItemStyleParams(color="#55e6cc")),
    LegendParams=LegendParams(show=FALSE),
    animation=FALSE,
    theme="nocturne",
    height=420,
    TitleParams=TitleParams(text="Household expenses · USD per month"),
    ToolboxParams=ToolboxParams(show=FALSE))
Export(chart, "daily-spend-native-r")