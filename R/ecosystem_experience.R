# Project installed Intelligence returns into supplied tables.
# No estimator, interval, rank, or missing-value fill is introduced here.

.vi_experience_ids <- c(
  "experience.inquiry","experience.network","experience.probability","experience.forecast",
  "experience.mathematical","experience.decision","experience.ranking","experience.measurement",
  "experience.structural","experience.survey","experience.financial"
)

.vi_experience_stop <- function(...) stop(paste0(...), call. = FALSE)

.vi_experience_need <- function(results, name) {
  if (!name %in% names(results) || is.null(results[[name]]))
    .vi_experience_stop("results$", name, " is required for this experience.")
  results[[name]]
}

.vi_experience_finite <- function(x, name) {
  value <- as.numeric(x)
  if (!length(value) || any(!is.finite(value)))
    .vi_experience_stop(name, " must be finite returned numbers.")
  value
}

.vi_experience_scalar <- function(x, name) {
  value <- .vi_experience_finite(x, name)
  if (length(value) != 1L) .vi_experience_stop(name, " must be one returned number.")
  value
}

.vi_experience_named <- function(x, name) {
  value <- .vi_experience_finite(x, name)
  labels <- names(x)
  if (is.null(labels) || any(!nzchar(labels)) || anyDuplicated(labels))
    .vi_experience_stop(name, " must carry unique returned names.")
  stats::setNames(value, labels)
}

.vi_experience_align <- function(order, named, name) {
  if (!setequal(order, names(named)))
    .vi_experience_stop(name, " names differ from the returned item order.")
  unname(named[order])
}

.vi_experience_field <- function(artifact, field) {
  if (!is.null(artifact[[field]])) artifact[[field]] else artifact$payload[[field]]
}

.vi_experience_records <- function(x, name) {
  if (is.data.frame(x)) return(lapply(seq_len(nrow(x)), function(i) as.list(x[i, , drop = FALSE])))
  if (is.list(x)) return(unname(x))
  .vi_experience_stop(name, " must be a table or a list of returned records.")
}

.vi_experience_copy <- function(table, columns, name) {
  if (!is.data.frame(table)) .vi_experience_stop(name, " must be a table.")
  missing <- setdiff(columns, names(table))
  if (length(missing)) .vi_experience_stop(name, " is missing ", paste(missing, collapse = ", "), ".")
  out <- data.table::as.data.table(table)[, columns, with = FALSE]
  data.table::copy(out)
}

#' Project Intelligence package returns into tables a discovered experience can draw
#'
#' Copies fields the caller already received. The function does not call an
#' Intelligence package, estimate a missing value, or build an interval from a
#' standard error.
#'
#' @param experience One experience id, such as `"experience.ranking"`.
#' @param results Named list of the package returns and supplied tables named
#'   by that experience. `vi_discover()` lists the required objects.
#' @return A named list of data.tables. Attributes record the experience id and
#'   the limits of the projection. Rendering still goes through `vi_spec_render()`.
#' @export
vi_experience_tables <- function(experience, results) {
  if (!is.character(experience) || length(experience) != 1L || is.na(experience) ||
      !experience %in% .vi_experience_ids)
    .vi_experience_stop("experience must be one of: ", paste(.vi_experience_ids, collapse = ", "), ".")
  if (!is.list(results) || is.null(names(results)) || !length(names(results)) ||
      any(!nzchar(names(results))) || anyDuplicated(names(results)))
    .vi_experience_stop("results must be a named list of package returns and supplied tables.")
  tables <- switch(experience,
    experience.inquiry = .vi_experience_inquiry(results),
    experience.network = .vi_experience_network(results),
    experience.probability = .vi_experience_probability(results),
    experience.forecast = .vi_experience_forecast(results),
    experience.mathematical = .vi_experience_mathematical(results),
    experience.decision = .vi_experience_decision(results),
    experience.ranking = .vi_experience_ranking(results),
    experience.measurement = .vi_experience_measurement(results),
    experience.structural = .vi_experience_structural(results),
    experience.survey = .vi_experience_survey(results),
    experience.financial = .vi_experience_financial(results)
  )
  structure(tables, class = c("vi_experience_tables", "list"), experience = experience,
            limitations = .vi_experience_limits(experience))
}

