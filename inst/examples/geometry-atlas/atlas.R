# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. The tables are illustrative geometry fixtures.
# Vectors, intervals, compositions, and grid values are supplied. Nothing is estimated.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

read_table <- function(file, character_cols, numeric_cols) {
  data.table::fread(file.path(here, file), colClasses = list(character = character_cols, numeric = numeric_cols))
}
save_open <- function(chart, name) {
  path <- file.path(out, paste0(name, ".rds"))
  vi_save(chart, path)
  opened <- vi_open(path)
  vi_save(opened, file.path(out, paste0(name, ".html")))
  opened
}
same_number <- function(x, target) isTRUE(all.equal(as.numeric(x), target, tolerance = 1e-12))

sparse <- read_table("vectors-sparse.csv", "name", c("x", "y", "xend", "yend"))
wide <- read_table("vectors-wide.csv", "name", c("x", "y", "xend", "yend"))
grid_x <- rep(0:13, each = 10)
grid_y <- rep(0:9, times = 14)
dense_vectors <- data.table::data.table(
  name = sprintf("v-%03d", seq_along(grid_x)),
  x = grid_x, y = grid_y,
  xend = grid_x + 0.35,
  yend = grid_y + ifelse(grid_x %% 2L == 0L, 0.15, -0.15)
)

forest <- read_table("forest-sparse.csv", "label", c("estimate", "lower", "upper"))
forest[label == "beta", estimate := -0]
long_forest <- read_table("forest-long.csv", "label", c("estimate", "lower", "upper"))
many_forest <- data.table::data.table(
  label = sprintf("row %02d", 0:99),
  estimate = (0:99) / 10,
  lower = (0:99) / 10 - 0.15,
  upper = (0:99) / 10 + 0.2
)
many_forest[label == "row 00", estimate := 0]

ternary <- data.table::data.table(
  name = c("a only", "b only", "c only", "interior", "center"),
  a = c(1, 0, 0, 0.6, 1/3),
  b = c(0, 1, 0, 0.3, 1/3),
  c = c(0, 0, 1, 0.1, 1/3)
)
raw_parts <- data.table::data.table(name = c("unscaled", "corner"), a = c(0.2, 1), b = c(0.2, 0), c = c(0.2, 0))
ternary_n <- 40L
aa <- rep(seq(0.05, 0.55, length.out = 8), each = 5)
bb <- rep(seq(0.05, 0.35, length.out = 5), times = 8)
dense_parts <- data.table::data.table(name = sprintf("p-%02d", seq_len(ternary_n)), a = aa, b = bb, c = 1 - aa - bb)

field <- data.table::data.table(
  x = c(0, 1, 0, 1),
  y = c(0, 0, 1, 1),
  v = c(NA_real_, 1 + 2^-52, 0, -0)
)
descending <- data.table::data.table(
  x = rep(c(2, 1, 0), each = 3),
  y = rep(c(0, 1, 2), times = 3),
  v = c(0, 1, 2, 3, 0, 4, 5, 6, 1)
)

