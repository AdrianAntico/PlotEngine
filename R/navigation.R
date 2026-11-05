# Display-only Cartesian navigation on ECharts dataZoom.
# filterMode "none" changes the visible window and leaves every supplied row in place.

.vi_zoom_off <- function(zoom) identical(zoom, FALSE) || identical(zoom, "none")

.vi_zoom_setting <- function(zoom) {
  if (is.null(zoom)) return(invisible(zoom))
  if (is.logical(zoom) && length(zoom) == 1L && !is.na(zoom) && is.null(dim(zoom)) && is.null(attr(zoom, "class")))
    return(invisible(zoom))
  ok <- is.character(zoom) && length(zoom) && !anyNA(zoom) && is.null(dim(zoom)) && is.null(attr(zoom, "class")) &&
    all(zoom %in% c("x", "y", "both", "none"))
  if (ok && (length(zoom) == 1L || (length(zoom) == 2L && setequal(zoom, c("x", "y"))))) return(invisible(zoom))
  .vi_parameter_error("zoom", "requires TRUE, FALSE, x, y, both, or none", "Use zoom = \"y\" or zoom = \"both\"")
}

# Character requests that the quickstart builder owns. TRUE and "x" stay on vi_zoom_options().
.vi_zoom_explicit_axes <- function(zoom) {
  if (identical(zoom, "y")) return("y")
  if (identical(zoom, "both")) return(c("x", "y"))
  if (is.character(zoom) && length(zoom) > 1L && !anyNA(zoom) && all(zoom %in% c("x", "y"))) return(unique(zoom))
  NULL
}

.vi_zoom_skips_dense_x <- function(zoom) {
  axes <- .vi_zoom_explicit_axes(zoom)
  !is.null(axes) && "y" %in% axes
}

.vi_nav_bounds <- function(x, field) {
  if (!is.numeric(x) || length(x) != 2L || anyNA(x) || any(!is.finite(x)) || x[[1L]] < 0 || x[[2L]] > 100 || x[[1L]] > x[[2L]])
    .vi_parameter_error(field, "requires percent bounds with 0 <= start <= end <= 100", "Use c(20, 80)")
  invisible(as.numeric(x))
}

.vi_hex_alpha <- function(hex, alpha) {
  if (!is.character(hex) || !length(hex) || !grepl("^#[0-9A-Fa-f]{6}$", hex[[1L]])) return("#2458A6")
  h <- hex[[1L]]
  sprintf("rgba(%d,%d,%d,%.2f)", strtoi(substr(h, 2, 3), 16L), strtoi(substr(h, 4, 5), 16L), strtoi(substr(h, 6, 7), 16L), alpha)
}

.vi_nav_accent <- function(option) {
  color <- option$color
  if (is.list(color) && !is.null(color$colorStops)) color <- color$colorStops[[1L]]$color
  if (is.list(color) && is.null(color$colorStops)) color <- color[[1L]]
  if (is.list(color) && !is.null(color$colorStops)) color <- color$colorStops[[1L]]$color
  if (!is.character(color) || !length(color) || !nzchar(color[[1L]])) "#2458A6" else color[[1L]]
}

.vi_nav_tone <- function(option, paper = NULL, ink = NULL) {
  if (!is.character(paper) || !length(paper) || !nzchar(paper[[1L]])) paper <- option$backgroundColor
  if (!is.character(paper) || !length(paper) || !nzchar(paper[[1L]])) paper <- "#F5F8FC"
  if (!is.character(ink) || !length(ink) || !nzchar(ink[[1L]])) ink <- option$textStyle$color
  if (!is.character(ink) || !length(ink) || !nzchar(ink[[1L]])) ink <- "#172D4A"
  list(paper = paper[[1L]], ink = ink[[1L]], accent = .vi_nav_accent(option))
}

