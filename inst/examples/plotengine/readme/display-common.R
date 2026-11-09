library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Display(
  list(
    main = Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Monthly takings"
      )
    ),
    side = Bars(
      data = sales,
      x = "month",
      y = "plan",
      TitleParams = TitleParams(
        text = "Monthly plan"
      )
    )
  ),
  layout = c("main main side"),
  widths = c(1, 1, 1),
  titles = c("Counter", "Target")
)
