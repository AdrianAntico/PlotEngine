# Codex-owned high-level presentation. Native renderer and theme registration stay Grok-owned.
.vi_object_merge <- function(base, patch) {
  .vi_hl_named(base,"base options"); .vi_hl_named(patch,"option patch")
  # New members have no lower object to merge. Install plain additions in
  # one operation when doing so preserves the original field order.
  if (length(patch) && !any(names(patch) %in% names(base)) && !any(vapply(patch,is.null,logical(1)))) {
    base[names(patch)] <- patch
    return(base)
  }
  for(n in names(patch)) {
    b <- base[[n]]; p <- patch[[n]]
    if (is.list(b) && is.list(p) && !is.data.frame(b) && !is.data.frame(p) &&
        length(b) && length(p) && !is.null(names(b)) && !is.null(names(p)) &&
        all(nzchar(names(b))) && all(nzchar(names(p)))) base[[n]] <- .vi_object_merge(b,p)
    else base[[n]] <- p
  }
  base
}
.vi_style_fields <- function(x, allowed, field) {
  .vi_hl_named(x,field)
  bad <- setdiff(names(x),allowed)
  if(length(bad)) .vi_chart_stop("PRESENTATION_FIELD",field,paste("not a presentation field:",paste(bad,collapse=", ")))
  x
}
.vi_theme_check <- function(x) {
  if(!inherits(x,"vi_theme_spec")||!is.list(x$options)||!is.list(x$axis)||!is.list(x$series)) .vi_chart_stop("INVALID_THEME","theme","use vi_theme()")
  .vi_style_fields(x$options,c("color","backgroundColor","textStyle","title","legend","tooltip","animation","aria"),"theme$options")
  .vi_style_fields(x$options$title,c("textStyle","subtextStyle","left","top","itemGap","padding"),"theme$options$title")
  .vi_style_fields(x$axis,c("axisLine","axisTick","axisLabel","splitLine","splitArea","nameTextStyle","nameGap","nameLocation"),"theme$axis")
  .vi_style_fields(x$series,c("label","lineStyle","itemStyle","emphasis","blur","select","areaStyle"),"theme$series")
  if(!is.character(x$options$color)||!length(x$options$color)||anyNA(x$options$color)||any(!nzchar(x$options$color))) .vi_chart_stop("INVALID_PALETTE","theme","supply finite explicit colors")
  for(v in c(x$options$backgroundColor,x$options$textStyle$color,x$options$textStyle$fontFamily)) .vi_hl_text(v,"theme value",FALSE)
  size <- x$options$textStyle$fontSize
  if(!is.numeric(size)||length(size)!=1L||!is.finite(size)||size<8||size>72) .vi_chart_stop("FONT_SIZE","theme","font size must be between8and72")
  invisible(x)
}
#' Reusable presentation presets and chart styling
#'
#' Themes change presentation only. Native positional arrays are replaced, never
#' recursively merged. No theme implies qualified contrast or accessibility.
#' @param preset Curated theme name, single-theme JSON path, or legacy report/midnight/paper/presentation preset.
#' @param extends Parent curated name or reusable theme value.
#' @param colors Reusable theme palette; legacy presets continue to use palette.
#' @param mode,style,fill,contrast,spacing,labels,interaction Semantic design preferences for curated themes; inherited explicit native properties retain precedence.
#' @param native Complete native theme overrides for reusable curated themes.
#' @param grid_color,grid_type Grid color (#RRGGBB) and solid/dashed/dotted/none treatment for curated themes.
#' @param title_size Heading size (8-72), overriding shared font_size.
#' @param line_width Native theme line width (.5-12); explicit chart options retain precedence.
#' @param corner_radius Native bar and tooltip corners (0-24).
#' @param selection_color Native selected-mark border color (#RRGGBB).
#' @param palette Explicit unnamed color vector; NULL uses the preset palette.
#' @param font_family,font_size Optional typography overrides.
#' @param background,foreground Optional explicit color strings.
#' @param grid Show native axis grid lines.
#' @param axis,legend,tooltip,label,text,title Named native presentation fields.
#' @return vi_theme() returns a reusable vi_theme_spec; vi_style() returns a
#' retained visualization, revalidated before each inspection/draw.
vi_theme <- function(preset=c("report","midnight","paper","presentation"),palette=NULL,
                     font_family=NULL,font_size=NULL,background=NULL,foreground=NULL,
                     grid=TRUE,axis=list(),legend=list(),tooltip=list(),label=list(),
                     text=list(),title=list(),extends=NULL,colors=NULL,
                     mode=NULL,style=NULL,fill=NULL,contrast=NULL,spacing=NULL,labels=NULL,
                     interaction=NULL,native=NULL,grid_color=NULL,grid_type=NULL,title_size=NULL,
                     line_width=NULL,corner_radius=NULL,selection_color=NULL) .vi_chart_try({
  if(inherits(preset,"vi_theme_ref")||!is.null(extends)||!is.null(colors)||(is.character(preset)&&length(preset)==1L&&!preset%in%c("report","midnight","paper","presentation"))) {
    bad<-setdiff(names(match.call()),c("","preset","extends","colors","font_family","font_size","background","foreground","mode","style","fill","contrast","spacing","labels","interaction","native","grid_color","grid_type","title_size","line_width","corner_radius","selection_color"))
    if(length(bad))stop("VI_THEME: reusable themes accept colors/font settings; use advanced design native options for ",paste(bad,collapse=", "),call.=FALSE)
    tokens<-.vi_theme_tokens(list(background=background,foreground=foreground,grid_color=grid_color,grid_type=grid_type,title_size=title_size,line_width=line_width,corner_radius=corner_radius,selection_color=selection_color,font_family=font_family,font_size=font_size))
    settings<-Filter(Negate(is.null),list(mode=mode,style=style,fill=fill,contrast=contrast,spacing=spacing,labels=labels,interaction=interaction))
    return(.vi_theme_value(preset,extends,colors,font_family,font_size,settings,.vi_object_merge(tokens,if(is.null(native))list() else native)))
  }
  new_values<-list(mode=mode,style=style,fill=fill,contrast=contrast,spacing=spacing,labels=labels,interaction=interaction,native=native,grid_color=grid_color,grid_type=grid_type,title_size=title_size,line_width=line_width,corner_radius=corner_radius,selection_color=selection_color)
  unsupported<-names(Filter(Negate(is.null),new_values))
  if(length(unsupported))stop("VI_THEME: legacy presets do not accept ",paste(unsupported,collapse=", "),"; derive from a curated theme such as studio",call.=FALSE)
  preset <- match.arg(preset)
  if(!is.logical(grid)||length(grid)!=1L||is.na(grid)) .vi_chart_stop("INVALID_GRID","grid","use TRUE or FALSE")
  dark <- preset=="midnight"; paper <- preset=="paper"
  bg <- if(dark)"#111827" else if(paper)"#fffdf8" else "#ffffff"
  fg <- if(dark)"#e5e7eb" else "#18263b"
  muted <- if(dark)"#d6dee8" else if(paper)"#6d6256" else "#5c6b80"
  rule <- if(dark)"rgba(148,163,184,0.42)" else if(paper)"#eadfce" else "#e3eaf2"
  harbor <- c("#1d4e89","#e07a2f","#0e8f7a","#c43b52","#6b46c1","#3c7ea6","#c4962c","#4a6741")
  night <- c("#7cb4ff","#ffb15a","#5eead4","#fb7185","#c4b5fd","#7dd3fc","#f5d27a","#9dcc8a")
  if(is.null(palette)) palette <- if(dark) night else harbor
  .vi_hl_array_boundary(palette,"palette")
  for(n in c("font_family","background","foreground")) .vi_hl_text(get(n),n)
  if(!is.null(background)) bg <- background
  if(!is.null(foreground)) fg <- foreground
  size <- if(is.null(font_size)) if(preset=="presentation") 16 else 13 else font_size
  font <- if(is.null(font_family)) {
    if(paper) "Georgia, \"Iowan Old Style\", Palatino, serif" else "\"Segoe UI\", system-ui, -apple-system, BlinkMacSystemFont, sans-serif"
  } else font_family
  .vi_style_fields(text,c("color","fontFamily","fontSize","fontStyle","fontWeight","lineHeight"),"text")
  .vi_style_fields(title,c("textStyle","subtextStyle","left","top","itemGap","padding"),"title")
  .vi_style_fields(label,c("show","position","color","fontSize","fontFamily","fontWeight","formatter","overflow","width"),"label")
  split_locked <- is.list(axis) && !is.null(axis$splitLine)
  name_locked <- is.list(axis) && !is.null(axis$nameLocation)
  title_text <- list(color=if(dark)"#f8fafc" else fg,fontSize=size+7,fontWeight="700",fontFamily=font)
  if(dark) { title_text$textShadowColor <- "#38bdf8"; title_text$textShadowBlur <- 14; title_text$textShadowOffsetX <- 0; title_text$textShadowOffsetY <- 0 }
  tip_bg <- if(dark) "rgba(15,23,42,0.96)" else "rgba(255,255,255,0.98)"
  tip_shadow <- if(dark) "border-radius:12px;box-shadow:0 12px 32px rgba(0,0,0,0.38);" else "border-radius:12px;box-shadow:0 10px 28px rgba(15,23,42,0.12);"
  ax <- list(
    axisLine=list(lineStyle=list(color=if(dark)"rgba(214,222,232,0.78)" else if(paper)"#d9cbb8" else "#c5d0dc",width=1)),
    axisTick=list(show=FALSE),
    axisLabel=list(color=fg,fontSize=size,fontFamily=font,margin=12,hideOverlap=TRUE),
    nameTextStyle=list(color=muted,fontSize=size,fontFamily=font,fontWeight="600"),
    splitLine=list(show=grid,lineStyle=list(color=rule,type="dashed",width=1)),
    nameLocation="middle", nameGap=26)
  out <- structure(list(
    preset=preset, grid_lines=isTRUE(grid), split_locked=isTRUE(split_locked), name_locked=isTRUE(name_locked),
    options=list(
      backgroundColor=bg, color=unname(palette),
      textStyle=.vi_object_merge(list(color=fg,fontFamily=font,fontSize=size),text),
      title=.vi_object_merge(list(left="center",top=6,itemGap=4,textStyle=title_text,
        subtextStyle=list(color=muted,fontSize=max(11,size-1),fontWeight="500",lineHeight=15,fontFamily=font)),title),
      legend=.vi_object_merge(list(type="scroll",icon="roundRect",itemWidth=14,itemHeight=8,itemGap=16,
        textStyle=list(color=fg,fontSize=size,fontFamily=font)),legend),
      tooltip=.vi_object_merge(list(confine=TRUE,backgroundColor=tip_bg,borderWidth=1,
        borderColor=if(dark)"rgba(148,163,184,0.35)" else "#e2e8f0",
        padding=c(10,12), extraCssText=tip_shadow,
        textStyle=list(color=fg,fontSize=size,fontFamily=font),
        axisPointer=list(type="line",lineStyle=list(color=muted,width=1,type="dashed"))),tooltip)),
    axis=.vi_object_merge(ax,axis),
    series=list(label=.vi_object_merge(list(color=fg,fontSize=size,fontFamily=font),label))),
    class=c("vi_theme_spec","list"))
  .vi_theme_check(out);out
})
#' @rdname vi_theme
#' @param chart A retained vi_visualization, including composition/family charts.
#'   vi_style() replaces the presentation profile. For incremental changes on
#'   configured charts, use vi_configure(chart, theme=...) instead.
#' @param theme A vi_theme_spec.
#' @param series Shared native series presentation fields; never data/encode/type.
#' @param options Native root presentation options, such as grid or dataZoom.
vi_style <- function(chart,theme=vi_theme(),series=list(),options=list()) .vi_chart_try({
  if(!inherits(chart,"vi_visualization")) .vi_chart_stop("INVALID_CHART","chart","requires a retained visualization")
  .vi_theme_check(theme)
  .vi_style_fields(series,c("label","lineStyle","itemStyle","emphasis","blur","select","areaStyle"),"series")
  .vi_style_fields(options,c("backgroundColor","color","textStyle","animation","animationDuration","animationEasing","grid","legend","tooltip","toolbox","dataZoom","aria"),"options")
  if(!is.null(chart$specification$configuration)) {
    current<-chart$specification$configuration
    return(vi_configure(chart,config=vi_config(title=current$title,theme=theme,
      zoom=current$zoom,native_series=series,native=options)))
  }
  out <- chart;out$prepared <- .vi_chart_snapshot(chart$prepared)
  out$specification$presentation <- list(theme=theme,series=series,options=options)
  vi_plot_option(out);out
})
.vi_shift_hex <- function(hex, amount = 0.45) {
  if (!is.character(hex) || length(hex) != 1L || !grepl("^#[0-9A-Fa-f]{6}$", hex)) return(hex)
  rgb <- strtoi(substring(hex, c(2, 4, 6), c(3, 5, 7)), 16L)
  mixed <- round(rgb + (255 - rgb) * amount)
  sprintf("#%02x%02x%02x", mixed[[1L]], mixed[[2L]], mixed[[3L]])
}
.vi_bar_gradient <- function(hex) {
  list(
    type = "linear", x = 0, y = 0, x2 = 0, y2 = 1,
    colorStops = list(
      list(offset = 0, color = .vi_shift_hex(hex, 0.5)),
      list(offset = 1, color = hex)
    )
  )
}
# Rise and fall compare supplied close with supplied open. They are display
# tokens from the theme palette, not a market convention or a computed return.
.vi_candle_marks <- function(paper, palette = NULL) {
  hex <- function(z) is.character(z) && length(z) == 1L && !is.na(z) && grepl("^#[0-9A-Fa-f]{6}$", z)
  cols <- Filter(hex, if (is.null(palette)) character() else unlist(palette, use.names = FALSE))
  key <- if (hex(paper)) tolower(paper) else ""
  if (identical(key, "#ffffff") && length(cols) && identical(tolower(cols[[1L]]), "#223047")) {
    return(list(color = "#FFFFFF", color0 = "#223047", borderColor = "#223047", borderColor0 = "#223047", borderWidth = 1.5))
  }
  # Curated papers keep a chosen pair only while their first palette color is intact.
  # An explicit palette on the same paper supplies the pair instead.
  pinned <- switch(key,
    "#f5f8fc" = list(first = "#2458a6", pair = c("#128C83", "#E58B42")),
    "#fcf8f0" = list(first = "#773f66", pair = c("#277A78", "#773F66")),
    "#101a2e" = list(first = "#63d5ff", pair = c("#5DE4C7", "#FFBC70")),
    "#08242c" = list(first = "#57f2cf", pair = c("#57F2CF", "#F98DB8")),
    "#251e1a" = list(first = "#eaa76c", pair = c("#8FD3CD", "#EAA76C")),
    NULL)
  if (!is.null(pinned) && length(cols) && identical(tolower(cols[[1L]]), pinned$first)) {
    rise <- pinned$pair[[1L]]; fall <- pinned$pair[[2L]]
  } else if (length(cols) >= 3L) {
    rise <- cols[[3L]]; fall <- cols[[2L]]
  } else if (length(cols) >= 2L) {
    rise <- cols[[2L]]; fall <- cols[[1L]]
  } else if (length(cols) == 1L) {
    rise <- cols[[1L]]; fall <- "#c43b52"
  } else {
    rise <- "#128C83"; fall <- "#E58B42"
  }
  list(color = rise, color0 = fall, borderColor = rise, borderColor0 = fall, borderWidth = 1.25)
}
.vi_candle_body <- function(n) {
  n <- if (is.numeric(n) && length(n) == 1L && is.finite(n)) as.integer(n) else 0L
  # A percent of the category slot tracks both the candle count and the viewport.
  # The pixel floor keeps a dense candle clickable.
  if (n <= 8L) list(max = "48%", min = 12L)
  else if (n <= 24L) list(max = "58%", min = 6L)
  else if (n <= 80L) list(max = "72%", min = 3L)
  else list(max = "86%", min = 2L)
}
.vi_candle_tooltip <- function(open, close, low, high, unit = NULL) {
  label <- function(name) if (is.character(unit) && length(unit) == 1L && !is.na(unit) && nzchar(unit)) paste0(name, " (", unit, ")") else name
  labels <- .vi_js_array(c(label(open), label(close), label(low), label(high)))
  .vi_js(paste0(
    "function(p){var v=(p&&Array.isArray(p.value))?p.value:[];",
    "function shown(x){if(x===null||x===undefined||x==='')return 'missing';",
    "if(typeof x==='number'&&Object.is(x,-0))return '-0';",
    "if(typeof x==='number'&&!isFinite(x))return 'missing';return String(x);}",
    "var open,close,low,high;",
    "if(v.length>=5&&typeof v[1]!=='string'){open=v[1];close=v[2];low=v[3];high=v[4];}",
    "else{open=v[0];close=v[1];low=v[2];high=v[3];}",
    "var name=(p&&p.name)?String(p.name):'';",
    "var rel='missing';",
    "if(typeof open==='number'&&typeof close==='number'&&isFinite(open)&&isFinite(close))",
    "rel=close>open?'close above open':(close<open?'close below open':'close equals open');",
    "var labels=", labels, ";var lines=[];if(name)lines.push(name);lines.push(rel);",
    "lines.push(labels[0]+' '+shown(open));lines.push(labels[1]+' '+shown(close));",
    "lines.push(labels[2]+' '+shown(low));lines.push(labels[3]+' '+shown(high));",
    "return lines.join('<br/>');}"
  ))
}
.vi_polish_series <- function(a, background, palette = NULL, index = 1L) {
  type <- a$type
  if (identical(type, "bar") && is.null(a$stack)) {
    fill <- if (!is.null(palette) && (is.null(a$itemStyle) || is.null(a$itemStyle$color))) {
      hex <- palette[[((index - 1L) %% length(palette)) + 1L]]
      list(color = .vi_bar_gradient(hex), borderRadius = c(5, 5, 0, 0))
    } else {
      list(borderRadius = c(5, 5, 0, 0))
    }
    a$itemStyle <- .vi_object_merge(fill, if (is.null(a$itemStyle)) list() else a$itemStyle)
    if (is.null(a$barMaxWidth)) a$barMaxWidth <- 64
  }
  if (identical(type, "line")) {
    a$lineStyle <- .vi_object_merge(list(width = 2.5, cap = "round", join = "round"), if (is.null(a$lineStyle)) list() else a$lineStyle)
    if (is.null(a$symbol)) a$symbol <- "circle"
    if (is.null(a$symbolSize)) a$symbolSize <- 7
    if (is.null(a$smooth)) a$smooth <- FALSE
  }
  if (identical(type, "scatter") && is.null(a$symbolSize)) a$symbolSize <- 12
  if (identical(type, "sankey")) {
    a$lineStyle <- .vi_object_merge(list(color = "source", curveness = 0.42, opacity = 0.38), if (is.null(a$lineStyle)) list() else a$lineStyle)
    if (is.null(a$nodeWidth)) a$nodeWidth <- 18
    if (is.null(a$nodeGap)) a$nodeGap <- 12
    a$label <- .vi_object_merge(list(fontWeight = "600", fontSize = 12, width = 120, overflow = "break"), if (is.null(a$label)) list() else a$label)
    if (is.null(a$itemStyle$borderColor)) {
      if (is.null(a$itemStyle)) a$itemStyle <- list()
      a$itemStyle$borderColor <- background
      if (is.null(a$itemStyle$borderWidth)) a$itemStyle$borderWidth <- 1
    }
  }
  if (identical(type, "graph")) {
    a$label <- .vi_object_merge(list(fontWeight = "600", fontSize = 12, position = "right", textBorderColor = background, textBorderWidth = 3, width = 96, overflow = "break"), if (is.null(a$label)) list() else a$label)
    if (is.null(a$labelLayout)) a$labelLayout <- list(hideOverlap = TRUE)
  }
  if (identical(type, "heatmap")) {
    a$itemStyle <- .vi_object_merge(list(borderRadius = 3, borderWidth = 2, borderColor = background), if (is.null(a$itemStyle)) list() else a$itemStyle)
  }
  if (identical(type, "candlestick")) {
    a$itemStyle <- .vi_object_merge(.vi_candle_marks(background, palette), if (is.null(a$itemStyle)) list() else a$itemStyle)
  }
  if (identical(type, "funnel") && is.null(a$gap)) a$gap <- 6
  if (identical(type, "pie")) {
    a$itemStyle <- .vi_object_merge(list(borderColor = background, borderWidth = 2, borderRadius = 5), if (is.null(a$itemStyle)) list() else a$itemStyle)
  }
  if (identical(type, "gauge")) {
    a$progress <- .vi_object_merge(list(roundCap = TRUE, width = 16), if (is.null(a$progress)) list() else a$progress)
    a$axisLine <- .vi_object_merge(list(roundCap = TRUE, lineStyle = list(width = 16)), if (is.null(a$axisLine)) list() else a$axisLine)
  }
  a
}
.vi_present_axes <- function(option, theme) {
  split_locked <- isTRUE(theme$split_locked)
  name_locked <- isTRUE(theme$name_locked)
  grid_lines <- if (is.null(theme$grid_lines)) TRUE else isTRUE(theme$grid_lines)
  for (n in c("xAxis", "yAxis")) if (!is.null(option[[n]])) option[[n]] <- lapply(seq_along(option[[n]]), function(i) {
    a <- option[[n]][[i]]
    patch <- theme$axis
    if (is.list(patch)) {
      kind <- a$type
      if (!split_locked) {
        if (identical(kind, "category") || identical(kind, "time")) {
          patch$splitLine <- .vi_object_merge(if (is.null(patch$splitLine)) list() else patch$splitLine, list(show = FALSE))
          patch$axisLine <- .vi_object_merge(if (is.null(patch$axisLine)) list() else patch$axisLine, list(show = TRUE))
        } else {
          patch$splitLine <- .vi_object_merge(if (is.null(patch$splitLine)) list() else patch$splitLine, list(show = grid_lines))
          patch$axisLine <- .vi_object_merge(if (is.null(patch$axisLine)) list() else patch$axisLine, list(show = FALSE))
        }
      }
      if (!name_locked && !identical(kind, "category") && !identical(kind, "time")) {
        patch$nameLocation <- "end"
        patch$nameGap <- 12
        if (is.null(patch$nameTextStyle)) patch$nameTextStyle <- list()
        if (is.null(patch$nameTextStyle$align)) {
          patch$nameTextStyle$align <- if (identical(n, "yAxis") && i == 1L) "left" else "right"
          patch$nameTextStyle$verticalAlign <- "bottom"
        }
      }
    }
    .vi_object_merge(a, patch)
  })
  option
}
.vi_present_option <- function(option,s,d=NULL,palette=NULL) {
  option <- .vi_notes_option(option,s,d)
  p <- s$presentation
  if(is.null(p)){
    pal <- if(is.null(palette)) c("#1d4e89","#e07a2f","#0e8f7a","#c43b52","#6b46c1","#3c7ea6","#c4962c","#4a6741") else palette
    if(!is.null(option$series)) option$series <- lapply(seq_along(option$series), function(i) .vi_polish_series(option$series[[i]], "#ffffff", pal, i))
    return(option)
  }
  .vi_theme_check(p$theme)
  .vi_style_fields(p$series,c("label","lineStyle","itemStyle","emphasis","blur","select","areaStyle"),"presentation$series")
  .vi_style_fields(p$options,c("backgroundColor","color","textStyle","animation","animationDuration","animationEasing","grid","legend","tooltip","toolbox","dataZoom","aria"),"presentation$options")
  # Data,axis domains,series identities and mandatory source/currentness are not theme fields.
  for(n in names(p$theme$options))option[[n]] <- if(is.list(option[[n]])&&is.list(p$theme$options[[n]])) .vi_object_merge(option[[n]],p$theme$options[[n]]) else p$theme$options[[n]]
  option <- .vi_present_axes(option, p$theme)
  palette <- p$theme$options$color
  option$series <- lapply(seq_along(option$series),function(i) {
    a <- option$series[[i]]
    a<-.vi_object_merge(.vi_object_merge(a,p$theme$series),p$series)
    if(is.character(a$type)&&length(a$type)==1L&&a$type%in%c("treemap","sunburst")) {
      user_size<-if(is.list(s$settings$series_options$label)) s$settings$series_options$label$fontSize else NULL
      style_size<-if(is.list(p$series$label)) p$series$label$fontSize else NULL
      preset_size<-if(identical(p$theme$preset,"presentation")) 16 else 13
      level_colors<-if(is.null(p$options$color)) p$theme$options$color else p$options$color
      a<-.vi_hierarchy_present_series(a, p$theme$options$backgroundColor, p$theme$options$textStyle$color, level_colors, user_size, style_size, preset_size)
    } else if(is.character(a$type)&&length(a$type)==1L&&identical(a$type,"heatmap")) {
      a$label<-.vi_object_merge(list(textBorderColor=p$theme$options$backgroundColor,textBorderWidth=3),a$label)
    }
    if(identical(a$type,"gauge")) {
      for(n in c("title","detail"))a[[n]]<-.vi_object_merge(list(color=p$theme$options$textStyle$color),if(is.null(a[[n]]))list() else a[[n]])
      a$axisLabel<-.vi_object_merge(p$theme$axis$axisLabel,if(is.null(a$axisLabel))list() else a$axisLabel)
      for(n in c("axisTick","splitLine"))a[[n]]<-.vi_object_merge(list(lineStyle=list(color=p$theme$axis$axisLine$lineStyle$color)),if(is.null(a[[n]]))list() else a[[n]])
    }
    a <- .vi_polish_series(a, p$theme$options$backgroundColor, palette, i)
    a
  })
  .vi_object_merge(option,p$options)
}
.vi_chart_initial_theme <- function(chart,theme) {
  if(!is.null(theme)){.vi_theme_check(theme);chart$specification$presentation<-list(theme=theme,series=list(),options=list())}
  vi_chart(vi_plot_option(chart),chart$specification$controls)
  chart
}