.vi_nav_paint_one <- function(z, tone) {
  if (!is.list(z) || !identical(z$type, "slider") || !identical(z$filterMode, "none") || is.null(tone)) return(z)
  z$backgroundColor <- "transparent"
  z$borderColor <- tone$accent
  z$fillerColor <- .vi_hex_alpha(tone$accent, 0.24)
  z$dataBackground <- list(lineStyle = list(color = tone$accent, width = 1), areaStyle = list(color = .vi_hex_alpha(tone$accent, 0.12)))
  z$selectedDataBackground <- list(lineStyle = list(color = tone$accent, width = 1.5), areaStyle = list(color = .vi_hex_alpha(tone$accent, 0.22)))
  z$handleStyle <- list(color = tone$paper, borderColor = tone$accent, borderWidth = 1)
  z$moveHandleStyle <- list(color = tone$accent)
  z$textStyle <- list(color = tone$ink, fontSize = 11)
  z$brushSelect <- FALSE
  z
}

.vi_nav_paint_list <- function(zooms, tone) {
  if (!length(zooms) || is.null(tone)) return(zooms)
  lapply(.vi_config_components(zooms), function(z) .vi_nav_paint_one(z, tone))
}

.vi_nav_overlay_zoom <- function(option, native) {
  user <- if (is.list(native)) native$dataZoom else NULL
  if (is.null(user) || inherits(user, c("vi_clear", "vi_replace", "vi_null"))) return(option)
  parts <- .vi_config_components(user)
  if (!length(parts)) return(option)
  base <- .vi_config_components(option$dataZoom)
  if (!length(base)) {
    option$dataZoom <- parts
    return(option)
  }
  for (i in seq_along(parts)) {
    p <- parts[[i]]
    hit <- integer()
    if (is.list(p) && is.character(p$id) && length(p$id) == 1L)
      hit <- which(vapply(base, function(z) is.list(z) && identical(z$id, p$id), logical(1)))
    if (length(hit) == 1L) base[[hit[[1L]]]] <- .vi_object_merge(base[[hit[[1L]]]], p)
    else if (i <= length(base)) base[[i]] <- .vi_object_merge(base[[i]], p)
    else base[[length(base) + 1L]] <- p
  }
  option$dataZoom <- base
  option
}

.vi_nav_paint_option <- function(option, tone) {
  if (!is.list(option) || is.null(tone)) return(option)
  if (length(option$dataZoom)) option$dataZoom <- .vi_nav_paint_list(option$dataZoom, tone)
  if (length(option$media)) option$media <- lapply(option$media, function(m) {
    if (is.list(m$option) && length(m$option$dataZoom)) m$option$dataZoom <- .vi_nav_paint_list(m$option$dataZoom, tone)
    m
  })
  option
}

.vi_nav_pair <- function(axis, start = 0, end = 100, literal = FALSE, tone = NULL, id = NULL) {
  index <- paste0(axis, "AxisIndex")
  inside <- list(type = "inside", filterMode = "none", start = start, end = end)
  slider <- list(type = "slider", filterMode = "none", start = start, end = end)
  inside[[index]] <- 0L
  slider[[index]] <- 0L
  if (axis == "x") {
    slider$height <- 22
    slider$bottom <- 12
  } else {
    slider$width <- 22
    slider$right <- 8
    slider$top <- 72
    slider$bottom <- 36
    slider$orient <- "vertical"
  }
  if (!is.null(id)) {
    inside$id <- paste0(id, "-inside")
    slider$id <- paste0(id, "-slider")
  }
  if (literal) {
    inside$viNavLiteral <- TRUE
    slider$viNavLiteral <- TRUE
  }
  if (!is.null(tone)) slider <- .vi_nav_paint_one(slider, tone)
  list(inside, slider)
}

.vi_nav_targets <- function(z, axis) {
  if (!is.list(z)) return(FALSE)
  key <- paste0(axis, "AxisIndex")
  other <- if (axis == "x") "yAxisIndex" else "xAxisIndex"
  if (is.null(z[[key]])) return(FALSE)
  other_value <- z[[other]]
  is.null(other_value) || identical(other_value, "none")
}

.vi_nav_has <- function(zooms, axis) any(vapply(.vi_config_components(zooms), function(z) .vi_nav_targets(z, axis), logical(1)))

