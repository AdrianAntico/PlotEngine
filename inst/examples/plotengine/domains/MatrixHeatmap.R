library(PlotEngine)
library(data.table)

data <- data.table(
    column=c('A','B','A','B'),row=c('p','p','q','q'),value=c(1,2,3,4)
)
print(data)

chart <- MatrixHeatmap(
    data=data,
    x='column',
    y='row',
    value='value',
    TitleParams=TitleParams(text="MatrixHeatmap")
)
