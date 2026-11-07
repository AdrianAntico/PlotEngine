library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden"
  ),
  amount = c(
    22,
    28,
    31,
    35,
    18,
    40,
    26,
    33,
    29,
    37,
    30,
    34,
    27,
    41,
    25,
    36,
    32,
    38,
    23,
    45,
    14,
    19,
    16,
    22,
    12,
    25,
    18,
    21,
    15,
    27
  ),
  plan = c(
    24,
    26,
    30,
    33,
    22,
    36,
    28,
    31,
    27,
    34,
    32,
    33,
    29,
    37,
    28,
    35,
    30,
    36,
    26,
    40,
    18,
    20,
    17,
    21,
    15,
    23,
    19,
    22,
    16,
    24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  TitleParams = TitleParams(
    text = "Tickets and plan"
  ),
  theme = "editorial",
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  ),
  DataZoomParams = list(
    DataZoomParams(
      type = "inside",
      filterMode = "none"
    ),
    DataZoomParams(
      type = "slider",
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = list(
    AxisParams(
      axis = "x",
      name = "Ticket"
    ),
    AxisParams(
      axis = "y",
      name = "Plan"
    )
  )
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
