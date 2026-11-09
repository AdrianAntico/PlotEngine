# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen the Studio chart and apply Aurora.
# The saved chart contains the package tooltip. A later theme change authorizes that JavaScript.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
chart <- vi_open(file.path(src, "small-studio.rds"))
before_alpha <- chart$option$dataset[[1]]$source$alpha
before_beta <- chart$option$dataset[[1]]$source$beta
before_gamma <- chart$option$dataset[[1]]$source$gamma
before_paper <- chart$option$backgroundColor
edited <- vi_customize(chart, theme = "aurora")
stopifnot(identical(edited$option$dataset[[1]]$source$alpha, before_alpha))
stopifnot(identical(edited$option$dataset[[1]]$source$beta, before_beta))
stopifnot(identical(edited$option$dataset[[1]]$source$gamma, before_gamma))
stopifnot(identical(edited$option$dataset[[1]]$source$alpha[[1]], 0))
stopifnot(identical(edited$option$dataset[[1]]$source$beta[[4]], 0))
stopifnot(is.null(edited$option$parallelAxis[[1]]$min))
stopifnot(identical(edited$option$title$subtext, "Each axis keeps its supplied range"))
stopifnot(grepl("^aurora@", edited$controls$theme))
stopifnot(!identical(tolower(edited$option$backgroundColor), tolower(before_paper)))
vi_save(edited, file.path(out, "small-reopened.rds"))
again <- vi_open(file.path(out, "small-reopened.rds"))
stopifnot(identical(again$option$dataset[[1]]$source$alpha, before_alpha))
vi_save(again, file.path(out, "small-reopened.html"))
cat("reopened parallel chart on aurora\n")
