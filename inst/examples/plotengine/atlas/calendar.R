library(PlotEngine)
library(data.table)
calendar_days <- data.table(
  day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"),
  n=c(12,18,9,22,15,11)
)
print(calendar_days)
chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  theme = "copper"
)

print(formals(Calendar))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "January", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
