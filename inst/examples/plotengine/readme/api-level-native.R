library(PlotEngine)
library(data.table)
sales <- data.table(
  month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"),
  amount=c(42,39,48,55,61,68,74,71,63,58,52,70),
  plan=c(44,44,50,54,60,66,70,70,64,58,54,66)
)
print(sales)
chart <- PlotEngine::Lines(
  data = sales,
  x = "month",
  y = "amount",
  title = PlotEngine::title(text = "Counter takings"),
  legend = PlotEngine::legend(itemGap = 28),
  tooltip = PlotEngine::tooltip(confine = TRUE)
)
chart <- PlotEngine::Update(
  chart,
  legend = PlotEngine::legend(show = TRUE, left = "center", top = NULL, bottom = 8, orient = "horizontal"),
  axis = list(PlotEngine::axis(axis = "y", name = "Takings"))
)
