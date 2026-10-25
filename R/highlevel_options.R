# Codex-owned native option-authoring helpers. No widget or data-preparation engine.
.vi_hl_named <- function(x, label) {
  if (!is.list(x) || is.data.frame(x) ||
      (length(x) && (is.null(names(x)) || anyNA(names(x)) ||
       any(!nzchar(names(x))) || anyDuplicated(names(x)))))
    stop(label, " must be a named list with unique nonempty names.", call. = FALSE)
  x
}
.vi_hl_text <- function(x, label, nullable = TRUE) {
  if (is.null(x) && nullable) return(invisible(NULL))
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x))
    stop(label, " must be one nonempty character value.", call. = FALSE)
  invisible(x)
}
.vi_hl_index <- function(x, label) {
  if (!is.null(dim(x)) || !is.null(names(x)) || !is.numeric(x) || !length(x) || anyNA(x) || any(!is.finite(x)) ||
      any(x < 0 | x != floor(x)) || any(x > .Machine$integer.max))
    stop(label, " must contain nonnegative native ECharts indexes.", call. = FALSE)
  invisible(x)
}
.vi_hl_extend <- function(base, options, reserved) {
  .vi_hl_named(options, "options")
  clash <- intersect(names(options), union(reserved, names(base)))
  if (length(clash)) stop("options conflicts with explicit helper field: ",
    paste(clash, collapse = ", "), ". Use the explicit argument or native vi_chart().", call. = FALSE)
  c(base, options)
}
.vi_hl_array_boundary <- function(x, label) {
  if (!is.null(dim(x))) stop(label, " requires a positional vector/list; dimensional shape is never flattened.", call. = FALSE)
  if (!is.null(names(x)))
    stop(label, " must be an unnamed positional array; use explicit name/value point records for identities.", call. = FALSE)
  invisible(x)
}
.vi_hl_native_values <- function(x) {
  if (!is.null(dim(x)))
    stop("Matrices/arrays require explicit native row records or the payload/preparation API; shape is never flattened.", call. = FALSE)
  if (is.data.frame(x) || is.factor(x) || inherits(x, c("Date", "POSIXt", "integer64")))
    stop("Use the agreed payload/preparation API for tabular or semantic typed values.", call. = FALSE)
  if (is.list(x)) {
    for (element in x) .vi_hl_native_values(element)
  } else if (!is.null(x)) {
    if (!(is.numeric(x) || is.character(x) || is.logical(x)))
      stop("Native data must be numeric, character, logical, NULL or lists of these.", call. = FALSE)
    if (is.numeric(x) && any(is.nan(x) | is.infinite(x)))
      stop("Native helper data refuses NaN/Inf; typed NA is a documented gap.", call. = FALSE)
  }
  invisible(x)
}

