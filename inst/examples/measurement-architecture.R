# Measurement artifacts from MeasurementIntelligence 0.5.0.
# meas_example tables are the installed fictional demonstrations.
# Alpha, split-half, ICC, eigenvalues, item correlations, and abilities are returned.
# Alpha is not validity. Non-finite Rasch abilities are omitted, not filled.
library(VisualizationIntelligence)
library(MeasurementIntelligence)
library(data.table)

measurement_read <- htmlwidgets::JS("function(p){var v=p.value;if(Array.isArray(v)){v=v[v.length-1];}else if(v&&typeof v==='object'){var key=null;if(p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key?v[key]:(v.value==null?NaN:v.value);}if(typeof v!=='number'||!isFinite(v))return '';var a=Math.abs(v);if(a!==0&&(a<0.001||a>=10000))return v.toExponential(2);var d=a>=1000?0:(a>=100?1:(a>=10?2:3));var m=Math.pow(10,d);return String(Math.round((v+Number.EPSILON)*m)/m);}")
measurement_bars <- list(label = list(formatter = measurement_read, fontSize = 11))

measurement_scale <- meas_example("scale")
measurement_proxy_table <- meas_example("proxy")
measurement_ratings <- meas_example("ratings")
measurement_irt <- meas_example("irt")
measurement_items <- c("item_a", "item_b", "item_c", "item_d")

measurement_clock <- system.time({
  measurement_alpha <- meas_cronbach(
    measurement_scale, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_split <- meas_split_half(
    measurement_scale, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_icc <- meas_icc(
    measurement_scale, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_dim <- meas_dimensionality(
    measurement_scale, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_item_total <- meas_item_total(
    measurement_scale, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_proxy <- meas_proxy(
    measurement_proxy_table,
    construct_col = "construct", proxy_col = "proxy", respondent_id = "respondent_id"
  )
  measurement_ratings_icc <- meas_icc(
    measurement_ratings, item_cols = c("rater_a", "rater_b"), respondent_id = "target_id"
  )
  measurement_rasch <- meas_rasch_fit(
    measurement_irt, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_twopl <- meas_2pl_fit(
    measurement_irt, item_cols = measurement_items, respondent_id = "respondent_id"
  )
  measurement_qualification <- meas_qualify_downstream(measurement_alpha)
})
measurement_elapsed <- unname(measurement_clock[["elapsed"]])

measurement_ok <- list(
  measurement_alpha, measurement_split, measurement_icc, measurement_dim,
  measurement_item_total, measurement_proxy, measurement_ratings_icc,
  measurement_rasch, measurement_twopl, measurement_qualification
)
if (any(vapply(measurement_ok, function(x) !isTRUE(x$ok), logical(1)))) {
  stop("MeasurementIntelligence did not return the requested artifacts.")
}

measurement_reliability <- data.table(
  label = c("alpha", "split-half", "scale icc1", "proxy r", "ratings icc1"),
  value = c(
    measurement_alpha$payload$alpha,
    measurement_split$payload$spearman_brown,
    measurement_icc$payload$icc1,
    measurement_proxy$payload$correlation,
    measurement_ratings_icc$payload$icc1
  )
)
measurement_shares <- data.table(
  component = paste("component", seq_along(measurement_dim$payload$variance_share)),
  variance_share = as.numeric(measurement_dim$payload$variance_share)
)
measurement_correlations <- data.table(
  item = names(measurement_item_total$payload$corrected_correlation),
  correlation = as.numeric(measurement_item_total$payload$corrected_correlation)
)
measurement_rasch_ability <- data.table(
  respondent = names(measurement_rasch$payload$ability),
  ability = as.numeric(measurement_rasch$payload$ability),
  finite = as.logical(measurement_rasch$payload$ability_finite_mle)
)
measurement_omitted <- sum(!measurement_rasch_ability$finite)
measurement_abilities <- rbindlist(list(
  measurement_rasch_ability[finite == TRUE, .(
    respondent, ability, model = "rasch finite MLE"
  )],
  data.table(
    respondent = names(measurement_twopl$payload$ability),
    ability = as.numeric(measurement_twopl$payload$ability),
    model = "2pl EAP"
  )
))

measurement_reliability_chart <- vi_bar(
  measurement_reliability, "label", "value",
  title = paste0(
    measurement_qualification$payload$relation,
    ". Confidence ", measurement_qualification$confidence, "."
  ),
  x_label = "Installed example", y_label = "Returned value",
  tooltip_digits = 6L,
  series_options = measurement_bars,
  native = list(animation = FALSE)
)
measurement_share_chart <- vi_bar(
  measurement_shares, "component", "variance_share",
  title = paste0(
    "First share ",
    format(measurement_dim$payload$first_share, digits = 3),
    ". Alpha is not validity."
  ),
  x_label = "Component", y_label = "Variance share",
  tooltip_digits = 6L,
  series_options = measurement_bars,
  native = list(animation = FALSE)
)
measurement_item_chart <- vi_bar(
  measurement_correlations, "item", "correlation",
  title = "Corrected item-total correlations",
  x_label = "Item", y_label = "Correlation",
  tooltip_digits = 6L,
  series_options = measurement_bars,
  native = list(animation = FALSE)
)
measurement_ability_chart <- vi_scatter(
  measurement_abilities, "respondent", "ability", group = "model",
  title = paste0(
    "Returned abilities. ", measurement_omitted,
    " non-finite Rasch MLEs are omitted."
  ),
  x_label = "Respondent", y_label = "Ability",
  x_rotate = 70, legend = "bottom", symbol_size = 9,
  palette = c("#1d4e89", "#e07a2f"),
  native = list(animation = FALSE)
)

measurement_spec <- vi_spec(
  "Bars", "measurement_reliability",
  mapping = list(XVar = "label", YVar = "value"),
  args = list(title = "Returned reliability", y_label = "Returned value")
)
measurement_compiled <- vi_spec_render(
  measurement_spec,
  list(measurement_reliability = measurement_reliability),
  render = FALSE
)

measurement_board <- vi_board(list(
  vi_panel(measurement_reliability_chart, row = 1L, col = 1L, height = "460px"),
  vi_panel(measurement_share_chart, row = 1L, col = 2L, height = "460px"),
  vi_panel(measurement_item_chart, row = 2L, col = 1L, height = "420px"),
  vi_panel(measurement_ability_chart, row = 2L, col = 2L, height = "420px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(measurement_board))
}
