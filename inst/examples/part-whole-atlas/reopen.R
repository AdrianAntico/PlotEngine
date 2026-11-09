# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen a saved donut, edit the theme, keep the slices and the funnel.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
donut <- vi_open(file.path(src, "donut.rds"))
funnel <- vi_open(file.path(src, "funnel-order.rds"))
before <- donut$option$series[[1]]$data
before_funnel <- vi_plot_option(funnel)$series[[1]]$data
before_paper <- donut$option$backgroundColor
edited <- vi_customize(donut, theme = "editorial")
stopifnot(identical(donut$option$series[[1]]$data, before))
stopifnot(identical(vi_plot_option(funnel)$series[[1]]$data, before_funnel))
stopifnot(identical(edited$option$series[[1]]$data, before))
stopifnot(identical(edited$option$series[[1]]$radius, c("58%", "72%")))
stopifnot(!identical(edited$option$backgroundColor, before_paper))
stopifnot(identical(edited$option$series[[1]]$itemStyle$borderColor, edited$option$backgroundColor))
vi_save(edited, file.path(out, "donut-reopened.rds"))
again <- vi_open(file.path(out, "donut-reopened.rds"))
stopifnot(identical(again$option$series[[1]]$data, before))
stopifnot(identical(again$option$backgroundColor, edited$option$backgroundColor))
vi_save(again, file.path(out, "donut-reopened.html"))
cat("reopened", length(before), "slices\n")
