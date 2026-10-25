# Design-based totals from SurveyIntelligence 0.1.0.
# The sample, weights, strata, and PSUs are supplied.
# Totals and standard errors are returned. No interval is constructed here.
# Installed GREG takes no auxiliary regressor.
library(VisualizationIntelligence)
library(SurveyIntelligence)
library(data.table)

survey_read <- htmlwidgets::JS("function(p){var v=p.value;if(Array.isArray(v)){v=v[v.length-1];}else if(v&&typeof v==='object'){var key=null;if(p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key?v[key]:(v.value==null?NaN:v.value);}if(typeof v!=='number'||!isFinite(v))return '';var a=Math.abs(v);if(a!==0&&(a<0.001||a>=10000))return v.toExponential(2);var d=a>=1000?0:(a>=100?1:(a>=10?2:3));var m=Math.pow(10,d);return String(Math.round((v+Number.EPSILON)*m)/m);}")
survey_bars <- list(label = list(formatter = survey_read, fontSize = 11))

survey_y <- c(12, 15, 9, 18, 11, 14, 20, 8, 16, 13, 10, 17)
survey_weight <- c(20, 20, 25, 25, 30, 30, 15, 15, 40, 40, 10, 10)
survey_stratum <- rep(c("north", "south", "east"), each = 4)
survey_psu <- c("n1", "n1", "n2", "n2", "s1", "s1", "s2", "s2", "e1", "e1", "e2", "e2")
survey_design <- data.table(
  unit = paste0("u", seq_along(survey_y)),
  stratum = survey_stratum,
  weight = survey_weight
)

survey_one <- function(weight, n_pop) {
  list(
    horvitz_thompson = svi_ht_total(
      survey_y, weight, stratum = survey_stratum, psu = survey_psu, n_pop = n_pop
    ),
    hajek = svi_hajek_total(
      survey_y, weight, stratum = survey_stratum, psu = survey_psu, n_pop = n_pop
    ),
    greg = svi_greg_total(
      survey_y, weight, stratum = survey_stratum, psu = survey_psu, n_pop = n_pop
    ),
    horvitz_thompson_no_psu = svi_ht_total(survey_y, weight)
  )
}

survey_clock <- system.time({
  survey_matched <- survey_one(survey_weight, 280)
  survey_heavy <- survey_one(survey_weight * 2, 280)
})
survey_elapsed <- unname(survey_clock[["elapsed"]])

survey_row <- function(design, name, fit) {
  data.table(
    design = design,
    method = name,
    total = fit$pop_total_hat,
    se = fit$se,
    n_hat = fit$N_hat,
    note = if (is.null(fit$method_note)) "" else fit$method_note
  )
}
survey_results <- rbindlist(list(
  rbindlist(lapply(names(survey_matched), function(name) {
    survey_row("weights sum to N", name, survey_matched[[name]])
  })),
  rbindlist(lapply(names(survey_heavy), function(name) {
    survey_row("weights above N", name, survey_heavy[[name]])
  }))
))
if (any(!is.finite(survey_results$total)) || any(!is.finite(survey_results$se))) {
  stop("SurveyIntelligence did not return finite totals.")
}

survey_totals <- survey_results[method != "horvitz_thompson_no_psu"]
survey_errors <- survey_results[method %in% c("horvitz_thompson", "horvitz_thompson_no_psu")]

survey_weight_chart <- vi_bar(
  survey_design, "unit", "weight", group = "stratum",
  title = "Supplied weights. These bars are the design, not an estimate.",
  x_label = "Sample unit", y_label = "Supplied weight",
  legend = "bottom",
  palette = c("#1d4e89", "#0e8f7a", "#e07a2f"),
  native = list(animation = FALSE)
)
survey_total_chart <- vi_bar(
  survey_totals, "method", "total", group = "design",
  title = "Returned population totals. GREG has no auxiliary on this install.",
  x_label = "Estimator", y_label = "Population total",
  legend = "bottom",
  palette = c("#1d4e89", "#c4962c"),
  native = list(animation = FALSE)
)
survey_se_chart <- vi_bar(
  survey_errors, "method", "se", group = "design",
  title = "Returned standard errors. No interval was constructed.",
  x_label = "Horvitz-Thompson call", y_label = "Standard error",
  legend = "bottom",
  palette = c("#1d4e89", "#c4962c"),
  tooltip_digits = 6L,
  series_options = survey_bars,
  native = list(animation = FALSE)
)

survey_spec <- vi_spec(
  "Bars", "survey_totals",
  mapping = list(XVar = "method", YVar = "total"),
  args = list(
    group = "design",
    title = "Returned population totals",
    y_label = "Population total",
    legend = "bottom"
  )
)
survey_compiled <- vi_spec_render(
  survey_spec, list(survey_totals = survey_totals), render = FALSE
)

survey_board <- vi_board(list(
  vi_panel(survey_weight_chart, row = 1L, col = 1L, colspan = 2L, height = "440px"),
  vi_panel(survey_total_chart, row = 2L, col = 1L, height = "460px"),
  vi_panel(survey_se_chart, row = 2L, col = 2L, height = "460px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(survey_board))
}