.vi_nav_stamp <- function(zooms, window, unlock = FALSE) {
  if (!length(zooms) || !is.list(window)) return(zooms)
  lapply(.vi_config_components(zooms), function(z) {
    for (axis in c("x", "y")) {
      bounds <- window[[axis]]
      if (!is.numeric(bounds) || length(bounds) != 2L || !.vi_nav_targets(z, axis)) next
      z$start <- bounds[[1L]]
      z$end <- bounds[[2L]]
      if (unlock) {
        z$disabled <- FALSE
        if (identical(z$type, "slider")) z$show <- TRUE
      }
    }
    z
  })
}

.vi_axis_limit_locked <- function(axis) {
  if (!is.list(axis)) return(FALSE)
  parts <- if (!is.null(names(axis)) || !length(axis) || !is.list(axis[[1L]])) list(axis) else axis
  any(vapply(parts, function(a) is.list(a) && (!is.null(a$min) || !is.null(a$max)), logical(1)))
}

.vi_nav_band <- function(values) {
  values <- values[is.finite(values)]
  if (length(values) < 8L) return(list(on = FALSE, reason = "fewer than 8 finite observations"))
  lo <- min(values)
  hi <- max(values)
  span <- hi - lo
  if (!is.finite(span) || span == 0) return(list(on = FALSE, reason = "value axis has no range to explore"))
  if (lo < 0 && hi > 0) {
    smaller <- min(abs(lo), abs(hi))
    if (smaller / span < 0.10) return(list(on = TRUE, reason = "one sign is a thin tail of a wide range"))
    return(list(on = FALSE, reason = "mixed signs fill both sides of zero"))
  }
  if (lo == 0 || hi == 0) return(list(on = FALSE, reason = "range includes zero"))
  peak <- max(abs(lo), abs(hi))
  if (peak <= 0) return(list(on = FALSE, reason = "value axis has no range to explore"))
  if (span / peak < 0.25) return(list(on = TRUE, reason = "values occupy a thin band"))
  list(on = FALSE, reason = "value range fills the axis")
}

.vi_nav_numbers <- function(option, table) {
  series <- .vi_config_components(option$series)
  if (!length(series) || any(vapply(series, function(s) identical(s$type, "bar"), logical(1)))) return(numeric())
  if (any(vapply(series, function(s) identical(s$type, "candlestick"), logical(1)))) {
    candle <- Filter(function(s) identical(s$type, "candlestick"), series)
    n <- max(vapply(candle, function(s) if (is.list(s$data)) length(s$data) else 0L, integer(1)))
    if (n < 8L) return(numeric())
    vals <- unlist(lapply(candle, function(s) {
      rows <- s$data
      if (!is.list(rows) || !length(rows)) return(numeric())
      lens <- lengths(rows, use.names = FALSE)
      # The R wire is index, open, close, low, high. Keep the four prices.
      if (all(lens >= 5L) && all(vapply(rows, is.list, logical(1)))) {
        raw <- unlist(rows, use.names = FALSE)
        if (is.numeric(raw) && length(raw) == sum(lens)) {
          pos <- sequence(lens)
          return(as.numeric(raw[pos >= 2L & pos <= 5L]))
        }
      }
      unlist(lapply(rows, function(row) {
        if (!is.list(row) || length(row) < 5L) return(numeric())
        as.numeric(unlist(row[2:5], use.names = FALSE))
      }), use.names = FALSE)
    }), use.names = FALSE)
    return(vals[is.finite(vals)])
  }
  if (!is.data.frame(table)) return(numeric())
  cols <- unique(unlist(lapply(series, function(s) {
    if (!is.list(s) || !s$type %in% c("line", "scatter")) return(character())
    y <- s$encode$y
    if (is.character(y) && length(y) == 1L && y %in% names(table)) y else character()
  }), use.names = FALSE))
  if (!length(cols)) return(numeric())
  vals <- unlist(lapply(cols, function(n) table[[n]]), use.names = FALSE)
  vals[is.finite(vals)]
}

.vi_nav_reserve_y <- function(option) {
  g <- option$grid
  if (!is.list(g)) return(option)
  bump <- function(one) {
    if (!is.list(one)) return(one)
    if (is.null(one$right) || (is.numeric(one$right) && length(one$right) == 1L && one$right < 56)) one$right <- 56
    one
  }
  if (is.null(names(g))) option$grid <- lapply(g, bump) else option$grid <- bump(g)
  option
}

