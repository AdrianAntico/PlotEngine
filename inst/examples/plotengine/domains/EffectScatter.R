library(PlotEngine)
library(data.table)

data <- data.table(
    x=c(1,2,3),y=c(3,1,4)
)
print(data)

chart <- EffectScatter(
    data=data,
    x='x',
    y='y',
    TitleParams=TitleParams(text="EffectScatter")
)
