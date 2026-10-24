test_that("schema metadata follows the pinned ECharts 6.1.0 option tree", {
  schema <- vi_config_schema()
  expect_identical(schema$echarts, "6.1.0")
  expect_true("series" %in% schema$root_keys)
  expect_false("legned" %in% schema$root_keys)
  expect_true("smooth" %in% vi_config_keys(series_type = "line"))
  expect_false("barWidth" %in% vi_config_keys(series_type = "line"))
  expect_true("barWidth" %in% vi_config_keys(series_type = "bar"))
  expect_true("trigger" %in% vi_config_keys("tooltip"))
  expect_true("containLabel" %in% vi_config_keys("grid"))
})

test_that("defaults fill absent paths and user values win", {
  resolved <- vi_resolve_config(
    user = list(
      title = list(text = "Supplied quarters"),
      backgroundColor = "#f4f1ea",
      series = list(list(type = "bar", name = "Actual", data = c(80, 110)))
    ),
    family = "cartesian"
  )
  expect_identical(resolved$contract, "visualizationintelligence.config")
  expect_identical(resolved$version, "0.3.0")
  expect_identical(resolved$option$backgroundColor, "#f4f1ea")
  expect_identical(resolved$option$title$text, "Supplied quarters")
  expect_identical(resolved$option$title$left, "center")
  expect_identical(resolved$option$tooltip$trigger, "axis")
  expect_true(isTRUE(resolved$option$aria$enabled))
  expect_true(isTRUE(resolved$option$grid$containLabel))
  expect_identical(resolved$option$series[[1]]$name, "Actual")
  expect_identical(resolved$option$series[[1]]$label$color, "#18263b")
  expect_true(any(vapply(resolved$report$displaced, function(item) {
    identical(item$path, "backgroundColor") && identical(item$to, "user")
  }, logical(1))))
  expect_false("subtext" %in% names(resolved$option$title))
})

test_that("explicit NULL is kept and a clear removes an inherited key", {
  kept <- vi_resolve_config(
    user = list(backgroundColor = NULL, series = list(list(type = "bar", data = c(1, 2)))),
    defaults = vi_presentation_defaults()
  )
  expect_true("backgroundColor" %in% names(kept$option))
  expect_null(kept$option$backgroundColor)
  expect_true("backgroundColor" %in% kept$report$explicit_null)

  cleared <- vi_resolve_config(
    user = list(series = list(list(type = "pie", data = list(list(name = "A", value = 1))))),
    clear = "legend"
  )
  expect_false("legend" %in% names(cleared$option))
  expect_true("legend" %in% cleared$report$cleared)

  nested <- vi_resolve_config(user = list(
    tooltip = list(trigger = "item", confine = vi_clear()),
    series = list(list(type = "bar", data = vi_array(1)))
  ))
  expect_identical(nested$option$tooltip$trigger, "item")
  expect_false("confine" %in% names(nested$option$tooltip))
})

test_that("clear outranks a user value only as a reported conflict", {
  expect_error(
    vi_resolve_config(
      user = list(legend = list(show = TRUE), series = list(list(type = "bar", data = c(1)))),
      clear = "legend"
    ),
    "CONFIG_CONFLICT"
  )
  reported <- vi_resolve_config(
    user = list(legend = list(show = TRUE), series = list(list(type = "bar", data = c(1)))),
    clear = "legend",
    on_conflict = "report"
  )
  expect_false("legend" %in% names(reported$option))
  expect_true(any(vapply(reported$report$conflicts, function(item) identical(item$path, "legend"), logical(1))))
})

