library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- NativeChart(
  SeriesParams = list(
    SeriesParams(
      type = "line",
      data = sales[["amount"]]
    )
  ),
  AxisParams = list(
    AxisParams(
      axis = "x",
      type = "category",
      data = sales[["month"]]
    ),
    AxisParams(
      axis = "y",
      type = "value"
    )
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)

chart <- Update(
  chart,
  AxisParams = AxisParams(
    axis = "y",
    name = "Takings"
  )
)