charts <- list(
  "vectors-sparse-studio" = Vectors(sparse, "x", "y", "xend", "yend", id = "name", TitleParams = TitleParams(text = "Supplied vectors"), design = "studio", height = 720),
  "vectors-dense-aurora" = Vectors(dense_vectors, "x", "y", "xend", "yend", id = "name", TitleParams = TitleParams(text = "Supplied dense vectors"), design = "aurora", height = 560),
  "vectors-wide-ink" = Vectors(wide, "x", "y", "xend", "yend", id = "name", TitleParams = TitleParams(text = "Supplied wide limits"), design = "ink", height = 560, native = list(xAxis = list(min = -1, max = 8), yAxis = list(min = -1, max = 1))),
  "forest-sparse-studio" = Forest(forest, "label", "estimate", "lower", "upper", reference = 0, TitleParams = TitleParams(text = "Supplied intervals"), x_label = "effect, supplied units", design = "studio", height = 520),
  "forest-long-editorial" = Forest(long_forest, "label", "estimate", "lower", "upper", reference = 0, TitleParams = TitleParams(text = "Supplied long labels"), x_label = "effect, supplied units", design = "editorial", height = 520),
  "forest-dense-nocturne" = Forest(many_forest, "label", "estimate", "lower", "upper", reference = 0, TitleParams = TitleParams(text = "Supplied dense intervals"), design = "nocturne", height = 560),
  "ternary-studio" = Ternary(ternary, "a", "b", "c", id = "name", TitleParams = TitleParams(text = "Supplied compositions"), design = "studio", height = 720),
  "ternary-raw-copper" = Ternary(raw_parts, "a", "b", "c", id = "name", TitleParams = TitleParams(text = "Supplied coordinates, not rescaled"), design = "copper", height = 720),
  "ternary-dense-ink" = Ternary(dense_parts, "a", "b", "c", id = "name", TitleParams = TitleParams(text = "Supplied dense compositions"), design = "ink", height = 560)
)
opened <- lapply(names(charts), function(name) save_open(charts[[name]], name))
names(opened) <- names(charts)

vectors <- opened[["vectors-sparse-studio"]]
stopifnot(identical(vectors$display$height, 720))
stopifnot(identical(vectors$option$series[[1]]$data[[1]]$name, "east"))
stopifnot(same_number(vectors$option$series[[1]]$data[[1]]$coords[[2]][[1]], 2))
stopifnot(same_number(vectors$option$series[[1]]$data[[2]]$coords[[2]][[2]], 1.5))
stopifnot(same_number(vectors$option$series[[1]]$data[[6]]$coords[[1]][[1]], vectors$option$series[[1]]$data[[6]]$coords[[2]][[1]]))
stopifnot(same_number(vectors$option$series[[1]]$symbolSize, 22))
stopifnot(same_number(vectors$option$series[[1]]$lineStyle$width, 3.2))
stopifnot(same_number(vectors$option$xAxis$max - vectors$option$xAxis$min, vectors$option$yAxis$max - vectors$option$yAxis$min))
stopifnot(vectors$option$xAxis$max - vectors$option$xAxis$min > 2.5)
stopifnot(identical(vectors$option$grid$width, 620))
stopifnot(identical(vectors$option$grid$height, 620))
stopifnot(!isTRUE(vectors$option$animation))
stopifnot(grepl("no analytical", vectors$metadata$geometry$interpolation, fixed = TRUE))

dense_v <- opened[["vectors-dense-aurora"]]
stopifnot(length(dense_v$option$series[[1]]$data) == 140L)
stopifnot(same_number(dense_v$option$series[[1]]$data[[140]]$coords[[1]][[1]], 13))
stopifnot(same_number(dense_v$option$series[[1]]$data[[140]]$coords[[2]][[1]], 13.35))
stopifnot(same_number(dense_v$option$series[[1]]$symbolSize, 4.5))
stopifnot(same_number(dense_v$option$series[[1]]$lineStyle$width, 1))

wide_v <- opened[["vectors-wide-ink"]]
stopifnot(identical(wide_v$option$xAxis$min, -1))
stopifnot(identical(wide_v$option$xAxis$max, 8))
stopifnot(identical(wide_v$option$yAxis$min, -1))
stopifnot(identical(wide_v$option$yAxis$max, 1))
stopifnot(is.null(wide_v$option$grid$width))
stopifnot(same_number(wide_v$option$series[[1]]$data[[1]]$coords[[2]][[1]], 6))

