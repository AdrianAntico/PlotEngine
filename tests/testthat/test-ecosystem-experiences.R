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
    ns <- asNamespace("PlotEngine")
    for (name in ls(ns, all.names = TRUE)) {
      obj <- tryCatch(get(name, envir = ns, inherits = FALSE), error = function(e) NULL)
      if (is.function(obj)) assign(name, obj, envir = env)
    }
    sys.source(path, env)
    env
  }
  ranking <- source_example("ranking-stability.R")
  held <- ranking$ranking_best$probabilities
  tables <- vi_experience_tables("experience.ranking", list(
    point = ranking$ranking_point, best = ranking$ranking_best,
    expected = ranking$ranking_expected, pairs = ranking$ranking_pairs, copula = ranking$ranking_copula
  ))
  expect_equal(tables$comparison$p_best, unname(held[tables$comparison$item]))
  expect_equal(tables$interval$lower, unname(ranking$ranking_copula$interval$q025[tables$interval$item]))
  before <- data.table::copy(tables$comparison)
  hit <- vi_discover("ranking uncertainty changes the preferred alternative")[[1]]
  board <- vi_spec_render(hit$constructors[[1]]$minimal_spec, tables, render = FALSE)
  expect_s3_class(board, "vi_board")
  bar <- hit$constructors[[2]]$minimal_spec
  args <- bar$args
  args$title <- "Preferred alternative under the returned uncertainty"
  changed <- vi_spec_modify(bar, args = args)
  chart <- vi_spec_render(changed, tables, render = FALSE)
  expect_match(vi_plot_option(chart)$title$text, "Preferred alternative", fixed = TRUE)
  expect_identical(tables$comparison, before)
  expect_identical(ranking$ranking_best$probabilities, held)

  structural <- source_example("structural-decomposition.R")
  projected <- vi_experience_tables("experience.structural", list(
    fits = list(strong = structural$structural_strong, mild = structural$structural_mild),
    refused = structural$structural_weak
  ))
  expect_equal(projected$beta$beta, c(structural$structural_strong$beta_hat, structural$structural_mild$beta_hat))
  expect_identical(projected$refused$code, structural$structural_weak$code)
  expect_false("indicators" %in% names(projected))

  survey <- source_example("survey-population.R")
  estimates <- c(
    lapply(names(survey$survey_matched), function(name) list(design = "weights sum to N", method = name, fit = survey$survey_matched[[name]])),
    lapply(names(survey$survey_heavy), function(name) list(design = "weights above N", method = name, fit = survey$survey_heavy[[name]]))
  )
  survey_tables <- vi_experience_tables("experience.survey", list(estimates = estimates))
  matched <- survey_tables$estimates[design == "weights sum to N" & method == "horvitz_thompson"]
  expect_equal(matched$total, survey$survey_matched$horvitz_thompson$pop_total_hat)
  expect_equal(matched$se, survey$survey_matched$horvitz_thompson$se)
  survey_board <- vi_spec_render(vi_discover("survey estimates under different weighting assumptions")[[1]]$constructors[[1]]$minimal_spec, survey_tables, render = FALSE)
  expect_s3_class(survey_board, "vi_board")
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

