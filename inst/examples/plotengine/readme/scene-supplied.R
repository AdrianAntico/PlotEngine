library(PlotEngine)

library(data.table)

scene_nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"),
  x = c(0, 1, 2, 2, 3, 4, 4),
  y = c(0, 0, 1, -1, 1, -1, 0)
)

links <- data.table(
  source = c(
    "dock",
    "storage",
    "storage",
    "storage",
    "roaster",
    "kitchen",
    "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(scene_nodes)

print(links)

chart <- Scene(
  scene_nodes,
  links,
  layout = "supplied",
  TitleParams = TitleParams(
    text = "Scene"
  )
)