# Relative luminance of a hex or rgb/rgba color. Gradients use the first stop.
.vi_hex_luminance <- function(hex) {
  if (!is.character(hex) || length(hex) != 1L || is.na(hex) || !nzchar(hex)) return(NA_real_)
  h <- hex
  if (grepl("^rgba?\\(", h, ignore.case = TRUE)) {
    nums <- as.numeric(regmatches(h, gregexpr("-?[0-9.]+", h, perl = TRUE))[[1L]])
    if (length(nums) < 3L) return(NA_real_)
    h <- sprintf("#%02x%02x%02x", nums[[1L]], nums[[2L]], nums[[3L]])
  }
  if (grepl("^#[0-9A-Fa-f]{3}$", h)) {
    chars <- strsplit(substring(h, 2L, 4L), "", fixed = FALSE)[[1L]]
    h <- paste0("#", paste0(chars, chars, collapse = ""))
  }
  if (!grepl("^#[0-9A-Fa-f]{6}$", h)) return(NA_real_)
  channel <- strtoi(substring(h, c(2L, 4L, 6L), c(3L, 5L, 7L)), 16L) / 255
  linear <- ifelse(channel <= 0.03928, channel / 12.92, ((channel + 0.055) / 1.055) ^ 2.4)
  0.2126 * linear[[1L]] + 0.7152 * linear[[2L]] + 0.0722 * linear[[3L]]
}
.vi_color_dark <- function(color) {
  if (is.list(color) && !is.null(color$colorStops) && length(color$colorStops)) {
    return(isTRUE(.vi_color_dark(color$colorStops[[1L]]$color)))
  }
  lum <- .vi_hex_luminance(if (is.character(color) && length(color)) color[[1L]] else NA_character_)
  !is.na(lum) && lum < 0.18
}
.vi_native_color_set <- function(native, root, index, rest) {
  if (is.null(native) || !is.list(native) || is.null(native[[root]])) return(FALSE)
  node <- native[[root]]
  single <- is.list(node) && length(node) && !is.null(names(node)) && all(nzchar(names(node)))
  if (!single) {
    if (!is.list(node) || index > length(node)) return(FALSE)
    node <- node[[index]]
  }
  for (key in rest) {
    if (!is.list(node) || is.null(node[[key]])) return(FALSE)
    node <- node[[key]]
  }
  TRUE
}
# Light presentation ink on a dark canvas is the shared contrast failure.
# Explicit foreground and native colors stay. Series paints and color scales stay.
.vi_lift_dark_text <- function(option, native = NULL, foreground = NULL, force = FALSE) {
  if (!is.list(option)) return(option)
  dark <- isTRUE(force) || isTRUE(.vi_color_dark(option$backgroundColor))
  if (!dark) return(option)
  ink <- "#f1f5f9"
  muted <- "#d6dee8"
  line <- "#94a3b8"
  rule <- "#4b6078"
  protected <- function(color) {
    is.character(foreground) && length(foreground) == 1L && !is.na(foreground) &&
      is.character(color) && length(color) == 1L && !is.na(color) &&
      identical(tolower(color), tolower(foreground))
  }
  text <- function(color) {
    if (protected(color) || !is.character(color) || length(color) != 1L || is.na(color)) return(color)
    key <- tolower(color)
    if (key %in% c("#18263b", "#14253d")) return(ink)
    if (key %in% c("#5c6b80", "#6d6256", "#9aa8bd", "#52657a")) return(muted)
    color
  }
  stroke <- function(color) {
    if (protected(color) || !is.character(color) || length(color) != 1L || is.na(color)) return(color)
    key <- tolower(color)
    if (key %in% c("#c5d0dc", "#d9cbb8", "#64748b")) return(line)
    color
  }
  grid <- function(color) {
    if (protected(color) || !is.character(color) || length(color) != 1L || is.na(color)) return(color)
    key <- tolower(color)
    if (key %in% c("#e3eaf2", "#e2e8f0", "#eadfce", "#334155")) return(rule)
    color
  }
  one <- function(node, root, index) {
    if (!is.list(node)) return(node)
    if (is.list(node$axisLabel) && !.vi_native_color_set(native, root, index, c("axisLabel", "color"))) node$axisLabel$color <- text(node$axisLabel$color)
    if (is.list(node$nameTextStyle) && !.vi_native_color_set(native, root, index, c("nameTextStyle", "color"))) node$nameTextStyle$color <- text(node$nameTextStyle$color)
    if (is.list(node$axisLine$lineStyle) && !.vi_native_color_set(native, root, index, c("axisLine", "lineStyle", "color"))) node$axisLine$lineStyle$color <- stroke(node$axisLine$lineStyle$color)
    if (is.list(node$splitLine$lineStyle) && !.vi_native_color_set(native, root, index, c("splitLine", "lineStyle", "color"))) node$splitLine$lineStyle$color <- grid(node$splitLine$lineStyle$color)
    if (is.list(node$textStyle) && !.vi_native_color_set(native, root, index, c("textStyle", "color"))) node$textStyle$color <- text(node$textStyle$color)
    node
  }
  put <- function(original, comps) {
    if (is.null(original)) return(NULL)
    single <- is.list(original) && length(original) && !is.null(names(original)) && all(nzchar(names(original)))
    if (single) comps[[1L]] else comps
  }
  if (is.list(option$textStyle) && !.vi_native_color_set(native, "textStyle", 1L, "color")) option$textStyle$color <- text(option$textStyle$color)
  if (!is.null(option$title)) {
    comps <- .vi_config_components(option$title)
    comps <- lapply(seq_along(comps), function(i) {
      node <- comps[[i]]
      if (is.list(node$textStyle) && !.vi_native_color_set(native, "title", i, c("textStyle", "color"))) node$textStyle$color <- text(node$textStyle$color)
      if (is.list(node$subtextStyle) && !.vi_native_color_set(native, "title", i, c("subtextStyle", "color"))) node$subtextStyle$color <- text(node$subtextStyle$color)
      node
    })
    option$title <- put(option$title, comps)
  }
  if (!is.null(option$legend)) {
    comps <- .vi_config_components(option$legend)
    comps <- lapply(seq_along(comps), function(i) one(comps[[i]], "legend", i))
    option$legend <- put(option$legend, comps)
  }
  if (is.list(option$tooltip)) {
    tip_bg <- option$tooltip$backgroundColor
    light_tip <- is.character(tip_bg) && length(tip_bg) == 1L && tolower(tip_bg) %in% c("rgba(255,255,255,0.98)", "#ffffff", "#fff", "white")
    if (light_tip && !.vi_native_color_set(native, "tooltip", 1L, "backgroundColor")) {
      option$tooltip$backgroundColor <- "rgba(15,23,42,0.96)"
      if (!.vi_native_color_set(native, "tooltip", 1L, "borderColor")) option$tooltip$borderColor <- "rgba(148,163,184,0.45)"
      if (is.character(option$tooltip$extraCssText) && grepl("rgba\\(15,23,42,0.12\\)", option$tooltip$extraCssText)) {
        option$tooltip$extraCssText <- "border-radius:12px;box-shadow:0 12px 32px rgba(0,0,0,0.38);"
      }
    }
    if (is.list(option$tooltip$textStyle) && !.vi_native_color_set(native, "tooltip", 1L, c("textStyle", "color"))) {
      option$tooltip$textStyle$color <- text(option$tooltip$textStyle$color)
    }
  }
  for (root in c("xAxis", "yAxis", "xAxis3D", "yAxis3D", "zAxis3D", "parallelAxis", "singleAxis", "angleAxis", "radiusAxis")) {
    if (is.null(option[[root]])) next
    comps <- .vi_config_components(option[[root]])
    comps <- lapply(seq_along(comps), function(i) one(comps[[i]], root, i))
    option[[root]] <- put(option[[root]], comps)
  }
  if (!is.null(option$series)) {
    comps <- .vi_config_components(option$series)
    comps <- lapply(seq_along(comps), function(i) {
      node <- comps[[i]]
      if (!is.list(node)) return(node)
      if (is.list(node$label)) {
        before <- node$label$color
        graph <- is.character(node$type) && length(node$type) == 1L && identical(node$type, "graph")
        if (!.vi_native_color_set(native, "series", i, c("label", "color"))) {
          node$label$color <- text(before)
          if (graph && (is.null(node$label$color) || isTRUE(.vi_color_dark(node$label$color)))) node$label$color <- ink
        }
        # A light halo from the previous paper hides the name on a dark theme.
        white_border <- is.character(node$label$textBorderColor) && length(node$label$textBorderColor) == 1L && tolower(node$label$textBorderColor) %in% c("#ffffff", "#fff", "#f5f8fc")
        if (white_border && !.vi_native_color_set(native, "series", i, c("label", "textBorderColor")) && (graph || !identical(before, node$label$color))) {
          node$label$textBorderColor <- if (graph && is.character(option$backgroundColor) && length(option$backgroundColor) == 1L && !is.na(option$backgroundColor)) option$backgroundColor else "#0f172a"
        }
      }
      for (part in c("axisLabel", "title", "detail")) {
        if (is.list(node[[part]]) && !.vi_native_color_set(native, "series", i, c(part, "color"))) node[[part]]$color <- text(node[[part]]$color)
      }
      if (is.null(node$select) && is.character(node$type) && length(node$type) == 1L && node$type %in% c("bar", "line", "scatter", "graph") && !.vi_native_color_set(native, "series", i, c("select", "itemStyle", "borderColor"))) {
        node$select <- list(itemStyle = list(borderWidth = 2, borderColor = "#f8fafc"))
      }
      node
    })
    option$series <- put(option$series, comps)
  }
  if (!is.null(option$visualMap)) {
    comps <- .vi_config_components(option$visualMap)
    comps <- lapply(seq_along(comps), function(i) {
      node <- comps[[i]]
      if (is.list(node$textStyle) && !.vi_native_color_set(native, "visualMap", i, c("textStyle", "color"))) node$textStyle$color <- text(node$textStyle$color)
      node
    })
    option$visualMap <- put(option$visualMap, comps)
  }
  if (!is.null(option$graphic)) {
    comps <- .vi_config_components(option$graphic)
    comps <- lapply(seq_along(comps), function(i) {
      node <- comps[[i]]
      if (!is.list(node) || !is.list(node$style)) return(node)
      if (!identical(node$type, "text") && is.null(node$style$text)) return(node)
      if (!.vi_native_color_set(native, "graphic", i, c("style", "fill"))) node$style$fill <- text(node$style$fill)
      node
    })
    option$graphic <- put(option$graphic, comps)
  }
  if (is.list(option$calendar)) {
    for (part in c("dayLabel", "monthLabel", "yearLabel")) {
      if (is.list(option$calendar[[part]]) && !.vi_native_color_set(native, "calendar", 1L, c(part, "color"))) option$calendar[[part]]$color <- text(option$calendar[[part]]$color)
    }
  }
  if (!isTRUE(force) && is.null(native$media) && is.list(option$media)) {
    option$media <- lapply(option$media, function(entry) {
      if (is.list(entry$option)) entry$option <- .vi_lift_dark_text(entry$option, native = NULL, foreground = foreground, force = TRUE)
      entry
    })
  }
  option
}
