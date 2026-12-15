# These examples call installed Intelligence packages. A missing package skips that example.

source_example <- function(file) {
  env <- new.env(parent = globalenv())
  path <- system.file("examples", file, package = "PlotEngine", mustWork = TRUE)
  imports <- grep("^library\\(", readLines(path, warn = FALSE), value = TRUE)
  packages <- sub("^library\\(([^)]+)\\).*$", "\\1", imports)
  for (package in packages) testthat::skip_if_not_installed(package)
  sys.source(path, env)
  env
}

testthat::test_that("scoping gold graphs become a scene board", {
  testthat::skip_if_not(requireNamespace("ScopingIntelligence", quietly = TRUE))
  env <- source_example("inquiry-scope.R")
  testthat::expect_identical(env$scope_terminals$simpler, "original_achievable")
  testthat::expect_identical(
    env$scope_terminals$infeasible,
    "original_infeasible_intent_preserving_search"
  )
  testthat::expect_true(env$scope_outcome_dt[inquiry == "simpler" & outcome == "o_v1", feasible] == 1L)
  testthat::expect_true(env$scope_outcome_dt[inquiry == "missing" & outcome == "o_site", feasible] == 0L)
  testthat::expect_true(nrow(env$scope_scenes$simpler$edges) >= 1L)
  testthat::expect_true(all(env$scope_scenes$simpler$edges$label %in% c("needs", "realizes", "repairs")))
  testthat::expect_true(any(env$scope_scenes$simpler$edges$relation == "NECESSARY_FOR"))
  testthat::expect_false(grepl("dominated", env$scope_scenes$simpler$title, fixed = TRUE))
  testthat::expect_s3_class(env$scope_board, "vi_board")
})

testthat::test_that("network diffusion trajectories drive the state scene", {
  testthat::skip_if_not(requireNamespace("NetworkIntelligence", quietly = TRUE))
  env <- source_example("network-diffusion.R")
  testthat::expect_identical(env$diffusion_certain$claim_class, "ASSOCIATIVE")
  start <- env$trajectory[scenario == "certain" & time == 0L & node == "ada"]
  testthat::expect_identical(start$state, "I")
  testthat::expect_true(env$network_components$payload$n_components >= 2L)
  testthat::expect_true(all(env$reach$reach_frequency >= 0 & env$reach$reach_frequency <= 1))
  testthat::expect_s3_class(env$network_board, "vi_board")
})

testthat::test_that("probability charts use returned ordinates", {
  testthat::skip_if_not(requireNamespace("ProbabilityEngine", quietly = TRUE))
  env <- source_example("probability-geometry.R")
  revision <- ProbabilityEngine::pe_revision("normal", 0, 1)
  at_zero <- env$probability_curves[law == "standard" & x == 0, density]
  testthat::expect_equal(at_zero, ProbabilityEngine::pe_pdf(revision, 0))
  outside <- env$probability_curves[law == "truncated" & x == -2, density]
  testthat::expect_equal(outside, 0)
  testthat::expect_s3_class(env$probability_surface, "vi_chart")
  testthat::expect_identical(env$probability_surface$option$viVisualMotion, FALSE)
  testthat::expect_s3_class(env$probability_motion, "vi_board")
  testthat::expect_equal(
    env$probability_scale_dt[time == 1L & vertex == 1L, z],
    ProbabilityEngine::pe_pdf(
      ProbabilityEngine::pe_revision("normal", 0, 0.6),
      env$probability_scale_dt[time == 1L & vertex == 1L, x]
    )
  )
  testthat::expect_s3_class(env$probability_board, "vi_board")
})

