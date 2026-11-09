# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen a saved histogram, edit the theme, keep the bins.
library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
hist <- vi_open(file.path(src, 'hist-width.rds'))
boxes <- vi_open(file.path(src, 'boxes.rds'))
before_bins <- hist$option$series[[1]]$data
before_boxes <- boxes$option$series[[1]]$data
before_paper <- hist$option$backgroundColor
edited <- vi_customize(hist, theme='aurora')
stopifnot(identical(hist$option$series[[1]]$data, before_bins))
stopifnot(identical(boxes$option$series[[1]]$data, before_boxes))
stopifnot(identical(edited$option$series[[1]]$data, before_bins))
stopifnot(!identical(edited$option$backgroundColor, before_paper))
stopifnot(identical(edited$option$series[[1]]$itemStyle$borderColor, edited$option$backgroundColor))
vi_save(edited, file.path(out, 'hist-reopened.rds'))
again <- vi_open(file.path(out, 'hist-reopened.rds'))
stopifnot(identical(again$option$series[[1]]$data, before_bins))
stopifnot(identical(again$option$backgroundColor, edited$option$backgroundColor))
vi_save(again, file.path(out, 'hist-reopened.html'))
cat('reopened', length(again$option$series[[1]]$data), 'bins\n')