#' @export
print.vi_experience_tables <- function(x, ...) {
  cat("VI experience tables: ", attr(x, "experience"), "\n", sep = "")
  cat("Tables: ", paste(names(x), collapse = ", "), "\n", sep = "")
  limits <- attr(x, "limitations")
  if (length(limits)) cat(paste(limits, collapse = "\n"), "\n", sep = "")
  invisible(x)
}

.vi_experience_limits <- function(experience) {
  common <- "VI copied returned fields. It did not call the source package and it did not estimate missing values."
  extra <- switch(experience,
    experience.inquiry = "One scene is the first inquiry. Needs and repairs stay on the edge row; color is a visual encoding of the returned relation. The inquiry player is the workflow example.",
    experience.network = "State counts are a tally of returned trajectory rows. Reach is unrounded. Component color is a visual encoding. The diffusion player is the workflow example.",
    experience.probability = "Ordinates must already be package evaluations. Non-finite hazard rows are omitted from the hazard table and are not replaced.",
    experience.forecast = "Sigma limits include a visual pad in ymin and ymax; sigma_min and sigma_max are the returned ends. A shared axis compresses series whose returned ranges differ. The pad is not applied unless you set it on the spec.",
    experience.mathematical = "Real and imaginary parts are the parts of the returned complex values. The phase chart uses the first two returned states.",
    experience.decision = "Rows follow the returned resource order for the line. A selected state is not permission to act.",
    experience.ranking = "The copula probabilities are the returned call. The correlation matrix is the caller's input to that call. No interval is built for the independence probabilities. A ranking is not a decision authorization.",
    experience.measurement = "Non-finite Rasch abilities stay in the omitted table and are absent from the scatter. Alpha is not construct validity. No Wald interval is drawn from a standard error.",
    experience.structural = "A refused fit contributes its code and no beta. Factor scores are drawn only when the fit returned them. Supplied indicator rows stay the caller's values.",
    experience.survey = "Standard errors are returned values. No interval is constructed. A method note is copied and is not interpreted as equality of estimators.",
    experience.financial = "The Monte Carlo summary is a separate return from the closed form. Probability bars keep downside probability and hitting when those measure ids were returned. Other measures stay in the measures table. A price is not permission to trade."
  )
  c(common, extra)
}

