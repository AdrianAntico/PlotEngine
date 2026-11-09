# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process: reopen the Studio interval chart and apply Aurora.
# The saved chart contains the package tooltip. A later theme change authorizes that JavaScript.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

chart <- vi_open(file.path(src, "forest-sparse-studio.rds"))
before_estimate <- chart$option$series[[2]]$data[[1]]$viEstimate
before_lower <- chart$option$series[[2]]$data[[1]]$viLower
before_upper <- chart$option$series[[2]]$data[[1]]$viUpper
before_signed <- chart$option$series[[2]]$data[[2]]$viEstimate
before_coords <- chart$option$series[[1]]$data[[1]]$coords
before_paper <- chart$option$backgroundColor
edited <- vi_customize(chart, theme = "aurora")
stopifnot(identical(edited$option$series[[2]]$data[[1]]$viEstimate, before_estimate))
stopifnot(identical(edited$option$series[[2]]$data[[1]]$viLower, before_lower))
stopifnot(identical(edited$option$series[[2]]$data[[1]]$viUpper, before_upper))
stopifnot(identical(edited$option$series[[1]]$data[[1]]$coords, before_coords))
stopifnot(is.infinite(1 / edited$option$series[[2]]$data[[2]]$viEstimate))
stopifnot(1 / edited$option$series[[2]]$data[[2]]$viEstimate < 0)
stopifnot(identical(edited$option$series[[2]]$data[[2]]$viEstimate, before_signed))
stopifnot(identical(edited$option$title$subtext, "supplied interval; level unspecified · Reference 0"))
stopifnot(identical(edited$option$series[[2]]$markLine$label$show, FALSE))
stopifnot(identical(edited$option$series[[2]]$markLine$data[[1]]$xAxis, 0))
stopifnot(grepl("^aurora@", edited$controls$theme))
stopifnot(!identical(tolower(edited$option$backgroundColor), tolower(before_paper)))
aurora_colors <- vi_design_inspect(vi_designs(), "aurora")$settings$colors
stopifnot(identical(edited$option$series[[2]]$data[[2]]$itemStyle$color, aurora_colors[[2]]))
stopifnot(identical(edited$option$series[[1]]$data[[1]]$coords, before_coords))
vi_save(edited, file.path(out, "forest-reopened.rds"))
again <- vi_open(file.path(out, "forest-reopened.rds"))
stopifnot(identical(again$option$series[[2]]$data[[1]]$viEstimate, before_estimate))
vi_save(again, file.path(out, "forest-reopened.html"))

vectors <- vi_open(file.path(src, "vectors-sparse-studio.rds"))
vector_coords <- vectors$option$series[[1]]$data[[1]]$coords
night <- vi_customize(vectors, theme = "nocturne")
stopifnot(identical(night$option$series[[1]]$data[[1]]$coords, vector_coords))
stopifnot(identical(length(night$option$series[[1]]$data), length(vectors$option$series[[1]]$data)))
nocturne_colors <- vi_design_inspect(vi_designs(), "nocturne")$settings$colors
stopifnot(identical(night$option$series[[1]]$data[[2]]$lineStyle$color, nocturne_colors[[2]]))
stopifnot(grepl("^nocturne@", night$controls$theme))
vi_save(night, file.path(out, "vectors-reopened.rds"))
vi_save(vi_open(file.path(out, "vectors-reopened.rds")), file.path(out, "vectors-reopened.html"))

minimal <- vi_open(file.path(src, "forest-minimal.rds"))
minimal_estimate <- minimal$option$series[[2]]$data[[1]]$viEstimate
minimal_subtitle <- minimal$option$title$subtext
recolored <- vi_customize(minimal, theme = "ink")
stopifnot(identical(recolored$option$series[[2]]$data[[1]]$viEstimate, minimal_estimate))
stopifnot(identical(recolored$option$title$subtext, minimal_subtitle))
stopifnot(is.null(recolored$option$series[[2]]$markLine))
stopifnot(identical(recolored$option$series[[2]]$data[[1]]$itemStyle$color, vi_design_inspect(vi_designs(), "ink")$settings$colors[[1]]))
vi_save(recolored, file.path(out, "forest-minimal-reopened.rds"))
vi_save(vi_open(file.path(out, "forest-minimal-reopened.rds")), file.path(out, "forest-minimal-reopened.html"))
cat("reopened geometry charts\n")
