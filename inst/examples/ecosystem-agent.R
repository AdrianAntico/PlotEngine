# Archived demonstration. Not current instructions. Current calls are Discover(), exported constructors, Update(), Display(), World(), Save(), Open(), and Export().
# Intent, discovery, supplied package returns, a rendered board, then a presentation change.
# The Intelligence calls live in the package examples. This script does not recompute them.
library(PlotEngine)
library(data.table)

agent_example_env <- function(file) {
  path <- system.file("examples", file, package = "PlotEngine")
  if (!nzchar(path)) stop("Install PlotEngine before running this example.", call. = FALSE)
  env <- new.env(parent = globalenv())
  sys.source(path, env)
  env
}

agent_discover <- function(intent, id) {
  hit <- vi_discover(intent, limit = 8)[[1]]
  if (!identical(hit$id, id)) stop("Discovery did not lead with ", id, ".", call. = FALSE)
  hit
}

ranking_env <- agent_example_env("ranking-stability.R")
ranking_tables <- vi_experience_tables("experience.ranking", list(
  point = ranking_env$ranking_point,
  best = ranking_env$ranking_best,
  expected = ranking_env$ranking_expected,
  pairs = ranking_env$ranking_pairs,
  copula = ranking_env$ranking_copula
))
ranking_hit <- agent_discover("ranking uncertainty changes the preferred alternative", "experience.ranking")
ranking_board <- vi_spec_render(ranking_hit$constructors[[1]]$minimal_spec, ranking_tables, render = FALSE)
ranking_bar <- ranking_hit$constructors[[2]]$minimal_spec
ranking_args <- ranking_bar$args
ranking_args$title <- "Preferred alternative under the returned uncertainty"
ranking_changed <- vi_spec_modify(ranking_bar, args = ranking_args)
ranking_chart <- vi_spec_render(ranking_changed, ranking_tables, render = FALSE)

math_env <- agent_example_env("mathematical-structure.R")
math_tables <- vi_experience_tables("experience.mathematical", list(
  runs = list(rk4 = math_env$math_rk4, euler = math_env$math_euler),
  eigen = math_env$math_eigen,
  sensitivity = math_env$math_sensitivity
))
math_hit <- agent_discover("returned mathematical trajectory eigenvalues and step sensitivity", "experience.mathematical")
math_board <- vi_spec_render(math_hit$constructors[[1]]$minimal_spec, math_tables, render = FALSE)

structural_env <- agent_example_env("structural-decomposition.R")
structural_tables <- vi_experience_tables("experience.structural", list(
  fits = list(strong = structural_env$structural_strong, mild = structural_env$structural_mild),
  refused = structural_env$structural_weak,
  indicators = structural_env$structural_supplied
))
structural_hit <- agent_discover("explain structural decomposition and identification limitations", "experience.structural")
structural_board <- vi_spec_render(structural_hit$constructors[[1]]$minimal_spec, structural_tables, render = FALSE)
structural_line <- structural_hit$constructors[[3]]$minimal_spec
structural_indicators <- vi_spec_render(structural_line, structural_tables, render = FALSE)

survey_env <- agent_example_env("survey-population.R")
survey_estimates <- c(
  lapply(names(survey_env$survey_matched), function(name) {
    list(design = "weights sum to N", method = name, fit = survey_env$survey_matched[[name]])
  }),
  lapply(names(survey_env$survey_heavy), function(name) {
    list(design = "weights above N", method = name, fit = survey_env$survey_heavy[[name]])
  })
)
survey_tables <- vi_experience_tables("experience.survey", list(estimates = survey_estimates))
survey_hit <- agent_discover("survey estimates under different weighting assumptions", "experience.survey")
survey_board <- vi_spec_render(survey_hit$constructors[[1]]$minimal_spec, survey_tables, render = FALSE)

forecast_env <- agent_example_env("regime-forecast.R")
forecast_scenario <- function(name, value) {
  fit <- forecast_env$forecast_fit[[name]]
  list(
    value = value,
    regime = fit$regime_path,
    sigma = forecast_env$forecast_garch[[name]]$sigma,
    transition = if (is.matrix(fit$transition)) fit$transition else NULL
  )
}
forecast_tables <- vi_experience_tables("experience.forecast", list(
  scenarios = list(
    separated = forecast_scenario("separated", forecast_env$forecast_separated),
    quiet = forecast_scenario("quiet", forecast_env$forecast_quiet)
  )
))
forecast_hit <- agent_discover("returned regime path and sigma forecast", "experience.forecast")
forecast_sigma <- forecast_hit$constructors[[2]]$minimal_spec
quiet <- forecast_tables$sigma_limits[scenario == "quiet"]
forecast_sigma_args <- forecast_sigma$args
forecast_sigma_args$title <- "Quiet returned sigma. The axis pad is visual."
forecast_sigma_args$y_min <- quiet$ymin
forecast_sigma_args$y_max <- quiet$ymax
forecast_sigma_changed <- vi_spec_modify(forecast_sigma, args = forecast_sigma_args)
forecast_quiet <- forecast_tables
forecast_quiet$sigma <- forecast_tables$sigma[scenario == "quiet"]
forecast_sigma_chart <- vi_spec_render(forecast_sigma_changed, forecast_quiet, render = FALSE)

agent_experience <- list(
  ranking_board = ranking_board,
  ranking_chart = ranking_chart,
  ranking_tables = ranking_tables,
  math_board = math_board,
  structural_board = structural_board,
  structural_indicators = structural_indicators,
  survey_board = survey_board,
  forecast_sigma_chart = forecast_sigma_chart,
  forecast_tables = forecast_tables
)

agent_args <- commandArgs(trailingOnly = TRUE)
if (length(agent_args)) {
  out <- agent_args[[1]]
  if (dir.exists(out)) stop("Choose a new output directory.", call. = FALSE)
  dir.create(out, recursive = TRUE)
  vi_export(ranking_board, file.path(out, "ranking"))
  vi_export(ranking_chart, file.path(out, "ranking-retitled"))
  vi_export(math_board, file.path(out, "mathematical"))
  vi_export(structural_board, file.path(out, "structural"))
  vi_export(survey_board, file.path(out, "survey"))
  vi_export(forecast_sigma_chart, file.path(out, "forecast-quiet"))
}
