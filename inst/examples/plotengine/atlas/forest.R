library(PlotEngine)
library(data.table)
forest <- data.table(
  label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Ellis 2022","Ford 2023"),
  estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5),
  lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1),
  upper=c(2.2,1.5,1.0,0.5,1.8,1.1)
)
print(forest)
chart <- Forest(
  data = forest,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  theme = "aurora"
)

print(formals(Forest))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Supplied effects", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE),
  AxisParams = AxisParams(
    axis = 'x',
    index = 0,
    min = -1,
    max = 2.5,
    scale = TRUE
  )
)
