test_that("eleven experiences are appended and historical identities stay first", {
  current <- vi_capability_catalog()
  historical <- vi_capability_catalog("0.2.0")
  current_ids <- vapply(current$capabilities, `[[`, "", "id")
  historical_ids <- vapply(historical$capabilities, `[[`, "", "id")
  expect_identical(current_ids[seq_along(historical_ids)], historical_ids)
  added <- c(
    "analytical.ternary", "analytical.effect_intervals", "analytical.event_time",
    "analytical.phase_space", "analytical.joint_geometry", "analytical.surface_sections",
    "experience.inquiry", "experience.network", "experience.probability", "experience.forecast",
    "experience.mathematical", "experience.decision", "experience.ranking",
    "experience.measurement", "experience.structural", "experience.survey", "experience.financial",
    "scientific.data_only_option", "workflow.editable_archive"
  )
  expect_setequal(setdiff(current_ids, historical_ids), added)
  expect_identical(length(current$capabilities), 165L)
})

test_that("declared analytical requests lead with the package experience", {
  expect_identical(vi_discover("ranking uncertainty changes the preferred alternative")[[1]]$id, "experience.ranking")
  expect_identical(vi_discover("survey estimates under different weighting assumptions")[[1]]$id, "experience.survey")
  expect_identical(vi_discover("explain structural decomposition and identification limitations")[[1]]$id, "experience.structural")
  expect_identical(vi_discover("reliability and agreement measures for this instrument")[[1]]$id, "experience.measurement")
  expect_identical(vi_discover("explore financial risk and sensitivity of these supplied results")[[1]]$id, "experience.financial")
  expect_identical(vi_discover("returned mathematical trajectory eigenvalues and step sensitivity")[[1]]$id, "experience.mathematical")
  ranking <- vi_discover("ranking uncertainty changes the preferred alternative")[[1]]
  expect_identical(ranking$construction_status, "COMPOSED_SPEC")
  expect_identical(ranking$constructors[[1]]$minimal_spec$family, "board")
  expect_error(vi_spec("experience.ranking"), "ambiguous")
  expect_error(vi_experience_tables("experience.ranking", list(point = list())), "results\\$best")
})

test_that("ranking, structure, survey, and forecast projections keep returned values and accept a presentation change", {
  source_example <- function(file) {
    env <- new.env(parent = globalenv())
    path <- system.file("examples", file, package = "PlotEngine")
    imports <- grep("^library\\(", readLines(path, warn = FALSE), value = TRUE)
    packages <- sub("^library\\(([^)]+)\\).*$", "\\1", imports)
    for(package in packages) skip_if_not_installed(package)
    sys.source(path, env)
    env
  }
  ranking <- source_example("ranking-stability.R")
  held <- ranking$ranking_best$probabilities
  before <- data.table::copy(ranking$ranking_settings)
  expect_equal(ranking$ranking_interval$lower, as.numeric(ranking$ranking_copula$interval$q025))
  expect_s3_class(ranking$ranking_board, "vi_board")
  titled <- Update(ranking$ranking_compiled, TitleParams = TitleParams(text = "Preferred alternative under the returned uncertainty"))
  expect_match(titled$specification$configuration$native$title$text, "Preferred alternative", fixed = TRUE)
  expect_identical(ranking$ranking_settings, before)
  expect_identical(ranking$ranking_best$probabilities, held)

  structural <- source_example("structural-decomposition.R")
  expect_equal(structural$structural_beta$beta, c(structural$structural_strong$beta_hat, structural$structural_mild$beta_hat))
  expect_identical(structural$structural_weak$code, "WEAKLY_IDENTIFIED")
  expect_false("indicators" %in% names(structural$structural_loadings))
  expect_s3_class(structural$structural_compiled, "vi_visualization")

  survey <- source_example("survey-population.R")
  matched <- survey$survey_results[design == "weights sum to N" & method == "horvitz_thompson"]
  expect_equal(matched$total, survey$survey_matched$horvitz_thompson$pop_total_hat)
  expect_equal(matched$se, survey$survey_matched$horvitz_thompson$se)
  expect_s3_class(survey$survey_board, "vi_board")
})

