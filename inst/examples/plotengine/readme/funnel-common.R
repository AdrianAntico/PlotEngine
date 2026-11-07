library(PlotEngine)

library(data.table)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

print(funnel_a)

chart <- Funnel(
  data = funnel_a[order(-n)],
  label = "stage",
  value = "n",
  TitleParams = TitleParams(
    text = "Visits to commits"
  )
)
