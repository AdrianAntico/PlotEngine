library(PlotEngine)
library(data.table)

data <- data.table(
    x=c(0,0,1,1,2,2),value=c(1,2,2,3,1,4),group=rep(c('A','B'),3)
)
print(data)

chart <- ThemeRiver(
    data=data,
    x='x',
    value='value',
    group='group',
    TitleParams=TitleParams(text="ThemeRiver")
)
