# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Configuration 0.3.0 examples. Quantities are literal illustrative inputs.
# Source this file after library(PlotEngine), then call
# vi_configuration_examples(). Chart constructors are not required.

vi_configuration_examples <- function() {
  quarters <- c("Q1", "Q2", "Q3", "Q4")
  actual <- c(80, 110, 128, 105)
  planned <- c(90, 100, 120, 115)
  margin <- c(0.18, 0.23, 0.26, 0.21)
  axes <- list(
    xAxis = list(type = "category", data = quarters),
    yAxis = list(
      list(type = "value", name = "USD"),
      list(type = "value", name = "Ratio", position = "right")
    )
  )
  mixed_series <- list(
    list(type = "bar", name = "Actual", data = actual),
    list(type = "line", name = "Planned", data = planned),
    list(
      type = "line", name = "Margin", yAxisIndex = 1L, data = margin,
      areaStyle = structure(list(), names = character(0))
    )
  )
  quiet_axes <- vi_config_reuse("quiet-axes", list(
    xAxis = list(axisTick = list(show = FALSE)),
    yAxis = list(axisTick = list(show = FALSE))
  ))
  tools <- vi_config_reuse("toolbox", vi_toolbox_options(data_zoom = FALSE))

  simple <- vi_resolve_config(
    family = "cartesian",
    user = list(
      title = list(text = "Supplied actual"),
      xAxis = list(type = "category", data = quarters),
      yAxis = list(type = "value", name = "USD"),
      series = list(list(type = "bar", name = "Actual", data = actual))
    )
  )
  mixed <- vi_resolve_config(
    family = "cartesian",
    user = c(list(title = list(text = "Supplied mixed series")), axes, list(series = mixed_series))
  )
  midnight <- vi_resolve_config(
    family = "cartesian",
    theme = vi_theme("midnight"),
    defaults = FALSE,
    user = c(list(title = list(text = "Midnight mixed series")), axes, list(series = mixed_series))
  )
  paper <- vi_resolve_config(
    family = "cartesian",
    theme = vi_theme("paper", font_size = 13),
    defaults = FALSE,
    user = c(list(title = list(text = "Paper mixed series")), axes, list(series = mixed_series))
  )
  series_override <- vi_resolve_config(
    family = "cartesian",
    user = c(list(title = list(text = "Series overrides")), axes, list(series = mixed_series)),
    series = list(
      vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
      vi_series_override("Planned", list(lineStyle = list(width = 3, type = "dashed"))),
      vi_series_override("Margin", list(areaStyle = list(opacity = 0.25)))
    )
  )
  legend_tooltip <- vi_resolve_config(
    family = "cartesian",
    user = c(list(
      title = list(text = "Legend and tooltip"),
      legend = list(left = 12, top = 56, orient = "vertical"),
      grid = list(left = 168),
      tooltip = list(trigger = "item", formatter = "{b}: {c}")
    ), axes, list(series = mixed_series))
  )
  advanced <- vi_resolve_config(
    family = "cartesian",
    user = c(list(
      title = list(text = "Advanced native options"),
      tooltip = list(axisPointer = list(type = "cross")),
      media = list(list(
        query = list(maxWidth = 520),
        option = list(legend = list(show = FALSE), grid = list(top = 48))
      ))
    ), axes, list(series = list(
      list(
        type = "bar", name = "Actual", data = actual,
        emphasis = list(focus = "series"),
        universalTransition = list(enabled = TRUE)
      ),
      mixed_series[[2]],
      mixed_series[[3]]
    )))
  )
  reused <- vi_resolve_config(
    family = "cartesian",
    reusable = list(quiet_axes, tools),
    user = c(list(title = list(text = "Reusable axes and toolbox")), axes, list(series = mixed_series))
  )
  list(
    simple = simple,
    mixed = mixed,
    midnight = midnight,
    paper = paper,
    series_override = series_override,
    legend_tooltip = legend_tooltip,
    advanced = advanced,
    reused = reused
  )
}
