library(data.table)
library(PlotEngine)
args <- commandArgs(TRUE)
n <- as.integer(args[1])
start <- proc.time()[[3]]
x <- seq_len(n) - 1L
data <- data.table(x=x, y=x %% 157L + (x %/% 157L) %% 97L)
chart <- Lines(data, x="x", y="y", height=460, smooth=FALSE, animation=FALSE,
               SeriesParams=SeriesParams(showSymbol=FALSE), LabelParams=LabelParams(show=FALSE))
Export(chart, args[2])
cat("elapsed", round((proc.time()[[3]] - start)*1000), "\n")
