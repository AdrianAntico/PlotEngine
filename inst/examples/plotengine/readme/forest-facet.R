library(PlotEngine)

library(data.table)

forest_study <- data.table(
  label = c(
    "Adams 2019",
    "Berg 2020",
    "Chen 2021",
    "Diaz 2021",
    "Adams 2019",
    "Berg 2020",
    "Chen 2021",
    "Diaz 2021"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.9, 1.1, 0.9, 0.3),
  set = c("One", "One", "One", "One", "Two", "Two", "Two", "Two")
)

print(forest_study)

chart <- Forest(
  data = forest_study,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  TitleParams = TitleParams(
    text = "Intervals"
  ),
  group = "set",
  display = "grid"
)
