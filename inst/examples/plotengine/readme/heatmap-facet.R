library(PlotEngine)

library(data.table)

heat_block <- data.table(
  x = c(
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri"
  ),
  y = c(
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday"
  ),
  value = c(
    22,
    24,
    26,
    25,
    28,
    41,
    44,
    48,
    46,
    52,
    14,
    16,
    18,
    17,
    30,
    28,
    31,
    33,
    36,
    44
  ),
  block = c(
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio"
  )
)

print(heat_block)

chart <- Heatmap(
  data = heat_block,
  x = "x",
  y = "y",
  value = "value",
  TitleParams = TitleParams(
    text = "Grid"
  ),
  group = "block",
  display = "grid"
)
