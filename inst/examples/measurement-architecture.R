# Measurement artifacts from MeasurementIntelligence 0.5.0.
# meas_example tables are the installed fictional demonstrations.
# Alpha, split-half, ICC, eigenvalues, item correlations, and abilities are returned.
# Alpha is not validity. Non-finite Rasch abilities are omitted, not filled.
library(PlotEngine)
library(MeasurementIntelligence)
library(data.table)

measurement_bars <- list(label = list(fontSize = 11))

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

measurement_reliability_chart <- Bars(
  measurement_reliability, x = "label", y = "value",
  TitleParams = TitleParams(text = paste0(
    measurement_qualification$payload$relation,
    ". Confidence ", measurement_qualification$confidence, "."
  ))
)
measurement_share_chart <- Bars(
  measurement_shares, x = "component", y = "variance_share",
  TitleParams = TitleParams(text = paste0(
    "First share ",
    format(measurement_dim$payload$first_share, digits = 3),
    ". Alpha is not validity."
  ))
)
measurement_item_chart <- Bars(
  measurement_correlations, x = "item", y = "correlation",
  TitleParams = TitleParams(text = "Corrected item-total correlations")
)
measurement_ability_chart <- Points(
  measurement_abilities, x = "respondent", y = "ability", group = "model",
  TitleParams = TitleParams(text = paste0(
    "Returned abilities. ", measurement_omitted,
    " non-finite Rasch MLEs are omitted."
  ))
)
measurement_compiled <- Bars(
  measurement_reliability, x = "label", y = "value",
  TitleParams = TitleParams(text = "Returned reliability")
)
measurement_board <- Display(
  list(
    reliability = measurement_reliability_chart, shares = measurement_share_chart,
    items = measurement_item_chart, ability = measurement_ability_chart
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(measurement_board)
}