test_that("reusable fragments and series overrides conflict inside their own layer", {
  quiet <- vi_config_reuse("quiet", list(tooltip = list(trigger = "item")))
  loud <- vi_config_reuse("loud", list(tooltip = list(trigger = "axis")))
  expect_error(
    vi_resolve_config(reusable = list(quiet, loud), user = list(series = list(list(type = "bar", data = c(1))))),
    "CONFIG_CONFLICT"
  )
  reported <- vi_resolve_config(
    reusable = list(quiet, loud),
    user = list(series = list(list(type = "bar", data = c(1)))),
    on_conflict = "report"
  )
  expect_identical(reported$option$tooltip$trigger, "item")

  same <- vi_resolve_config(
    reusable = list(quiet, vi_config_reuse("also-quiet", list(tooltip = list(trigger = "item")))),
    user = list(series = list(list(type = "bar", data = c(1))))
  )
  expect_identical(same$option$tooltip$trigger, "item")
  expect_length(same$report$conflicts, 0)

  expect_error(
    vi_resolve_config(
      user = list(series = list(list(type = "bar", name = "Actual", data = c(1, 2)))),
      series = list(
        vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
        vi_series_override("Actual", list(itemStyle = list(color = "#1763b1")))
      )
    ),
    "CONFIG_CONFLICT"
  )
})

test_that("series overrides win over theme and lose to the user", {
  theme <- vi_config_theme(
    option = list(color = c("#111111", "#222222")),
    series = list(itemStyle = list(color = "#333333"))
  )
  overridden <- vi_resolve_config(
    user = list(series = list(
      list(type = "bar", name = "Actual", data = c(1, 2)),
      list(type = "line", name = "Planned", data = c(3, 4))
    )),
    theme = theme,
    series = list(
      vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
      vi_series_override(1L, list(lineStyle = list(width = 3)))
    ),
    defaults = FALSE
  )
  expect_identical(overridden$option$series[[1]]$itemStyle$color, "#b33d53")
  expect_identical(overridden$option$series[[2]]$lineStyle$width, 3)
  expect_identical(overridden$option$series[[2]]$itemStyle$color, "#333333")

  user_wins <- vi_resolve_config(
    user = list(series = list(list(
      type = "bar", name = "Actual", data = c(1),
      itemStyle = list(color = "#1763b1")
    ))),
    series = vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
    defaults = FALSE
  )
  expect_identical(user_wins$option$series[[1]]$itemStyle$color, "#1763b1")
  expect_true(any(vapply(user_wins$report$displaced, function(item) identical(item$from, "user"), logical(1))))

  expect_error(
    vi_resolve_config(
      user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
      series = vi_series_override("Missing", list(itemStyle = list(color = "#b33d53"))),
      defaults = FALSE
    ),
    "CONFIG_INVALID"
  )
})

test_that("family, theme inheritance, and replacement follow precedence", {
  pie <- vi_resolve_config(
    family = "pie",
    user = list(series = list(list(type = "pie", data = list(list(name = "A", value = 2)))))
  )
  expect_identical(pie$option$tooltip$trigger, "item")
  expect_false("grid" %in% names(pie$option))

  user_trigger <- vi_resolve_config(
    family = "cartesian",
    user = list(
      tooltip = list(trigger = "item"),
      series = list(list(type = "scatter", data = list(c(1, 2))))
    )
  )
  expect_identical(user_trigger$option$tooltip$trigger, "item")
  expect_true(isTRUE(user_trigger$option$tooltip$confine))

  parent <- vi_config_theme(
    name = "parent",
    option = list(backgroundColor = "#111111", textStyle = list(fontSize = 15, color = "#dddddd"))
  )
  child <- vi_config_theme(
    name = "child",
    extends = parent,
    option = list(backgroundColor = "#eeeeee")
  )
  inherited <- vi_resolve_config(
    theme = child,
    defaults = FALSE,
    user = list(series = list(list(type = "bar", data = c(1))))
  )
  expect_identical(inherited$option$backgroundColor, "#eeeeee")
  expect_identical(inherited$option$textStyle$fontSize, 15)

  cycle <- vi_config_theme(name = "a", option = list(backgroundColor = "#111111"))
  cycle$extends <- vi_config_theme(name = "b", extends = cycle, option = list(backgroundColor = "#222222"))
  expect_error(vi_resolve_config(theme = cycle, defaults = FALSE), "cycle")

  replaced <- vi_resolve_config(user = list(
    tooltip = vi_replace(list(trigger = "item")),
    series = list(list(type = "bar", data = vi_array(4)))
  ))
  expect_identical(replaced$option$tooltip, list(trigger = "item"))
  expect_false("confine" %in% names(replaced$option$tooltip))
})

