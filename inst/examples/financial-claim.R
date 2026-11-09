# Claim value, sensitivity, and path risk from FinancialIntelligence 0.4.4.
# Every grid cell is one fi_bs return. The payoff path is fi_claim_mc.
# Risk measures are fi_risk on those returned payoffs.
# A closed-form value is not permission to trade.
library(PlotEngine)
library(FinancialIntelligence)
library(data.table)

financial_bars <- list(label = list(fontSize = 11))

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

financial_path_chart <- Lines(
  financial_paths, x = "path", y = "discounted_payoff",
  TitleParams = TitleParams(text = paste0(
    "Returned discounted payoffs. Mean ",
    format(financial_mc$summary$mean, digits = 3),
    ". Not permission to trade."
  ))
)
financial_surface <- Heatmap(
  financial_grid, x = "volatility", y = "spot", value = "value",
  domain = range(financial_grid$value),
  TitleParams = TitleParams(text = "Each cell is a returned fi_bs call value")
)
financial_price_chart <- Bars(
  financial_prices, x = "contract", y = "value",
  TitleParams = TitleParams(text = "Returned call, put, and forward")
)
financial_greek_chart <- Bars(
  financial_greeks, x = "greek", y = "value", group = "source",
  TitleParams = TitleParams(text = "Analytic greeks and the package finite moves")
)
financial_probability_measures <- financial_measures[measure %in% c("DOWNSIDE_PROB", "HITTING")]
financial_level_text <- paste(
  vapply(c("VOLATILITY", "VAR", "ES"), function(name) {
    paste(name, format(financial_measures[measure == name, value], digits = 3))
  }, ""),
  collapse = ". "
)
financial_risk_chart <- Bars(
  financial_probability_measures, x = "measure", y = "value",
  TitleParams = TitleParams(text = paste0(
    "Returned ", financial_level_text,
    ". ", financial_risk$convention, "."
  ))
)
financial_compiled <- Bars(
  financial_prices, x = "contract", y = "value",
  TitleParams = TitleParams(text = "Returned closed form")
)
financial_board <- Display(
  list(
    paths = financial_path_chart, surface = financial_surface, prices = financial_price_chart,
    greeks = financial_greek_chart, risk = financial_risk_chart
  ),
  columns = 2L
)

if (sys.nframe() == 0L) {
  print(financial_board)
}