#' Describe one native ECharts series
#'
#' This authoring helper does not aggregate, transform, estimate or serialize data.
#' Options extend distinct fields; conflicts with explicit arguments refuse.
#' Native raw options remain available through vi_chart()/vi_render().
#' @param type Native ECharts series type; extension availability is separate.
#' @param data Unnamed native values/point records or NULL for dataset/encode use.
#'   Named outer arrays and dimensional matrices/arrays refuse; nested named point
#'   records retain their fields. No dimensions are silently flattened.
#' @param name Optional display name.
#' @param encode Optional native named encode list.
#' @param x_axis,y_axis Scalar native 0-based Cartesian axis indexes.
#' @param options Additional distinct native series fields.
#' @return A native series list, not a widget or scientific qualification.
#' @export
vi_series_spec <- function(type, data = NULL, name = NULL, encode = NULL,
                           x_axis = 0L, y_axis = 0L, options = list()) {
  .vi_hl_text(type, "type", FALSE); .vi_hl_text(name, "name")
  .vi_hl_index(x_axis, "x_axis"); .vi_hl_index(y_axis, "y_axis")
  if (length(x_axis) != 1L || length(y_axis) != 1L)
    stop("Each series needs one x_axis and one y_axis index.", call. = FALSE)
  if (!is.null(encode)) .vi_hl_named(encode, "encode")
  out <- list(type = type)
  if (!is.null(data)) { .vi_hl_native_values(data); .vi_hl_array_boundary(data, "data"); out$data <- vi_array(data) }
  if (!is.null(name)) out$name <- name
  if (!is.null(encode)) out$encode <- encode
  # Axis references only belong on Cartesian series, not graph/pie/radar etc.
  cartesian <- c("line", "bar", "scatter", "effectScatter", "heatmap", "boxplot", "candlestick", "custom")
  coordinate <- options[["coordinateSystem"]]
  if (type %in% cartesian && (is.null(coordinate) || identical(coordinate, "cartesian2d"))) {
    out$xAxisIndex <- x_axis; out$yAxisIndex <- y_axis
  } else if (x_axis != 0 || y_axis != 0) {
    stop("Explicit Cartesian axis indexes are not supported for this series type.", call. = FALSE)
  }
  .vi_hl_extend(out, options, c("type", "data", "name", "encode", "xAxisIndex", "yAxisIndex"))
}

#' Describe a native Cartesian axis
#' @param type Axis type: value, category, time or log.
#' @param name Optional axis/unit label.
#' @param data Optional explicit category domain; singletons stay arrays.
#' @param position Optional native axis position.
#' @param options Distinct native axis fields such as axisLabel, min or max.
#' @return A native axis list.
#' @export
vi_axis_spec <- function(type = c("value", "category", "time", "log"),
                         name = NULL, data = NULL, position = NULL, options = list()) {
  type <- match.arg(type); .vi_hl_text(name, "name"); .vi_hl_text(position, "position")
  out <- list(type = type)
  if (!is.null(name)) out$name <- name
  if (!is.null(position)) out$position <- position
  if (!is.null(data)) {
    if (type != "category") stop("Explicit axis data requires type='category'.", call. = FALSE)
    .vi_hl_array_boundary(data, "category data"); .vi_hl_native_values(data); out$data <- vi_array(data)
  }
  .vi_hl_extend(out, options, c("type", "name", "position", "data"))
}
.vi_hl_axes <- function(x, label) {
  if (!is.list(x) || !length(x) || is.data.frame(x))
    stop(label, " must be an axis or nonempty list of axes.", call. = FALSE)
  if (!is.null(x[["type"]])) x <- list(x)
  for (axis in x) {
    .vi_hl_named(axis, label)
    if (is.null(axis$type)) stop(label, " entries need an explicit native type.", call. = FALSE)
  }
  unname(x)
}