test_that("Codex theme objects are a configuration theme layer", {
  midnight <- vi_theme("midnight")
  resolved <- vi_resolve_config(
    theme = midnight,
    family = "cartesian",
    defaults = FALSE,
    user = list(
      xAxis = list(type = "category", data = c("Q1", "Q2")),
      yAxis = list(type = "value"),
      series = list(list(type = "bar", name = "Actual", data = c(80, 110)))
    )
  )
  expect_identical(resolved$option$backgroundColor, midnight$options$backgroundColor)
  expect_identical(resolved$option$xAxis$axisLabel$color, midnight$axis$axisLabel$color)
  expect_identical(resolved$option$series[[1]]$data, c(80, 110))
})

test_that("invalid options are detected and the caller list is left unchanged", {
  user <- list(title = list(text = "Kept"), series = list(list(type = "bar", data = c(1, 2))))
  expect_error(vi_resolve_config(user = list(legned = list(show = TRUE), series = user$series)), "CONFIG_INVALID")
  reported <- vi_resolve_config(
    user = list(legned = list(show = TRUE), series = user$series),
    on_invalid = "report"
  )
  expect_true(any(vapply(reported$report$invalid, function(item) identical(item$path, "legned"), logical(1))))
  allowed <- vi_resolve_config(
    user = list(series = user$series, customExtension = list(enabled = TRUE)),
    allow_unknown = TRUE,
    defaults = FALSE
  )
  expect_true("customExtension" %in% allowed$report$unknown)

  expect_error(vi_resolve_config(user = list(series = data.frame(a = 1))), "CONFIG_INVALID")
  expect_error(
    vi_resolve_config(user = list(series = list(list(type = "bar", data = c(1, Inf))))),
    "CONFIG_INVALID"
  )
  expect_error(vi_config_family("not-a-family"), "CONFIG_FAMILY")

  resolved <- vi_resolve_config(user = user, defaults = FALSE)
  user$title$text <- "Changed"
  expect_identical(resolved$option$title$text, "Kept")
})

test_that("component arrays merge by index and value arrays are replaced", {
  resolved <- vi_resolve_config(
    reusable = vi_config_reuse("seed", list(
      series = list(
        list(type = "bar", name = "Actual", data = c(1, 2), itemStyle = list(opacity = 0.5)),
        list(type = "line", name = "Extra", data = c(3, 4))
      )
    )),
    user = list(series = list(
      list(name = "Actual", data = c(8), itemStyle = list(color = "#1763b1"))
    )),
    defaults = FALSE
  )
  expect_length(resolved$option$series, 1)
  expect_identical(resolved$option$series[[1]]$data, c(8))
  expect_identical(resolved$option$series[[1]]$type, "bar")
  expect_identical(resolved$option$series[[1]]$itemStyle$opacity, 0.5)
  expect_identical(resolved$option$series[[1]]$itemStyle$color, "#1763b1")
})

