# Presentation defaults only. No statistical marks, fitted values, or axis domains.

#' Explicit JSON null.
#'
#' A named NULL inside an option list is the same intent. \code{vi_null()}
#' remains distinguishable in helpers that drop bare NULL.
#' @return A sentinel kept through resolution and stored as NULL.
#' @export
vi_null <- function() {
  structure(list(), class = c("vi_null", "list"))
}

#' Remove one option node.
#'
#' Place this sentinel on a key to remove that key from the resolved option,
#' including a value inherited from a lower layer. A path in
#' \code{vi_resolve_config(clear = )} is the same intent and outranks a user
#' value on that path.
#' @return A clear sentinel.
#' @export
vi_clear <- function() {
  structure(list(), class = c("vi_clear", "list"))
}

#' Replace a node instead of merging it.
#'
#' Nested objects and component arrays otherwise merge. \code{vi_replace()}
#' keeps the supplied value as written.
#' @param value The replacement option node.
#' @return A replace sentinel.
#' @export
vi_replace <- function(value) {
  if (missing(value)) {
    stop("CONFIG_LAYER: vi_replace() requires the replacement value.", call. = FALSE)
  }
  structure(list(value = value), class = c("vi_replace", "list"))
}

#' Presentation defaults for native ECharts options.
#'
#' Colors, type, spacing, legend, tooltip, and aria decals are presentation.
#' No series data, axis domain, or statistical annotation is included. Enabling
#' aria does not assert a contrast or accessibility audit.
#' @return A \code{vi_config_defaults} list with \code{option}, \code{axis},
#'   and \code{series} role patches.
#' @export
vi_presentation_defaults <- function() {
  ink <- "#18263b"
  muted <- "#5c6b80"
  rule <- "#e3eaf2"
  font <- "\"Segoe UI\", system-ui, -apple-system, BlinkMacSystemFont, sans-serif"
  text <- list(color = ink, fontFamily = font, fontSize = 13)
  structure(list(
    option = list(
      color = c("#1d4e89", "#e07a2f", "#0e8f7a", "#c43b52", "#6b46c1", "#3c7ea6", "#c4962c", "#4a6741"),
      backgroundColor = "#ffffff",
      textStyle = text,
      title = list(
        left = "center",
        top = 6,
        itemGap = 4,
        textStyle = list(color = ink, fontSize = 20, fontWeight = "700", fontFamily = font),
        subtextStyle = list(color = muted, fontSize = 11, fontWeight = "500", lineHeight = 15, fontFamily = font)
      ),
      legend = list(
        type = "scroll", icon = "roundRect", itemWidth = 14, itemHeight = 8, itemGap = 16,
        textStyle = list(color = ink, fontSize = 13, fontFamily = font)
      ),
      tooltip = list(
        confine = TRUE,
        backgroundColor = "rgba(255,255,255,0.98)",
        borderColor = "#e2e8f0",
        borderWidth = 1,
        padding = c(10, 12),
        extraCssText = "border-radius:12px;box-shadow:0 10px 28px rgba(15,23,42,0.12);",
        textStyle = list(color = ink, fontSize = 13, fontFamily = font)
      ),
      grid = list(containLabel = TRUE, left = 8, right = 16, top = 64, bottom = 36),
      animation = TRUE,
      animationDuration = 480,
      animationEasing = "cubicOut",
      aria = list(enabled = TRUE, decal = list(show = TRUE))
    ),
    axis = list(
      axisLine = list(lineStyle = list(color = "#c5d0dc", width = 1)),
      axisTick = list(show = FALSE),
      axisLabel = list(color = ink, fontSize = 13, fontFamily = font, margin = 10),
      nameLocation = "middle",
      nameGap = 26,
      nameTextStyle = list(color = muted, fontSize = 13, fontFamily = font, fontWeight = "600"),
      splitLine = list(show = TRUE, lineStyle = list(color = rule, type = "dashed", width = 1))
    ),
    series = list(label = list(color = ink, fontSize = 13, fontFamily = font))
  ), class = c("vi_config_defaults", "list"))
}