.vi_experience_ranking <- function(results) {
  point <- .vi_experience_need(results, "point")
  best <- .vi_experience_need(results, "best")
  expected <- .vi_experience_need(results, "expected")
  pairs <- .vi_experience_need(results, "pairs")
  copula <- .vi_experience_need(results, "copula")
  order <- as.character(point$order)
  scores <- .vi_experience_finite(point$scores, "point$scores")
  if (!length(order) || length(order) != length(scores))
    .vi_experience_stop("point$order and point$scores must be the same returned length.")
  probabilities <- .vi_experience_named(best$probabilities, "best$probabilities")
  ranks <- .vi_experience_named(expected$expected_rank, "expected$expected_rank")
  comparison <- data.table(
    item = order,
    point = scores,
    p_best = .vi_experience_align(order, probabilities, "best$probabilities"),
    expected_rank = .vi_experience_align(order, ranks, "expected$expected_rank")
  )
  matrix <- pairs$matrix
  if (!is.matrix(matrix) || !is.numeric(matrix) || any(!is.finite(matrix)) ||
      is.null(rownames(matrix)) || is.null(colnames(matrix)))
    .vi_experience_stop("pairs$matrix must be the returned finite matrix with item dimnames.")
  pair_table <- as.data.table(as.table(matrix))
  setnames(pair_table, c("item", "other", "probability"))
  pair_table[, probability := as.numeric(probability)]
  copula_p <- .vi_experience_named(copula$probabilities, "copula$probabilities")
  lower <- .vi_experience_named(copula$interval$q025, "copula$interval$q025")
  upper <- .vi_experience_named(copula$interval$q975, "copula$interval$q975")
  if (!identical(names(copula_p), names(lower)) || !identical(names(copula_p), names(upper)))
    .vi_experience_stop("copula probabilities and interval ends must name the same items in the same order.")
  settings <- rbindlist(list(
    data.table(item = names(probabilities), setting = "independence", probability = unname(probabilities)),
    data.table(item = names(copula_p), setting = "supplied copula", probability = unname(copula_p))
  ))
  interval <- data.table(
    item = names(copula_p), probability = unname(copula_p),
    lower = unname(lower), upper = unname(upper)
  )
  out <- list(comparison = comparison, pairs = pair_table, settings = settings, interval = interval)
  if (!is.null(results$hetero_point) || !is.null(results$hetero_best)) {
    hetero_point <- .vi_experience_need(results, "hetero_point")
    hetero_best <- .vi_experience_need(results, "hetero_best")
    hetero_order <- as.character(hetero_point$order)
    hetero_scores <- .vi_experience_finite(hetero_point$scores, "hetero_point$scores")
    hetero_p <- .vi_experience_named(hetero_best$probabilities, "hetero_best$probabilities")
    out$heterogeneous <- data.table(
      item = hetero_order, point = hetero_scores,
      p_best = .vi_experience_align(hetero_order, hetero_p, "hetero_best$probabilities")
    )
  }
  out
}

.vi_experience_measurement <- function(results) {
  alpha <- .vi_experience_need(results, "alpha")
  split <- .vi_experience_need(results, "split")
  icc <- .vi_experience_need(results, "icc")
  proxy <- .vi_experience_need(results, "proxy")
  ratings <- .vi_experience_need(results, "ratings_icc")
  dimensionality <- .vi_experience_need(results, "dimensionality")
  item_total <- .vi_experience_need(results, "item_total")
  rasch <- .vi_experience_need(results, "rasch")
  twopl <- .vi_experience_need(results, "twopl")
  reliability <- data.table(
    label = c("alpha", "split-half", "scale icc1", "proxy r", "ratings icc1"),
    value = c(
      .vi_experience_scalar(alpha$payload$alpha, "alpha$payload$alpha"),
      .vi_experience_scalar(split$payload$spearman_brown, "split$payload$spearman_brown"),
      .vi_experience_scalar(icc$payload$icc1, "icc$payload$icc1"),
      .vi_experience_scalar(proxy$payload$correlation, "proxy$payload$correlation"),
      .vi_experience_scalar(ratings$payload$icc1, "ratings_icc$payload$icc1")
    )
  )
  share <- as.numeric(dimensionality$payload$variance_share)
  if (!length(share) || any(!is.finite(share)))
    .vi_experience_stop("dimensionality$payload$variance_share must be finite returned shares.")
  shares <- data.table(component = paste("component", seq_along(share)), variance_share = share)
  corrected <- .vi_experience_named(item_total$payload$corrected_correlation, "item_total corrected correlation")
  items <- data.table(item = names(corrected), correlation = unname(corrected))
  ability <- as.numeric(rasch$payload$ability)
  finite <- as.logical(rasch$payload$ability_finite_mle)
  respondents <- names(rasch$payload$ability)
  if (is.null(respondents) || length(ability) != length(finite) || length(ability) != length(respondents))
    .vi_experience_stop("rasch abilities, names, and ability_finite_mle must be the same returned length.")
  rasch_rows <- data.table(respondent = respondents, ability = ability, finite = finite)
  omitted <- rasch_rows[finite != TRUE]
  eap <- .vi_experience_named(twopl$payload$ability, "twopl$payload$ability")
  abilities <- rbindlist(list(
    rasch_rows[finite == TRUE, .(respondent, ability, model = "rasch finite MLE")],
    data.table(respondent = names(eap), ability = unname(eap), model = "2pl EAP")
  ))
  list(reliability = reliability, shares = shares, items = items,
       abilities = abilities, omitted = omitted[, .(respondent, ability)])
}

