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
    target = c("Revenue", "Costs", "Profit"),
    LineStyleParams = LineStyleParams(
      width = c(Costs = 2),
      type = c(Revenue = "solid", Profit = "dashed")
    )
  )
)

path <- tempfile(
  fileext = ".rds"
)

Save(
  chart = chart,
  path = path
)

chart <- Open(
  path = path
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Costs",
    LineStyleParams = LineStyleParams(
      opacity = 0.7
    )
  )
)

print(PlotOption(chart))
