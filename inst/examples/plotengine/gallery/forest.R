library(PlotEngine)
library(data.table)

data <- data.table(
  Term = c("Input A", "Input B", "Input C", "Input D"),
  Estimate = c(1.2, 0.75, 1.6, 0.95),
  Lower = c(0.8, 0.4, 1.1, 0.65),
  Upper = c(1.7, 1.2, 2.0, 1.3)
)
print(data)

chart <- Forest(
  data,
  label = "Term",
  estimate = "Estimate",
  lower = "Lower",
  upper = "Upper",
  reference = 1.0,
  theme = "editorial",
  TitleStyle = TitleStyle(
    text = "Supplied estimates and bounds"
  )
)
chart