.vi_nav_shown_slider <- function(z, axis) {
  is.list(z) && identical(z$type, "slider") && identical(z$filterMode, "none") &&
    !isTRUE(z$disabled) && !identical(z$show, FALSE) && .vi_nav_targets(z, axis)
}

.vi_nav_room <- function(option, native = NULL) {
  parts <- .vi_config_components(option$dataZoom)
  y_on <- any(vapply(parts, function(z) .vi_nav_shown_slider(z, "y"), logical(1)))
  x_on <- any(vapply(parts, function(z) .vi_nav_shown_slider(z, "x"), logical(1)))
  if (!y_on && !x_on) return(option)
  native_grid <- if (is.list(native) && is.list(native$grid)) native$grid else list()
  # A bottom legend and a centered category name occupy separate rows above
  # the horizontal navigator. The former 96px floor put both on the same line.
  bottom_legend<-any(vapply(.vi_config_components(option$legend),function(l)
    !identical(l$show,FALSE)&&is.numeric(l$bottom)&&length(l$bottom)==1L&&
    is.finite(l$bottom)&&l$bottom>=0&&(is.null(l$top)||identical(l$top,"auto")),logical(1)))
  named_x<-any(vapply(.vi_config_components(option$xAxis),function(a)
    is.character(a$name)&&length(a$name)==1L&&nzchar(a$name)&&identical(a$nameLocation,"middle"),logical(1)))
  floor_bottom<-if(bottom_legend&&named_x)120 else 96
  bump <- function(g) {
    if (!is.list(g) || is.null(names(g))) return(g)
    if (y_on && is.null(native_grid$right) && (is.null(g$right) || (is.numeric(g$right) && length(g$right) == 1L && g$right < 56))) g$right <- 56
    if (x_on && is.null(native_grid$bottom) && is.numeric(g$bottom) && length(g$bottom) == 1L && g$bottom < floor_bottom) g$bottom <- floor_bottom
    g
  }
  if (is.list(option$grid)) option$grid <- if (is.null(names(option$grid))) lapply(option$grid, bump) else bump(option$grid)
  if (x_on && is.list(option$grid) && !is.null(names(option$grid)) && is.null(native_grid$bottom) &&
      (is.null(option$grid$bottom) || (is.numeric(option$grid$bottom) && length(option$grid$bottom) == 1L && option$grid$bottom < floor_bottom)))
    option$grid$bottom <- floor_bottom
  if (length(option$media) && (is.null(native) || is.null(native$media))) option$media <- lapply(option$media, function(m) {
    if (is.list(m$option) && is.list(m$option$grid)) {
      g <- m$option$grid
      m$option$grid <- if (is.null(names(g))) lapply(g, bump) else bump(g)
    }
    m
  })
  if (x_on && is.list(option$legend) && !is.null(names(option$legend)) && (is.null(native) || is.null(native$legend)) &&
      is.numeric(option$legend$bottom) && length(option$legend$bottom) == 1L && option$legend$bottom < 50)
    option$legend$bottom <- 50
  option
}

.vi_nav_ensure_restore <- function(option) {
  # Reset view is the last toolbox icon. A y-only navigator used to insert it
  # before the range brush, and TRUE/"x" never added it on a short series.
  if (!length(option$xAxis) || !length(option$yAxis)) return(option)
  if (!is.list(option$toolbox) || identical(option$toolbox$show, FALSE)) return(option)
  # configuration$native already contains the design toolbox, so that object
  # cannot tell a caller toolbox from the generated one. A hidden toolbox
  # above is the caller's off switch. An existing restore title is kept.
  zooms <- .vi_config_components(option$dataZoom)
  owned <- any(vapply(zooms, function(z) {
    is.list(z) && identical(z$filterMode, "none") && (is.null(z$type) || z$type %in% c("inside", "slider"))
  }, logical(1)))
  if (!isTRUE(owned)) return(option)
  if (!is.list(option$toolbox$feature)) option$toolbox$feature <- list()
  title <- option$toolbox$feature$restore$title
  if (!is.character(title) || !length(title) || !nzchar(title[[1L]])) title <- "Reset view"
  option$toolbox$feature$restore <- NULL
  option$toolbox$feature$restore <- list(title = title[[1L]])
  option
}

