library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- Bars(
    data=data,
    x='x',
    y='value',
    group='group',
    barGap='10%',
    TitleParams=TitleParams(text="GroupedBars")
)