.vi_experience_structural <- function(results) {
  fits <- .vi_experience_need(results, "fits")
  if (!is.list(fits) || is.null(names(fits)) || !length(fits))
    .vi_experience_stop("fits must be a named list of returned path fits.")
  loadings <- rbindlist(lapply(names(fits), function(name) {
    fit <- fits[[name]]
    beta <- .vi_experience_scalar(fit$beta_hat, paste0(name, "$beta_hat"))
    x <- .vi_experience_finite(fit$loadings_x, paste0(name, "$loadings_x"))
    y <- .vi_experience_finite(fit$loadings_y, paste0(name, "$loadings_y"))
    rbind(
      data.table(scenario = name, indicator = paste0("x", seq_along(x)), loading = x),
      data.table(scenario = name, indicator = paste0("y", seq_along(y)), loading = y)
    )
  }))
  beta <- data.table(
    scenario = names(fits),
    beta = vapply(fits, function(fit) as.numeric(fit$beta_hat), numeric(1))
  )
  out <- list(loadings = loadings, beta = beta)
  if (!is.null(results$indicators)) {
    out$indicators <- .vi_experience_copy(results$indicators, c("index", "series", "value"), "indicators")
    out$indicators[, index := .vi_experience_finite(index, "indicators$index")]
    out$indicators[, value := .vi_experience_finite(value, "indicators$value")]
    out$indicators[, series := as.character(series)]
  }
  if (!is.null(results$refused)) {
    code <- results$refused$code
    if (length(code) != 1L || !is.character(code) || is.na(code) || !nzchar(code))
      .vi_experience_stop("refused$code must be the returned refusal code.")
    out$refused <- data.table(code = code)
  }
  out
}

.vi_experience_survey <- function(results) {
  estimates <- .vi_experience_need(results, "estimates")
  if (!is.list(estimates) || !length(estimates))
    .vi_experience_stop("estimates must be a list of returned total calls.")
  rows <- rbindlist(lapply(estimates, function(item) {
    fit <- item$fit
    note <- fit$method_note
    data.table(
      design = as.character(item$design),
      method = as.character(item$method),
      total = .vi_experience_scalar(fit$pop_total_hat, "pop_total_hat"),
      se = .vi_experience_scalar(fit$se, "se"),
      n_hat = .vi_experience_scalar(fit$N_hat, "N_hat"),
      note = if (length(note) == 1L && !is.na(note)) as.character(note) else ""
    )
  }))
  out <- list(estimates = rows)
  if (!is.null(results$sample))
    out$sample <- .vi_experience_copy(results$sample, c("unit", "stratum", "weight"), "sample")
  out
}

