library(PlotEngine)

library(data.table)

gauge <- data.table(
  name = "Roaster",
  reading = 72
)

print(gauge)

chart <- Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = TitleParams(
    text = "Roaster"
  ),
  SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(
    SeriesParams(
      AxisLineParams = AxisLineParams(
        LineStyleParams = LineStyleParams(
          width = 14
        )
      )
    )
  ))
)
