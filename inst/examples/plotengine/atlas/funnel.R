library(PlotEngine)
library(data.table)
funnel_a <- data.table(
  stage=c("Visit","Inquire","Propose","Revise","Commit"),
  n=c(120,74,41,28,16)
)
print(funnel_a)
chart <- Funnel(
  data = funnel_a,
  label = "stage",
  value = "n",
  theme = "copper"
)

print(formals(Funnel))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Visits to commits", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE),
  SeriesParams = SeriesParams(top = 118, bottom = 28)
)
