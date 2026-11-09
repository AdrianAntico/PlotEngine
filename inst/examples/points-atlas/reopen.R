# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen a saved points archive, edit presentation, keep the table.
library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
chart <- vi_open(file.path(src, 'point-cloud.rds'))
before <- lapply(chart$prepared$data, serialize, NULL)
edited <- vi_customize(chart, theme='editorial', symbol_size=18)
stopifnot(identical(vi_plot_option(chart)$series[[1]]$symbolSize, 12))
stopifnot(identical(vi_plot_option(edited)$series[[1]]$symbolSize, 18))
stopifnot(identical(vi_plot_option(edited)$series[[1]]$itemStyle$borderColor, vi_plot_option(edited)$backgroundColor))
stopifnot(identical(lapply(edited$prepared$data, serialize, NULL), before))
stopifnot(sum(is.na(edited$prepared$data$y)) == 1L)
vi_save(edited, file.path(out, 'point-reopened.rds'))
again <- vi_open(file.path(out, 'point-reopened.rds'))
stopifnot(identical(lapply(again$prepared$data, serialize, NULL), before))
stopifnot(identical(vi_plot_option(again)$series[[1]]$symbolSize, 18))
vi_save(again, file.path(out, 'point-reopened.html'))
cat('reopened', nrow(again$prepared$data), 'missing', sum(is.na(again$prepared$data$y)), '\n')
