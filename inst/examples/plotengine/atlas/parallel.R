library(PlotEngine)
library(data.table)
par <- data.table(
  id=c("r1","r2","r3","r4","r5","r6","r7","r8"),
  ticket=c(12,28,18,36,22,40,16,30),
  wait=c(48,22,36,18,44,26,40,20),
  remake=c(8,16,24,14,30,12,22,28),
  score=c(30,42,18,36,14,38,26,16)
)
print(par)
chart <- Parallel(
  data = par,
  variables = c("ticket", "wait", "remake", "score"),
  id = "id",
  theme = "copper"
)

print(formals(Parallel))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Service measures", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
