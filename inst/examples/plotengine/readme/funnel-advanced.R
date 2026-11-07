library(PlotEngine)

library(data.table)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

funnel_b <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(90, 60, 33, 20, 11)
)

print(funnel_a)

print(funnel_b)

chart <- Display(
  list(
    Funnel(
      data = funnel_a,
      label = "stage",
      value = "n",
      TitleParams = TitleParams(
        text = "Front"
      )
    ),
    Funnel(
      data = funnel_b,
      label = "stage",
      value = "n",
      TitleParams = TitleParams(
        text = "Patio"
      )
    )
  ),
  columns = 2,
  titles = c("Front", "Patio")
)