.vi_experience_financial <- function(results) {
  bs <- .vi_experience_need(results, "bs")
  mc <- .vi_experience_need(results, "mc")
  sensitivity <- .vi_experience_need(results, "sensitivity")
  risk <- .vi_experience_need(results, "risk")
  grid <- .vi_experience_copy(.vi_experience_need(results, "grid"), c("spot", "volatility", "value"), "grid")
  grid[, value := .vi_experience_finite(value, "grid$value")]
  prices <- data.table(
    contract = c("call", "put", "forward"),
    value = c(
      .vi_experience_scalar(bs$call, "bs$call"),
      .vi_experience_scalar(bs$put, "bs$put"),
      .vi_experience_scalar(bs$forward, "bs$forward")
    )
  )
  payoffs <- .vi_experience_finite(mc$values, "mc$values")
  paths <- data.table(path = seq_along(payoffs), discounted_payoff = payoffs)
  analytic <- sensitivity$analytic
  finite_move <- sensitivity$finite_move
  greeks <- rbindlist(list(
    data.table(
      greek = c("delta", "vega", "theta", "rho"), source = "analytic",
      value = c(
        .vi_experience_scalar(analytic$delta, "analytic$delta"),
        .vi_experience_scalar(analytic$vega, "analytic$vega"),
        .vi_experience_scalar(analytic$theta, "analytic$theta"),
        .vi_experience_scalar(analytic$rho, "analytic$rho")
      )
    ),
    data.table(
      greek = c("delta", "vega", "theta", "rho"), source = "finite move",
      value = c(
        .vi_experience_scalar(finite_move$dV_dstate, "finite_move$dV_dstate"),
        .vi_experience_scalar(finite_move$dV_dvol, "finite_move$dV_dvol"),
        .vi_experience_scalar(finite_move$dV_dtime, "finite_move$dV_dtime"),
        .vi_experience_scalar(finite_move$dV_drate, "finite_move$dV_drate")
      )
    )
  ))
  measures <- rbindlist(lapply(risk$measures, function(item) {
    data.table(measure = as.character(item$measure_id), value = .vi_experience_scalar(item$value, "risk measure"))
  }))
  wanted <- c("DOWNSIDE_PROB", "HITTING")
  if (!all(wanted %in% measures$measure))
    .vi_experience_stop("risk$measures did not include DOWNSIDE_PROB and HITTING.")
  summary <- mc$summary
  path_summary <- data.table(
    mean = .vi_experience_scalar(summary$mean, "mc$summary$mean"),
    median = .vi_experience_scalar(summary$median, "mc$summary$median"),
    # Some public fi_claim_mc returns omit a standard error. Missing is not zero
    # and does not prevent displaying the separately supplied mean and median.
    se = if (is.null(summary$se)) NA_real_ else .vi_experience_scalar(summary$se, "mc$summary$se"),
    se_status = if (is.null(summary$se)) "not_supplied" else "supplied"
  )
  list(prices = prices, paths = paths, path_summary = path_summary, greeks = greeks,
       measures = measures, probability_measures = measures[measure %in% wanted], grid = grid)
}

.vi_experience_probability <- function(results) {
  curves <- .vi_experience_copy(.vi_experience_need(results, "curves"),
    c("law", "x", "density", "cdf", "survival", "hazard"), "curves")
  curves[, c("x", "density", "cdf", "survival") := .(
    .vi_experience_finite(x, "curves$x"),
    .vi_experience_finite(density, "curves$density"),
    .vi_experience_finite(cdf, "curves$cdf"),
    .vi_experience_finite(survival, "curves$survival")
  )]
  curves[, hazard := as.numeric(hazard)]
  curves[, law := as.character(law)]
  hazard <- curves[is.finite(hazard)]
  out <- list(curves = curves, hazard = hazard)
  if (!is.null(results$quantiles)) {
    quantiles <- .vi_experience_copy(results$quantiles, c("law", "p", "quantile"), "quantiles")
    quantiles[, p := .vi_experience_finite(p, "quantiles$p")]
    quantiles[, quantile := .vi_experience_finite(quantile, "quantiles$quantile")]
    quantiles[, law := as.character(law)]
    out$quantiles <- quantiles
  }
  out
}

