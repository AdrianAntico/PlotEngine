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
  layers = list(
    BarLayer(
      y = "Volume",
      axis = 1L,
      id = "volume",
      ItemStyleParams = ItemStyleParams(opacity = 0.65)
    )
  )
)
chart
