library(PlotEngine)

library(data.table)

hist_site <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70, 0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80, 10, 20, 30, 40, 50, 60, 70, 80),
  count = c(4, 11, 22, 30, 24, 14, 7, 3, 8, 16, 26, 28, 22, 12, 6, 2),
  site = c(
    "North",
    "North",
    "North",
    "North",
    "North",
    "North",
    "North",
    "North",
    "South",
    "South",
    "South",
    "South",
    "South",
    "South",
    "South",
    "South"
  )
)

print(hist_site)

chart <- Histogram(
  data = hist_site,
  lower = "lower",
  upper = "upper",
  count = "count",
  TitleParams = TitleParams(
    text = "Counts"
  ),
  group = "site",
  display = "grid"
)
