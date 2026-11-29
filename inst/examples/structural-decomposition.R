# Marker-Bartlett score association from StatisticalModelingIntelligence.
# The indicator tables are supplied. Loadings and beta are the fit.
# A weak indicator block is refused. Factor scores are not returned.
library(PlotEngine)
library(StatisticalModelingIntelligence)
library(data.table)

structural_bars <- list(label = list(fontSize = 11))

structural_table <- function(kind) {
  i <- seq_len(40)
  base <- (i - 20.5) / 10
  if (identical(kind, "strong")) {
    return(data.table(
      x1 = base,
      x2 = base + 0.15 * ((i %% 3) - 1),
      x3 = 0.9 * base - 0.1 * ((i %% 5) - 2),
      y1 = 0.7 * base,
      y2 = 0.6 * base + 0.05 * ((i %% 4) - 1.5),
      y3 = 0.55 * base
    ))
  }
  if (identical(kind, "mild")) {
    return(data.table(
      x1 = base,
      x2 = base + 0.15 * ((i %% 3) - 1),
      x3 = 0.9 * base - 0.1 * ((i %% 5) - 2),
      y1 = 0.25 * base + 0.02 * ((i %% 3) - 1),
      y2 = 0.22 * base,
      y3 = 0.20 * base + 0.03 * ((i %% 4) - 1.5)
    ))
  }
  data.table(
    x1 = rep(c(-1, 1), 20),
    x2 = rep(c(-1, -1, 1, 1), 10),
    x3 = rep(c(1, -1, -1, 1), 10),
    y1 = base,
    y2 = base / 1.2,
    y3 = base / 1.4
  )
}

structural_clock <- system.time({
  structural_strong_table <- structural_table("strong")
  structural_mild_table <- structural_table("mild")
  structural_weak_table <- structural_table("weak")
  structural_strong <- smi_structural_score(
    structural_strong_table, c("x1", "x2", "x3"), c("y1", "y2", "y3")
  )
  structural_mild <- smi_structural_score(
    structural_mild_table, c("x1", "x2", "x3"), c("y1", "y2", "y3")
  )
  structural_weak <- smi_structural_score(
    structural_weak_table, c("x1", "x2", "x3"), c("y1", "y2", "y3")
  )
})
structural_elapsed <- unname(structural_clock[["elapsed"]])

if (!isTRUE(structural_strong$ok) || !isTRUE(structural_mild$ok)) {
  stop("StatisticalModelingIntelligence did not return the two score slopes.")
}
if (!is_smi_failure(structural_weak)) {
  stop("StatisticalModelingIntelligence accepted the weak indicator block.")
}

structural_one <- function(name, fit) {
  rbind(
    data.table(
      scenario = name,
      indicator = paste0("x", seq_along(fit$loadings_x)),
      loading = as.numeric(fit$loadings_x)
    ),
    data.table(
      scenario = name,
      indicator = paste0("y", seq_along(fit$loadings_y)),
      loading = as.numeric(fit$loadings_y)
    )
  )
}
structural_loadings <- rbindlist(list(
  structural_one("strong", structural_strong),
  structural_one("mild", structural_mild)
))

structural_beta <- data.table(
  scenario = c("strong", "mild"),
  beta = c(structural_strong$beta_hat, structural_mild$beta_hat)
)
structural_supplied <- rbindlist(list(
  data.table(index = seq_len(40), series = "strong x1", value = structural_strong_table$x1),
  data.table(index = seq_len(40), series = "strong y1", value = structural_strong_table$y1),
  data.table(index = seq_len(40), series = "mild y1", value = structural_mild_table$y1)
))

structural_loading_chart <- Bars(
  structural_loadings, x = "indicator", y = "loading", group = "scenario",
  TitleParams = TitleParams(text = "Returned loadings on two supplied indicator tables")
)
structural_beta_chart <- Bars(
  structural_beta, x = "scenario", y = "beta",
  TitleParams = TitleParams(text = paste0(
    "Returned marker-score slope. Weak block: ", structural_weak$code, "."
  ))
)
structural_input_chart <- Lines(
  structural_supplied, x = "index", y = "value", group = "series",
  TitleParams = TitleParams(text = "Supplied indicators. Factor scores were not returned.")
)
structural_compiled <- Bars(
  structural_beta, x = "scenario", y = "beta",
  TitleParams = TitleParams(text = "Returned marker-score slope")
)
structural_board <- Display(
  list(
    loadings = structural_loading_chart, beta = structural_beta_chart,
    supplied = structural_input_chart
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(structural_board)
}