test_that("probability, decision, measurement, network, and inquiry returns render through discovery", {
  source_example <- function(file) {
    env <- new.env(parent = globalenv())
    path <- system.file("examples", file, package = "PlotEngine")
    imports <- grep("^library\\(", readLines(path, warn = FALSE), value = TRUE)
    packages <- sub("^library\\(([^)]+)\\).*$", "\\1", imports)
    for(package in packages) skip_if_not_installed(package)
    ns <- asNamespace("PlotEngine")
    for (name in ls(ns, all.names = TRUE)) {
      obj <- tryCatch(get(name, envir = ns, inherits = FALSE), error = function(e) NULL)
      if (is.function(obj)) assign(name, obj, envir = env)
    }
    sys.source(path, env)
    env
  }
  render_board <- function(intent, id, tables) {
    hit <- vi_discover(intent)[[1]]
    expect_identical(hit$id, id)
    board <- vi_spec_render(hit$constructors[[1]]$minimal_spec, tables, render = FALSE)
    expect_s3_class(board, "vi_board")
    board
  }

  probability <- source_example("probability-geometry.R")
  probability_tables <- vi_experience_tables("experience.probability", list(
    curves = probability$probability_curves,
    quantiles = probability$probability_quantiles
  ))
  expect_equal(probability_tables$curves$density, probability$probability_curves$density)
  expect_identical(nrow(probability_tables$hazard), nrow(probability$probability_hazard))
  render_board("returned probability density distribution and survival", "experience.probability", probability_tables)

  decision <- source_example("decision-frontier.R")
  decision_tables <- vi_experience_tables("experience.decision", list(
    states = decision$frontier_states,
    selections = decision$frontier_choices
  ))
  expect_equal(decision_tables$states$outcome, decision$frontier_states$outcome)
  expect_equal(decision_tables$selections$resource, decision$frontier_choices$resource)
  render_board("returned resource outcome frontier", "experience.decision", decision_tables)

  measurement <- source_example("measurement-architecture.R")
  measurement_tables <- vi_experience_tables("experience.measurement", list(
    alpha = measurement$measurement_alpha,
    split = measurement$measurement_split,
    icc = measurement$measurement_icc,
    proxy = measurement$measurement_proxy,
    ratings_icc = measurement$measurement_ratings_icc,
    dimensionality = measurement$measurement_dim,
    item_total = measurement$measurement_item_total,
    rasch = measurement$measurement_rasch,
    twopl = measurement$measurement_twopl
  ))
  expect_equal(
    measurement_tables$reliability[label == "alpha", value],
    measurement$measurement_alpha$payload$alpha
  )
  render_board("reliability and agreement measures for this instrument", "experience.measurement", measurement_tables)

  network <- source_example("network-diffusion.R")
  network_tables <- vi_experience_tables("experience.network", list(
    runs = list(certain = network$diffusion_certain, partial = network$diffusion_partial),
    reach = network$diffusion_ensemble$payload$reach_frequency,
    betweenness = network$network_centrality$payload$betweenness,
    edges = network$network_edges,
    components = network$network_components$payload$components
  ))
  expect_equal(
    network_tables$reach$reach_frequency,
    unname(network$diffusion_ensemble$payload$reach_frequency[network_tables$reach$node])
  )
  render_board("network diffusion reach and betweenness", "experience.network", network_tables)
  network_scene <- vi_spec_render(
    vi_discover("network diffusion reach and betweenness")[[1]]$constructors[[3]]$minimal_spec,
    network_tables, render = FALSE
  )
  expect_true(inherits(network_scene, c("vi_chart", "vi_visualization", "htmlwidget")))

  inquiry <- source_example("inquiry-scope.R")
  inquiry_items <- lapply(names(inquiry$inquiries), function(name) {
    graph <- inquiry$inquiries[[name]]()
    list(
      nodes = ScopingIntelligence::scp_graph_nodes(graph),
      edges = ScopingIntelligence::scp_graph_edges(graph),
      scope = ScopingIntelligence::scp_scope(graph),
      paths = graph$paths
    )
  })
  names(inquiry_items) <- names(inquiry$inquiries)
  inquiry_tables <- vi_experience_tables("experience.inquiry", list(inquiries = inquiry_items))
  expect_equal(sum(inquiry_tables$outcomes$feasible), sum(inquiry$scope_outcome_dt$feasible))
  render_board("inquiry feasibility and path cost", "experience.inquiry", inquiry_tables)
  inquiry_scene <- vi_spec_render(
    vi_discover("inquiry feasibility and path cost")[[1]]$constructors[[3]]$minimal_spec,
    inquiry_tables, render = FALSE
  )
  expect_true(inherits(inquiry_scene, c("vi_chart", "vi_visualization", "htmlwidget")))
})
