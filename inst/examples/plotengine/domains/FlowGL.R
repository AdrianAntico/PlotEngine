library(PlotEngine)
library(data.table)

# Supplied synthetic constant vectors, not an estimated scientific field.
data <- data.table(
    x=c(0, 1, 0, 1),
    y=c(0, 0, 1, 1),
    u=c(1, 1, 1, 1),
    v=c(.5, .5, .5, .5)
)
print(data)
chart <- FlowGL(
    data=data,
    x='x',
    y='y',
    u='u',
    v='v',
    TitleParams=TitleParams(text='FlowGL')
)
