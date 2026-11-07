library(PlotEngine)

library(data.table)

heat <- data.table(
  x = c(
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun"
  ),
  y = c(
    "Open",
    "Open",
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
    "Midday",
    "Midday",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Close",
    "Close",
    "Close",
    "Close",
    "Close",
    "Close",
    "Close"
  ),
  value = c(
    22,
    24,
    26,
    25,
    28,
    18,
    12,
    41,
    44,
    48,
    46,
    52,
    49,
    33,
    36,
    38,
    40,
    42,
    55,
    58,
    36,
    18,
    19,
    21,
    23,
    34,
    40,
    22
  )
)

print(heat)

chart <- Update(
  Heatmap(
    data = heat,
    x = "x",
    y = "y",
    value = "value",
    TitleParams = TitleParams(
      text = "Grid"
    )
  ),
  AxisParams = list(
    AxisParams(
      axis = "x",
      name = "Column"
    ),
    AxisParams(
      axis = "y",
      name = "Row"
    )
  )
)
