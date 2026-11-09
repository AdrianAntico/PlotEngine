# Ranking probabilities from RankingIntelligence 0.4.0.
# The fixtures supply the items. The probabilities, ranks, and intervals are returned.
# The Gaussian correlation is an input to the copula call, not a fixture output.
# A ranking revision is not a decision authorization.
library(PlotEngine)
library(RankingIntelligence)
library(data.table)

ranking_bars <- list(label = list(fontSize = 11))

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
ranking_point_chart <- Bars(
  ranking_disagreement, x = "item", y = c("point", "p_best"), y_axis = c(0L, 1L),
  TitleParams = TitleParams(text = paste0(
    "Point ", ranking_point_leader,
    ". P(best) ", ranking_probability_leader,
    ". Rank ", ranking_expected_leader, "."
  ))
)
ranking_heatmap <- Heatmap(
  ranking_pair_table, x = "other", y = "item", value = "probability",
  domain = c(0, 1),
  TitleParams = TitleParams(text = "Returned P(item > other), rounded to 4 decimals")
)
ranking_setting_chart <- Bars(
  ranking_settings, x = "item", y = "probability", group = "setting",
  TitleParams = TitleParams(text = "Independence and the supplied Gaussian copula")
)
ranking_forest <- Forest(
  ranking_interval, label = "item", estimate = "probability",
  lower = "lower", upper = "upper",
  TitleParams = TitleParams(text = "Copula P(best) and the returned interval ends")
)
ranking_hetero_chart <- Bars(
  ranking_hetero, x = "item", y = c("point", "p_best"), y_axis = c(0L, 1L),
  TitleParams = TitleParams(text = "Heterogeneous laws. Point and P(best) are both returned.")
)
ranking_compiled <- Bars(
  ranking_settings, x = "item", y = "probability", group = "setting",
  TitleParams = TitleParams(text = "Returned probability of being best")
)
ranking_board <- Display(
  list(
    point = ranking_point_chart, pairs = ranking_heatmap, settings = ranking_setting_chart,
    interval = ranking_forest, hetero = ranking_hetero_chart
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(ranking_board)
}
