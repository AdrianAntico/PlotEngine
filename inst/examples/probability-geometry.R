# Probability geometry from ProbabilityEngine 2.5.3.
# Every ordinate is pe_pdf, pe_cdf, pe_sf, pe_hazard, or pe_quantile.
# The density curve glides between supplied scale frames. That paint is visual.
library(VisualizationIntelligence)
library(ProbabilityEngine)
library(data.table)

probability_standard <- pe_revision("normal", 0, 1)
probability_truncated <- pe_truncate(probability_standard, -1.5, 1.5)
probability_affine <- pe_transform(probability_standard, "affine", a = 0.4, b = 1.2)
probability_grid <- seq(-4, 4, length.out = 161)

probability_curve <- function(name, revision, x) {
  data.table(
    law = name,
    x = x,
    density = pe_pdf(revision, x),
    cdf = pe_cdf(revision, x),
    survival = pe_sf(revision, x),
    hazard = pe_hazard(revision, x)
  )
}
probability_curves <- rbindlist(list(
  probability_curve("standard", probability_standard, probability_grid),
  probability_curve("truncated", probability_truncated, probability_grid),
  probability_curve("affine", probability_affine, probability_grid)
))
if (any(!is.finite(probability_curves$density)) || any(!is.finite(probability_curves$cdf))) {
  stop("ProbabilityEngine returned a non-finite density or cdf.")
}
probability_hazard <- probability_curves[is.finite(hazard)]
probability_quantiles <- rbindlist(lapply(c("standard", "truncated", "affine"), function(name) {
  revision <- switch(name,
    standard = probability_standard,
    truncated = probability_truncated,
    affine = probability_affine
  )
  p <- seq(0.02, 0.98, by = 0.02)
  data.table(law = name, p = p, quantile = pe_quantile(revision, p))
}), fill = TRUE)
if (any(!is.finite(probability_quantiles$quantile))) {
  stop("ProbabilityEngine returned a non-finite quantile.")
}

probability_moments <- pe_moments(probability_standard)
probability_density <- vi_line(
  probability_curves, "x", "density", group = "law",
  title = paste0(
    "Returned densities. Standard moments ",
    paste(round(as.numeric(probability_moments), 4), collapse = ", ")
  ),
  x_label = "x", y_label = "Density",
  x_min = -4, x_max = 4, y_min = 0, legend = "bottom",
  theme = "midnight", native = list(animation = FALSE)
)
distribution_long <- rbindlist(list(
  probability_curves[, .(law, x, value = cdf, measure = "cdf")],
  probability_curves[, .(law, x, value = survival, measure = "survival")]
))
distribution_long[, series := paste(law, measure)]
probability_distribution <- vi_line(
  distribution_long, "x", "value", group = "series",
  title = "Returned cdf and survival",
  x_label = "x", y_label = "Probability",
  x_min = -4, x_max = 4, y_min = 0, y_max = 1, legend = "bottom",
  native = list(animation = FALSE)
)
probability_hazard_chart <- vi_line(
  probability_hazard, "x", "hazard", group = "law",
  title = "Returned hazard on finite ordinates",
  x_label = "x", y_label = "Hazard",
  x_min = -4, x_max = 4, y_min = 0, legend = "bottom",
  native = list(animation = FALSE)
)
probability_quantile_chart <- vi_line(
  probability_quantiles, "p", "quantile", group = "law",
  title = "Returned quantiles",
  x_label = "Probability", y_label = "Quantile",
  x_min = 0, x_max = 1, legend = "bottom",
  native = list(animation = FALSE)
)

surface_x <- seq(-3.5, 3.5, length.out = 29)
surface_sd <- seq(0.55, 1.65, length.out = 17)
probability_surface_dt <- rbindlist(lapply(surface_sd, function(sd) {
  revision <- pe_revision("normal", 0, sd)
  data.table(x = surface_x, sd = sd, density = pe_pdf(revision, surface_x))
}))
probability_surface <- vi_surface_3d(
  probability_surface_dt, "x", "sd", "density",
  title = "Returned normal density over x and scale",
  x_label = "x", y_label = "Scale", z_label = "Density",
  xlim = c(-3.5, 3.5), ylim = c(0.55, 1.65), zlim = c(0, 0.8),
  native = list(visualMap = list(min = 0, max = 0.8), grid3D = list(viewControl = list(distance = 180)))
)

scale_frames <- c(0.6, 0.9, 1.25, 1.6)
scale_x <- seq(-3.5, 3.5, length.out = 41)
probability_scale_dt <- rbindlist(lapply(seq_along(scale_frames), function(i) {
  sd <- scale_frames[[i]]
  revision <- pe_revision("normal", 0, sd)
  data.table(
    time = i,
    path = "density",
    vertex = seq_along(scale_x),
    x = scale_x,
    y = 0,
    z = pe_pdf(revision, scale_x),
    sd = sd
  )
}))
probability_scale_dt[, time := as.integer(time)]
probability_scale_dt[, vertex := as.integer(vertex)]
probability_scale_frames <- vi_prepare_frames(probability_scale_dt, "time", "vertex")
probability_motion <- vi_evolution(
  function(frame) {
    sd <- frame$data$sd[[1]]
    vi_path_3d(
      frame, "x", "y", "z", "path",
      title = paste0("Supplied density at scale ", format(sd, digits = 3)),
      x_label = "x", y_label = "y", z_label = "Density",
      xlim = c(-3.5, 3.5), ylim = c(-0.2, 0.2), zlim = c(0, 0.75),
      native = list(
        viVisualMotion = "matched-vertices",
        grid3D = list(viewControl = list(distance = 170))
      )
    )
  },
  probability_scale_frames,
  labels = paste0("Scale ", format(scale_frames, digits = 3)),
  interval = 2000, loop = FALSE, autoplay = FALSE, show_controls = TRUE,
  playback_group = "probability-scale", elementId = "probability-motion"
)

probability_board <- vi_board(list(
  vi_panel(probability_density, row = 1L, col = 1L, height = "420px"),
  vi_panel(probability_distribution, row = 1L, col = 2L, height = "420px"),
  vi_panel(probability_hazard_chart, row = 2L, col = 1L, height = "400px"),
  vi_panel(probability_quantile_chart, row = 2L, col = 2L, height = "400px"),
  vi_panel(probability_surface, row = 3L, col = 1L, height = "520px"),
  vi_panel(probability_motion, row = 3L, col = 2L, height = "520px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(probability_board))
}