.vi_experience_mathematical <- function(results) {
  runs <- .vi_experience_need(results, "runs")
  if (!is.list(runs) || is.null(names(runs)) || length(runs) < 1L)
    .vi_experience_stop("runs must be a named list of returned ODE solutions.")
  states <- rbindlist(lapply(names(runs), function(name) {
    payload <- runs[[name]]$payload
    times <- .vi_experience_finite(payload$times, paste0(name, "$payload$times"))
    y <- payload$y
    if (!is.matrix(y) || !is.numeric(y) || nrow(y) != length(times) || ncol(y) < 2L || any(!is.finite(y)))
      .vi_experience_stop(name, "$payload$y must be a finite returned matrix with one row per time and at least two states.")
    row <- data.table(method = name, t = times)
    for (j in seq_len(ncol(y))) row[, paste0("y", j) := y[, j]]
    row
  }))
  long <- rbindlist(lapply(grep("^y[0-9]+$", names(states), value = TRUE), function(column) {
    data.table(method = states$method, t = states$t, value = states[[column]], state = column,
               series = paste(states$method, column))
  }))
  eigen <- .vi_experience_need(results, "eigen")
  values <- eigen$payload$values
  if (!length(values)) .vi_experience_stop("eigen$payload$values is empty.")
  spectrum <- data.table(
    pair = paste0("lambda ", seq_along(values)),
    real = Re(values), imag = Im(values)
  )
  sensitivity <- .vi_experience_need(results, "sensitivity")
  scales <- .vi_experience_finite(sensitivity$payload$scales, "sensitivity$payload$scales")
  derivatives <- .vi_experience_finite(sensitivity$payload$derivatives, "sensitivity$payload$derivatives")
  if (length(scales) != length(derivatives))
    .vi_experience_stop("sensitivity scales and derivatives must be the same returned length.")
  steps <- data.table(scale = scales, derivative = derivatives)
  list(states = states, series = long, spectrum = spectrum, steps = steps)
}

.vi_experience_decision <- function(results) {
  states <- .vi_experience_copy(.vi_experience_need(results, "states"),
    c("resource", "outcome", "marginal"), "states")
  states[, resource := .vi_experience_finite(resource, "states$resource")]
  states[, outcome := .vi_experience_finite(outcome, "states$outcome")]
  states[, marginal := .vi_experience_finite(marginal, "states$marginal")]
  data.table::setorder(states, resource)
  selections <- .vi_experience_copy(.vi_experience_need(results, "selections"),
    c("choice", "resource", "outcome"), "selections")
  selections[, resource := .vi_experience_finite(resource, "selections$resource")]
  selections[, outcome := .vi_experience_finite(outcome, "selections$outcome")]
  selections[, choice := as.character(choice)]
  list(states = states, selections = selections)
}

.vi_experience_network <- function(results) {
  runs <- .vi_experience_need(results, "runs")
  if (!is.list(runs) || is.null(names(runs)) || !length(runs))
    .vi_experience_stop("runs must be a named list of returned diffusion results.")
  trajectory <- rbindlist(lapply(names(runs), function(name) {
    rows <- as.data.table(runs[[name]]$payload$trajectory)
    if (!"t" %in% names(rows) && "time" %in% names(rows)) setnames(rows, "time", "t")
    if (!all(c("t", "node", "state") %in% names(rows)))
      .vi_experience_stop(name, " trajectory must return t, node, and state.")
    data.table(scenario = name, time = as.integer(rows$t), node = as.character(rows$node),
               state = as.character(rows$state))
  }))
  counts <- trajectory[, .N, by = .(scenario, time, state)]
  setnames(counts, "N", "nodes")
  counts[, series := paste(scenario, state)]
  reach <- .vi_experience_named(.vi_experience_need(results, "reach"), "reach")
  between <- .vi_experience_named(.vi_experience_need(results, "betweenness"), "betweenness")
  edges <- .vi_experience_copy(.vi_experience_need(results, "edges"), c("from", "to"), "edges")
  node_ids <- unique(trajectory$node)
  scene_nodes <- data.table(id = node_ids, label = node_ids, height = 9)
  if (!is.null(results$components)) {
    members <- results$components
    if (!is.list(members) || !length(members))
      .vi_experience_stop("components must be the returned list of member vectors.")
    scene_nodes[, group := NA_character_]
    scene_nodes[, fill := NA_character_]
    fills <- c("#1d4e89", "#0e8f7a", "#c4962c", "#c43b52")
    for (i in seq_along(members)) {
      hit <- scene_nodes$id %in% as.character(members[[i]])
      scene_nodes[hit, group := paste0("component-", i)]
      scene_nodes[hit, fill := fills[[((i - 1L) %% length(fills)) + 1L]]]
    }
  }
  list(
    trajectory = trajectory,
    counts = counts,
    reach = data.table(node = names(reach), reach_frequency = unname(reach)),
    betweenness = data.table(node = names(between), betweenness = unname(between)),
    edges = data.table(id = paste0("edge-", seq_len(nrow(edges))), source = as.character(edges$from),
                       target = as.character(edges$to)),
    scene_nodes = scene_nodes
  )
}

