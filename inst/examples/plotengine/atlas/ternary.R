library(PlotEngine)
library(data.table)
tern <- data.table(
  a=c(0.2,0.5,0.1,0.4,0.3,0.15),
  b=c(0.3,0.2,0.6,0.4,0.1,0.25),
  c=c(0.5,0.3,0.3,0.2,0.6,0.6),
  name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino")
)
print(tern)
chart <- Ternary(
  data = tern,
  a = "a",
  b = "b",
  c = "c",
  theme = "aurora"
)

print(formals(Ternary))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "Cup compositions", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
