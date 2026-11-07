library(PlotEngine)
library(data.table)

data <- data.table(
    angle=c(0,90,180,270),radius=c(1,3,2,4)
)
print(data)

chart <- PolarLines(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=TitleParams(text="PolarLines")
)
