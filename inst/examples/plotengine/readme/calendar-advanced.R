library(PlotEngine)

library(data.table)

calendar_days <- data.table(
  day = c(
    "2026-01-02",
    "2026-01-05",
    "2026-01-09",
    "2026-01-14",
    "2026-01-20",
    "2026-01-27"
  ),
  n = c(12, 18, 9, 22, 15, 11)
)

print(calendar_days)

chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  TitleParams = TitleParams(
    text = "January"
  ),
  CalendarParams = CalendarParams(
    cellSize = c(18, 18),
    right = NULL,
    bottom = NULL,
    width = NULL,
    height = NULL
  )
)
