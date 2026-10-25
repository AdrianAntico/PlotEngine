# Structural path from StructuralIntelligence 0.1.0.
# The indicator tables are supplied. Loadings and beta are the fit.
# A weak indicator block is refused. Factor scores are not returned.
library(VisualizationIntelligence)
library(StructuralIntelligence)
library(data.table)

structural_read <- htmlwidgets::JS("function(p){var v=p.value;if(Array.isArray(v)){v=v[v.length-1];}else if(v&&typeof v==='object'){var key=null;if(p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key?v[key]:(v.value==null?NaN:v.value);}if(typeof v!=='number'||!isFinite(v))return '';var a=Math.abs(v);if(a!==0&&(a<0.001||a>=10000))return v.toExponential(2);var d=a>=1000?0:(a>=100?1:(a>=10?2:3));var m=Math.pow(10,d);return String(Math.round((v+Number.EPSILON)*m)/m);}")
structural_bars <- list(label = list(formatter = structural_read, fontSize = 11))

structural_table <- function(kind) {
  i <- seq_len(40)
  base <- (i - 20.5) / 10
  if (identical(kind, "strong")) {
    return(data.frame(
      x1 = base,
      x2 = base + 0.15 * ((i %% 3) - 1),
      x3 = 0.9 * base - 0.1 * ((i %% 5) - 2),
      y1 = 0.7 * base,
      y2 = 0.6 * base + 0.05 * ((i %% 4) - 1.5),
      y3 = 0.55 * base
    ))
  }
  if (identical(kind, "mild")) {
    return(data.frame(
      x1 = base,
      x2 = base + 0.15 * ((i %% 3) - 1),
      x3 = 0.9 * base - 0.1 * ((i %% 5) - 2),
      y1 = 0.25 * base + 0.02 * ((i %% 3) - 1),
      y2 = 0.22 * base,
      y3 = 0.20 * base + 0.03 * ((i %% 4) - 1.5)
    ))
  }
  data.frame(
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
  structural_strong <- sti_fit_sem(
    structural_strong_table, c("x1", "x2", "x3"), c("y1", "y2", "y3")
  )
  structural_mild <- sti_fit_sem(
    structural_mild_table, c("x1", "x2", "x3"), c("y1", "y2", "y3")
  )
  structural_weak <- sti_fit_sem(
    structural_weak_table, c("x1", "x2", "x3"), c("y1", "y2", "y3")
  )
})
structural_elapsed <- unname(structural_clock[["elapsed"]])

if (!isTRUE(structural_strong$ok) || !isTRUE(structural_mild$ok)) {
  stop("StructuralIntelligence did not return the two path fits.")
}
if (!is_sti_failure(structural_weak)) {
  stop("StructuralIntelligence accepted the weak indicator block.")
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

structural_loading_chart <- vi_bar(
  structural_loadings, "indicator", "loading", group = "scenario",
  title = "Returned loadings on two supplied indicator tables",
  x_label = "Indicator", y_label = "Loading",
  legend = "bottom",
  palette = c("#1d4e89", "#0e8f7a"),
  tooltip_digits = 6L,
  series_options = structural_bars,
  native = list(animation = FALSE)
)
structural_beta_chart <- vi_bar(
  structural_beta, "scenario", "beta",
  title = paste0(
    "Returned beta. Weak block: ", structural_weak$code, "."
  ),
  x_label = "Supplied table", y_label = "Beta",
  tooltip_digits = 6L,
  series_options = structural_bars,
  native = list(animation = FALSE)
)
structural_input_chart <- vi_line(
  structural_supplied, "index", "value", group = "series",
  title = "Supplied indicators. Factor scores were not returned.",
  x_label = "Row", y_label = "Supplied value",
  legend = "bottom",
  palette = c("#1d4e89", "#e07a2f", "#0e8f7a"),
  native = list(animation = FALSE)
)

structural_spec <- vi_spec(
  "Bars", "structural_beta",
  mapping = list(XVar = "scenario", YVar = "beta"),
  args = list(title = "Returned structural beta", y_label = "Beta")
)
structural_compiled <- vi_spec_render(
  structural_spec, list(structural_beta = structural_beta), render = FALSE
)

structural_board <- vi_board(list(
  vi_panel(structural_loading_chart, row = 1L, col = 1L, colspan = 2L, height = "460px"),
  vi_panel(structural_beta_chart, row = 2L, col = 1L, height = "420px"),
  vi_panel(structural_input_chart, row = 2L, col = 2L, height = "420px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(structural_board))
}