#' A reusable configuration theme.
#'
#' \code{extends} inherits another \code{vi_config_theme()} or a Codex
#' \code{vi_theme()} object. Child fields win. \code{axis} and \code{series}
#' are role patches applied to axis components and series the resolved option
#' actually contains. They are not root keys.
#' @param option Native root presentation fields.
#' @param extends A parent theme, or a list of parent themes.
#' @param name Optional theme name used to report inheritance cycles.
#' @param axis,series Role patches merged under axis components and series.
#' @return A \code{vi_config_theme} object.
#' @export
vi_config_theme <- function(option = list(), extends = NULL, name = NULL, axis = NULL, series = NULL) {
  .vi_cfg_check_object(option, "theme option")
  if (!is.null(axis)) .vi_cfg_check_object(axis, "theme axis")
  if (!is.null(series)) .vi_cfg_check_object(series, "theme series")
  if (!is.null(name)) .vi_cfg_text(name, "theme name")
  structure(list(
    name = name,
    option = option,
    axis = if (is.null(axis)) list() else axis,
    series = if (is.null(series)) list() else series,
    extends = extends
  ), class = c("vi_config_theme", "list"))
}

.vi_cfg_family_preset <- function(name) {
  switch(name,
    cartesian = list(tooltip = list(trigger = "axis")),
    pie = list(
      tooltip = list(trigger = "item"),
      grid = vi_clear(),
      xAxis = vi_clear(),
      yAxis = vi_clear()
    ),
    polar = list(tooltip = list(trigger = "item")),
    scatter = list(tooltip = list(trigger = "item")),
    heatmap = list(tooltip = list(trigger = "item")),
    NULL
  )
}

#' Chart-family presentation settings.
#'
#' Built-in families are \code{cartesian}, \code{pie}, \code{polar},
#' \code{scatter}, and \code{heatmap}. They set presentation only. An explicit
#' \code{option} on the same family wins over the built-in preset.
#' @param name A built-in family name, or NULL when \code{option} supplies the
#'   whole family fragment.
#' @param option Native option fields added to the preset.
#' @param extends Another family object.
#' @return A \code{vi_config_family} object.
#' @export
vi_config_family <- function(name = NULL, option = NULL, extends = NULL) {
  if (!is.null(name)) .vi_cfg_text(name, "family name")
  if (!is.null(option)) .vi_cfg_check_object(option, "family option")
  preset <- if (is.null(name)) NULL else .vi_cfg_family_preset(name)
  if (!is.null(name) && is.null(preset) && is.null(option) && is.null(extends)) {
    stop("CONFIG_FAMILY: unknown chart family.", call. = FALSE)
  }
  structure(list(name = name, preset = preset, option = option, extends = extends),
            class = c("vi_config_family", "list"))
}

#' A named reusable option fragment.
#'
#' Fragments merge in order at the reusable layer. Two fragments that set the
#' same path to different values conflict.
#' @param id Non-empty fragment id.
#' @param option Native option fragment.
#' @return A \code{vi_config_reuse} object.
#' @export
vi_config_reuse <- function(id, option) {
  .vi_cfg_text(id, "reusable id")
  .vi_cfg_check_object(option, "reusable option")
  structure(list(id = id, option = option), class = c("vi_config_reuse", "list"))
}

#' One series-specific option patch.
#'
#' \code{target} is a 0-based series index or a series name or id. The patch
#' wins over family, reusable, theme, and defaults. A user value on the same
#' path wins over the patch.
#' @param target Series index, name, or id.
#' @param option Native fields merged onto the matched series.
#' @param by \code{auto}, \code{index}, \code{name}, or \code{id}.
#' @return A \code{vi_series_override} object.
#' @export
vi_series_override <- function(target, option, by = c("auto", "index", "name", "id")) {
  by <- match.arg(by)
  if (is.numeric(target)) {
    if (length(target) != 1L || is.na(target) || !is.finite(target) || target < 0 || target != floor(target)) {
      stop("CONFIG_SERIES: a series index must be one nonnegative integer.", call. = FALSE)
    }
  } else {
    .vi_cfg_text(target, "series target")
  }
  .vi_cfg_check_object(option, "series override")
  structure(list(target = target, option = option, by = by), class = c("vi_series_override", "list"))
}
