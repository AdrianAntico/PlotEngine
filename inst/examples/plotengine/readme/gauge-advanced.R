library(PlotEngine)
library(data.table)
gauge <- data.table(
  name="Roaster",
  reading=72
)
print(gauge)
chart <- PlotEngine::Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = PlotEngine::TitleParams(text = "Roaster"),
  SeriesParams = list(PlotEngine::SeriesParams(AxisLineParams = PlotEngine::AxisLineParams(LineStyleParams = PlotEngine::LineStyleParams(width = 14))))
)
