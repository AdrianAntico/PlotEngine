# These examples call installed Intelligence packages. A missing package skips that example.

source_example <- function(file) {
  env <- new.env(parent = globalenv())
  sys.source(system.file("examples", file, package="VisualizationIntelligence", mustWork=TRUE), env)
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
  testthat::expect_identical(env$probability_motion$x$option$viVisualMotion, "matched-vertices")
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
