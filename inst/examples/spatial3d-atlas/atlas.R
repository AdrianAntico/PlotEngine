# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The tables are illustrative 3D fixtures.
# Surfaces, points, paths, and vectors are supplied. Nothing is estimated.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
themes <- c("studio", "nocturne", "editorial", "aurora", "copper", "ink")

surface <- data.table::CJ(x = 0:4, y = 0:3)
surface[, z := round(((x - 2) * (y - 1.5)) / 3, 4)]
points <- data.table::data.table(
  name = sprintf("p%02d", 1:12),
  x = c(0, 0.4, 1.1, 1.8, 2.4, 3.0, 3.6, 4.2, 0.8, 2.1, 3.3, 4.6),
  y = c(0, 0.6, 0.2, 1.4, 0.8, 1.8, 1.1, 2.4, 2.2, 2.8, 0.4, 1.6),
  z = c(0.2, 1.1, 0.4, 2.2, 1.4, 2.8, 0.7, 3.1, 1.8, 0.9, 2.4, 1.2),
  mass = c(1, 2, 1, 4, 3, 5, 2, 4, 3, 1, 5, 2)
)
points[name == "p01", x := 1 / -Inf]
path <- data.table::data.table(
  path = rep(c("east", "north"), each = 8),
  x = c(0, 0.6, 1.2, 1.8, 2.4, 3.0, 3.6, 4.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2),
  y = c(0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0, 0.4, 0.8, 1.2, 1.6, 2.0, 2.4, 2.8),
  z = c(0, 0.8, 1.4, 0.6, 1.8, 2.2, 1.0, 0.4, 0.2, 0.6, 1.2, 1.6, 1.1, 0.7, 1.4, 2.0)
)
vectors <- data.table::data.table(
  name = c("short", "east", "up", "diagonal", "west", "tall"),
  x = c(0, 1, 2, 3, 4, 1.5),
  y = c(0, 0.2, 1, 0.4, 1.6, 2),
  z = c(0, 0.2, 0.4, 0.2, 0.8, 0.2),
  xe = c(0.4, 3.2, 2, 4.2, 2.2, 1.5),
  ye = c(0.1, 0.2, 1, 1.8, 1.6, 2),
  ze = c(0.2, 0.6, 2.4, 1.6, 0.2, 3.2)
)
dense_x <- rep(seq(0, 4, length.out = 40), each = 40)
dense_y <- rep(seq(0, 3, length.out = 40), times = 40)
dense_points <- data.table::data.table(x = dense_x, y = dense_y, z = round((dense_x - 2)^2 / 8 + dense_y / 5, 4))
grid_x <- rep(0:19, each = 12)
grid_y <- rep(seq(0, 2.2, length.out = 12), times = 20)
dense_vectors <- data.table::data.table(
  x = grid_x / 4, y = grid_y, z = 0,
  xe = grid_x / 4 + 0.12, ye = grid_y + 0.04, ze = 0.35 + (grid_x %% 5) * 0.05
)

save_open <- function(chart, name) {
  rds <- file.path(out, paste0(name, ".rds"))
  vi_save(chart, rds)
  opened <- vi_open(rds)
  vi_save(opened, file.path(out, paste0(name, ".html")))
  opened
}
same_grid <- function(a, b) identical(a$option$series[[1]]$data, b$option$series[[1]]$data)