#' Compose native Cartesian series with multiple axes
#'
#' Returns a native option list accepted by Grok's vi_chart()/vi_render().
#' Dataset attachment, typed data admission and rendering stay with their owners.
#' @param series One native series or a list of Cartesian series.
#' @param x_axis,y_axis One native axis or a list of axes.
#' @param title Optional human-authored chart title.
#' @param legend Show native legend.
#' @param tooltip Native trigger axis, item or none.
#' @param options Distinct native root fields; arrays are never deep-merged.
#' @return A native ECharts option list. No source/authority receipt is created.
#' @export
vi_cartesian_option <- function(series, x_axis = vi_axis_spec("category"),
                                y_axis = vi_axis_spec("value"), title = NULL,
                                legend = TRUE, tooltip = c("axis", "item", "none"),
                                options = list()) {
  if (!is.list(series) || !length(series) || is.data.frame(series))
    stop("series must be a nonempty native series list.", call. = FALSE)
  if (!is.null(series[["type"]])) series <- list(series)
  x_axis <- .vi_hl_axes(x_axis, "x_axis"); y_axis <- .vi_hl_axes(y_axis, "y_axis")
  allowed <- c("line", "bar", "scatter", "effectScatter", "heatmap", "boxplot", "candlestick", "custom")
  for (s in series) {
    .vi_hl_named(s, "series entry")
    if (!is.null(s$coordinateSystem) && !identical(s$coordinateSystem, "cartesian2d"))
      stop("Cartesian composition requires coordinateSystem=cartesian2d; use native vi_chart() otherwise.", call. = FALSE)
    if (!is.character(s$type) || length(s$type) != 1L || !s$type %in% allowed)
      stop("This Cartesian composer requires a supported Cartesian series; use native vi_chart() otherwise.", call. = FALSE)
    for (axis in c("x", "y")) {
      key <- paste0(axis, "AxisIndex"); i <- s[[key]]
      if (is.null(i)) i <- 0L
      .vi_hl_index(i, key)
      n <- if (axis == "x") length(x_axis) else length(y_axis)
      if (length(i) != 1L || i >= n) stop("Series has a dangling ", key, ".", call. = FALSE)
    }
  }
  .vi_hl_text(title, "title")
  if (!is.logical(legend) || length(legend) != 1L || is.na(legend))
    stop("legend must be TRUE or FALSE.", call. = FALSE)
  tooltip <- match.arg(tooltip)
  out <- list(xAxis = x_axis, yAxis = y_axis, series = unname(series),
              legend = list(show = legend, top = if (is.null(title)) 0 else 34), tooltip = list(trigger = tooltip))
  if (!is.null(title)) out$title <- list(text = title)
  .vi_hl_extend(out, options, c("xAxis", "yAxis", "series", "legend", "tooltip", "title"))
}

#' Presentation palette and canvas overrides
#'
#' These fields stamp option colors. They do not register a renderer theme.
#' The widget applies built-in theme \code{vi} when \code{vi_controls(theme=)}
#' is omitted, and \code{vi-dark} when that name is selected. \code{dark}
#' remains the ECharts built-in.
#' @param theme light or dark baseline. Does not register an engine theme.
#' @param palette Optional explicit nonempty categorical color vector.
#' @return Distinct root option fields: backgroundColor,color,textStyle.
#' @export
vi_theme_options <- function(theme = c("light", "dark"), palette = NULL) {
  theme <- match.arg(theme)
  if (is.null(palette)) palette <- if (theme == "light") {
    c("#1d4e89", "#e07a2f", "#0e8f7a", "#c43b52", "#6b46c1", "#3c7ea6")
  } else {
    c("#7cb4ff", "#ffb15a", "#5eead4", "#fb7185", "#c4b5fd", "#7dd3fc")
  }
  .vi_hl_array_boundary(palette, "palette")
  if (!is.character(palette) || !length(palette) || anyNA(palette) || any(!nzchar(palette)))
    stop("palette must contain explicit nonempty color strings.", call. = FALSE)
  list(backgroundColor = if (theme == "light") "#ffffff" else "#111827",
       color = vi_array(palette), textStyle = list(
         color = if (theme == "light") "#18263b" else "#e5e7eb",
         fontFamily = "\"Segoe UI\", system-ui, -apple-system, BlinkMacSystemFont, sans-serif"))
}

#' Native inside/slider zoom options
#' @param axes Native zero-based target indexes.
#' @param axis x or y.
#' @param start,end Percent window bounds from0 through100.
#' @param inside,slider Whether to include each native zoom component.
#' @return A root dataZoom option fragment, or an empty no-op when both false.
#' @export
vi_zoom_options <- function(axes = 0L, axis = c("x", "y"), start = 0, end = 100,
                            inside = TRUE, slider = TRUE) {
  .vi_hl_index(axes, "axes"); axis <- match.arg(axis)
  if (!is.numeric(start) || length(start) != 1L || is.na(start) || !is.finite(start) ||
      !is.numeric(end) || length(end) != 1L || is.na(end) || !is.finite(end) ||
      start < 0 || end > 100 || start > end)
    stop("Zoom bounds must satisfy0 <= start <= end <=100.", call. = FALSE)
  for (flag in list(inside, slider)) if (!is.logical(flag) || length(flag) != 1L || is.na(flag))
    stop("Zoom component flags must be TRUE or FALSE.", call. = FALSE)
  parts <- list()
  for (type in c(if (inside) "inside", if (slider) "slider")) {
    z <- list(type = type, start = start, end = end)
    z[[paste0(axis, "AxisIndex")]] <- vi_array(axes); parts[[length(parts) + 1L]] <- z
  }
  if (!length(parts)) return(list())
  list(dataZoom = parts)
}