testthat::test_that("markov fits keep an identified regime distinct from a refusal", {
  testthat::skip_if_not(requireNamespace("ForecastIntelligence", quietly = TRUE))
  env <- source_example("regime-forecast.R")
  testthat::expect_identical(env$forecast_fit$separated$n_regimes, 2L)
  testthat::expect_false(isTRUE(env$forecast_fit$separated$single_regime))
  testthat::expect_true(is.matrix(env$forecast_fit$separated$transition))
  testthat::expect_identical(env$forecast_fit$quiet$n_regimes, 1L)
  testthat::expect_true(isTRUE(env$forecast_fit$quiet$single_regime))
  testthat::expect_null(env$forecast_fit$quiet$transition)
  testthat::expect_true(all(env$forecast_sigma$sigma > 0))
  testthat::expect_true(all(env$forecast_sigma_limits$ymin < env$forecast_sigma_limits$sigma_min))
  testthat::expect_true(all(env$forecast_sigma_limits$pad_is_visual))
  testthat::expect_s3_class(env$forecast_board, "vi_board")
})

testthat::test_that("the direct frontier and its selections are returned states", {
  testthat::skip_if_not(requireNamespace("DecisionIntelligence", quietly = TRUE))
  testthat::skip_if_not(requireNamespace("ResponseIntelligence", quietly = TRUE))
  env <- source_example("decision-frontier.R")
  testthat::expect_true(isTRUE(env$frontier_revision$ok))
  testthat::expect_true(nrow(env$frontier_states) >= 5L)
  testthat::expect_true(all(is.finite(env$frontier_states$resource)))
  testthat::expect_true(all(is.finite(env$frontier_states$outcome)))
  testthat::expect_equal(nrow(env$frontier_choices), 3L)
  testthat::expect_true(all(env$frontier_choices$trusted))
  testthat::expect_s3_class(env$frontier_board, "vi_board")
})

testthat::test_that("ode and eigen outputs are the plotted mathematical states", {
  testthat::skip_if_not(requireNamespace("MathematicalIntelligence", quietly = TRUE))
  env <- source_example("mathematical-structure.R")
  testthat::expect_equal(env$math_rk4$payload$y[1, ], c(1, 0.4))
  testthat::expect_true(is.finite(env$math_rk4$residual$euler_vs_rk4_linf))
  testthat::expect_true(env$math_eigen$residual$max < 1e-8)
  testthat::expect_true(all(is.finite(env$math_steps$derivative)))
  testthat::expect_s3_class(env$math_board, "vi_board")
})

testthat::test_that("a glide can name the supplied rows while the paint is visual", {
  widget_path <- file.path("..", "..", "inst", "htmlwidgets", "plotengine.js")
  if (!file.exists(widget_path)) widget_path <- system.file("htmlwidgets", "plotengine.js", package = "PlotEngine", mustWork = TRUE)
  widget <- paste(readLines(
    widget_path,
    warn = FALSE
  ), collapse = "\n")
  testthat::expect_match(widget, "__viSuppliedRows", fixed = TRUE)
  testthat::expect_match(widget, "phase === \"visual\" && plan", fixed = TRUE)
})

testthat::test_that("ranking probabilities stay attached to the returned items", {
  testthat::skip_if_not(requireNamespace("RankingIntelligence", quietly = TRUE))
  env <- source_example("ranking-stability.R")
  testthat::expect_identical(env$ranking_point$order[[1]], "noisy_star")
  testthat::expect_false(isTRUE(env$ranking_revision$payload$is_decision_authorization))
  testthat::expect_false(isTRUE(env$ranking_copula$independence))
  testthat::expect_true(isTRUE(env$ranking_best$independence))
  testthat::expect_equal(
    env$ranking_interval$lower,
    as.numeric(env$ranking_copula$interval$q025)
  )
  testthat::expect_equal(
    sum(env$ranking_best$probabilities),
    1,
    tolerance = 1e-8
  )
  testthat::expect_s3_class(env$ranking_compiled, "vi_visualization")
  testthat::expect_s3_class(env$ranking_board, "vi_board")
  testthat::expect_true(is.finite(env$ranking_elapsed))
})

testthat::test_that("measurement charts use the returned artifacts", {
  testthat::skip_if_not(requireNamespace("MeasurementIntelligence", quietly = TRUE))
  env <- source_example("measurement-architecture.R")
  testthat::expect_equal(
    env$measurement_reliability[label == "alpha", value],
    env$measurement_alpha$payload$alpha
  )
  testthat::expect_equal(sum(env$measurement_shares$variance_share), 1, tolerance = 1e-8)
  testthat::expect_true(env$measurement_omitted > 0L)
  testthat::expect_true(all(env$measurement_rasch_ability[finite == TRUE, is.finite(ability)]))
  testthat::expect_identical(env$measurement_qualification$payload$relation, "QUALIFIES")
  testthat::expect_identical(env$measurement_qualification$confidence, "not_established")
  testthat::expect_s3_class(env$measurement_compiled, "vi_visualization")
  testthat::expect_s3_class(env$measurement_board, "vi_board")
})

