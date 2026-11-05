library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

print(names(formals(Lines)))
print(names(formals(lineStyle)))
print(names(formals(axis)))
print(names(formals(series)))
# Interactive help: ?legend
