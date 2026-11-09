# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The CSVs are illustrative display fixtures, not estimated shares.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
num <- function(d, cols) { for (n in cols) d[[n]] <- as.numeric(d[[n]]); d }
shares <- num(data.table::fread(file.path(here, "shares.csv")), "value")
donut <- num(data.table::fread(file.path(here, "donut.csv")), "value")
many <- num(data.table::fread(file.path(here, "many.csv")), "value")
rose <- num(data.table::fread(file.path(here, "rose.csv")), "value")
aurora <- num(data.table::fread(file.path(here, "aurora.csv")), "value")
stages <- num(data.table::fread(file.path(here, "stages.csv")), "value")
gauges <- num(data.table::fread(file.path(here, "gauges.csv")), c("value", "min", "max"))
native_colors <- c("#B4532A", "#1C1917", "#78716C", "#A8A29E", "#44403C")
one <- function(table, i) table[i, , drop = FALSE]
plots <- list(
  "pie-shares" = Pie(shares, "name", "value", design = "studio", zoom = FALSE, height = 460, TitleParams = TitleParams(text = "Supplied channel values")),
  "donut" = Pie(donut, "name", "value", hole = 58, design = "nocturne", zoom = FALSE, height = 460, TitleParams = TitleParams(text = "Supplied regional values")),
  "pie-many" = Pie(many, "name", "value", design = "editorial", zoom = FALSE, height = 460, TitleParams = TitleParams(text = "Supplied channel values, including a zero")),
  "rose" = Pie(rose, "name", "value", rose = "radius", design = "copper", zoom = FALSE, height = 460, TitleParams = TitleParams(text = "Supplied quarter values")),
  "pie-native" = Pie(shares, "name", "value", design = "ink", zoom = FALSE, height = 460, TitleParams = TitleParams(text = "Native slice colors"), native = list(color = native_colors, series = list(list(itemStyle = list(borderColor = "#1C1917"))))),
  "pie-aurora" = Pie(aurora, "name", "value", design = "aurora", zoom = FALSE, height = 460, TitleParams = TitleParams(text = "Supplied owned, partner, and field values")),
  "funnel-order" = Funnel(stages, "stage", "value", SeriesParams = SeriesParams(sort = "none"), design = "aurora", height = 460, TitleParams = TitleParams(text = "Supplied stage values, supplied order")),
  "funnel-sort" = Funnel(stages, "stage", "value", SeriesParams = SeriesParams(sort = "descending"), design = "ink", height = 460, TitleParams = TitleParams(text = "Supplied stage values, descending display order")),
  "gauge-temperature" = Gauge(one(gauges, 1), "value", gauges$min[[1]], gauges$max[[1]], LabelVar = "name", design = "editorial", height = 460, TitleParams = TitleParams(text = "Supplied temperature")),
  "gauge-load" = Gauge(one(gauges, 2), "value", gauges$min[[2]], gauges$max[[2]], LabelVar = "name", design = "copper", height = 460, TitleParams = TitleParams(text = "Supplied load")),
  "gauge-level" = Gauge(one(gauges, 3), "value", gauges$min[[3]], gauges$max[[3]], LabelVar = "name", design = "aurora", height = 300, TitleParams = TitleParams(text = "Supplied level"), native = list(toolbox = list(show = FALSE)))
)
opt <- function(chart) if (inherits(chart, "vi_visualization")) vi_plot_option(chart) else chart$option
snap <- function(chart) lapply(opt(chart)$series, function(s) s$data)
for (name in names(plots)) {
  p <- plots[[name]]
  path <- file.path(out, paste0(name, ".rds"))
  vi_save(p, path)
  q <- vi_open(path)
  stopifnot(identical(snap(p), snap(q)))
  vi_save(q, file.path(out, paste0(name, ".html")))
}
values <- function(chart) vapply(opt(chart)$series[[1]]$data, `[[`, 0, "value")
names_of <- function(chart) vapply(opt(chart)$series[[1]]$data, `[[`, "", "name")
pie <- opt(vi_open(file.path(out, "pie-shares.rds")))
stopifnot(identical(pie$series[[1]]$radius, c("0%", "72%")))
stopifnot(identical(pie$series[[1]]$label$formatter, "{b}\n{c}"))
stopifnot(!grepl("\\{d\\}", pie$series[[1]]$label$formatter))
stopifnot(isFALSE(pie$legend$show))
stopifnot(isFALSE(pie$aria$decal$show))
stopifnot(identical(pie$series[[1]]$itemStyle$borderColor, pie$backgroundColor))
stopifnot(is.character(pie$color[[1]]))
stopifnot(identical(values(vi_open(file.path(out, "pie-shares.rds"))), shares$value))
hole <- opt(vi_open(file.path(out, "donut.rds")))
stopifnot(identical(hole$series[[1]]$radius, c("58%", "72%")))
stopifnot(identical(values(vi_open(file.path(out, "donut.rds"))), donut$value))
crowd <- opt(vi_open(file.path(out, "pie-many.rds")))
stopifnot(isTRUE(crowd$legend$show))
stopifnot(identical(utils::tail(values(vi_open(file.path(out, "pie-many.rds"))), 1), 0))
rose_option <- opt(vi_open(file.path(out, "rose.rds")))
stopifnot(identical(rose_option$series[[1]]$roseType, "radius"))
stopifnot(identical(rose_option$series[[1]]$radius, c("0%", "72%")))
native <- opt(vi_open(file.path(out, "pie-native.rds")))
stopifnot(identical(unlist(native$color)[1:5], native_colors))
stopifnot(identical(native$series[[1]]$itemStyle$borderColor, "#1C1917"))
stopifnot(identical(values(vi_open(file.path(out, "pie-native.rds"))), shares$value))
funnel <- opt(vi_open(file.path(out, "funnel-order.rds")))
stopifnot(identical(funnel$series[[1]]$sort, "none"))
stopifnot(identical(names_of(vi_open(file.path(out, "funnel-order.rds"))), stages$stage))
stopifnot(identical(values(vi_open(file.path(out, "funnel-order.rds"))), stages$value))
stopifnot(identical(funnel$series[[1]]$label$formatter, "{b}\n{c}"))
stopifnot(isFALSE(funnel$legend$show))
stopifnot(isFALSE(funnel$aria$decal$show))
stopifnot(identical(funnel$series[[1]]$itemStyle$borderColor, funnel$backgroundColor))
ordered <- opt(vi_open(file.path(out, "funnel-sort.rds")))
stopifnot(identical(ordered$series[[1]]$sort, "descending"))
stopifnot(identical(names_of(vi_open(file.path(out, "funnel-sort.rds"))), stages$stage))
gauge <- opt(vi_open(file.path(out, "gauge-temperature.rds")))
stopifnot(identical(gauge$series[[1]]$data[[1]]$value, gauges$value[[1]]))
stopifnot(identical(gauge$series[[1]]$min, gauges$min[[1]]))
stopifnot(identical(gauge$series[[1]]$max, gauges$max[[1]]))
stopifnot(identical(gauge$series[[1]]$detail$formatter, "{value}"))
stopifnot(identical(gauge$series[[1]]$detail$valueAnimation, FALSE))
stopifnot(isFALSE(gauge$aria$decal$show))
stopifnot(is.null(gauge$xAxis), is.null(gauge$yAxis))
load_option <- opt(vi_open(file.path(out, "gauge-load.rds")))
stopifnot(identical(load_option$series[[1]]$data[[1]]$value, 62))
level <- vi_open(file.path(out, "gauge-level.rds"))
stopifnot(identical(level$display$height, 300))
stopifnot(isFALSE(opt(level)$toolbox$show))
stopifnot(identical(opt(level)$series[[1]]$data[[1]]$value, 18))
cat("Public R create/save/reopen/export workflows; supplied values exact\n")
