# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen a saved network, change its theme, keep the supplied links.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
network <- vi_open(file.path(src, "network-circular.rds"))
sankey <- vi_open(file.path(src, "sankey-flows.rds"))
values <- function(chart) vapply(vi_plot_option(chart)$series[[1]]$links, function(z) z$value, numeric(1))
before <- values(network)
before_flow <- values(sankey)
before_paper <- vi_plot_option(network)$backgroundColor
edited <- vi_customize(network, theme = "aurora")
stopifnot(identical(values(network), before))
stopifnot(identical(values(sankey), before_flow))
stopifnot(identical(values(edited), before))
stopifnot(identical(before[[3]], 0))
stopifnot(identical(before_flow[[5]], 0))
stopifnot(!identical(vi_plot_option(edited)$backgroundColor, before_paper))
vi_save(edited, file.path(out, "network-reopened.rds"))
again <- vi_open(file.path(out, "network-reopened.rds"))
stopifnot(identical(values(again), before))
vi_save(again, file.path(out, "network-reopened.html"))
cat("reopened network on aurora\n")