effects <- opened[["forest-sparse-studio"]]
beta <- effects$option$series[[2]]$data[[2]]
stopifnot(is.infinite(1 / beta$viEstimate))
stopifnot(1 / beta$viEstimate < 0)
stopifnot(is.na(effects$option$series[[2]]$data[[3]]$viLower))
stopifnot(is.na(effects$option$series[[2]]$data[[3]]$viUpper))
stopifnot(!any(vapply(effects$option$series[[1]]$data, function(item) identical(item$name, "gamma"), logical(1))))
stopifnot(same_number(effects$option$series[[2]]$data[[1]]$viEstimate, 1.25))
stopifnot(same_number(effects$option$series[[1]]$data[[1]]$coords[[1]][[1]], 0.8))
stopifnot(same_number(effects$option$series[[1]]$data[[1]]$coords[[2]][[1]], 1.7))
stopifnot(identical(effects$option$series[[2]]$markLine$data[[1]]$xAxis, 0))
stopifnot(identical(effects$option$title$subtext, "supplied interval; level unspecified · Reference 0"))
stopifnot(identical(effects$option$series[[2]]$markLine$label$show, FALSE))
stopifnot(!grepl("confidence", effects$option$title$subtext, ignore.case = TRUE))
stopifnot(identical(effects$option$xAxis$name, "effect, supplied units"))
stopifnot(same_number(effects$option$series[[2]]$symbolSize, 16))
stopifnot(same_number(effects$option$series[[1]]$lineStyle$width, 3.25))
stopifnot(isTRUE(effects$option$yAxis$inverse))

long_fx <- opened[["forest-long-editorial"]]
stopifnot(identical(vapply(long_fx$option$series[[2]]$data, function(item) item$name, ""), long_forest$label))
stopifnot(identical(long_fx$option$yAxis$axisLabel$overflow, "break"))
stopifnot(identical(long_fx$option$yAxis$axisLabel$width, 132))
stopifnot(!grepl("\n", long_fx$option$series[[2]]$data[[1]]$name, fixed = TRUE))

many_fx <- opened[["forest-dense-nocturne"]]
stopifnot(length(many_fx$option$series[[2]]$data) == 100L)
stopifnot(same_number(many_fx$option$series[[2]]$data[[1]]$viEstimate, 0))
stopifnot(same_number(many_fx$option$series[[2]]$data[[100]]$viEstimate, 9.9))
stopifnot(same_number(many_fx$option$series[[2]]$symbolSize, 5))
stopifnot(same_number(many_fx$option$series[[1]]$lineStyle$width, 1.1))

composition <- opened[["ternary-studio"]]
interior <- composition$option$series[[4]]$data[[4]]$value
stopifnot(same_number(interior[[1]], 0.3 + 0.05))
stopifnot(same_number(interior[[2]], sqrt(3) / 2 * 0.1))
stopifnot(same_number(interior[[3]], 0.6))
stopifnot(same_number(interior[[4]], 0.3))
stopifnot(same_number(interior[[5]], 0.1))
stopifnot(identical(composition$option$series[[4]]$data[[4]]$name, "interior"))
stopifnot(identical(composition$option$xAxis$min, -0.12))
stopifnot(identical(composition$option$xAxis$max, 1.12))
stopifnot(identical(composition$option$grid$width, 620))
stopifnot(!isTRUE(composition$option$xAxis$axisLine$show))
stopifnot(same_number(composition$option$series[[4]]$symbolSize, 18))

raw_chart <- opened[["ternary-raw-copper"]]
raw_value <- raw_chart$option$series[[4]]$data[[1]]$value
stopifnot(same_number(raw_value[[3]], 0.2))
stopifnot(same_number(raw_value[[4]], 0.2))
stopifnot(same_number(raw_value[[5]], 0.2))
stopifnot(same_number(raw_value[[1]], 0.3))
stopifnot(same_number(raw_value[[2]], sqrt(3) / 2 * 0.2))
stopifnot(!same_number(raw_value[[3]], 1/3))

dense_t <- opened[["ternary-dense-ink"]]
stopifnot(length(dense_t$option$series[[4]]$data) == 40L)
stopifnot(same_number(dense_t$option$series[[4]]$symbolSize, 11))
stopifnot(same_number(sum(unlist(dense_t$option$series[[4]]$data[[1]]$value[3:5])), 1))

