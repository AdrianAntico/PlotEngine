library(PlotEngine)

library(data.table)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

print(states)

print(trans_r)

chart <- Transitions(
  states,
  trans_r,
  source = "from",
  target = "to",
  value = "value"
)

folder <- tempfile()

dir.create(
  folder
)

archive <- file.path(
  folder,
  "states.rds"
)

Save(
  chart,
  archive
)

chart <- Open(
  archive
)