testthat::test_that("structural loadings are the fit and a weak block is refused", {
  testthat::skip_if_not(requireNamespace("StatisticalModelingIntelligence", quietly = TRUE))
  env <- source_example("structural-decomposition.R")
  testthat::expect_true(isTRUE(env$structural_strong$ok))
  testthat::expect_true(isTRUE(env$structural_strong$claimed_signal))
  testthat::expect_false(isTRUE(env$structural_strong$pca_path))
  testthat::expect_equal(
    env$structural_loadings[scenario == "strong" & indicator == "x1", loading],
    env$structural_strong$loadings[indicator == 'x1', loading]
  )
  for (which_fit in c("strong", "mild")) {
    fitted <- env[[paste0("structural_", which_fit)]]$loadings
    plotted <- env$structural_loadings[scenario == which_fit]
    testthat::expect_setequal(plotted$indicator, c("x1","x2","x3","y1","y2","y3"))
    testthat::expect_equal(nrow(plotted), 6L)
    testthat::expect_identical(plotted$loading, fitted$loading[match(plotted$indicator, fitted$indicator)])
  }
  testthat::expect_true(env$structural_strong$beta_hat != env$structural_mild$beta_hat)
  testthat::expect_identical(env$structural_weak$code, "WEAKLY_IDENTIFIED")
  testthat::expect_s3_class(env$structural_compiled, "vi_visualization")
  testthat::expect_s3_class(env$structural_board, "vi_board")
})

testthat::test_that("survey totals and standard errors are the returned estimates", {
  testthat::skip_if_not(requireNamespace("SurveyIntelligence", quietly = TRUE))
  env <- source_example("survey-population.R")
  matched <- env$survey_results[design == "weights sum to N" & method == "horvitz_thompson"]
  heavy_ht <- env$survey_results[design == "weights above N" & method == "horvitz_thompson"]
  heavy_hj <- env$survey_results[design == "weights above N" & method == "hajek"]
  plain <- env$survey_results[design == "weights sum to N" & method == "horvitz_thompson_no_psu"]
  testthat::expect_equal(matched$total, env$survey_matched$horvitz_thompson$pop_total_hat)
  testthat::expect_true(heavy_ht$total != heavy_hj$total)
  testthat::expect_true(matched$se != plain$se)
  testthat::expect_identical(env$survey_heavy$greg$method_note, "stratum_hajek")
  testthat::expect_s3_class(env$survey_compiled, "vi_visualization")
  testthat::expect_s3_class(env$survey_board, "vi_board")
})

testthat::test_that("financial charts preserve closed form, paths, and risk measures", {
  testthat::skip_if_not(requireNamespace("FinancialIntelligence", quietly = TRUE))
  env <- source_example("financial-claim.R")
  cell <- env$financial_grid[spot == "100" & volatility == "0.20", value]
  testthat::expect_equal(cell, env$financial_bs$value)
  testthat::expect_equal(nrow(env$financial_paths), 80L)
  testthat::expect_true(all(is.finite(env$financial_paths$discounted_payoff)))
  testthat::expect_true(all(env$financial_measures$measure %in% c(
    "VOLATILITY", "DOWNSIDE_PROB", "VAR", "ES", "HITTING"
  )))
  testthat::expect_identical(env$financial_risk$pnl_definition, "MARK_TO_MODEL_VS_MEAN")
  testthat::expect_true(isTRUE(env$financial_risk$uncertainty_axes$PROCESS))
  testthat::expect_s3_class(env$financial_compiled, "vi_visualization")
  testthat::expect_s3_class(env$financial_board, "vi_board")
  testthat::expect_true(is.finite(env$financial_elapsed))
})
