# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The CSVs are illustrative display fixtures.
library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
d <- data.table::fread(file.path(here, 'observations.csv'))
labels <- data.table::fread(file.path(here, 'labels.csv'))
reference <- data.table::fread(file.path(here, 'reference.csv'))
level <- reference$level[[1]]
mark <- reference$name[[1]]
plots <- list(
  'point-cloud'=Points(data=d, x='x', y='y', theme='nocturne', zoom=FALSE, height=460, TitleParams=TitleParams(text='Supplied points, one missing y')),
  'point-groups'=Points(data=d, x='x', y='y', group='cohort', theme='editorial', zoom=FALSE, height=460, TitleParams=TitleParams(text='Supplied cohorts')),
  'point-bubble'=Points(
    data=d, x='x', y='y', color_by='score', size_by='mass',
    color_limits=c(0, 10), size_limits=c(0, 16), theme='aurora', zoom=FALSE, height=460,
    TitleParams=TitleParams(text='Supplied score and mass')
  ),
  'point-labels'=Points(data=labels, x='x', y='y', label_by='id', theme='copper', zoom=FALSE, height=460, TitleParams=TitleParams(text='Twelve supplied labels')),
  'point-cohort'=Points(data=d, x='x', y='y', color_by='cohort', theme='studio', zoom=FALSE, height=460, TitleParams=TitleParams(text='Supplied cohort colors')),
  'point-reference'=Points(
    data=d, x='x', y='y', theme='editorial', zoom=FALSE, height=460, TitleParams=TitleParams(text='A supplied level, not a fitted line'),
    native=list(series=list(list(markLine=list(symbol='none', lineStyle=list(type='dashed'), data=list(list(yAxis=level, name=mark))))))
  ),
  'point-select'=vi_selection(
    Points(data=labels, x='x', y='y', theme='studio', labels=FALSE, zoom=FALSE, height=460, TitleParams=TitleParams(text='Select a supplied point')),
    keys='id', mode='single'
  ),
  'point-symbol'=Points(
    data=labels, x='x', y='y', theme='ink', zoom=FALSE, height=460, TitleParams=TitleParams(text='Native symbol and size'),
    native=list(series=list(list(symbol='diamond', symbolSize=16)))
  )
)
maps <- function(option) {
  vm <- option$visualMap
  if (is.null(vm)) return(list())
  if (is.list(vm) && !is.null(names(vm))) list(vm) else vm
}
for (name in names(plots)) {
  p <- plots[[name]]
  path <- file.path(out, paste0(name, '.rds'))
  vi_save(p, path)
  q <- vi_open(path)
  if (!is.null(p$prepared$data)) {
    stopifnot(identical(lapply(p$prepared$data, serialize, NULL), lapply(q$prepared$data, serialize, NULL)))
  }
  vi_save(q, file.path(out, paste0(name, '.html')))
}
cloud <- vi_open(file.path(out, 'point-cloud.rds'))
o <- vi_plot_option(cloud)
stopifnot(nrow(cloud$prepared$data) == 60L)
stopifnot(sum(is.na(cloud$prepared$data$y)) == 1L)
stopifnot(identical(o$series[[1]]$symbolSize, 12))
stopifnot(identical(o$series[[1]]$itemStyle$opacity, 0.8))
stopifnot(identical(o$series[[1]]$itemStyle$borderColor, o$backgroundColor))
stopifnot(isTRUE(o$xAxis$scale) && isTRUE(o$yAxis$scale))
stopifnot(!length(maps(o)))
groups <- vi_plot_option(vi_open(file.path(out, 'point-groups.rds')))
stopifnot(length(groups$series) == 3L)
stopifnot(!length(maps(groups)))
stopifnot(isTRUE(groups$xAxis$scale))
bubble_chart <- vi_open(file.path(out, 'point-bubble.rds'))
bubble <- vi_plot_option(bubble_chart)
stopifnot(sum(is.na(bubble_chart$prepared$data$y)) == 1L)
stopifnot(sum(is.na(bubble_chart$prepared$data$mass)) == 1L)
vm <- maps(bubble)
ids <- vapply(vm, function(m) m$id, character(1))
color <- vm[[match('vi-color', ids)]]
size <- vm[[match('vi-size', ids)]]
stopifnot(identical(color$min, 0), identical(color$max, 10))
stopifnot(identical(color$orient, 'horizontal'))
stopifnot(!isTRUE(size$show))
stopifnot(identical(size$min, 0), identical(size$max, 16))
stopifnot(is.null(bubble$series[[1]]$itemStyle$color))
named_chart <- vi_open(file.path(out, 'point-labels.rds'))
named <- vi_plot_option(named_chart)
stopifnot(identical(named_chart$display$height, 460))
stopifnot(isTRUE(named$series[[1]]$label$show))
stopifnot(identical(named$series[[1]]$itemStyle$opacity, 1))
stopifnot(any(vapply(named$media, function(m) identical(m$query$maxWidth, 420) && isFALSE(m$option$series[[1]]$label$show), logical(1))))
cohort <- maps(vi_plot_option(vi_open(file.path(out, 'point-cohort.rds'))))[[1]]
stopifnot(identical(unlist(cohort$categories), c('East', 'West', 'North')))
ref <- vi_open(file.path(out, 'point-reference.rds'))
ro <- vi_plot_option(ref)
stopifnot(identical(ro$series[[1]]$markLine$data[[1]]$yAxis, level))
stopifnot(sum(is.na(ref$prepared$data$y)) == 1L)
symbol <- vi_plot_option(vi_open(file.path(out, 'point-symbol.rds')))
stopifnot(identical(symbol$series[[1]]$symbol, 'diamond'))
stopifnot(identical(symbol$series[[1]]$symbolSize, 16))
cat('Public R create/save/reopen/export workflows; supplied columns exact\n')
