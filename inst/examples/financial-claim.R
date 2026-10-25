# Claim value, sensitivity, and path risk from FinancialIntelligence 0.4.4.
# Every grid cell is one fi_bs return. The payoff path is fi_claim_mc.
# Risk measures are fi_risk on those returned payoffs.
# A closed-form value is not permission to trade.
library(VisualizationIntelligence)
library(FinancialIntelligence)
library(data.table)

financial_read <- htmlwidgets::JS("function(p){var v=p.value;if(Array.isArray(v)){v=v[v.length-1];}else if(v&&typeof v==='object'){var key=null;if(p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key?v[key]:(v.value==null?NaN:v.value);}if(typeof v!=='number'||!isFinite(v))return '';var a=Math.abs(v);if(a!==0&&(a<0.001||a>=10000))return v.toExponential(2);var d=a>=1000?0:(a>=100?1:(a>=10?2:3));var m=Math.pow(10,d);return String(Math.round((v+Number.EPSILON)*m)/m);}")
financial_bars <- list(label = list(formatter = financial_read, fontSize = 11))

financial_terms <- list(spot = 100, strike = 100, rate = 0.05, vol = 0.2, horizon = 1)
financial_claim <- fi_claim(
  spot = financial_terms$spot, strike = financial_terms$strike,
  horizon = financial_terms$horizon, rate = financial_terms$rate,
  vol = financial_terms$vol, kind = "TERMINAL_CALL"
)

financial_clock <- system.time({
  financial_bs <- fi_bs(
    financial_terms$spot, financial_terms$strike, financial_terms$rate,
    financial_terms$vol, financial_terms$horizon, "TERMINAL_CALL"
  )
  financial_sensitivity <- fi_claim_sensitivities(financial_claim)
  financial_mc <- fi_claim_mc(financial_claim, n_paths = 80L, seed = 11L)
  financial_risk <- fi_risk(
    pnl = as.numeric(financial_mc$values),
    alpha = 0.95,
    axes = list(
      PROCESS = TRUE, PARAMETER = FALSE, STRUCTURAL = FALSE,
      STATE_ESTIMATION = FALSE, DATA = FALSE
    )
  )
  financial_spots <- seq(80, 120, by = 10)
  financial_vols <- c(0.10, 0.15, 0.20, 0.30, 0.40)
  financial_grid <- rbindlist(lapply(financial_spots, function(spot) {
    rbindlist(lapply(financial_vols, function(vol) {
      price <- fi_bs(
        spot, financial_terms$strike, financial_terms$rate,
        vol, financial_terms$horizon, "TERMINAL_CALL"
      )
      data.table(
        spot = sprintf("%.0f", spot),
        volatility = sprintf("%.2f", vol),
        value = price$value
      )
    }))
  }))
})
financial_elapsed <- unname(financial_clock[["elapsed"]])

if (!isTRUE(financial_bs$ok) || !isTRUE(financial_sensitivity$ok) || !isTRUE(financial_mc$ok)) {
  stop("FinancialIntelligence did not return the claim results.")
}
if (fi_is_failure(financial_risk)) {
  stop("FinancialIntelligence did not return risk measures for the path payoffs.")
}

financial_prices <- data.table(
  contract = c("call", "put", "forward"),
  value = c(financial_bs$call, financial_bs$put, financial_bs$forward)
)
financial_paths <- data.table(
  path = seq_along(financial_mc$values),
  discounted_payoff = as.numeric(financial_mc$values)
)
financial_greeks <- rbindlist(list(
  data.table(
    greek = c("delta", "vega", "theta", "rho"),
    source = "analytic",
    value = c(
      financial_sensitivity$analytic$delta,
      financial_sensitivity$analytic$vega,
      financial_sensitivity$analytic$theta,
      financial_sensitivity$analytic$rho
    )
  ),
  data.table(
    greek = c("delta", "vega", "theta", "rho"),
    source = "finite move",
    value = c(
      financial_sensitivity$finite_move$dV_dstate,
      financial_sensitivity$finite_move$dV_dvol,
      financial_sensitivity$finite_move$dV_dtime,
      financial_sensitivity$finite_move$dV_drate
    )
  )
))
financial_measures <- rbindlist(lapply(financial_risk$measures, function(item) {
  data.table(measure = item$measure_id, value = item$value)
}))
financial_axes <- paste(
  names(financial_risk$uncertainty_axes)[vapply(financial_risk$uncertainty_axes, isTRUE, logical(1))],
  collapse = ", "
)

financial_path_chart <- vi_line(
  financial_paths, "path", "discounted_payoff",
  title = paste0(
    "Returned discounted payoffs. Mean ",
    format(financial_mc$summary$mean, digits = 3),
    ". Not permission to trade."
  ),
  x_label = "Path", y_label = "Discounted payoff",
  show_symbol = FALSE,
  native = list(animation = FALSE)
)
financial_surface <- vi_heatmap(
  financial_grid, "volatility", "spot", "value",
  domain = range(financial_grid$value),
  colors = c("#e7eef8", "#1d4e89"),
  labels = FALSE,
  title = "Each cell is a returned fi_bs call value"
)
financial_price_chart <- vi_bar(
  financial_prices, "contract", "value",
  title = "Returned call, put, and forward",
  x_label = "Closed form", y_label = "Value",
  tooltip_digits = 6L,
  series_options = financial_bars,
  native = list(animation = FALSE)
)
financial_greek_chart <- vi_bar(
  financial_greeks, "greek", "value", group = "source",
  title = "Analytic greeks and the package finite moves",
  x_label = "Greek", y_label = "Returned derivative",
  legend = "bottom",
  palette = c("#1d4e89", "#e07a2f"),
  tooltip_digits = 6L,
  series_options = financial_bars,
  native = list(animation = FALSE)
)
financial_probability_measures <- financial_measures[measure %in% c("DOWNSIDE_PROB", "HITTING")]
financial_level_text <- paste(
  vapply(c("VOLATILITY", "VAR", "ES"), function(name) {
    paste(name, format(financial_measures[measure == name, value], digits = 3))
  }, ""),
  collapse = ". "
)
financial_risk_chart <- vi_bar(
  financial_probability_measures, "measure", "value",
  title = paste0(
    "Returned ", financial_level_text,
    ". ", financial_risk$convention, "."
  ),
  x_label = "Probability measure", y_label = "Returned value",
  y_min = 0, y_max = 1,
  tooltip_digits = 6L,
  series_options = financial_bars,
  native = list(animation = FALSE)
)

financial_spec <- vi_spec(
  "Bars", "financial_prices",
  mapping = list(XVar = "contract", YVar = "value"),
  args = list(title = "Returned closed form", y_label = "Value")
)
financial_compiled <- vi_spec_render(
  financial_spec, list(financial_prices = financial_prices), render = FALSE
)

financial_board <- vi_board(list(
  vi_panel(financial_path_chart, row = 1L, col = 1L, colspan = 2L, height = "420px"),
  vi_panel(financial_surface, row = 2L, col = 1L, height = "460px"),
  vi_panel(financial_price_chart, row = 2L, col = 2L, height = "460px"),
  vi_panel(financial_greek_chart, row = 3L, col = 1L, height = "420px"),
  vi_panel(financial_risk_chart, row = 3L, col = 2L, height = "420px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(financial_board))
}