.vi_nav_strip <- function(option) {
  clear <- function(zooms) lapply(.vi_config_components(zooms), function(z) { z$viNavLiteral <- NULL; z })
  if (length(option$dataZoom)) option$dataZoom <- clear(option$dataZoom)
  if (length(option$media)) option$media <- lapply(option$media, function(m) {
    if (is.list(m$option) && length(m$option$dataZoom)) m$option$dataZoom <- clear(m$option$dataZoom)
    m
  })
  option
}

.vi_nav_apply_window <- function(option, navigation) {
  if (!is.list(navigation) || !length(option$xAxis) || !length(option$yAxis)) return(option)
  window <- if (is.list(navigation$window)) navigation$window else list()
  force <- navigation$force
  if (!length(window) && !length(force)) return(option)
  tone <- .vi_nav_tone(option)
  zooms <- .vi_config_components(option$dataZoom)
  for (axis in force) if (!.vi_nav_has(zooms, axis)) zooms <- c(zooms, .vi_nav_pair(axis, tone = tone, id = paste0("vi-nav-", axis)))
  zooms <- .vi_nav_stamp(zooms, window, unlock = TRUE)
  if (length(zooms)) option$dataZoom <- zooms
  if (length(option$media)) option$media <- lapply(option$media, function(m) {
    dz <- if (is.list(m$option)) m$option$dataZoom else NULL
    if (!length(dz)) return(m)
    for (axis in force) if (!.vi_nav_has(dz, axis)) dz <- c(dz, .vi_nav_pair(axis, tone = tone, id = paste0("vi-nav-", axis)))
    m$option$dataZoom <- .vi_nav_stamp(dz, window, unlock = TRUE)
    if (is.numeric(window$x) && .vi_nav_has(m$option$dataZoom, "x") && is.list(m$option$grid) && is.numeric(m$option$grid$bottom) && m$option$grid$bottom < 96)
      m$option$grid$bottom <- 96
    m
  })
  if ("y" %in% force || (is.numeric(window$y) && length(window$y) == 2L)) option <- .vi_nav_reserve_y(option)
  if ("x" %in% force || (is.numeric(window$x) && length(window$x) == 2L)) {
    g <- option$grid
    if (is.list(g) && !is.null(names(g)) && (is.null(g$bottom) || (is.numeric(g$bottom) && length(g$bottom) == 1L && g$bottom < 96)))
      option$grid$bottom <- 96
  }
  if (is.list(option$toolbox) && !identical(option$toolbox$show, FALSE) && is.null(option$toolbox$feature$restore))
    option$toolbox$feature$restore <- list(title = "Reset view")
  option
}

.vi_nav_read_axis <- function(zooms, axis) {
  hits <- Filter(function(z) .vi_nav_targets(z, axis), .vi_config_components(zooms))
  sliders <- Filter(function(z) identical(z$type, "slider"), hits)
  inside <- Filter(function(z) identical(z$type, "inside"), hits)
  pick <- if (length(sliders)) sliders[[1L]] else if (length(inside)) inside[[1L]] else NULL
  list(
    enabled = length(hits) > 0L,
    inside = length(inside) > 0L,
    slider = length(sliders) > 0L,
    start = if (is.null(pick) || !is.numeric(pick$start)) 0 else pick$start,
    end = if (is.null(pick) || !is.numeric(pick$end)) 100 else pick$end
  )
}

.vi_nav_x_reason <- function(chart, option) {
  config <- chart$specification$configuration
  zoom <- if (is.list(config)) config$zoom else NULL
  if (.vi_zoom_off(zoom)) return("caller disabled navigation")
  if (isTRUE(zoom) || identical(zoom, "x") || identical(zoom, "both") || (is.character(zoom) && "x" %in% zoom))
    return("caller requested horizontal navigation")
  ids <- unlist(lapply(.vi_config_components(option$dataZoom), function(z) if (is.character(z$id)) z$id else character()), use.names = FALSE)
  if (is.character(ids) && any(startsWith(ids, "vi-nav-x"))) return("first call keeps a horizontal navigator")
  if (is.character(ids) && any(startsWith(ids, "vi-adaptive-"))) return("width query shows the horizontal navigator when the series needs it")
  "horizontal navigation stays off at this size"
}

