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
  title = PlotEngine::title(text = "Roaster"),
  series = list(PlotEngine::series(axisLine = PlotEngine::axisLine(lineStyle = PlotEngine::lineStyle(width = 14))))
)
