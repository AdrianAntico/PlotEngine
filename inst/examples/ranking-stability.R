# Ranking probabilities from RankingIntelligence 0.4.0.
# The fixtures supply the items. The probabilities, ranks, and intervals are returned.
# The Gaussian correlation is an input to the copula call, not a fixture output.
# A ranking revision is not a decision authorization.
library(VisualizationIntelligence)
library(RankingIntelligence)
library(data.table)

ranking_read <- htmlwidgets::JS("function(p){var v=p.value;if(Array.isArray(v)){v=v[v.length-1];}else if(v&&typeof v==='object'){var key=null;if(p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key?v[key]:(v.value==null?NaN:v.value);}if(typeof v!=='number'||!isFinite(v))return '';var a=Math.abs(v);if(a!==0&&(a<0.001||a>=10000))return v.toExponential(2);var d=a>=1000?0:(a>=100?1:(a>=10?2:3));var m=Math.pow(10,d);return String(Math.round((v+Number.EPSILON)*m)/m);}")
ranking_bars <- list(label = list(formatter = ranking_read, fontSize = 11))

ranking_items_from <- function(fixture) {
  rows <- fixture$items
  if (!is.null(rows[[1]]$dist_family)) {
    return(rk_items(
      id = vapply(rows, `[[`, "", "id"),
      dist_family = vapply(rows, `[[`, "", "dist_family"),
      dist_params = lapply(rows, `[[`, "dist_params"),
      point = vapply(rows, `[[`, 0, "point"),
      credibility = vapply(rows, `[[`, 0, "credibility")
    ))
  }
  rk_items(
    id = vapply(rows, `[[`, "", "id"),
    pe_revision = lapply(rows, `[[`, "pe_revision"),
    point = vapply(rows, `[[`, 0, "point")
  )
}

ranking_clock <- system.time({
  ranking_point_items <- ranking_items_from(rk_fixture_point_vs_uncertainty())
  ranking_hetero_items <- ranking_items_from(rk_fixture_heterogeneous())
  ranking_point <- rk_rank(ranking_point_items)
  ranking_best <- rk_p_best(ranking_point_items, n_grid = 256L)
  ranking_expected <- rk_expected_rank(ranking_point_items, n_grid = 256L)
  ranking_pairs <- rk_p_gt(ranking_point_items, n_grid = 256L)
  ranking_correlation <- matrix(c(
    1, 0.85, 0.20,
    0.85, 1, 0.15,
    0.20, 0.15, 1
  ), 3, 3)
  ranking_copula <- rk_p_best_gaussian_copula(
    ranking_point_items, ranking_correlation, n_draws = 2000L, seed = 11L
  )
  ranking_revision <- rk_ranking_revision(ranking_best)
  ranking_hetero_point <- rk_rank(ranking_hetero_items)
  ranking_hetero_best <- rk_p_best(ranking_hetero_items, n_grid = 256L)
})
ranking_elapsed <- unname(ranking_clock[["elapsed"]])

if (!isTRUE(ranking_best$ok) || !isTRUE(ranking_copula$ok) || !isTRUE(ranking_pairs$ok)) {
  stop("RankingIntelligence did not return ranking probabilities.")
}

ranking_named <- function(result, field) {
  data.table(item = names(result[[field]]), value = as.numeric(result[[field]]))
}
ranking_disagreement <- merge(
  data.table(item = ranking_point$order, point = ranking_point$scores),
  ranking_named(ranking_best, "probabilities"),
  by = "item"
)
setnames(ranking_disagreement, "value", "p_best")
ranking_disagreement <- merge(
  ranking_disagreement,
  ranking_named(ranking_expected, "expected_rank"),
  by = "item"
)
setnames(ranking_disagreement, "value", "expected_rank")
ranking_disagreement <- ranking_disagreement[match(ranking_point$order, item)]

ranking_pair_table <- as.data.table(as.table(ranking_pairs$matrix))
setnames(ranking_pair_table, c("item", "other", "probability"))
ranking_pair_table[, probability := round(probability, 4)]

