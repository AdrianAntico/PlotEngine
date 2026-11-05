library(PlotEngine)
library(data.table)
gauge <- data.table(
  name="Roaster",
  reading=72
)
print(gauge)
chart <- Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  theme = "ink"
)

print(formals(Gauge))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleStyle = TitleStyle(
    text = "Roaster",
    fontSize = 24
  ),
  TooltipStyle = TooltipStyle(confine = TRUE)
)
