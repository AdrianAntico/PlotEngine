library(PlotEngine)

library(data.table)

gauges <- data.table(
  name = c("Roaster", "Bar"),
  reading = c(72, 64)
)

print(gauges)

chart <- Gauge(
  data = gauges,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = TitleParams(
    text = "Stations"
  )
)
