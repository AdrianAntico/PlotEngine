library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140)
)
print(data)
base <- Theme("nocturne")
research <- Theme(
  "research",
  extends = base,
  lineStyle = lineStyle(width = 4),
  title = title(fontSize = 22)
)
chart <- Lines(
  data,
  x = "Month",
  y = "Revenue",
  theme = research
)
print(research)
file <- tempfile(fileext = ".json")
Save(research, file)
reopened <- Open(file)