ranking_settings <- rbindlist(list(
  data.table(
    item = names(ranking_best$probabilities),
    setting = "independence",
    probability = as.numeric(ranking_best$probabilities)
  ),
  data.table(
    item = names(ranking_copula$probabilities),
    setting = "supplied copula",
    probability = as.numeric(ranking_copula$probabilities)
  )
))
ranking_interval <- data.table(
  item = names(ranking_copula$probabilities),
  probability = as.numeric(ranking_copula$probabilities),
  lower = as.numeric(ranking_copula$interval$q025),
  upper = as.numeric(ranking_copula$interval$q975)
)

ranking_hetero <- merge(
  data.table(item = ranking_hetero_point$order, point = ranking_hetero_point$scores),
  ranking_named(ranking_hetero_best, "probabilities"),
  by = "item"
)
setnames(ranking_hetero, "value", "p_best")
ranking_hetero <- ranking_hetero[match(ranking_hetero_point$order, item)]

ranking_point_leader <- ranking_point$order[[1]]
ranking_probability_leader <- names(ranking_best$probabilities)[[which.max(ranking_best$probabilities)]]
ranking_expected_leader <- names(ranking_expected$expected_rank)[[which.min(ranking_expected$expected_rank)]]
ranking_point_chart <- vi_bar(
  ranking_disagreement, "item", c("point", "p_best"),
  y_axis = c(0L, 1L),
  title = paste0(
    "Point ", ranking_point_leader,
    ". P(best) ", ranking_probability_leader,
    ". Rank ", ranking_expected_leader, "."
  ),
  x_label = "Item", y_label = "Point", secondary_label = "P(best)",
  legend = "bottom",
  tooltip_digits = 6L,
  series_options = ranking_bars,
  native = list(animation = FALSE)
)
ranking_heatmap <- vi_heatmap(
  ranking_pair_table, "other", "item", "probability",
  domain = c(0, 1), colors = c("#e7eef8", "#1d4e89"),
  title = "Returned P(item > other), rounded to 4 decimals"
)
ranking_setting_chart <- vi_bar(
  ranking_settings, "item", "probability", group = "setting",
  title = "Independence and the supplied Gaussian copula",
  x_label = "Item", y_label = "P(best)",
  legend = "bottom",
  palette = c("#1d4e89", "#e07a2f"),
  tooltip_digits = 6L,
  series_options = ranking_bars,
  native = list(animation = FALSE)
)
ranking_forest <- vi_forest(
  ranking_interval, label = "item", estimate = "probability",
  lower = "lower", upper = "upper",
  kind = "returned copula interval",
  title = "Copula P(best) and the returned interval ends",
  x_label = "P(best)"
)
ranking_hetero_chart <- vi_bar(
  ranking_hetero, "item", c("point", "p_best"),
  y_axis = c(0L, 1L),
  title = "Heterogeneous laws. Point and P(best) are both returned.",
  x_label = "Item", y_label = "Point", secondary_label = "P(best)",
  legend = "bottom",
  tooltip_digits = 6L,
  series_options = ranking_bars,
  native = list(animation = FALSE)
)

ranking_spec <- vi_spec(
  "Bars", "ranking_settings",
  mapping = list(XVar = "item", YVar = "probability"),
  args = list(
    group = "setting",
    title = "Returned probability of being best",
    y_label = "P(best)",
    legend = "bottom"
  )
)
ranking_compiled <- vi_spec_render(
  ranking_spec, list(ranking_settings = ranking_settings), render = FALSE
)

ranking_board <- vi_board(list(
  vi_panel(ranking_point_chart, row = 1L, col = 1L, height = "460px"),
  vi_panel(ranking_heatmap, row = 1L, col = 2L, height = "460px"),
  vi_panel(ranking_setting_chart, row = 2L, col = 1L, height = "440px"),
  vi_panel(ranking_forest, row = 2L, col = 2L, height = "440px"),
  vi_panel(ranking_hetero_chart, row = 3L, col = 1L, colspan = 2L, height = "420px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(ranking_board))
}