test_that("a financial field list is copied without becoming a package result", {
  placeholder <- list(
    bs = list(call = 1, put = 2, forward = 3),
    mc = list(values = c(4, 5), summary = list(mean = 4.5, median = 4.5, se = 0.5)),
    sensitivity = list(
      analytic = list(delta = 0.1, vega = 0.2, theta = -0.3, rho = 0.4),
      finite_move = list(dV_dstate = 0.11, dV_dvol = 0.21, dV_dtime = -0.31, dV_drate = 0.41)
    ),
    risk = list(measures = list(
      list(measure_id = "VOLATILITY", value = 9),
      list(measure_id = "DOWNSIDE_PROB", value = 0),
      list(measure_id = "HITTING", value = 0.2)
    )),
    grid = data.table::data.table(spot = "100", volatility = "0.20", value = 1)
  )
  tables <- vi_experience_tables("experience.financial", placeholder)
  expect_equal(tables$prices$value, c(1, 2, 3))
  expect_equal(tables$paths$discounted_payoff, c(4, 5))
  expect_identical(tables$path_summary$se_status, "supplied")
  expect_identical(tables$path_summary$se, 0.5)
  placeholder$mc$summary$se <- NULL
  original <- data.table::copy(placeholder)
  without_se <- vi_experience_tables("experience.financial", placeholder)
  expect_identical(without_se$path_summary$se, NA_real_)
  expect_identical(without_se$path_summary$se_status, "not_supplied")
  expect_identical(without_se$path_summary$mean, 4.5)
  expect_identical(without_se$prices, tables$prices)
  expect_identical(without_se$paths, tables$paths)
  expect_identical(placeholder, original)
  expect_equal(tables$probability_measures$measure, c("DOWNSIDE_PROB", "HITTING"))
  expect_equal(tables$measures[measure == "VOLATILITY", value], 9)
  expect_equal(tables$greeks[source == "finite move" & greek == "delta", value], 0.11)
})

test_that("probability, decision, measurement, network, and inquiry returns render through the public API", {
  source_example <- function(file) {
    env <- new.env(parent = globalenv())
    path <- system.file("examples", file, package = "PlotEngine")
    imports <- grep("^library\\(", readLines(path, warn = FALSE), value = TRUE)
    packages <- sub("^library\\(([^)]+)\\).*$", "\\1", imports)
    for(package in packages) skip_if_not_installed(package)
    sys.source(path, env)
    env
  }

  probability <- source_example("probability-geometry.R")
  expect_equal(
    probability$probability_curves[law == "standard" & x == 0, density],
    ProbabilityEngine::pe_pdf(ProbabilityEngine::pe_revision("normal", 0, 1), 0)
  )
  expect_true(nrow(probability$probability_hazard) >= 1L)
  expect_s3_class(probability$probability_surface, "vi_chart")
  expect_s3_class(probability$probability_motion, "vi_board")
  expect_s3_class(probability$probability_board, "vi_board")

  decision <- source_example("decision-frontier.R")
  held_outcome <- data.table::copy(decision$frontier_states$outcome)
  held_resource <- data.table::copy(decision$frontier_choices$resource)
  expect_s3_class(decision$frontier_board, "vi_board")
  expect_identical(decision$frontier_states$outcome, held_outcome)
  expect_identical(decision$frontier_choices$resource, held_resource)

  measurement <- source_example("measurement-architecture.R")
  expect_equal(
    measurement$measurement_reliability[label == "alpha", value],
    measurement$measurement_alpha$payload$alpha
  )
  expect_s3_class(measurement$measurement_board, "vi_board")

  network <- source_example("network-diffusion.R")
  expect_equal(
    network$reach$reach_frequency,
    round(unname(network$diffusion_ensemble$payload$reach_frequency[network$reach$node]), 4)
  )
  expect_s3_class(network$network_board, "vi_board")
  expect_s3_class(network$network_structure, "vi_chart")

  inquiry <- source_example("inquiry-scope.R")
  expect_identical(inquiry$scope_terminals$simpler, "original_achievable")
  expect_true(sum(inquiry$scope_outcome_dt$feasible) >= 1)
  expect_s3_class(inquiry$scope_scene, "vi_chart")
  expect_s3_class(inquiry$scope_board, "vi_board")
})
