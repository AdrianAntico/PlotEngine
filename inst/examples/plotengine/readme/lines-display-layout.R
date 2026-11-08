library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  DisplayParams = DisplayParams(
    type = "grid",
    layout = c("Harbor Harbor", "Market Garden"),
    widths = c(2, 1),
    breakpoints = ComponentsParams(
      DisplayBreakpointParams(
        max_width = 700,
        layout = c("Harbor", "Market", "Garden")
      )
    )
  )
)
