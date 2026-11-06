library(PlotEngine)
library(data.table)
states <- data.table(
  id=c("a","b","c","d"),
  label=c("Arrive","Queue","Serve","Leave")
)
trans_r <- data.table(
  from=c("a","b","c","b","c"),
  to=c("b","c","d","b","b"),
  value=c(8,6,5,2,1)
)
print(states)
print(trans_r)
chart <- Transitions(
  data = states,
  transitions = trans_r,
  source = "from",
  target = "to",
  value = "value",
  theme = "copper"
)

print(formals(Transitions))
print(PlotOption(chart))

customized <- Update(
  chart,
  TitleParams = TitleParams(text = "States", TextStyleParams = TextStyleParams(fontSize = 24)),
  TooltipParams = TooltipParams(confine = TRUE)
)
