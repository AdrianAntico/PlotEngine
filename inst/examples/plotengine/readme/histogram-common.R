library(PlotEngine)

library(data.table)

hist <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80),
  count = c(6, 14, 28, 36, 31, 18, 9, 4)
)

print(hist)

chart <- Update(
  Histogram(
    data = hist,
    lower = "lower",
    upper = "upper",
    count = "count",
    TitleParams = TitleParams(
      text = "Counts"
    )
  ),
  AxisParams = AxisParams(
  XAxisParams = XAxisParams(name = "Bin"),
  YAxisParams = YAxisParams(name = "Count")
)
)