views <- vi_surface_views(field, "x", "y", "v")
kept <- vi_design_apply(views$x_section, "aurora")
kept_values <- kept$option$series[[1]]$data
focused <- vi_customize(vi_design_apply(views$surface, "aurora"), title = "Focused surface")
stopifnot(identical(kept$option$series[[1]]$data, kept_values))
stopifnot(identical(focused$option$title$text, "Focused surface"))
stopifnot(is.na(focused$option$series[[1]]$data[[1]]$value[[3]]))

board <- SurfaceViews(field, "x", "y", "v", design = "aurora", height = 560)
desc_board <- SurfaceViews(descending, "x", "y", "v", design = "editorial", height = 560)
save_open(board, "surface-aurora")
save_open(desc_board, "surface-editorial")
surface <- vi_open(file.path(out, "surface-aurora.rds"))
stopifnot(inherits(surface, "vi_board"))
stopifnot(identical(surface$frame, "instrument"))
stopifnot(identical(surface$gap, "0px"))
stopifnot(identical(surface$panels[[1]]$colspan, 2L))
stopifnot(length(surface$panels) == 3L)
cell <- surface$panels[[1]]$widget$x$option$series[[1]]$data
stopifnot(is.na(cell[[1]]$value[[3]]))
stopifnot(same_number(cell[[2]]$value[[3]], 1 + 2^-52))
stopifnot(same_number(cell[[3]]$value[[3]], 0))
stopifnot(is.infinite(1 / cell[[4]]$value[[3]]))
stopifnot(1 / cell[[4]]$value[[3]] < 0)
stopifnot(!isTRUE(surface$panels[[1]]$widget$x$option$series[[1]]$smooth))
section <- surface$panels[[2]]$widget$x$option$series[[1]]$data
stopifnot(same_number(section[[2]][[2]], 1 + 2^-52))
desc <- vi_open(file.path(out, "surface-editorial.rds"))
stopifnot(identical(unlist(desc$panels[[1]]$widget$x$option$xAxis$data, use.names = FALSE), c("2", "1", "0")))
stopifnot(isTRUE(desc$panels[[2]]$widget$x$option$xAxis$inverse))
stopifnot(same_number(desc$panels[[1]]$widget$x$option$series[[1]]$data[[1]]$value[[3]], 0))

# Same supplied rows and the same mappings. Only the theme changes.
# The minimal call omits the theme. The public constructor applies nocturne.
themes <- c("studio", "nocturne", "editorial", "aurora", "copper", "ink")
theme_color <- function(name) vi_design_inspect(vi_designs(), name)$settings$colors[[1]]
vector_minimal <- Vectors(sparse, "x", "y", "xend", "yend")
save_open(vector_minimal, "vectors-minimal")
stopifnot(identical(vector_minimal$option$title$text, "Supplied vectors"))
stopifnot(vector_minimal$display$height == 720)
stopifnot(identical(vector_minimal$option$grid$width, 620))
stopifnot(identical(vector_minimal$option$series[[1]]$data[[1]]$name, "1"))
stopifnot(identical(tolower(vector_minimal$option$series[[1]]$data[[1]]$lineStyle$color), tolower(theme_color("nocturne"))))
for (theme in themes) {
  opened <- save_open(Vectors(sparse, "x", "y", "xend", "yend", design = theme), paste0("vectors-theme-", theme))
  stopifnot(identical(opened$option$series[[1]]$data[[1]]$coords, vector_minimal$option$series[[1]]$data[[1]]$coords))
  stopifnot(identical(opened$option$series[[1]]$data[[6]]$coords[[1]], opened$option$series[[1]]$data[[6]]$coords[[2]]))
  stopifnot(identical(tolower(opened$option$series[[1]]$data[[1]]$lineStyle$color), tolower(theme_color(theme))))
  stopifnot(identical(opened$option$title$text, "Supplied vectors"))
}
vector_custom <- save_open(Vectors(sparse, "x", "y", "xend", "yend", id = "name", TitleParams = TitleParams(text = "Named vectors"), height = 560, native = list(
  xAxis = list(min = -1, max = 4), yAxis = list(min = -1, max = 2)
)), "vectors-custom")
stopifnot(identical(vector_custom$option$series[[1]]$data[[1]]$name, "east"))
stopifnot(identical(tolower(vector_custom$option$series[[1]]$data[[1]]$lineStyle$color), tolower(theme_color("nocturne"))))
stopifnot(is.null(vector_custom$option$grid$width))
stopifnot(same_number(vector_custom$option$series[[1]]$data[[1]]$coords[[2]][[1]], 2))
stopifnot(identical(vector_custom$display$height, 560))

