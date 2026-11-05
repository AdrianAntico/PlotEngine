# Context-aware readings and placement. Supplied values, units, and explicit
# formatters stay untouched. Digits rise only far enough to separate values
# above float dust. They stop at 15 significant digits, the decimal width of
# a double. Endpoint labels that still collide use a 17-digit round trip.
# The stored number remains exact.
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
  as.integer(max(4L, min(15L, need)))
}
.vi_shown_decimals <- function(values, cap = 6L) {
  v <- .vi_reading_finite(values)
  if (!length(v)) return(0L)
  cap <- as.integer(cap)
  tol <- 100 * .Machine$double.eps
  for (d in 0:cap) {
    if (all(abs(round(v, d) - v) <= tol * pmax(1, abs(v)))) return(as.integer(d))
  }
  cap
}
.vi_reading_notation <- function(values) {
  v <- abs(.vi_reading_finite(values))
  v <- v[v > 0]
  if (!length(v)) return("decimal")
  med <- stats::median(v)
  if (!is.finite(med)) return("decimal")
  if (med < 1e-3 || med >= 1e6) return("scientific")
  if (any(v < 1e-3 | v >= 1e6)) return("mixed")
  "decimal"
}
.vi_currency_symbol <- function(unit) {
  key <- tolower(trimws(if (is.character(unit) && length(unit) == 1L && !is.na(unit)) unit else ""))
  switch(key,
    usd = "$", dollar = "$", dollars = "$",
    eur = "\u20ac", euro = "\u20ac", euros = "\u20ac",
    gbp = "\u00a3",
    jpy = "\u00a5", cny = "\u00a5",
    ""
  )
}
.vi_currency_body <- function(value, fraction) {
  body <- formatC(abs(value), format = "f", digits = fraction, big.mark = ",")
  body <- sub("(\\.[0-9]*[1-9])0+$", "\\1", body)
  body <- sub("\\.0+$", "", body)
  if (!grepl(".", body, fixed = TRUE)) return(paste0(body, ".00"))
  frac <- sub(".*\\.", "", body)
  if (nchar(frac) < 2L) body <- paste0(body, strrep("0", 2L - nchar(frac)))
  body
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
    neg <- (1 / value) < 0
    if (identical(kind, "currency")) {
      symbol <- .vi_currency_symbol(unit)
      return(paste0(if (neg) "-" else "", if (nzchar(symbol)) symbol else "", .vi_currency_body(0, fraction), if (!nzchar(symbol) && nzchar(unit)) paste0(" ", unit) else ""))
    }
    return(if (neg) "-0" else "0")
  }
  if (identical(kind, "currency")) {
    symbol <- .vi_currency_symbol(unit)
    body <- .vi_currency_body(value, fraction)
    if (value != 0 && identical(body, "0.00")) body <- sub("e([+-])0+", "e\\1", formatC(abs(value), format = "e", digits = 1L), perl = TRUE)
    return(paste0(if (value < 0) "-" else "", if (nzchar(symbol)) symbol else "", body, if (!nzchar(symbol) && nzchar(unit)) paste0(" ", unit) else ""))
  }
  a <- abs(value)
  if (a < 1e-3 || a >= 1e6) return(formatC(value, format = "e", digits = max(0L, digits - 1L)))
  if (identical(kind, "percent")) {
    t <- .vi_reading_trim(formatC(value, format = "f", digits = max(0L, fraction)))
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
  policy$digits <- 15L
  labels <- c(.vi_reading_label(high, policy), .vi_reading_label(low, policy))
  if (!identical(labels[[1L]], labels[[2L]]) || high == low) return(labels)
  format(c(high, low), trim = TRUE, digits = 17, scientific = FALSE)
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
  notation <- .vi_reading_notation(finite)
  shown <- .vi_shown_decimals(finite, 6L)
  fraction <- if (identical(kind, "currency")) {
    as.integer(min(6L, max(.vi_reading_currency_fraction(finite), shown, 2L)))
  } else if (identical(kind, "proportion")) {
    as.integer(min(6L, max(.vi_reading_proportion_fraction(finite), shown)))
  } else if (identical(kind, "percent")) {
    as.integer(min(4L, shown))
  } else digits
  declared <- if (!identical(kind, "number") && is.character(unit) && length(unit) == 1L && !is.na(unit) && nzchar(unit)) unit else ""
  list(digits = as.integer(digits), fraction = as.integer(fraction), kind = kind, unit = as.character(declared), scientific = !identical(notation, "decimal"), notation = notation)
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
  .vi_columns_safe(.vi_js(paste0(
    "function(p){var v=p,key=", field, ";if(p&&typeof p==='object'){v=p.value;if(Array.isArray(v)){var at=typeof key==='number'?key:(p.dimensionNames?p.dimensionNames.indexOf(key):-1);v=at>=0?v[at]:v[v.length-1];}else if(v&&typeof v==='object'){if(key==null&&p.encode&&p.encode.y&&p.encode.y.length&&p.dimensionNames)key=p.dimensionNames[p.encode.y[0]];v=key!=null?v[key]:(v.value==null?NaN:v.value);}}",
    "if(typeof v!=='number'||!isFinite(v))return '';",
    "var digits=", as.integer(policy$digits), ",fraction=", as.integer(policy$fraction),
    ",kind=", .vi_js_string(policy$kind), ",unit=", .vi_js_string(policy$unit),
    ",notation=", .vi_js_string(if (is.null(policy$notation)) "decimal" else policy$notation), ";",
    "var sym='';var key=String(unit||'').toLowerCase();",
    "if(key==='usd'||key==='dollar'||key==='dollars')sym='$';",
    "else if(key==='eur'||key==='euro'||key==='euros')sym='\\u20ac';",
    "else if(key==='gbp')sym='\\u00a3';else if(key==='jpy'||key==='cny')sym='\\u00a5';",
    "function money(v){var neg=v<0||Object.is(v,-0);var body=Math.abs(v).toLocaleString(undefined,{minimumFractionDigits:2,maximumFractionDigits:fraction});if(body.indexOf('.')>=0){var cut=body.replace(/0+$/,'');var frac=cut.slice(cut.indexOf('.')+1);body=frac.length<2?cut+'0'.repeat(2-frac.length):cut;}if(v!==0&&body==='0.00')body=Math.abs(v).toExponential(1);return (neg?'-':'')+sym+body+(sym?'':(unit?' '+unit:''));}",
    "if(v===0){if(kind==='currency')return money(v);return Object.is(v,-0)?'-0':'0';}",
    "var a=Math.abs(v);if(notation==='scientific'||(notation!=='decimal'&&(a<1e-3||a>=1e6)))return v.toExponential(Math.max(0,digits-1));",
    "if(kind==='currency')return money(v);",
    "if(kind==='percent'){var t=v.toFixed(fraction);", trim, "return unit==='%'?t+'%':t+' '+unit;}",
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
  .vi_columns_safe(.vi_js(paste0(
    "function(params){var out={moveOverlap:'shiftY',hideOverlap:", hide, "};",
    "var lab=params&&params.labelRect,box=params&&params.rect;",
    "if(box&&box.width>box.height)out.moveOverlap='shiftX';",
    "if(lab&&box&&lab.width>box.width&&box.width>0){",
    "var size=lab.height&&lab.height>0?Math.round(lab.height*0.72):12;",
    "out.fontSize=Math.max(9,Math.min(size,Math.floor(size*box.width/lab.width)));}",
    "return out;}/*viShift*/"
  )))
}
.vi_calendar_date_formatter <- function() {
  # Date-only readings use UTC components; never reinterpret a calendar day in
  # the browser's local timezone. Keep the year visible after zooming.
  .vi_columns_safe(.vi_js(paste0(
    "function(v){var d=new Date(v);if(!isFinite(d.getTime()))return String(v);",
    "return d.getUTCDate()+' '+['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getUTCMonth()]+",
    "String.fromCharCode(10)+d.getUTCFullYear();}/*viCalendarDate*/"
  )))
}
.vi_category_wrap_formatter <- function() {
  .vi_columns_safe(.vi_js(paste0(
    "function(v){var s=v==null?'':String(v);if(s.length<=16)return s;",
    "var lines=[],rest=s,n=0;while(rest.length>16&&n<2){var cut=rest.lastIndexOf(' ',16);",
    "if(cut<8)cut=16;lines.push(rest.slice(0,cut));rest=rest.slice(cut).replace(/^ /,'');n++;}",
    "if(rest.length)lines.push(rest);return lines.slice(0,3).join(String.fromCharCode(10));}/*viWrap*/"
  )))
}
.vi_category_plain_formatter <- function() {
  .vi_columns_safe(.vi_js(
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
    subtextStyle = list(overflow = "break", lineHeight = max(14L, line - 2L))
  )
}
.vi_responsive_media <- function(caption_top = NULL, title_wrap = TRUE, native_grid=list(), has_native=FALSE, category_layout = NULL, axes = TRUE, color_bar = FALSE, contain_labels = FALSE) {
  grid_mid <- list(left = 8, right = 12, containLabel = FALSE, outerBoundsMode="same", outerBoundsContain="all")
  grid_narrow <- list(left = 4, right = 8, containLabel = FALSE, outerBoundsMode="same", outerBoundsContain="all")
  if (isTRUE(contain_labels)) {
    grid_mid$containLabel <- TRUE
    grid_narrow$containLabel <- TRUE
    grid_mid$left <- 12
    grid_narrow$left <- 8
  }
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
  color_scale <- NULL
  if (isTRUE(color_bar) && isTRUE(axes)) {
    grid_narrow$bottom <- (if (is.numeric(grid_narrow$bottom)) grid_narrow$bottom else 16L) + 28L
    color_scale <- list(orient = "horizontal", left = "center", right = "auto", top = "auto", bottom = 6, itemWidth = 140, itemHeight = 10, textStyle = list(fontSize = 10))
  }
  if (!isTRUE(axes)) {
    grid_mid <- NULL
    grid_narrow <- NULL
    x_mid <- NULL
    x_narrow <- NULL
    y_mid <- NULL
    y_narrow <- NULL
    color_scale <- NULL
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
        visualMap = color_scale,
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
                              font = "600 13px \"Segoe UI\", system-ui, sans-serif",
                              label_room = NULL, legend = FALSE, scale = FALSE) {
  mid_left <- 72L
  narrow_left <- 24L
  if (is.numeric(label_room) && length(label_room) == 1L && is.finite(label_room)) {
    mid_left <- as.integer(max(72L, min(150L, label_room)))
    # GL clips labels to its viewport: reserve room inside, not outside it.
  }
  mid <- list(
    grid3D = list(boxWidth = 90, boxDepth = 90, boxHeight = 64, left = mid_left, right = 108, top = 68, bottom = 48, viewControl = list(distance = 280)),
    xAxis3D = list(axisLabel = list(fontSize = 11, margin = 8, hideOverlap = TRUE)),
    yAxis3D = list(axisLabel = list(fontSize = 11, margin = 8, hideOverlap = TRUE)),
    zAxis3D = list(axisLabel = list(fontSize = 11, margin = 8, hideOverlap = TRUE)),
    title = .vi_title_wrap(620, 18)
  )
  phone <- list(
    grid3D = list(boxWidth = 72, boxDepth = 72, boxHeight = 50, left = narrow_left, right = 24, top = 58, bottom = 48, viewControl = list(distance = 220)),
    xAxis3D = list(name = x_label, nameGap = 16, nameTextStyle = list(fontSize = 14), axisLabel = list(fontSize = 12, margin = 6, hideOverlap = TRUE)),
    yAxis3D = list(name = y_label, nameGap = 16, nameTextStyle = list(fontSize = 14), axisLabel = list(fontSize = 12, margin = 6, hideOverlap = TRUE)),
    zAxis3D = list(axisLabel = list(fontSize = 12, margin = 6, hideOverlap = TRUE)),
    # Native axis names follow the supplied scene during rotation. Detached
    # corner graphics have no reliable relationship to a narrow projection.
    graphic = list(),
    title = .vi_title_wrap(268, 16)
  )
  if (isTRUE(legend)) {
    mid$legend <- list(type = "scroll")
    phone$legend <- list(type = "scroll")
  }
  # A media visualMap creates a color bar. Restyle one that already exists.
  if (isTRUE(scale)) {
    phone$visualMap <- list(orient = "horizontal", left = "center", right = "auto", top = 42, bottom = "auto", itemWidth = 8, itemHeight = 120, textStyle = list(fontSize = 10))
  }
  list(
    list(query = list(maxWidth = 1100), option = list(grid3D = list(viewControl = list(distance = 230)))),
    list(query = list(maxWidth = 700), option = mid),
    list(query = list(maxWidth = 420), option = phone)
  )
}
