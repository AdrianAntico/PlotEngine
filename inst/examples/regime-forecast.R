# Regime path and variance forecast from ForecastIntelligence 0.5.1.
# The two series are inputs. The regime path, transition, and sigma path are returned.
library(PlotEngine)
library(ForecastIntelligence)
library(data.table)

forecast_separated <- c(rep(-1.1, 40), rep(1.4, 40)) + rep(c(-0.2, 0.1, 0.05, -0.1), 20)
forecast_quiet <- rep(c(0.02, -0.01, 0, 0.01), 15)
forecast_fit <- list(
  separated = fi_fit_markov_switching(forecast_separated),
  quiet = fi_fit_markov_switching(forecast_quiet)
)
forecast_garch <- list(
  separated = fi_garch_forecast(fi_garch_fit(forecast_separated), horizon = 6L),
  quiet = fi_garch_forecast(fi_garch_fit(forecast_quiet), horizon = 6L)
)
forecast_series <- rbindlist(list(
  data.table(scenario = "separated", t = seq_along(forecast_separated), value = forecast_separated,
    regime = as.numeric(forecast_fit$separated$regime_path)),
  data.table(scenario = "quiet", t = seq_along(forecast_quiet), value = forecast_quiet,
    regime = as.numeric(forecast_fit$quiet$regime_path))
))
forecast_sigma <- rbindlist(lapply(names(forecast_garch), function(name) {
  ahead <- forecast_garch[[name]]
  data.table(scenario = name, horizon = seq_along(ahead$sigma), sigma = as.numeric(ahead$sigma))
}))
forecast_sigma_limits <- rbindlist(lapply(split(forecast_sigma, by = "scenario"), function(rows) {
  lo <- min(rows$sigma)
  hi <- max(rows$sigma)
  span <- hi - lo
  pad <- if (span == 0) max(abs(lo) * 0.04, 1e-4) else max(span * 0.35, 1e-4)
  data.table(
    scenario = rows$scenario[[1]],
    sigma_min = lo, sigma_max = hi,
    ymin = lo - pad, ymax = hi + pad,
    pad_is_visual = TRUE
  )
}))

forecast_series_chart <- Lines(
  forecast_series, x = "t", y = c("value", "regime"), y_axis = c(0L, 1L), group = "scenario",
  TitleParams = TitleParams(text = paste0(
    forecast_fit$separated$markov_state, " · p_stay ",
    format(forecast_fit$separated$p_stay, digits = 4)
  ))
)
transition <- forecast_fit$separated$transition
if (is.null(rownames(transition))) rownames(transition) <- paste("regime", seq_len(nrow(transition)))
if (is.null(colnames(transition))) colnames(transition) <- paste("regime", seq_len(ncol(transition)))
forecast_cells <- as.data.table(as.table(transition))
setnames(forecast_cells, c("from", "to", "probability"))
forecast_cells[, probability := round(probability, 4)]
forecast_transition <- Heatmap(
  forecast_cells, x = "to", y = "from", value = "probability", domain = c(0, 1),
  TitleParams = TitleParams(text = "Returned transition probabilities")
)
forecast_quiet_stay <- Bars(
  data.table(quantity = "p_stay", value = forecast_fit$quiet$p_stay),
  x = "quantity", y = "value",
  TitleParams = TitleParams(text = paste0(
    forecast_fit$quiet$markov_state, ". No transition matrix was returned."
  ))
)
forecast_sigma_chart <- Lines(
  forecast_sigma, x = "horizon", y = "sigma", group = "scenario",
  TitleParams = TitleParams(text = "Returned sigma. Axis pad is visual.")
)
forecast_board <- Display(
  list(
    series = forecast_series_chart, transition = forecast_transition,
    quiet = forecast_quiet_stay, sigma = forecast_sigma_chart
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(forecast_board)
}