forest_minimal <- Forest(forest, "label", "estimate", "lower", "upper")
save_open(forest_minimal, "forest-minimal")
stopifnot(identical(forest_minimal$option$title$text, "Supplied effect intervals"))
stopifnot(identical(forest_minimal$option$title$subtext, "supplied interval; level unspecified"))
stopifnot(identical(forest_minimal$option$xAxis$name, "estimate"))
stopifnot(forest_minimal$display$height == 472)
stopifnot(is.null(forest_minimal$option$series[[2]]$markLine))
stopifnot(same_number(forest_minimal$option$series[[2]]$data[[1]]$viEstimate, 1.25))
stopifnot(is.infinite(1 / forest_minimal$option$series[[2]]$data[[2]]$viEstimate))
stopifnot(1 / forest_minimal$option$series[[2]]$data[[2]]$viEstimate < 0)
for (theme in themes) {
  opened <- save_open(Forest(forest, "label", "estimate", "lower", "upper", design = theme), paste0("forest-theme-", theme))
  stopifnot(same_number(opened$option$series[[2]]$data[[1]]$viEstimate, 1.25))
  stopifnot(identical(opened$option$series[[2]]$data[[1]]$itemStyle$color, theme_color(theme)))
  stopifnot(identical(opened$option$title$subtext, "supplied interval; level unspecified"))
  stopifnot(is.null(opened$option$series[[2]]$markLine))
}
forest_custom <- save_open(Forest(forest, "label", "estimate", "lower", "upper", reference = 0, TitleParams = TitleParams(text = "Supplied intervals"), x_label = "effect, supplied units", color = "#7c3aed", point_size = 14, line_width = 5, height = 520), "forest-custom")
stopifnot(identical(forest_custom$option$title$subtext, "supplied interval; level unspecified · Reference 0"))
stopifnot(identical(forest_custom$option$xAxis$name, "effect, supplied units"))
stopifnot(identical(forest_custom$option$series[[2]]$markLine$data[[1]]$xAxis, 0))
stopifnot(identical(forest_custom$option$series[[2]]$itemStyle$color, "#7c3aed"))
stopifnot(is.null(forest_custom$option$series[[2]]$data[[1]]$itemStyle$color))
stopifnot(same_number(forest_custom$option$series[[2]]$data[[1]]$viEstimate, 1.25))
stopifnot(identical(forest_custom$display$height, 520))

