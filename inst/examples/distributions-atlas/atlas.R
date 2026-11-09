# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The CSVs are illustrative display fixtures, not estimates.
library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
num <- function(d, cols) { for (n in cols) d[[n]] <- as.numeric(d[[n]]); d }
bins <- num(data.table::fread(file.path(here, 'bins.csv')), c('lower', 'upper', 'count'))
north <- num(data.table::fread(file.path(here, 'density-north.csv')), c('x', 'y'))
south <- num(data.table::fread(file.path(here, 'density-south.csv')), c('x', 'y'))
boxes <- num(data.table::fread(file.path(here, 'boxes.csv')), c('lower', 'q1', 'median', 'q3', 'upper'))
outliers <- num(data.table::fread(file.path(here, 'outliers.csv')), 'value')
residuals <- num(data.table::fread(file.path(here, 'residuals.csv')), c('fitted', 'residual'))
calibration <- num(data.table::fread(file.path(here, 'calibration.csv')), c('predicted', 'observed'))
roc <- num(data.table::fread(file.path(here, 'roc.csv')), c('fpr', 'tpr'))
qq <- num(data.table::fread(file.path(here, 'qq.csv')), c('position', 'theoretical', 'observed'))
marks <- data.table::fread(file.path(here, 'marks.csv'))
threshold <- marks[name == 'Supplied threshold']
tail <- marks[name == 'Supplied tail']
diagonal <- marks[name == 'Supplied diagonal']
ink <- '#9A3412'
supplied_line <- function(name, x0, y0, x1, y1) list(
  symbol='none',
  label=list(formatter='Diagonal', position='middle'),
  lineStyle=list(type='dashed', width=1.25, color=ink),
  data=list(list(list(coord=list(x0, y0), name=name), list(coord=list(x1, y1))))
)
curve <- function(table, title, design) {
  chart <- vi_distribution(vi_prepare_distribution(table, 'density'), 'density', title=title)
  chart <- vi_design_apply(chart, design)
  chart$display$height <- 460
  chart
}
north_chart <- curve(north, 'Supplied ordinates and supplied bounds', 'editorial')
north_chart <- vi_customize(north_chart, native=list(series=list(list(
  markLine=list(symbol='none', label=list(formatter=threshold$name[[1]]), lineStyle=list(type='dashed', width=1.25, color=ink), data=list(list(xAxis=threshold$x0[[1]], name=threshold$name[[1]]))),
  markArea=list(silent=TRUE, itemStyle=list(color='rgba(154,52,18,0.16)'), label=list(show=TRUE, position='insideTop', formatter=tail$name[[1]]), data=list(list(list(name=tail$name[[1]], xAxis=tail$x0[[1]]), list(xAxis=tail$x1[[1]]))))
))))
plots <- list(
  'hist-width'=Histogram(bins, 'lower', 'upper', 'count', ClosureVar='closure', design='studio', height=460, zoom=FALSE, TitleParams=TitleParams(text='Supplied bin widths and counts')),
  'hist-native'=Histogram(bins, 'lower', 'upper', 'count', ClosureVar='closure', design='ink', height=460, zoom=FALSE, TitleParams=TitleParams(text='Native bin color'), native=list(series=list(list(itemStyle=list(color='#B4532A', borderColor='#1C1917'))))),
  'density-tail'=north_chart,
  'density-south'=curve(south, 'A second supplied curve', 'aurora'),
  'boxes'=Boxes(boxes, 'label', 'lower', 'q1', 'median', 'q3', 'upper', outliers=outliers, design='copper', height=460, TitleParams=TitleParams(text='Supplied five-number summaries')),
  'boxes-compact'=Boxes(boxes, 'label', 'lower', 'q1', 'median', 'q3', 'upper', design='nocturne', height=240, labels=FALSE, TitleParams=TitleParams(text='Compact supplied summaries'), native=list(toolbox=list(show=FALSE))),
  'residuals'=Diagnostics(residuals, 'fitted', 'residual', kind='residuals', design='nocturne', height=460, zoom=FALSE, TitleParams=TitleParams(text='Supplied residuals. The dashed line is the origin, not a fit.')),
  'calibration'=Diagnostics(calibration, 'predicted', 'observed', kind='calibration', design='aurora', height=460, zoom=FALSE, TitleParams=TitleParams(text='Supplied calibration and a supplied diagonal'), native=list(series=list(list(markLine=supplied_line(diagonal$name[[1]], diagonal$x0[[1]], diagonal$y0[[1]], diagonal$x1[[1]], diagonal$y1[[1]]))))),
  'roc'=Diagnostics(roc, 'fpr', 'tpr', kind='roc', design='ink', height=460, zoom=FALSE, TitleParams=TitleParams(text='Supplied ROC coordinates and a supplied diagonal'), native=list(series=list(list(markLine=supplied_line(diagonal$name[[1]], diagonal$x0[[1]], diagonal$y0[[1]], diagonal$x1[[1]], diagonal$y1[[1]]))))),
  'qq'={
    chart <- vi_distribution(vi_prepare_distribution(qq, 'qq'), 'qq', title='Supplied quantile pairs')
    chart <- vi_design_apply(chart, 'studio')
    chart$display$height <- 460
    chart
  }
)
opt <- function(chart) if (inherits(chart, 'vi_visualization')) vi_plot_option(chart) else chart$option
snap <- function(chart) {
  if (inherits(chart, 'vi_visualization') && !is.null(chart$prepared$data)) lapply(chart$prepared$data, serialize, NULL) else lapply(opt(chart)$series, function(s) s$data)
}
for (name in names(plots)) {
  p <- plots[[name]]
  path <- file.path(out, paste0(name, '.rds'))
  vi_save(p, path)
  q <- vi_open(path)
  stopifnot(identical(snap(p), snap(q)))
  vi_save(q, file.path(out, paste0(name, '.html')))
}
width <- opt(vi_open(file.path(out, 'hist-width.rds')))
stopifnot(identical(width$series[[1]]$data[[1]], list(0, 1, 4, '[)')))
stopifnot(identical(width$series[[1]]$data[[3]], list(2, 3.5, 16, '[)')))
stopifnot(identical(width$yAxis$min, 0))
stopifnot(identical(width$series[[1]]$itemStyle$borderColor, width$backgroundColor))
native <- opt(vi_open(file.path(out, 'hist-native.rds')))
stopifnot(identical(native$series[[1]]$itemStyle$color, '#B4532A'))
stopifnot(identical(native$series[[1]]$itemStyle$borderColor, '#1C1917'))
stopifnot(identical(native$series[[1]]$data, width$series[[1]]$data))
tail_option <- opt(vi_open(file.path(out, 'density-tail.rds')))
stopifnot(identical(tail_option$series[[1]]$type, 'line'))
stopifnot(isFALSE(tail_option$series[[1]]$showSymbol))
stopifnot(identical(tail_option$series[[1]]$areaStyle$opacity, 0.28))
stopifnot(identical(tail_option$series[[1]]$lineStyle$width, 2.5))
stopifnot(!is.list(tail_option$series[[1]]$areaStyle$color))
stopifnot(identical(tail_option$series[[1]]$markLine$data[[1]]$xAxis, threshold$x0[[1]]))
stopifnot(identical(tail_option$series[[1]]$markArea$data[[1]][[1]]$xAxis, tail$x0[[1]]))
south_option <- opt(vi_open(file.path(out, 'density-south.rds')))
stopifnot(identical(south_option$series[[1]]$areaStyle$opacity, 0.28))
stopifnot(length(south_option$series) == 1L)
box <- opt(vi_open(file.path(out, 'boxes.rds')))
stopifnot(identical(box$series[[1]]$name, 'Supplied summary'))
stopifnot(all.equal(unlist(box$series[[1]]$data[[1]]), c(12, 18, 24, 31, 40)))
stopifnot(identical(box$series[[2]]$name, 'Supplied outliers'))
outlier_values <- vapply(box$series[[2]]$data, function(row) as.numeric(row[[2]]), numeric(1))
stopifnot(all.equal(sort(outlier_values), c(-2, 52)))
compact <- vi_open(file.path(out, 'boxes-compact.rds'))
stopifnot(identical(compact$display$height, 240))
stopifnot(isFALSE(opt(compact)$toolbox$show))
residual <- opt(vi_open(file.path(out, 'residuals.rds')))
stopifnot(identical(residual$series[[1]]$markLine$data[[1]]$yAxis, 0))
stopifnot(sum(is.na(vi_open(file.path(out, 'residuals.rds'))$prepared$data$residual)) == 1L)
stopifnot(identical(residual$yAxis$min, -0.48), identical(residual$yAxis$max, 0.61))
cal <- opt(vi_open(file.path(out, 'calibration.rds')))
stopifnot(identical(cal$series[[1]]$type, 'line'))
stopifnot(is.null(cal$series[[1]]$areaStyle))
stopifnot(identical(cal$xAxis$min, 0), identical(cal$xAxis$max, 1))
stopifnot(identical(cal$yAxis$min, 0), identical(cal$yAxis$max, 1))
stopifnot(all.equal(unlist(cal$series[[1]]$markLine$data[[1]][[1]]$coord), c(diagonal$x0[[1]], diagonal$y0[[1]])))
stopifnot(all.equal(unlist(cal$series[[1]]$markLine$data[[1]][[2]]$coord), c(diagonal$x1[[1]], diagonal$y1[[1]])))
roc_option <- opt(vi_open(file.path(out, 'roc.rds')))
stopifnot(identical(roc_option$series[[1]]$type, 'line'))
stopifnot(is.null(roc_option$series[[1]]$areaStyle))
stopifnot(identical(roc_option$xAxis$min, 0), identical(roc_option$yAxis$max, 1))
qq_option <- opt(vi_open(file.path(out, 'qq.rds')))
stopifnot(identical(qq_option$series[[1]]$type, 'scatter'))
stopifnot(identical(qq_option$series[[1]]$symbolSize, 12))
stopifnot(identical(qq_option$series[[1]]$itemStyle$borderColor, qq_option$backgroundColor))
cat('Public R create/save/reopen/export workflows; supplied columns exact\n')