test_that("advanced native options validate and the renderer contract stays in place", {
  resolved <- vi_resolve_config(
    family = "cartesian",
    user = list(
      tooltip = list(trigger = "axis", axisPointer = list(type = "cross")),
      aria = list(decal = list(show = TRUE)),
      media = list(list(
        query = list(maxWidth = 480),
        option = list(legend = list(show = FALSE))
      )),
      xAxis = list(type = "category", data = c("Q1", "Q2")),
      yAxis = list(type = "value"),
      series = list(list(
        type = "bar",
        name = "Actual",
        data = c(80, 110),
        emphasis = list(focus = "series"),
        universalTransition = list(enabled = TRUE),
        label = list(formatter = htmlwidgets::JS("function(p){return p.value;}"))
      ))
    )
  )
  expect_identical(resolved$option$series[[1]]$emphasis$focus, "series")
  expect_identical(resolved$option$media[[1]]$query$maxWidth, 480)
  expect_s3_class(resolved$option$series[[1]]$label$formatter, "JS_EVAL")
  widget <- vi_render(vi_chart(resolved$option, vi_controls(renderer = "svg")))
  expect_identical(attr(widget$x, "TOJSON_ARGS")$digits, 17L)
  expect_identical(widget$x$option$series[[1]]$emphasis$focus, "series")
  expect_null(attr(htmlwidgets:::toJSON, "vi_wrapped", exact = TRUE))

  payload <- htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))
  expect_match(payload, '"maxWidth":480', fixed = TRUE)

  nulled <- vi_resolve_config(
    user = list(backgroundColor = NULL, series = list(list(type = "bar", data = vi_array(1)))),
    defaults = FALSE
  )
  widget <- vi_render(nulled$option)
  payload <- htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))
  expect_match(payload, '"backgroundColor":null', fixed = TRUE)
})