charts <- list(
  "surface-minimal" = Surface3D(surface, "x", "y", "z"),
  "points-minimal" = vi_points_3d(points, "x", "y", "z"),
  "path-minimal" = vi_path_3d(path, "x", "y", "z", "path"),
  "vectors-minimal" = vi_vectors_3d(vectors, "x", "y", "z", "xe", "ye", "ze")
)
for(theme in themes) {
  charts[[paste0("surface-", theme)]] <- Surface3D(surface, "x", "y", "z", design = theme)
  charts[[paste0("points-", theme)]] <- vi_points_3d(points, "x", "y", "z", design = theme)
  charts[[paste0("path-", theme)]] <- vi_path_3d(path, "x", "y", "z", "path", design = theme)
  charts[[paste0("vectors-", theme)]] <- vi_vectors_3d(vectors, "x", "y", "z", "xe", "ye", "ze", design = theme)
}
charts[["surface-custom"]] <- Surface3D(
  surface, "x", "y", "z", TitleParams = TitleParams(text = "Supplied elevation"),
  x_label = "easting", y_label = "northing", z_label = "elevation, m",
  height = 640, camera_distance = 260,
  native = list(grid3D = list(viewControl = list(alpha = 32, beta = 50, distance = 260)))
)
charts[["points-custom"]] <- vi_points_3d(
  points, "x", "y", "z", color = "mass", size = "mass", id = "name",
  title = "Supplied observations", x_label = "easting", y_label = "northing", z_label = "elevation, m",
  design = "editorial",
  native = list(grid3D = list(viewControl = list(alpha = 28, beta = 46, distance = 210)))
)
charts[["path-custom"]] <- vi_path_3d(
  path, "x", "y", "z", "path", colors = c("#aa0000", "#0e8f7a"), width = 4,
  title = "Supplied trajectories", design = "copper",
  native = list(grid3D = list(viewControl = list(alpha = 36, beta = 24, distance = 220)))
)
charts[["vectors-custom"]] <- vi_vectors_3d(
  vectors, "x", "y", "z", "xe", "ye", "ze", id = "name", color = "#7c3aed", width = 3,
  title = "Supplied vectors", design = "aurora",
  native = list(grid3D = list(viewControl = list(alpha = 20, beta = 55, distance = 200)))
)

t0 <- proc.time()
charts[["points-dense"]] <- vi_points_3d(dense_points, "x", "y", "z", design = "studio")
points_sec <- (proc.time() - t0)[["elapsed"]]
t0 <- proc.time()
charts[["vectors-dense"]] <- vi_vectors_3d(dense_vectors, "x", "y", "z", "xe", "ye", "ze", design = "nocturne")
vectors_sec <- (proc.time() - t0)[["elapsed"]]

opened <- lapply(names(charts), function(name) save_open(charts[[name]], name))
names(opened) <- names(charts)
stopifnot(same_grid(opened[["surface-minimal"]], opened[["surface-studio"]]))
for(theme in themes) stopifnot(same_grid(opened[["surface-minimal"]], opened[[paste0("surface-", theme)]]))
stopifnot(same_grid(opened[["surface-minimal"]], opened[["surface-custom"]]))
stopifnot(identical(opened[["points-minimal"]]$option$series[[1]]$data, opened[["points-nocturne"]]$option$series[[1]]$data))
stopifnot(identical(opened[["path-minimal"]]$option$series[[1]]$data, opened[["path-ink"]]$option$series[[1]]$data))
stopifnot(identical(opened[["vectors-minimal"]]$option$series[[1]]$data, opened[["vectors-aurora"]]$option$series[[1]]$data))
stopifnot(identical(opened[["vectors-custom"]]$option$series[[1]]$lineStyle$color, "#7c3aed"))
stopifnot(identical(opened[["path-custom"]]$option$series[[1]]$lineStyle$color, "#aa0000"))
stopifnot(opened[["surface-minimal"]]$option$grid3D$viewControl$distance == 180)
stopifnot(opened[["surface-custom"]]$option$grid3D$viewControl$distance == 260)
stopifnot(opened[["surface-custom"]]$option$grid3D$viewControl$alpha == 32)
held <- opened[["points-minimal"]]$option$series[[1]]$data[1, 1]
stopifnot(held == 0 && is.infinite(1 / held) && 1 / held < 0)
stopifnot(nrow(opened[["points-dense"]]$option$series[[1]]$data) == 1600)
stopifnot(length(opened[["vectors-dense"]]$option$series) == 242)
incomplete <- data.table::copy(surface)[1:3]
stopifnot(inherits(tryCatch(vi_surface_3d(incomplete, "x", "y", "z"), error = function(e) e), "vi_data_error"))
writeLines(c(
  paste("points-dense-constructor-seconds", points_sec),
  paste("vectors-dense-constructor-seconds", vectors_sec),
  "rows-points-dense 1600",
  "rows-vectors-dense 240"
), file.path(out, "timings.txt"))
cat("atlas-r", length(opened), "points", points_sec, "vectors", vectors_sec, "\n")
