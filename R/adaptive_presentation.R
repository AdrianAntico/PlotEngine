# Context-aware readings and placement. Supplied values, units, and explicit
# formatters stay untouched. Digits rise only far enough to separate values
# above float dust, and they stop at 12. The stored number remains exact.
.vi_reading_finite <- function(values) {
  values <- suppressWarnings(as.numeric(values))
  values[is.finite(values)]
}
.vi_reading_digits <- function(values) {
  v <- .vi_reading_finite(values)
  if (length(v) < 2L) return(4L)
  ordered <- sort(unique(v))
  if (length(ordered) < 2L) return(4L)
  scale <- max(abs(ordered))
  if (!is.finite(scale) || scale == 0) return(4L)
  dust <- 100 * .Machine$double.eps * max(scale, 1)
  gaps <- diff(ordered)
  gaps <- gaps[is.finite(gaps) & gaps > dust]
  if (!length(gaps)) return(4L)
  need <- ceiling(log10(scale / min(gaps))) + 1
  if (!is.finite(need)) return(4L)
  as.integer(max(4L, min(12L, need)))
}
.vi_to_precision <- function(value, digits) {
  digits <- as.integer(digits)
  if (!is.finite(value) || digits < 1L) return("")
  if (value == 0) return("0")
  sign <- if (value < 0) "-" else ""
  x <- abs(value)
  exp <- floor(log10(x))
  if (!is.finite(exp)) return("0")
  if (exp < -6 || exp >= digits) {
    return(paste0(sign, formatC(x, format = "e", digits = digits - 1L)))
  }
  paste0(sign, formatC(x, format = "f", digits = max(0L, digits - exp - 1L)))
}
.vi_reading_trim <- function(text) {
  if (!is.character(text) || length(text) != 1L || is.na(text)) return("")
  if (grepl("e", text, fixed = TRUE) || !grepl(".", text, fixed = TRUE)) return(text)
  sub("\\.$", "", sub("0+$", "", text))
}
.vi_reading_label <- function(value, policy) {
  if (!is.numeric(value) || length(value) != 1L || !is.finite(value)) return("")
  digits <- as.integer(policy$digits)
  fraction <- as.integer(policy$fraction)
  kind <- policy$kind
  unit <- if (is.character(policy$unit) && length(policy$unit) == 1L && !is.na(policy$unit)) policy$unit else ""
  if (value == 0) {
    if (identical(kind, "currency")) return(paste(formatC(0, format = "f", digits = fraction), unit))
    return("0")
  }
  a <- abs(value)
  if (a < 1e-3 || a >= 1e6) return(formatC(value, format = "e", digits = max(0L, digits - 1L)))
  if (identical(kind, "currency")) return(paste(formatC(value, format = "f", digits = fraction, big.mark = ","), unit))
  if (identical(kind, "percent")) {
    t <- .vi_reading_trim(.vi_to_precision(value, digits))
    return(if (identical(unit, "%")) paste0(t, "%") else paste(t, unit))
  }
  if (identical(kind, "proportion")) return(.vi_reading_trim(formatC(value, format = "f", digits = fraction)))
  .vi_reading_trim(.vi_to_precision(value, digits))
}
.vi_visual_precision <- function(low, high) {
  gap <- abs(high - low)
  if (!is.finite(gap) || gap <= 0) return(0L)
  decimals <- ceiling(-log10(gap)) + 1
  if (!is.finite(decimals) || decimals < 1) return(0L)
  as.integer(min(8L, decimals))
}
.vi_endpoint_text <- function(low, high) {
  if (!is.numeric(low) || !is.numeric(high) || length(low) != 1L || length(high) != 1L || !is.finite(low) || !is.finite(high)) return(NULL)
  default <- format(c(high, low), trim = TRUE, scientific = FALSE)
  default <- ifelse(grepl(".", default, fixed = TRUE) & !grepl("e", default, fixed = TRUE), sub("\\.$", "", sub("0+$", "", default)), default)
  if (!identical(default[[1L]], default[[2L]])) return(unname(default))
  policy <- .vi_reading_policy(c(low, high))
  labels <- c(.vi_reading_label(high, policy), .vi_reading_label(low, policy))
  if (!identical(labels[[1L]], labels[[2L]])) return(labels)
  policy$digits <- 12L
  c(.vi_reading_label(high, policy), .vi_reading_label(low, policy))
}
.vi_reading_scientific <- function(values) {
  v <- abs(.vi_reading_finite(values))
  any(v >= 1e6 | (v > 0 & v < 1e-3))
}
.vi_reading_kind <- function(unit, values) {
  if (!is.character(unit) || length(unit) != 1L || is.na(unit) || !nzchar(unit)) return("number")
  token <- tolower(trimws(unit))
  if (token %in% c("%", "percent", "percentage")) return("percent")
  if (token %in% c("probability", "proportion")) {
    v <- .vi_reading_finite(values)
    if (length(v) && all(v >= 0 & v <= 1)) return("proportion")
    return("number")
  }
  if (token %in% c("usd", "eur", "gbp", "jpy", "cny", "dollar", "dollars", "euro", "euros")) return("currency")
  "number"
}
.vi_reading_currency_fraction <- function(values) {
  v <- .vi_reading_finite(values)
  if (length(v) < 2L) return(2L)
  ordered <- sort(unique(v))
  if (length(ordered) < 2L) return(2L)
  dust <- 100 * .Machine$double.eps * max(max(abs(ordered)), 1)
  gaps <- diff(ordered)
  gaps <- gaps[is.finite(gaps) & gaps > dust]
  if (!length(gaps) || min(gaps) >= 0.01) return(2L)
  as.integer(max(2L, min(6L, ceiling(-log10(min(gaps))))))
}
.vi_reading_proportion_fraction <- function(values) {
  v <- .vi_reading_finite(values)
  if (!length(v)) return(2L)
  digits <- .vi_reading_digits(v)
  scale <- max(abs(v))
  if (!is.finite(scale) || scale <= 0) return(2L)
  frac <- digits - 1 - floor(log10(scale))
  as.integer(max(2L, min(12L, frac)))
}
.vi_reading_policy <- function(values, unit = NULL) {
  finite <- .vi_reading_finite(values)
  kind <- .vi_reading_kind(unit, finite)
  digits <- .vi_reading_digits(finite)
  fraction <- if (identical(kind, "currency")) .vi_reading_currency_fraction(finite) else if (identical(kind, "proportion")) .vi_reading_proportion_fraction(finite) else digits
  declared <- if (!identical(kind, "number") && is.character(unit) && length(unit) == 1L && !is.na(unit) && nzchar(unit)) unit else ""
  list(digits = as.integer(digits), fraction = as.integer(fraction), kind = kind, unit = as.character(declared), scientific = .vi_reading_scientific(finite))
}
.vi_reading_needs_axis <- function(policy) {
  isTRUE(policy$digits > 4L) || !identical(policy$kind, "number") || isTRUE(policy$scientific)
}
.vi_js_string <- function(text) {
  if (!is.character(text) || length(text) != 1L || is.na(text)) return('""')
  trimws(jsonlite::toJSON(text, auto_unbox = TRUE))
}
.vi_reading_trim_js <- function() {
  paste0("if(t.indexOf('e')<0&&t.indexOf('.')>=0){t=t.replace(/0+$/,'').replace(/", "\\", ".$/,'');}")
}
.vi_columns_safe <- function(reading) {
  attr(reading, "vi_columns_safe") <- TRUE
  reading
}
.vi_reading_formatter <- function(policy = NULL, value_dimension = NULL) {
  if (is.null(policy)) policy <- .vi_reading_policy(NULL)
  trim <- .vi_reading_trim_js()
  field <- as.character(jsonlite::toJSON(value_dimension, auto_unbox = TRUE, null = "null"))
  .vi_columns_safe(htmlwidgets::JS(paste0(
    "function(p){var v=p,key=", field, ";if(p&&typeof p==='object'){v=p.value;if(Array.isArray(v)){var at=typeof key==='number'?key:(p.dimensionNames?p.dimensionNames.indexOf(key):-1);v=at>=0?v[at]:v[v.length-1];}else if(v&&typeof v==='object'){if(key==null&&p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key!=null?v[key]:(v.value==null?NaN:v.value);}}",
    "if(typeof v!=='number'||!isFinite(v))return '';",
    "var digits=", as.integer(policy$digits), ",fraction=", as.integer(policy$fraction),
    ",kind=", .vi_js_string(policy$kind), ",unit=", .vi_js_string(policy$unit), ";",
    "if(v===0){if(kind==='currency')return (0).toLocaleString(undefined,{minimumFractionDigits:fraction,maximumFractionDigits:fraction})+' '+unit;return '0';}",
    "var a=Math.abs(v);if(a<1e-3||a>=1e6)return v.toExponential(Math.max(0,digits-1));",
    "if(kind==='currency')return v.toLocaleString(undefined,{minimumFractionDigits:fraction,maximumFractionDigits:fraction})+' '+unit;",
    "if(kind==='percent'){var t=v.toPrecision(digits);", trim, "return unit==='%'?t+'%':t+' '+unit;}",
    "if(kind==='proportion'){var t=v.toFixed(fraction);", trim, "return t;}",
    "var t=v.toPrecision(digits);", trim, "return t;}/*viReading*/"
  )))
}
.vi_shared_unit <- function(prepared, columns) {
  columns <- unique(as.character(columns))
  columns <- columns[!is.na(columns) & nzchar(columns)]
  if (!length(columns) || is.null(prepared)) return(NULL)
  units <- lapply(columns, function(col) .vi_plot_unit(prepared, col))
  if (!length(units) || any(vapply(units, is.null, logical(1)))) return(NULL)
  vals <- vapply(units, function(u) if (is.character(u) && length(u) == 1L && !is.na(u)) u else "", "")
  if (any(!nzchar(vals)) || length(unique(vals)) != 1L) return(NULL)
  vals[[1L]]
}
.vi_chart_reading <- function(chart) {
  empty <- .vi_reading_policy(NULL)
  spec <- chart$specification
  data <- chart$prepared$data
  blank <- list(default = empty, series = list(), axes = list(), x = empty, categories = character())
  if (is.null(spec) || is.null(data)) return(blank)
  y <- spec$y
  if (!is.character(y) || !length(y) || anyNA(y) || !all(y %in% names(data))) return(blank)
  axes_index <- if (is.numeric(spec$y_axis) && length(spec$y_axis) == length(y)) as.integer(spec$y_axis) else rep(0L, length(y))
  axes <- list()
  for (ax in unique(axes_index)) {
    cols <- y[axes_index == ax]
    vals <- unlist(lapply(cols, function(col) data[[col]]), use.names = FALSE)
    axes[[as.character(ax)]] <- .vi_reading_policy(vals, .vi_shared_unit(chart$prepared, cols))
  }
  series <- lapply(seq_along(y), function(i) axes[[as.character(axes_index[[i]])]])
  x_name <- if (is.character(spec$x) && length(spec$x) == 1L) spec$x else NULL
  x_vals <- if (!is.null(x_name) && x_name %in% names(data)) data[[x_name]] else NULL
  x_policy <- if (is.numeric(x_vals)) .vi_reading_policy(x_vals, .vi_shared_unit(chart$prepared, x_name)) else empty
  categories <- if (is.null(x_vals)) character() else as.character(x_vals)
  list(default = if (length(axes)) axes[[1L]] else empty, series = series, axes = axes, x = x_policy, categories = categories)
}
.vi_label_layout <- function(n = NULL) {
  # A short series keeps every reading and lets shift separate them.
  # A long series may still hide a reading that has no free cell.
  hide <- if (is.numeric(n) && length(n) == 1L && is.finite(n) && n <= 10) "false" else "true"
  .vi_columns_safe(htmlwidgets::JS(paste0(
    "function(params){var out={moveOverlap:'shiftY',hideOverlap:", hide, "};",
    "var lab=params&&params.labelRect,box=params&&params.rect;",
    "if(box&&box.width>box.height)out.moveOverlap='shiftX';",
    "if(lab&&box&&lab.width>box.width&&box.width>0){",
    "var size=lab.height&&lab.height>0?Math.round(lab.height*0.72):12;",
    "out.fontSize=Math.max(9,Math.min(size,Math.floor(size*box.width/lab.width)));}",
    "return out;}/*viShift*/"
  )))
}
.vi_category_wrap_formatter <- function() {
  .vi_columns_safe(htmlwidgets::JS(paste0(
    "function(v){var s=v==null?'':String(v);if(s.length<=16)return s;",
    "var lines=[],rest=s,n=0;while(rest.length>16&&n<2){var cut=rest.lastIndexOf(' ',16);",
    "if(cut<8)cut=16;lines.push(rest.slice(0,cut));rest=rest.slice(cut).replace(/^ /,'');n++;}",
    "if(rest.length)lines.push(rest);return lines.slice(0,3).join(String.fromCharCode(10));}/*viWrap*/"
  )))
}
.vi_category_plain_formatter <- function() {
  .vi_columns_safe(htmlwidgets::JS(
    "function(v){return v==null?'':String(v);}/*viPlain*/"
  ))
}
.vi_needs_category_wrap <- function(labels) {
  if (is.null(labels) || !length(labels)) return(FALSE)
  labs <- as.character(labels)
  any(!is.na(labs) & nchar(labs) > 16L)
}
# Narrow media only. A cell that can hold the longest word wraps on spaces.
# A cell that cannot stands the full name on one upright line.
.vi_category_axis <- function(labels, budget) {
  labs <- unique(as.character(labels))
  labs <- labs[!is.na(labs) & nzchar(labs)]
  n <- length(labs)
  if (!n || !is.numeric(budget) || length(budget) != 1L || !is.finite(budget) || budget < 80) return(NULL)
  longest <- max(nchar(labs))
  words <- unlist(strsplit(labs, "[[:space:]_-]+", perl = TRUE))
  word <- if (length(words)) max(nchar(words)) else longest
  slot <- floor(budget / n)
  if (longest * 7 <= slot) return(NULL)
  if (word * 6.6 <= slot - 4 && slot >= 44) {
    width <- as.integer(max(40L, min(as.integer(slot - 8L), 120L)))
    per <- max(6L, as.integer(floor(width / 6.2)))
    lines <- as.integer(min(4L, max(2L, ceiling(longest / per))))
    gap <- as.integer(12L + lines * 14L)
    return(list(
      axis = list(nameGap = gap, axisLabel = list(width = width, overflow = "break", lineHeight = 14, hideOverlap = FALSE, margin = 8)),
      bottom = as.integer(gap + 18L)
    ))
  }
  rise <- as.integer(min(168L, max(88L, ceiling(longest * 6.5) + 18L)))
  list(
    axis = list(
      nameGap = rise,
      axisLabel = list(
        rotate = 90,
        align = "right",
        verticalAlign = "middle",
        interval = 0,
        hideOverlap = FALSE,
        margin = 2,
        fontSize = 11,
        formatter = .vi_category_plain_formatter()
      )
    ),
    bottom = 16L
  )
}
.vi_label_headroom <- function(n) {
  n <- suppressWarnings(as.numeric(n))
  if (length(n) != 1L || !is.finite(n) || n < 0) n <- 0
  max(0.18, min(0.42, 0.08 + n * 0.012))
}
.vi_axis_reading <- function(axis, policy) {
  if (!.vi_reading_needs_axis(policy)) return(axis)
  label <- if (is.list(axis$axisLabel)) axis$axisLabel else list()
  if (!is.null(label$formatter)) return(axis)
  label$formatter <- .vi_reading_formatter(policy)
  if (is.null(label$hideOverlap)) label$hideOverlap <- TRUE
  if (is.null(label$margin)) label$margin <- 12
  axis$axisLabel <- label
  axis
}
.vi_title_wrap <- function(width, line) {
  list(
    textStyle = list(width = width, overflow = "break", lineHeight = line),
    subtextStyle = list(width = width, overflow = "break", lineHeight = max(14L, line - 2L))
  )
}
.vi_responsive_media <- function(caption_top = NULL, title_wrap = TRUE, native_grid=list(), has_native=FALSE, category_layout = NULL, axes = TRUE) {
  grid_mid <- list(left = 8, right = 12, containLabel = FALSE, outerBoundsMode="same", outerBoundsContain="all")
  grid_narrow <- list(left = 4, right = 8, containLabel = FALSE, outerBoundsMode="same", outerBoundsContain="all")
  if (is.numeric(caption_top) && length(caption_top) == 1L && is.finite(caption_top)) {
    grid_narrow$top <- caption_top + 18
  }
  x_mid <- NULL
  x_narrow <- list(nameGap = 36, axisLabel = list(hideOverlap = TRUE, margin = 8))
  if (is.list(category_layout)) {
    if (is.list(category_layout$mid)) {
      x_mid <- category_layout$mid$axis
      if (is.numeric(category_layout$mid$bottom)) grid_mid$bottom <- category_layout$mid$bottom
    }
    if (is.list(category_layout$narrow)) {
      x_narrow <- category_layout$narrow$axis
      if (is.numeric(category_layout$narrow$bottom)) grid_narrow$bottom <- category_layout$narrow$bottom
    }
  }
  drop_null <- function(x) x[!vapply(x, is.null, logical(1L))]
  # A graph or other non-cartesian chart can carry a caption grid. Inventing
  # an axis there makes a narrow frame fail while it renders.
  y_mid <- list(splitNumber = 5, axisLabel = list(hideOverlap = TRUE, margin = 8))
  y_narrow <- list(splitNumber = 4, axisLabel = list(hideOverlap = TRUE, margin = 6))
  if (!isTRUE(axes)) {
    grid_mid <- NULL
    grid_narrow <- NULL
    x_mid <- NULL
    x_narrow <- NULL
    y_mid <- NULL
    y_narrow <- NULL
  }
  out<-list(
    list(
      query = list(maxWidth = 700),
      option = drop_null(list(
        grid = grid_mid,
        legend = list(type = "scroll", itemGap = 8, textStyle = list(fontSize = 12)),
        xAxis = x_mid,
        yAxis = y_mid,
        title = if (isTRUE(title_wrap)) .vi_title_wrap(620, 18) else NULL
      ))
    ),
    list(
      query = list(maxWidth = 420),
      option = drop_null(list(
        grid = grid_narrow,
        legend = list(type = "scroll", itemGap = 6, textStyle = list(fontSize = 11)),
        xAxis = x_narrow,
        yAxis = y_narrow,
        title = if (isTRUE(title_wrap)) .vi_title_wrap(268, 16) else NULL
      ))
    )
  )
  if(has_native && isTRUE(axes))for(i in seq_along(out)) {
    if(is.null(native_grid)||inherits(native_grid,c("vi_clear","vi_null","vi_replace")))out[[i]]$option$grid<-NULL else {
      if(!length(native_grid))next
      grids<-.vi_config_components(native_grid)
      merged<-lapply(grids,function(g).vi_object_merge(out[[i]]$option$grid,g))
      out[[i]]$option$grid<-if(!is.null(names(native_grid)))merged[[1L]] else merged
    }
  }
  out
}
.vi_spatial_media <- function(x_label = NULL, y_label = NULL, ink = "#5c6b80",
                              font = "600 13px \"Segoe UI\", system-ui, sans-serif") {
  text_label <- function(text) is.character(text) && length(text) == 1L && !is.na(text) && nzchar(text)
  # Media replaces the graphic array. A position-only element drops the title.
  placed <- function(text, position) {
    if (!text_label(text)) return(NULL)
    c(position, list(type = "text", style = list(text = text, fill = ink, font = font)))
  }
  narrow_graphic <- Filter(Negate(is.null), list(
    placed(x_label, list(left = 8, right = "auto", top = "auto", bottom = 16)),
    placed(y_label, list(left = 8, right = "auto", top = 84, bottom = "auto"))
  ))
  list(
    list(
      query = list(maxWidth = 700),
      option = list(
        grid3D = list(boxWidth = 90, boxDepth = 90, boxHeight = 64, left = 72, right = 108, top = 68, bottom = 48),
        xAxis3D = list(axisLabel = list(fontSize = 11, margin = 8, hideOverlap = TRUE)),
        yAxis3D = list(axisLabel = list(fontSize = 11, margin = 8, hideOverlap = TRUE)),
        zAxis3D = list(axisLabel = list(fontSize = 11, margin = 8, hideOverlap = TRUE)),
        legend = list(type = "scroll"),
        title = .vi_title_wrap(620, 18)
      )
    ),
    list(
      query = list(maxWidth = 420),
      option = list(
        grid3D = list(boxWidth = 72, boxDepth = 72, boxHeight = 50, left = 100, right = 36, top = 58, bottom = 48),
        xAxis3D = list(axisLabel = list(fontSize = 10, margin = 6, hideOverlap = TRUE)),
        yAxis3D = list(axisLabel = list(fontSize = 10, margin = 6, hideOverlap = TRUE)),
        zAxis3D = list(axisLabel = list(fontSize = 10, margin = 6, hideOverlap = TRUE)),
        legend = list(type = "scroll"),
        visualMap = list(orient = "horizontal", left = "center", right = "auto", top = 42, bottom = "auto", itemWidth = 8, itemHeight = 120, textStyle = list(fontSize = 10)),
        graphic = if (length(narrow_graphic)) narrow_graphic else NULL,
        title = .vi_title_wrap(268, 16)
      )
    )
  )
}
