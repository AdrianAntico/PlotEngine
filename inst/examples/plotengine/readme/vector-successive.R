library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Revenue",
    LineStyleParams = LineStyleParams(
      width = 4
    )
  )
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Costs",
    LineStyleParams = LineStyleParams(
      width = 2
    )
  )
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Costs",
    LineStyleParams = LineStyleParams(
      type = "dashed"
    )
  )
)

print(PlotOption(chart))