test_that("clear paths, series sentinels, and peer fragments keep their contracts", {
  expect_error(
    vi_resolve_config(
      user = list(legend = list(show = TRUE), series = list(list(type = "bar", data = c(1)))),
      clear = "legend.show"
    ),
    "CONFIG_CONFLICT"
  )
  reported_clear <- vi_resolve_config(
    user = list(legend = list(show = TRUE), series = list(list(type = "bar", data = c(1)))),
    clear = "legend.show",
    on_conflict = "report"
  )
  expect_false("show" %in% names(reported_clear$option$legend))
  expect_true(any(vapply(reported_clear$report$conflicts, function(item) identical(item$path, "legend.show"), logical(1))))

  trimmed <- vi_resolve_config(
    user = list(series = list(
      list(type = "bar", name = "A", data = c(1)),
      list(type = "bar", name = "B", data = c(2)),
      list(type = "bar", name = "C", data = c(3))
    )),
    clear = c("series[0]", "series[1]"),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_length(trimmed$option$series, 1)
  expect_identical(trimmed$option$series[[1]]$name, "C")

  held <- vi_resolve_config(
    user = list(tooltip = NULL, series = list(list(type = "bar", data = c(1)))),
    clear = "tooltip.trigger",
    defaults = FALSE
  )
  expect_null(held$option$tooltip)
  expect_true("tooltip" %in% names(held$option))
  expect_true("tooltip" %in% held$report$explicit_null)
  expect_false("tooltip.trigger" %in% held$report$cleared)

  filled <- vi_resolve_config(
    user = list(series = list(list(
      type = "bar", name = "Actual", data = c(1),
      itemStyle = list(color = "#112233")
    ))),
    series = vi_series_override("Actual", list(
      itemStyle = list(borderWidth = 2),
      label = vi_clear()
    ))
  )
  expect_identical(filled$option$series[[1]]$itemStyle$color, "#112233")
  expect_identical(filled$option$series[[1]]$itemStyle$borderWidth, 2)
  expect_false("label" %in% names(filled$option$series[[1]]))

  nulled_color <- vi_resolve_config(
    user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
    series = vi_series_override("Actual", list(itemStyle = list(color = vi_null()))),
    defaults = FALSE
  )
  expect_null(nulled_color$option$series[[1]]$itemStyle$color)
  expect_true("series[0].itemStyle.color" %in% nulled_color$report$explicit_null)

  replaced <- vi_resolve_config(
    user = list(series = list(vi_replace(list(type = "bar", data = c(1, 2))))),
    defaults = vi_presentation_defaults()
  )
  expect_false("label" %in% names(replaced$option$series[[1]]))
  expect_identical(replaced$option$series[[1]]$type, "bar")

  first <- vi_config_reuse("first", list(backgroundColor = vi_clear(), legend = vi_clear()))
  second <- vi_config_reuse("second", list(backgroundColor = "#abcdef", legend = list(show = TRUE)))
  expect_error(
    vi_resolve_config(
      reusable = list(first, second),
      user = list(series = list(list(type = "bar", data = c(1)))),
      defaults = FALSE
    ),
    "CONFIG_CONFLICT"
  )
  kept_clear <- vi_resolve_config(
    reusable = list(first, second),
    user = list(series = list(list(type = "bar", data = c(1)))),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_false("backgroundColor" %in% names(kept_clear$option))
  expect_false("legend" %in% names(kept_clear$option))

  longer <- vi_config_reuse("longer", list(series = list(
    list(type = "bar", name = "A", data = c(1)),
    list(type = "line", name = "B", data = c(2))
  )))
  shorter <- vi_config_reuse("shorter", list(series = list(
    list(type = "bar", name = "A", data = c(1))
  )))
  kept_series <- vi_resolve_config(reusable = list(longer, shorter), defaults = FALSE)
  expect_length(kept_series$option$series, 2)
  expect_identical(kept_series$option$series[[2]]$name, "B")

  empty <- vi_resolve_config(
    series = list(),
    reusable = list(),
    user = list(series = list(list(type = "bar", data = c(1)))),
    defaults = FALSE
  )
  expect_identical(empty$option$series[[1]]$type, "bar")
  printed <- paste(capture.output(print(empty)), collapse = "\n")
  expect_match(printed, "vi_resolved_config 0.3.0", fixed = TRUE)
  expect_match(paste(capture.output(print(empty$report)), collapse = "\n"), "vi_config_report", fixed = TRUE)
})

test_that("same-layer tails, parent clears, and unindexed names keep the earlier value", {
  longer <- vi_config_reuse("longer", list(series = list(
    list(type = "bar", name = "A", data = c(1)),
    list(type = "line", name = "B", data = c(2))
  )))
  shorter <- vi_config_reuse("shorter", list(series = list(
    list(type = "bar", name = "A", data = c(1))
  )))
  kept_defaults <- vi_resolve_config(reusable = list(longer, shorter))
  expect_length(kept_defaults$option$series, 2)
  expect_identical(kept_defaults$option$series[[2]]$name, "B")
  expect_identical(kept_defaults$option$series[[2]]$type, "line")

  long_axis <- vi_config_reuse("axes", list(
    xAxis = list(
      list(type = "category", data = c("Q1", "Q2")),
      list(type = "value")
    ),
    series = list(list(type = "bar", data = c(1, 2)))
  ))
  short_axis <- vi_config_reuse("axis-one", list(
    xAxis = list(list(type = "category", data = c("Q1", "Q2")))
  ))
  kept_axis <- vi_resolve_config(reusable = list(long_axis, short_axis))
  expect_length(kept_axis$option$xAxis, 2)
  expect_identical(kept_axis$option$xAxis[[2]]$type, "value")

  truncated <- vi_resolve_config(
    reusable = longer,
    user = list(series = list(list(name = "Actual", data = c(8))))
  )
  expect_length(truncated$option$series, 1)
  expect_identical(truncated$option$series[[1]]$name, "Actual")
  expect_identical(truncated$option$series[[1]]$type, "bar")

  show_legend <- vi_config_reuse("show-legend", list(
    legend = list(show = TRUE),
    series = list(list(type = "bar", data = c(1)))
  ))
  clear_legend <- vi_config_reuse("clear-legend", list(legend = vi_clear()))
  expect_error(
    vi_resolve_config(reusable = list(show_legend, clear_legend), defaults = FALSE),
    "CONFIG_CONFLICT"
  )
  kept_legend <- vi_resolve_config(
    reusable = list(show_legend, clear_legend),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_true(isTRUE(kept_legend$option$legend$show))

  cleared_by_user <- vi_resolve_config(
    reusable = show_legend,
    user = list(legend = vi_clear(), series = list(list(type = "bar", data = c(1)))),
    defaults = FALSE
  )
  expect_false("legend" %in% names(cleared_by_user$option))

  first_style <- vi_series_override("Actual", list(itemStyle = list(color = "#112233")))
  base_series <- list(series = list(list(type = "bar", name = "Actual", data = c(1))))
  kept_clear_style <- vi_resolve_config(
    user = base_series,
    series = list(first_style, vi_series_override("Actual", list(itemStyle = vi_clear()))),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_identical(kept_clear_style$option$series[[1]]$itemStyle$color, "#112233")
  expect_gte(length(kept_clear_style$report$conflicts), 1)

  kept_null_style <- vi_resolve_config(
    user = base_series,
    series = list(first_style, vi_series_override("Actual", list(itemStyle = vi_null()))),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_identical(kept_null_style$option$series[[1]]$itemStyle$color, "#112233")
  expect_false("series[0].itemStyle" %in% kept_null_style$report$explicit_null)

  bar_a <- vi_config_reuse("bar-a", list(series = list(
    list(type = "bar", name = "A", data = c(1))
  )))
  replace_z <- vi_config_reuse("replace-z", list(series = list(
    vi_replace(list(type = "line", name = "Z", data = c(9)))
  )))
  expect_error(
    vi_resolve_config(reusable = list(bar_a, replace_z), defaults = FALSE),
    "CONFIG_CONFLICT"
  )
  kept_a <- vi_resolve_config(
    reusable = list(bar_a, replace_z),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_identical(kept_a$option$series[[1]]$name, "A")
  expect_identical(kept_a$option$series[[1]]$type, "bar")
  expect_identical(kept_a$option$series[[1]]$data, c(1))

  clear_label <- vi_config_reuse("clear-label", list(
    xAxis = list(axisLabel = vi_clear(), type = "value"),
    series = list(list(type = "bar", data = c(1)))
  ))
  paint_label <- vi_config_reuse("paint-label", list(
    xAxis = list(axisLabel = list(color = "#111111"))
  ))
  expect_error(
    vi_resolve_config(reusable = list(clear_label, paint_label)),
    "CONFIG_CONFLICT"
  )
  kept_label <- vi_resolve_config(
    reusable = list(clear_label, paint_label),
    on_conflict = "report"
  )
  axis <- kept_label$option$xAxis
  if (is.list(axis) && is.null(names(axis))) axis <- axis[[1]]
  expect_false("axisLabel" %in% names(axis))
  expect_identical(axis$type, "value")
  expect_true(any(grepl("axisLabel", kept_label$report$cleared, fixed = TRUE)))

  named <- vi_resolve_config(
    user = list(series = list(
      list(type = "bar", name = "A", data = c(1)),
      list(type = "bar", name = "B", data = c(2))
    )),
    clear = "series.name",
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_false("name" %in% names(named$option$series[[1]]))
  expect_identical(named$option$series[[2]]$name, "B")
  expect_true(any(vapply(named$report$conflicts, function(item) {
    identical(item$path, "series.name")
  }, logical(1))))
  expect_true("series.name" %in% named$report$cleared)

  object_named <- vi_resolve_config(
    user = list(series = list(type = "bar", name = "A", data = c(1))),
    clear = "series.name",
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_false("name" %in% names(object_named$option$series))
  expect_identical(object_named$option$series$type, "bar")

  absent <- vi_resolve_config(
    user = list(series = list(list(type = "bar", data = c(1)))),
    clear = "series.name",
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_false("series.name" %in% absent$report$cleared)
  expect_length(absent$report$conflicts, 0)
})

test_that("object replacement, null slots, and series targets stay explicit", {
  expect_error(
    vi_resolve_config(
      user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
      series = list(
        vi_series_override("Actual", list(itemStyle = list(color = "#112233", borderWidth = 2))),
        vi_series_override("Actual", list(itemStyle = vi_replace(list(opacity = 0.5))))
      ),
      defaults = FALSE
    ),
    "CONFIG_CONFLICT"
  )
  kept_style <- vi_resolve_config(
    user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
    series = list(
      vi_series_override("Actual", list(itemStyle = list(color = "#112233", borderWidth = 2))),
      vi_series_override("Actual", list(itemStyle = vi_replace(list(opacity = 0.5))))
    ),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_identical(kept_style$option$series[[1]]$itemStyle$color, "#112233")
  expect_identical(kept_style$option$series[[1]]$itemStyle$borderWidth, 2)
  expect_false("opacity" %in% names(kept_style$option$series[[1]]$itemStyle))

  nulled <- vi_resolve_config(
    user = list(series = list(
      list(type = "bar", name = "A", data = c(1)),
      vi_null()
    )),
    defaults = FALSE
  )
  expect_identical(nulled$option$series[[1]]$name, "A")
  expect_null(nulled$option$series[[2]])
  expect_true("series[1]" %in% nulled$report$explicit_null)

  bare_null <- vi_resolve_config(
    user = list(series = list(list(type = "bar", name = "A", data = c(1)), NULL)),
    defaults = FALSE
  )
  expect_identical(bare_null$option$series[[1]]$type, "bar")
  expect_null(bare_null$option$series[[2]])

  first_series <- vi_config_reuse("series-a", list(series = list(
    list(type = "bar", name = "A", data = c(1))
  )))
  null_series <- vi_config_reuse("series-null", list(series = list(vi_null())))
  expect_error(
    vi_resolve_config(reusable = list(first_series, null_series), defaults = FALSE),
    "CONFIG_CONFLICT"
  )
  kept_null_slot <- vi_resolve_config(
    reusable = list(first_series, null_series),
    defaults = FALSE,
    on_conflict = "report"
  )
  expect_identical(kept_null_slot$option$series[[1]]$name, "A")

  empty_override <- vi_resolve_config(
    user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
    series = vi_series_override("Actual", list()),
    defaults = FALSE
  )
  expect_identical(empty_override$option$series[[1]]$type, "bar")
  expect_identical(empty_override$option$series[[1]]$data, c(1))
  expect_error(vi_series_override("Actual", vi_clear()), "CONFIG_LAYER")
  expect_error(vi_series_override("Actual", vi_null()), "CONFIG_LAYER")

  expect_error(
    vi_resolve_config(
      user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
      series = vi_series_override("Actual", list(itemStyle = list(color = "#112233")), by = "index"),
      defaults = FALSE
    ),
    "CONFIG_INVALID"
  )
  expect_error(
    vi_resolve_config(
      user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
      series = vi_series_override(.Machine$integer.max + 1, list(itemStyle = list(color = "#112233"))),
      defaults = FALSE
    ),
    "CONFIG_INVALID"
  )

  ambiguous <- vi_resolve_config(
    user = list(series = list(
      list(type = "bar", name = "Actual", data = c(1)),
      list(type = "bar", name = "Actual", data = c(2))
    )),
    series = vi_series_override("Actual", list(itemStyle = list(color = "#112233"))),
    defaults = FALSE,
    on_invalid = "report"
  )
  expect_true(any(vapply(ambiguous$report$invalid, function(item) {
    grepl("ambiguous", item$reason, fixed = TRUE)
  }, logical(1))))
  expect_false("itemStyle" %in% names(ambiguous$option$series[[1]]))

  missing_target <- vi_resolve_config(
    user = list(series = list(list(type = "bar", name = "Actual", data = c(1)))),
    series = vi_series_override("Missing", list(itemStyle = list(color = "#112233"))),
    defaults = FALSE,
    on_invalid = "report"
  )
  expect_true(any(vapply(missing_target$report$invalid, function(item) {
    grepl("not found", item$reason, fixed = TRUE)
  }, logical(1))))
})
