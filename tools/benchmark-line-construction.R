# Run from outside the checkout against each installed package in a fresh process.
# Rscript benchmark-line-construction.R PlotEngine  (or echarts4r)
args <- commandArgs(TRUE)
host <- match.arg(args[1], c("PlotEngine", "echarts4r"))
clock <- function() as.numeric(Sys.time())
started <- clock()
invisible(loadNamespace(host))
import <- clock() - started
tables <- lapply(seq_len(24L), function(i) {
  day <- seq_len(120L)
  data.table::data.table(day = day, units = round(40 + i + 8 * sin((day + i) / 9), 2))
})
build <- if (host == "PlotEngine") {
  function(d) PlotEngine::Lines(d, x = "day", y = "units",
                               LabelParams = PlotEngine::LabelParams(show = FALSE))
} else {
  function(d) echarts4r::e_line(echarts4r::e_charts(d, day, height = "320px"), units)
}
charts <- vector("list", length(tables))
times <- numeric(length(tables))
for (i in seq_along(tables)) {
  start <- clock()
  charts[[i]] <- build(tables[[i]])
  times[i] <- clock() - start
}
cat(jsonlite::toJSON(list(host = host, version = as.character(packageVersion(host)),
    import = import, build = sum(times), first = times[1], remaining = sum(times[-1]),
    each = times), auto_unbox = TRUE, digits = 6), "\n")
