library(PlotEngine)
library(data.table)
chart <- PlotEngine::NativeChart(
  series = list(PlotEngine::series(type = "line", data = c(42.0, 39.0, 48.0))),
  axis = list(PlotEngine::axis(axis = "x", type = "category", data = c("Jan", "Feb", "Mar")), PlotEngine::axis(axis = "y", type = "value"))
)
chart <- PlotEngine::Update(
  chart,
  axis = list(PlotEngine::axis(axis = "y", name = "Takings"))
)
