# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Fresh process. Authored camera and supplied coordinates survive reopen.
# A later theme change authorizes the package tooltip JavaScript.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
args <- commandArgs(trailingOnly = TRUE)
src <- args[[1]]
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

surface <- vi_open(file.path(src, "surface-minimal.rds"))
before <- surface$option$series[[1]]$data
before_distance <- surface$option$grid3D$viewControl$distance
before_alpha <- surface$option$grid3D$viewControl$alpha
stopifnot(before_distance == 180)
stopifnot(before_alpha == 24)
night <- vi_customize(surface, theme = "nocturne")
stopifnot(identical(night$option$series[[1]]$data, before))
stopifnot(night$option$grid3D$viewControl$distance == before_distance)
stopifnot(night$option$grid3D$viewControl$alpha == before_alpha)
stopifnot(!identical(night$option$grid3D$environment, surface$option$grid3D$environment))
vi_save(night, file.path(out, "surface-reopened.rds"))
again <- vi_open(file.path(out, "surface-reopened.rds"))
stopifnot(identical(again$option$series[[1]]$data, before))
stopifnot(again$option$grid3D$viewControl$distance == 180)
vi_save(again, file.path(out, "surface-reopened.html"))

points <- vi_open(file.path(src, "points-minimal.rds"))
point_data <- points$option$series[[1]]$data
edited <- vi_customize(surface, title = "Edited surface")
stopifnot(identical(points$option$series[[1]]$data, point_data))
stopifnot(identical(edited$option$series[[1]]$data, before))
bars <- Bars(data.frame(region = c("N", "S"), orders = c(1, 2)), "region", "orders")
bar_source <- bars$option$dataset
stopifnot(identical(vi_customize(edited, theme = "ink")$option$series[[1]]$data, before))
stopifnot(identical(bars$option$dataset, bar_source))

custom <- vi_open(file.path(src, "surface-custom.rds"))
stopifnot(custom$option$grid3D$viewControl$distance == 260)
stopifnot(custom$option$grid3D$viewControl$alpha == 32)
stopifnot(identical(custom$option$series[[1]]$data, before))
vectors <- vi_open(file.path(src, "vectors-custom.rds"))
stopifnot(identical(vectors$option$series[[1]]$lineStyle$color, "#7c3aed"))
stopifnot(identical(vectors$option$series[[1]]$data[2, ], c(0.4, 0.1, 0.2)))
cat("reopen-r ok\n")
