library(PlotEngine)
library(data.table)

data <- data.table(
  Category = c("North", "East", "West", "South"),
  Value = c(34.0, 58.0, 47.0, 71.0)
)
print(data)

chart <- Bars(
  data,
  x = "Category",
  y = "Value",
  theme = "studio",
  TitleParams = TitleParams(
    text = "Compare supplied categories"
  )
)
chart
