library(PlotEngine)

library(data.table)

panel <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
    "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
    "May", "May", "May", "Jun", "Jun", "Jun"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
    21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
  ),
  plan = c(
    20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
    22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
  ),
  scenario = c(
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
  )
)

print(panel)

chart <- World(
  panel,
  time = "month",
  keys = "region",
  scenario = "scenario",
  columns = 2,
  views = list(
    Lines(
      data = panel,
      x = "region",
      y = "amount",
      TitleParams = TitleParams(
        text = "Takings"
      )
    ),
    Bars(
      data = panel,
      x = "region",
      y = "plan",
      TitleParams = TitleParams(
        text = "Plan"
      )
    )
  )
)
