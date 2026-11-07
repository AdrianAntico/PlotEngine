library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  Observed = c(24, 32, 29, 45, 48, 58),
  Comparison = c(27, 29, 36, 39, 47, 52)
)

print(data)

base <- Theme(
  "studio"
)

research <- Theme(
  "research",
  extends = base,
  LineStyleParams = LineStyleParams(
    width = 4
  ),
  TitleParams = TitleParams(
    TextStyleParams = TextStyleParams(
      fontSize = 24,
      fontFamily = "Georgia, serif"
    )
  )
)

print(research)

path <- tempfile(
  fileext = ".json"
)

Save(
  research,
  path
)

restored <- Open(
  path
)

chart <- Lines(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = base
)

customized <- Lines(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = restored
)

customized <- Update(
  customized,
  SeriesParams = SeriesParams(
    target = "Comparison",
    LineStyleParams = LineStyleParams(
      type = "dashed",
      width = 2
    )
  )
)

chart <- Display(
  list(
    Inherited = chart,
    Targeted = customized
  ),
  columns = 2
)
