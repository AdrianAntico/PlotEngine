# Regime path and variance forecast from ForecastIntelligence 0.5.1.
# The two series are inputs. The regime path, transition, and sigma path are returned.
library(VisualizationIntelligence)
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

forecast_registry <- data.table(scenario = c("separated", "quiet"), marker = "forecast")
forecast_frames <- vi_prepare_frames(forecast_registry, "scenario", "marker")
forecast_labels <- c(
  "Separated levels: two regimes identified",
  "Quiet series: one regime, transition not returned"
)

forecast_series_chart <- vi_evolution(
  function(frame) {
    key <- as.character(frame$data$scenario[[1]])
    fit <- forecast_fit[[key]]
    rows <- forecast_series[scenario == key]
    vi_line(
      rows, "t", c("value", "regime"), y_axis = c(0L, 1L),
      title = paste0(fit$markov_state, " · p_stay ", format(fit$p_stay, digits = 4)),
      x_label = "Time", y_label = "Series", secondary_label = "Regime index",
      legend = "bottom", native = list(animation = FALSE)
    )
  },
  forecast_frames, labels = forecast_labels, interval = 900, loop = FALSE,
  autoplay = FALSE, show_controls = TRUE, playback_group = "regime-forecast",
  elementId = "forecast-series", frame_order = "supplied"
)

forecast_transition <- vi_evolution(
  function(frame) {
    key <- as.character(frame$data$scenario[[1]])
    fit <- forecast_fit[[key]]
    if (is.matrix(fit$transition)) {
      transition <- fit$transition
      if (is.null(rownames(transition))) {
        rownames(transition) <- paste("regime", seq_len(nrow(transition)))
      }
      if (is.null(colnames(transition))) {
        colnames(transition) <- paste("regime", seq_len(ncol(transition)))
      }
      cells <- as.data.table(as.table(transition))
      setnames(cells, c("from", "to", "probability"))
      cells[, probability := round(probability, 4)]
      cells[, from := paste("from", from)]
      cells[, to := paste("to", to)]
      vi_heatmap(
        cells, "to", "from", "probability", domain = c(0, 1),
        colors = c("#e7eef8", "#1d4e89"),
        title = "Returned transition probabilities"
      )
    } else {
      vi_bar(
        data.table(quantity = "p_stay", value = fit$p_stay),
        "quantity", "value",
        title = paste0(fit$markov_state, ". No transition matrix was returned."),
        y_label = "Returned stay probability",
        y_min = 0, y_max = 1, native = list(animation = FALSE)
      )
    }
  },
  forecast_frames, labels = forecast_labels, interval = 900, loop = FALSE,
  autoplay = FALSE, show_controls = FALSE, playback_group = "regime-forecast",
  elementId = "forecast-transition", frame_order = "supplied"
)

forecast_sigma_chart <- vi_evolution(
  function(frame) {
    key <- as.character(frame$data$scenario[[1]])
    rows <- forecast_sigma[scenario == key]
    window <- forecast_sigma_limits[scenario == key]
    vi_line(
      rows, "horizon", "sigma",
      title = sprintf(
        "Returned sigma %s to %s. Axis pad is visual.",
        format(window$sigma_min, digits = 8),
        format(window$sigma_max, digits = 8)
      ),
      x_label = "Horizon", y_label = "Sigma",
      x_min = 1, x_max = 6,
      y_min = window$ymin, y_max = window$ymax,
      show_symbol = TRUE,
      native = list(animation = FALSE)
    )
  },
  forecast_frames, labels = forecast_labels, interval = 900, loop = FALSE,
  autoplay = FALSE, show_controls = FALSE, playback_group = "regime-forecast",
  elementId = "forecast-sigma", frame_order = "supplied"
)

forecast_board <- vi_board(list(
  vi_panel(forecast_series_chart, row = 1L, col = 1L, colspan = 2L, height = "460px"),
  vi_panel(forecast_transition, row = 2L, col = 1L, height = "440px"),
  vi_panel(forecast_sigma_chart, row = 2L, col = 2L, height = "440px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(forecast_board))
}
