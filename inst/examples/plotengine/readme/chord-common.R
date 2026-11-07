library(PlotEngine)

library(data.table)

chord_nodes <- data.table(
  id = c("Harbor", "Market", "Garden"),
  label = c("Harbor", "Market", "Garden")
)

chord_edges <- data.table(
  edge = c("hm-a", "hm-b", "mg", "gh"),
  source = c("Harbor", "Harbor", "Market", "Garden"),
  target = c("Market", "Market", "Garden", "Harbor"),
  value = c(12, 4, 9, 7)
)

print(chord_nodes)

print(chord_edges)

chart <- Chord(
  chord_nodes,
  setnames(
    copy(
      chord_edges
    ),
    "edge",
    "id"
  ),
  TitleParams = TitleParams(
    text = "Exchanges"
  )
)
