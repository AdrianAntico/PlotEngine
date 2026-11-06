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
  y = "Revenue"
)
chart
archive <- tempfile(fileext = ".rds")
Save(chart, archive)
reopened <- Open(archive)
reopened <- Update(
  reopened,
  LineStyleParams = LineStyleParams(width = 5)
)
export_directory <- tempfile("plotengine-export-")
Export(reopened, export_directory)
print(export_directory)