#' Native named toolbox features
#' @param save_image,restore,data_zoom Include native PNG,restore and selection zoom.
#' @return A native toolbox fragment. Accessible extra DOM controls remain roadmap.
#' @export
vi_toolbox_options <- function(save_image = TRUE, restore = TRUE, data_zoom = TRUE) {
  for (flag in list(save_image, restore, data_zoom)) if (!is.logical(flag) || length(flag) != 1L || is.na(flag))
    stop("Toolbox flags must be TRUE or FALSE.", call. = FALSE)
  f <- list()
  if (save_image) f$saveAsImage <- list(type = "png", title = "Save PNG")
  if (restore) f$restore <- list(title = "Reset view")
  if (data_zoom) f$dataZoom <- list(title = list(zoom = "Select zoom", back = "Reset selection"))
  list(toolbox = list(show = length(f) > 0L, feature = f))
}

#' Supplied reference lines without statistical estimation
#' @param values Explicit finite numeric reference values.
#' @param axis x or y.
#' @param labels Optional same-length literal names.
#' @param options Distinct native markLine fields; cannot replace generated data.
#' @return A series markLine fragment.
#' @export
vi_mark_line_options <- function(values, axis = c("y", "x"), labels = NULL, options = list()) {
  axis <- match.arg(axis)
  if (!is.numeric(values) || !length(values) || anyNA(values) || any(!is.finite(values)))
    stop("Reference values must be explicit finite numbers.", call. = FALSE)
  if (!is.null(labels) && (!is.character(labels) || length(labels) != length(values) || anyNA(labels)))
    stop("labels must be character and match reference values without recycling.", call. = FALSE)
  data <- lapply(seq_along(values), function(i) {
    r <- list(values[[i]]); names(r) <- paste0(axis, "Axis")
    if (!is.null(labels)) r$name <- labels[[i]]
    r
  })
  base <- list(data = data)
  if (!is.null(labels) && !("label" %in% names(options)))
    base$label <- list(formatter = "{b}: {c}", position = "insideEndTop")
  list(markLine = .vi_hl_extend(base, options, "data"))
}
#' Select a finite explicit reusable color palette
#' @param name default,okabe_ito or sequential. No accessibility acceptance inferred.
#' @param n Optional positive number of colors, no greater than palette capacity.
#' @return Unnamed native color vector; no interpolation or color recycling.
#' @export
vi_palette <- function(name=c("default","okabe_ito","sequential"),n=NULL) {
 name <- match.arg(name)
 colors <- switch(name,
  default=c("#2563eb","#d97706","#059669","#dc2626","#7c3aed","#0891b2"),
  okabe_ito=c("#0072B2","#E69F00","#009E73","#D55E00","#CC79A7","#56B4E9","#F0E442","#000000"),
  sequential=c("#eff3ff","#c6dbef","#9ecae1","#6baed6","#3182bd","#08519c"))
 if(is.null(n))return(colors)
 if(!is.numeric(n)||length(n)!=1L||is.na(n)||!is.finite(n)||n<1||n!=floor(n)||n>length(colors))
   .vi_chart_stop("PALETTE_CAPACITY","n","request a positive integer within the explicit palette capacity")
 colors[seq_len(n)]
}
