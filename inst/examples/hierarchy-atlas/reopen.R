# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen a saved treemap, change its theme, keep the supplied nodes.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
treemap <- vi_open(file.path(src, "treemap-shallow.rds"))
sunburst <- vi_open(file.path(src, "sunburst-shallow.rds"))
before <- vi_plot_option(treemap)$series[[1]]$data
before_sun <- vi_plot_option(sunburst)$series[[1]]$data
before_paper <- vi_plot_option(treemap)$backgroundColor
edited <- vi_customize(treemap, theme = "editorial")
stopifnot(identical(vi_plot_option(treemap)$series[[1]]$data, before))
stopifnot(identical(vi_plot_option(sunburst)$series[[1]]$data, before_sun))
stopifnot(identical(vi_plot_option(edited)$series[[1]]$data, before))
stopifnot(identical(vi_plot_option(edited)$series[[1]]$data[[1]]$children[[1]]$value, 46))
stopifnot(!identical(vi_plot_option(edited)$backgroundColor, before_paper))
stopifnot(identical(vi_plot_option(edited)$series[[1]]$levels[[2]]$itemStyle$borderColor, vi_plot_option(edited)$backgroundColor))
vi_save(edited, file.path(out, "treemap-reopened.rds"))
again <- vi_open(file.path(out, "treemap-reopened.rds"))
stopifnot(identical(vi_plot_option(again)$series[[1]]$data, before))
vi_save(again, file.path(out, "treemap-reopened.html"))
cat("reopened treemap on editorial\n")
