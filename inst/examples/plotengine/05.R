library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast"),
  LineStyleParams = LineStyleParams(width = 3),
  SeriesParams = SeriesParams(target= "Forecast",
    LineStyleParams = LineStyleParams(
      width = 5,
      type = "dashed"
    )
  )
)
chart
