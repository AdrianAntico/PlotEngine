library(data.table)
library(PlotEngine)
library(echarts4r)
d <- fread("input.csv")
p <- Lines(d, x="x", y="y", height=460, smooth=FALSE, animation=FALSE,
           SeriesParams=SeriesParams(showSymbol=FALSE), LabelParams=LabelParams(show=FALSE))
Export(p,"r")
w <- e_line(e_charts(d, x, height="460px"), y, showSymbol=FALSE)
w$x$opts$animation <- FALSE
dir.create("echarts4r")
htmlwidgets::saveWidget(w,"echarts4r/index.html",selfcontained=FALSE)
jsonlite::write_json(list(R=R.version.string, echarts4r=as.character(packageVersion("echarts4r")),
                          PlotEngine=as.character(packageVersion("PlotEngine"))),"versions.json",auto_unbox=TRUE)
