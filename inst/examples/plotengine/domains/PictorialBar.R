library(PlotEngine)
library(data.table)

data <- data.table(
    category=c('A','B','C'),value=c(20,40,30)
)
print(data)

chart <- PictorialBar(
    data=data,
    x='category',
    y='value',
    TitleParams=TitleParams(text="PictorialBar")
)