ternary_minimal <- Ternary(ternary, "a", "b", "c")
save_open(ternary_minimal, "ternary-minimal")
stopifnot(identical(ternary_minimal$option$title$text, "Supplied compositions"))
stopifnot(ternary_minimal$display$height == 720)
stopifnot(identical(ternary_minimal$option$grid$width, 620))
stopifnot(identical(ternary_minimal$option$series[[4]]$data[[4]]$name, "4"))
stopifnot(same_number(ternary_minimal$option$series[[4]]$data[[4]]$value[[3]], 0.6))
stopifnot(same_number(ternary_minimal$option$series[[4]]$data[[4]]$value[[4]], 0.3))
stopifnot(same_number(ternary_minimal$option$series[[4]]$data[[4]]$value[[5]], 0.1))
for (theme in themes) {
  opened <- save_open(Ternary(ternary, "a", "b", "c", design = theme), paste0("ternary-theme-", theme))
  stopifnot(same_number(opened$option$series[[4]]$data[[4]]$value[[3]], 0.6))
  stopifnot(identical(opened$option$series[[4]]$data[[1]]$itemStyle$color, theme_color(theme)))
  stopifnot(identical(opened$option$series[[4]]$data[[4]]$name, "4"))
}
ternary_custom <- save_open(Ternary(ternary, "a", "b", "c", id = "name", TitleParams = TitleParams(text = "Named fractions"), color = "#aa0000", point_size = 20, height = 560), "ternary-custom")
stopifnot(identical(ternary_custom$option$series[[4]]$data[[4]]$name, "interior"))
stopifnot(same_number(ternary_custom$option$series[[4]]$data[[4]]$value[[1]], 0.3 + 0.05))
stopifnot(identical(ternary_custom$option$series[[4]]$itemStyle$color, "#aa0000"))
stopifnot(is.null(ternary_custom$option$series[[4]]$data[[4]]$itemStyle$color))
stopifnot(identical(ternary_custom$option$grid$width, 520))
stopifnot(identical(ternary_custom$display$height, 560))

surface_cell <- function(board, index) board$panels[[1]]$widget$x$option$series[[1]]$data[[index]]$value[[3]]
surface_minimal <- SurfaceViews(field, "x", "y", "v")
save_open(surface_minimal, "surface-minimal")
stopifnot(identical(surface_minimal$panels[[1]]$height, "562px"))
stopifnot(identical(surface_minimal$panels[[2]]$height, "302px"))
stopifnot(identical(surface_minimal$panels[[1]]$widget$x$option$grid$width, 372L))
stopifnot(identical(surface_minimal$panels[[1]]$widget$x$option$grid$top, 112L))
stopifnot(is.na(surface_cell(surface_minimal, 1)))
stopifnot(same_number(surface_cell(surface_minimal, 2), 1 + 2^-52))
stopifnot(same_number(surface_cell(surface_minimal, 3), 0))
stopifnot(is.infinite(1 / surface_cell(surface_minimal, 4)))
stopifnot(1 / surface_cell(surface_minimal, 4) < 0)
surface_ramp <- function(board) {
  scale <- board$panels[[1]]$widget$x$option$visualMap
  if (is.null(names(scale))) scale <- scale[[1]]
  unlist(scale$inRange$color)
}
surface_aurora <- NULL
for (theme in themes) {
  opened <- save_open(SurfaceViews(field, "x", "y", "v", design = theme), paste0("surface-theme-", theme))
  if (identical(theme, "aurora")) surface_aurora <- opened
  stopifnot(is.na(surface_cell(opened, 1)))
  stopifnot(same_number(surface_cell(opened, 2), 1 + 2^-52))
  stopifnot(identical(opened$panels[[1]]$widget$x$option$grid$width, 372L))
  stopifnot(identical(opened$panels[[1]]$height, "562px"))
}
stopifnot(!identical(surface_ramp(surface_minimal), surface_ramp(surface_aurora)))
surface_custom <- save_open(SurfaceViews(field, "x", "y", "v", height = 560), "surface-custom")
stopifnot(identical(surface_custom$panels[[1]]$height, "437px"))
stopifnot(identical(surface_custom$panels[[2]]$height, "235px"))
stopifnot(identical(surface_custom$panels[[1]]$widget$x$option$grid$width, 240L))
stopifnot(same_number(surface_cell(surface_custom, 2), 1 + 2^-52))

cat("Public R geometry create/save/reopen/export; supplied coordinates exact\n")
