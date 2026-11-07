library(PlotEngine)

library(data.table)

forest <- data.table(
  label = c("Adams 2019", "Berg 2020"),
  estimate = c(1.4, 0.8),
  lower = c(0.6, 0.1),
  upper = c(2.2, 1.5)
)

print(forest)

option <- DataOnlyOption(
  forest,
  kind = "interval",
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  title = "Intervals"
)