.vi_experience_forecast <- function(results) {
  scenarios <- .vi_experience_need(results, "scenarios")
  if (!is.list(scenarios) || is.null(names(scenarios)) || !length(scenarios))
    .vi_experience_stop("scenarios must be a named list of supplied series and returned fits.")
  series <- rbindlist(lapply(names(scenarios), function(name) {
    item <- scenarios[[name]]
    value <- .vi_experience_finite(item$value, paste0(name, "$value"))
    regime <- as.numeric(item$regime)
    if (length(regime) != length(value) || any(!is.finite(regime)))
      .vi_experience_stop(name, "$regime must be a finite returned path of the same length as the supplied series.")
    data.table(scenario = name, t = seq_along(value), value = value, regime = regime)
  }))
  sigma <- rbindlist(lapply(names(scenarios), function(name) {
    path <- .vi_experience_finite(scenarios[[name]]$sigma, paste0(name, "$sigma"))
    data.table(scenario = name, horizon = seq_along(path), sigma = path)
  }))
  limits <- rbindlist(lapply(split(sigma, by = "scenario"), function(rows) {
    lo <- min(rows$sigma)
    hi <- max(rows$sigma)
    span <- hi - lo
    pad <- if (span == 0) max(abs(lo) * 0.04, 1e-4) else max(span * 0.35, 1e-4)
    data.table(scenario = rows$scenario[[1]], sigma_min = lo, sigma_max = hi,
               ymin = lo - pad, ymax = hi + pad, pad_is_visual = TRUE)
  }))
  transition <- rbindlist(lapply(names(scenarios), function(name) {
    matrix <- scenarios[[name]]$transition
    if (is.null(matrix)) return(NULL)
    if (!is.matrix(matrix) || any(!is.finite(matrix)))
      .vi_experience_stop(name, "$transition must be the returned finite matrix or NULL.")
    table <- as.data.table(as.table(matrix))
    setnames(table, c("from", "to", "probability"))
    table[, scenario := name]
    table[, probability := as.numeric(probability)]
    table
  }))
  out <- list(series = series, sigma = sigma, sigma_limits = limits)
  if (nrow(transition)) out$transition <- transition
  out
}

.vi_inquiry_status_fill <- c(
  established = "#0e8f7a", refuted = "#c43b52", unresolved = "#e07a2f",
  declared = "#1d4e89", proposed = "#8a5a12", alternative = "#3c7ea6"
)
.vi_inquiry_status_mark <- c(
  established = "set", unresolved = "open", declared = "named", proposed = "proposed",
  alternative = "alt", refuted = "refuted", outcome = "out", condition = "cond"
)
.vi_inquiry_relation_color <- c(
  NECESSARY_FOR = "#1d4e89", REALIZES = "#0e8f7a", REPAIRS = "#c4962c"
)
.vi_inquiry_relation_word <- c(
  NECESSARY_FOR = "needs", REALIZES = "realizes", REPAIRS = "repairs"
)

