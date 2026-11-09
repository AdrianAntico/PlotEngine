# Probability geometry from ProbabilityEngine 2.5.3.
# Every ordinate is pe_pdf, pe_cdf, pe_sf, pe_hazard, or pe_quantile.
# The density curve glides between supplied scale frames. That paint is visual.
library(PlotEngine)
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
probability_density <- Lines(
  probability_curves, x = "x", y = "density", group = "law",
  TitleParams = TitleParams(text = paste0(
    "Returned densities. Standard moments ",
    paste(round(as.numeric(probability_moments), 4), collapse = ", ")
  ))
)
distribution_long <- rbindlist(list(
  probability_curves[, .(law, x, value = cdf, measure = "cdf")],
  probability_curves[, .(law, x, value = survival, measure = "survival")]
))
distribution_long[, series := paste(law, measure)]
probability_distribution <- Lines(
  distribution_long, x = "x", y = "value", group = "series",
  TitleParams = TitleParams(text = "Returned cdf and survival")
)
probability_hazard_chart <- Lines(
  probability_hazard, x = "x", y = "hazard", group = "law",
  TitleParams = TitleParams(text = "Returned hazard on finite ordinates")
)
probability_quantile_chart <- Lines(
  probability_quantiles, x = "p", y = "quantile", group = "law",
  TitleParams = TitleParams(text = "Returned quantiles")
)

surface_x <- seq(-3.5, 3.5, length.out = 29)
surface_sd <- seq(0.55, 1.65, length.out = 17)
probability_surface_dt <- rbindlist(lapply(surface_sd, function(sd) {
  revision <- pe_revision("normal", 0, sd)
  data.table(x = surface_x, sd = sd, density = pe_pdf(revision, surface_x))
}))
probability_surface <- Surface3D(
  probability_surface_dt, x = "x", y = "sd", z = "density",
  TitleParams = TitleParams(text = "Returned normal density over x and scale")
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
probability_motion <- World(
  probability_scale_dt,
  views = list(Lines(probability_scale_dt[time == 1L], x = "x", y = "z", group = "path")),
  time = "time", keys = "vertex", interval = 2000, loop = FALSE,
  autoplay = FALSE, show_controls = TRUE, playback_group = "probability-scale"
)
probability_board <- Display(
  list(
    density = probability_density, distribution = probability_distribution,
    hazard = probability_hazard_chart, quantile = probability_quantile_chart,
    surface = probability_surface
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(probability_board)
  print(probability_motion)
}
