library(PlotEngine)
library(data.table)
hist <- data.table(
  lower=c(0,10,20,30,40,50,60,70),
  upper=c(10,20,30,40,50,60,70,80),
  count=c(6,14,28,36,31,18,9,4)
)
print(hist)
chart <- PlotEngine::Update(
  PlotEngine::Histogram(data = hist, lower = "lower", upper = "upper", count = "count", title = PlotEngine::title(text = "Counts")),
  axis = list(PlotEngine::axis(axis = "x", name = "Bin"), PlotEngine::axis(axis = "y", name = "Count"))
)