.vi_inquiry_short <- function(id) {
  id <- as.character(id)[1]
  if (startsWith(id, "goal:")) "Goal"
  else if (identical(id, "state")) "State"
  else if (startsWith(id, "repair:")) sub("^repair:", "", id)
  else id
}

.vi_experience_inquiry <- function(results) {
  inquiries <- .vi_experience_need(results, "inquiries")
  if (!is.list(inquiries) || is.null(names(inquiries)) || !length(inquiries))
    .vi_experience_stop("inquiries must be a named list of returned graphs and scope results.")
  nodes <- list()
  edges <- list()
  outcomes <- list()
  paths <- list()
  for (name in names(inquiries)) {
    item <- inquiries[[name]]
    node_rows <- rbindlist(lapply(.vi_experience_records(item$nodes, "nodes"), function(node) {
      status <- as.character(node$status)[1]
      if (length(status) != 1L || is.na(status) || !nzchar(status)) status <- as.character(node$node_type)[1]
      data.table(
        inquiry = name,
        id = as.character(node$node_id)[1],
        status = status,
        label = paste0(.vi_inquiry_short(node$node_id), " \u00c2\u00b7 ",
                       if (status %in% names(.vi_inquiry_status_mark)) .vi_inquiry_status_mark[[status]] else status),
        fill = if (status %in% names(.vi_inquiry_status_fill)) unname(.vi_inquiry_status_fill[[status]]) else "#4a3d8f",
        group = as.character(node$node_type)[1]
      )
    }))
    edge_rows <- rbindlist(lapply(.vi_experience_records(item$edges, "edges"), function(edge) {
      relation <- as.character(edge$relation)[1]
      data.table(
        inquiry = name,
        id = as.character(edge$edge_id)[1],
        source = as.character(edge$source_id)[1],
        target = as.character(edge$target_id)[1],
        relation = relation,
        word = if (relation %in% names(.vi_inquiry_relation_word)) unname(.vi_inquiry_relation_word[[relation]]) else relation,
        color = if (relation %in% names(.vi_inquiry_relation_color)) unname(.vi_inquiry_relation_color[[relation]]) else "#5b6d82"
      )
    }))
    scope <- item$scope
    evaluated <- .vi_experience_field(scope, "evaluated")
    outcome_rows <- if (!length(evaluated)) {
      data.table(inquiry = character(), outcome = character(), feasible = integer(), blockers = integer())
    } else rbindlist(lapply(evaluated, function(outcome) {
      data.table(
        inquiry = name,
        outcome = as.character(outcome$outcome_id)[1],
        feasible = as.integer(isTRUE(outcome$feasible)),
        blockers = as.integer(outcome$n_blockers)
      )
    }))
    path_rows <- if (length(item$paths)) rbindlist(lapply(item$paths, function(path) {
      data.table(
        inquiry = name, path = as.character(path$path_id)[1],
        cost_rank = as.integer(path$cost_rank), kind = as.character(path$kind)[1]
      )
    })) else data.table(inquiry = character(), path = character(), cost_rank = integer(), kind = character())
    nodes[[name]] <- node_rows
    edges[[name]] <- edge_rows
    outcomes[[name]] <- outcome_rows
    paths[[name]] <- path_rows
  }
  focus <- names(inquiries)[[1]]
  scene_edges <- lapply(seq_len(nrow(edges[[focus]])), function(i) {
    row <- as.list(edges[[focus]][i])
    if (!identical(row$relation, "REALIZES")) row$label <- NULL else row$label <- row$word
    row$word <- NULL
    row$inquiry <- NULL
    row
  })
  list(
    outcomes = rbindlist(outcomes),
    paths = rbindlist(paths),
    nodes = rbindlist(nodes),
    edges = rbindlist(edges),
    scene_nodes = nodes[[focus]][, setdiff(names(nodes[[focus]]), "inquiry"), with = FALSE],
    scene_edges = scene_edges
  )
}