.vi_nav_y_reason <- function(chart, option) {
  config <- chart$specification$configuration
  zoom <- if (is.list(config)) config$zoom else NULL
  if (.vi_zoom_off(zoom)) return("caller disabled navigation")
  if (identical(zoom, "y") || identical(zoom, "both") || (is.character(zoom) && "y" %in% zoom))
    return("caller requested vertical navigation")
  series <- .vi_config_components(option$series)
  if (length(series) && any(vapply(series, function(s) identical(s$type, "bar"), logical(1))))
    return("bars keep a zero baseline")
  y_locked <- is.list(config) && (!is.null(config$y_axis$min) || !is.null(config$y_axis$max))
  if (y_locked || .vi_axis_limit_locked(option$yAxis)) return("explicit axis limits")
  ya <- .vi_config_components(option$yAxis)
  if (!length(ya) || !identical(ya[[1L]]$type, "value")) return("the vertical axis is not a value axis")
  table <- chart$prepared$data
  .vi_nav_band(.vi_nav_numbers(option, table))$reason
}

#' Read the authored Cartesian window
#'
#' This is the option stored on the chart. A browser drag is transient and is
#' not part of the result. Supplied rows are not inspected or rewritten.
#' @param chart A retained VI chart.
#' @return Horizontal and vertical window, with the reason each direction is on or off.
vi_viewport <- function(chart) {
  if (!inherits(chart, "vi_visualization")) stop("VI_VIEWPORT: use a retained VI chart", call. = FALSE)
  option <- vi_plot_option(chart)
  x <- .vi_nav_read_axis(option$dataZoom, "x")
  y <- .vi_nav_read_axis(option$dataZoom, "y")
  x$reason <- .vi_nav_x_reason(chart, option)
  y$reason <- .vi_nav_y_reason(chart, option)
  list(x = x, y = y, filterMode = "none", displayOnly = TRUE)
}

#' Commit an authored percent window
#'
#' Display-only. The supplied table, identities, units, intervals and explicit
#' axis limits stay as they were. Save and reopen restore this window.
#' @param chart A retained Cartesian chart.
#' @param x,y Percent bounds `c(start, end)` with `0 <= start <= end <= 100`.
#' @return The chart, ready to render or save.
vi_navigate <- function(chart, x = NULL, y = NULL) {
  if (!inherits(chart, "vi_visualization")) stop("VI_NAVIGATE: use a retained VI chart", call. = FALSE)
  if (is.null(x) && is.null(y)) stop("VI_NAVIGATE: supply an x or y percent window", call. = FALSE)
  nav <- chart$specification$navigation
  if (!is.list(nav)) nav <- list()
  window <- if (is.list(nav$window)) nav$window else list()
  force <- nav$force
  if (!is.null(x)) {
    window$x <- .vi_nav_bounds(x, "x")
    force <- union(force, "x")
  }
  if (!is.null(y)) {
    window$y <- .vi_nav_bounds(y, "y")
    force <- union(force, "y")
  }
  prior <- chart$resolution
  current <- if (!isTRUE(.vi_cfg_env$force_resolve) && is.list(prior)) .vi_option_stamp(chart) else NULL
  nav$window <- window
  nav$force <- force
  chart$specification$navigation <- nav
  if (is.list(prior) && identical(prior$revision, current)) {
    opt <- .vi_nav_apply_window(.vi_resolution_copy(prior$option), chart$specification$navigation)
    .vi_validate_partial(opt, c("dataZoom", "grid", "media", "toolbox"))
    return(.vi_resolution_store(chart, option = opt))
  }
  .vi_resolution_store(chart)
}

.vi_public_viewport <- function(chart, viewport) {
  if (is.null(viewport)) return(chart)
  if (!is.list(viewport) || is.null(names(viewport)) || !all(names(viewport) %in% c("x", "y")))
    .vi_parameter_error("viewport", "requires x and y percent windows", "Use list(x = c(0, 100), y = c(20, 80))")
  do.call(vi_navigate, c(list(chart = chart), viewport))
}
