# High-level presentation adapter. The owner resolver performs all native merging,
# inheritance, array/null/clear handling and schema validation.
.vi_config_common <- function(config,provided,title,theme,palette,labels) {
  changes<-list()
  for(n in c("title","theme","palette"))if(n%in%provided)changes[n]<-list(get(n))
  if("labels"%in%provided)changes["labels"]<-list(if(inherits(labels,"vi_labels"))labels else vi_labels(show=labels))
  if(length(changes))config<-do.call(vi_config_update,c(list(config=config),changes))
  .vi_config_validate(config)
}
.vi_config_effective_theme <- function(config) {
  if(is.character(config$theme))return(vi_theme(config$theme,palette=config$palette,
    font_size=config$font_size,background=config$background,foreground=config$foreground))
  option<-list();axis<-list();series<-list()
  if(!is.null(config$palette))option$color<-config$palette
  if(!is.null(config$background)){option$backgroundColor<-config$background;option$tooltip$backgroundColor<-config$background}
  if(!is.null(config$foreground)) {
    fg<-config$foreground
    option$textStyle$color<-fg;option$title$textStyle$color<-fg
    option$legend$textStyle$color<-fg;option$tooltip$textStyle$color<-fg
    axis$axisLabel$color<-fg;axis$nameTextStyle$color<-fg;series$label$color<-fg
  }
  if(!is.null(config$font_size)) {
    size<-config$font_size
    option$textStyle$fontSize<-size;option$title$textStyle$fontSize<-size+5
    option$title$subtextStyle$fontSize<-max(10,size-1)
    option$legend$textStyle$fontSize<-size;option$tooltip$textStyle$fontSize<-size
    axis$axisLabel$fontSize<-size;axis$nameTextStyle$fontSize<-size;series$label$fontSize<-size
  }
  if(!length(option)&&!length(axis)&&!length(series))return(config$theme)
  vi_config_theme(option=option,extends=config$theme,axis=axis,series=series)
}
.vi_config_axis <- function(axis) {
  out<-list()
  if(!is.null(axis$label))out$name<-axis$label
  if(!is.null(axis$rotate))out$axisLabel<-list(rotate=axis$rotate)
  if(!is.null(axis$grid))out$splitLine<-list(show=axis$grid)
  for(n in c("min","max"))if(!is.null(axis[[n]]))out[[n]]<-axis[[n]]
  if(!is.null(axis$name_gap))out$nameGap<-axis$name_gap
  out
}
.vi_config_labels <- function(labels) {
  out<-list()
  for(n in c("show","position","color"))if(!is.null(labels[[n]]))out[[n]]<-labels[[n]]
  if(!is.null(labels$size))out$fontSize<-labels$size
  out
}
# Room for a wrapped provenance caption. A short caption stays near the floor.
.vi_caption_room <- function(subtext, size, floor) {
  if (!is.character(subtext) || length(subtext) != 1L || is.na(subtext) || !nzchar(subtext)) return(floor)
  if (!is.numeric(size) || length(size) != 1L || !is.finite(size)) size <- 13
  breaks <- length(strsplit(subtext, "\n", fixed = TRUE)[[1L]])
  per <- max(22L, as.integer(floor(320 / max(size, 11))))
  wraps <- max(breaks, as.integer(ceiling(nchar(subtext) / per)))
  max(floor, 24 + size + 8 + wraps * max(14, size - 1))
}
.vi_config_series <- function(style) {
  out<-list()
  if(!is.null(style$color)){out$itemStyle$color<-style$color;out$lineStyle$color<-style$color}
  if(!is.null(style$width))out$lineStyle$width<-style$width
  if(!is.null(style$dash))out$lineStyle$type<-style$dash
  if(!is.null(style$symbol))out$symbol<-style$symbol
  if(!is.null(style$symbol_size))out$symbolSize<-style$symbol_size
  if(!is.null(style$opacity))out$itemStyle$opacity<-style$opacity
  if(!is.null(style$labels))out$label<-.vi_config_labels(style$labels)
  out
}
.vi_config_auto_title <- function(specification) {
  if(identical(specification$kind,"family"))return(paste("Supplied",specification$family,"view"))
  y<-gsub("_"," ",specification$y,fixed=TRUE)
  if(!length(y))return("Supplied analytical view")
  text<-if(length(y)==1L)y else paste(paste(y[-length(y)],collapse=", "),y[[length(y)]],sep=" and ")
  paste0(toupper(substr(text,1,1)),substring(text,2)," by ",gsub("_"," ",specification$x,fixed=TRUE))
}
.vi_config_preparation_caption <- function(prepared) {
  text<-function(x)is.character(x)&&is.null(dim(x))&&length(x)==1L&&!is.na(x)&&nzchar(x)
  records<-prepared$metadata$transformations
  if(!is.list(records))return(NULL)
  lines<-lapply(records,function(record) {
    if(!is.list(record)||!identical(record$operation,"group_statistics")||
       !is.list(record$statistics)||!length(record$statistics)||is.null(names(record$statistics))||
       anyNA(names(record$statistics))||any(!nzchar(names(record$statistics)))||
       !is.character(record$groups)||anyNA(record$groups)||!text(record$missing))return(NULL)
    if(!all(vapply(record$statistics,function(z)is.list(z)&&text(z$column)&&text(z$method),logical(1))))return(NULL)
    statistics<-vapply(seq_along(record$statistics),function(i) {
      value<-record$statistics[[i]]
      paste0(names(record$statistics)[[i]]," = ",value$method,"(",value$column,")")
    },"")
    paste0("Recorded preparation: ",paste(statistics,collapse="; "),"; groups: ",
      if(length(record$groups))paste(record$groups,collapse=", ") else "all rows",
      "; missing: ",record$missing)
  })
  lines<-Filter(Negate(is.null),lines)
  if(length(lines))paste(unlist(lines,use.names=FALSE),collapse="\n") else NULL
}

.vi_config_resolve_chart <- function(chart, option_only=FALSE) {
  config<-.vi_config_validate(chart$specification$configuration)
  if(!is.null(chart$specification$presentation))
    .vi_parameter_error("presentation","contains two retained presentation systems","Use vi_configure() or vi_style() to replace the profile through its public API")
  theme<-.vi_config_effective_theme(config)
  core<-chart;core$specification$configuration<-NULL
  if(!is.null(core$specification$aesthetics)&&is.null(core$specification$aesthetics$color_scale)){
    colors<-if(!is.null(config$palette))config$palette else if(is.list(theme))theme$option$color else NULL
    if(!is.null(colors))core$specification$aesthetics$color_scale<-colors
  }
  before<-.vi_plot_option_base(core,palette=config$palette)
  before<-.vi_theme_value_option(core,before,config$palette)
  preparation<-.vi_config_preparation_caption(core$prepared)
  if(!is.null(preparation))before$title$subtext<-paste(before$title$subtext,preparation,sep="\n")
  base<-before
  # This font size is a constructor-generated caption default, not source data.
  # Leave its required text intact and let the owner theme/defaults supply type.
  if(is.list(base$title$subtextStyle)) {
    base$title$subtextStyle$fontSize<-NULL
    if(!length(base$title$subtextStyle))base$title$subtextStyle<-NULL
  }
  # Theme metrics from the basis merge. Scientific rows stay leaves, and this
  # scratch option is not the chart. The following resolve checks supplied fields.
  # Only these component families feed the preview's typography and color
  # decisions below. Keep the full base for the final validated merge.
  series <- .vi_config_components(base$series)
  # Only these families consult the preview's per-series paint below. Ordinary
  # Cartesian charts still merge and validate every series in the final option.
  needs_series_paint <- any(vapply(series, function(item)
    isTRUE(item$type %in% c("treemap","sunburst","gauge")), logical(1)))
  preview_keys <- c("title","textStyle","backgroundColor","color","visualMap")
  if (needs_series_paint) preview_keys <- c(preview_keys, "series")
  preview_base <- base[intersect(names(base), preview_keys)]
  preview <- .vi_basis_resolve(
    reusable = vi_config_reuse("admitted-preview", preview_base),
    theme = theme,
    allow_unknown = TRUE,
    validate = FALSE, option_only = TRUE
  )$option
  preview_series <- if (needs_series_paint) .vi_config_components(preview$series)
  if(!is.null(config$native$series)&&!inherits(config$native$series,'vi_replace')&&any(vapply(.vi_config_components(config$native$series),function(part)!is.null(part$id)||!is.null(part$name),logical(1))))config$native$series<-.vi_native_series_align(series,config$native$series)
  targets<-vapply(series,function(s)if(is.null(s$name))"" else s$name,"")
  config<-.vi_config_targets(config,unique(targets[nzchar(targets)]),validated=TRUE)
  title<-if(isTRUE(config$title)).vi_config_auto_title(core$specification) else if(is.null(config$title)||identical(config$title,FALSE))"" else config$title
  ordinary<-list(title=list(text=title))
  reading<-.vi_chart_reading(core)
  label_rows<-if(is.data.frame(core$prepared$data))nrow(core$prepared$data) else 0L
  native_axis_formatter<-function(key) {
    ax<-config$native[[key]]
    if(is.null(ax))return(FALSE)
    comps<-if(is.null(names(ax)))ax else list(ax)
    any(vapply(comps,function(a)is.list(a)&&!is.null(a$axisLabel$formatter),logical(1)))
  }
  wrap_categories<-.vi_needs_category_wrap(reading$categories)&&is.null(config$x_axis$rotate)&&!native_axis_formatter("xAxis")
  for(key in c("xAxis","yAxis"))if(length(base[[key]]))ordinary[[key]]<-lapply(seq_along(.vi_config_components(base[[key]])),function(i) {
    settings<-if(key=="xAxis")config$x_axis else if(i==1L)config$y_axis else if(i==2L)config$secondary_axis else vi_axis()
    prior<-.vi_config_components(base[[key]])[[i]]
    patch<-c(list(type=prior$type),.vi_config_axis(settings))
    # Value/time bars need view padding so edge glyphs are not clipped. This
    # family default stays below explicit native values, NULL and clear intent.
    if(key=="xAxis"&&patch$type%in%c("value","time")&&any(vapply(series,function(s)identical(s$type,"bar"),logical(1))))
      patch$boundaryGap<-list(.2,.2)
    # A small drawing allowance belongs only to visible bar labels. Row count
    # must not inflate the scientific axis domain; native min/max/gap still win.
    if(key=="yAxis"&&i==1L&&patch$type%in%c("value","time")&&
       any(vapply(series,function(s)identical(s$type,"bar"),logical(1)))&&
       (isTRUE(config$labels$show)||(is.null(config$labels$show)&&label_rows<=24L))&&
       is.null(settings$min)&&is.null(settings$max))
      patch$boundaryGap<-list(0,.08)
    if(key=="yAxis"&&is.null(settings$name_gap)&&is.character(config$theme))patch$nameGap<-64
    if(is.null(prior$axisLabel$formatter)&&is.null(patch$axisLabel$formatter)&&!native_axis_formatter(key)) {
      if(key=="yAxis"&&patch$type%in%c("value","time")) {
        pol<-reading$axes[[as.character(i-1L)]]
        if(is.null(pol))pol<-reading$default
        patch<-.vi_axis_reading(patch,pol)
      }
      if(key=="xAxis"&&patch$type%in%c("value","time"))patch<-.vi_axis_reading(patch,reading$x)
      if(key=="xAxis"&&identical(patch$type,"time")&&
         inherits(core$prepared$data[[core$specification$x]],"Date")) {
        patch$axisLabel$formatter<-.vi_calendar_date_formatter()
        patch$axisLabel$hideOverlap<-TRUE
        patch$axisLabel$lineHeight<-18
        if(is.null(settings$name_gap))patch$nameGap<-60
      }
      if(key=="xAxis"&&identical(patch$type,"category")&&wrap_categories) {
        label<-if(is.list(patch$axisLabel))patch$axisLabel else list()
        label$formatter<-.vi_category_wrap_formatter()
        label$overflow<-"break"
        label$lineHeight<-14
        patch$axisLabel<-label
      }

    }
    patch
  })
  position<-config$legend$position
  ordinary$legend<-list(show=if(position=="auto")length(unique(targets[nzchar(targets)]))>1L else position!="none")
  # Automatic top legends must not occupy multi-line scientific captions.
  # Explicit named/native placement and authored media remain authoritative.
  caption<-before$title$subtext
  if(is.character(config$native$title$subtext)&&length(config$native$title$subtext)==1L)caption<-config$native$title$subtext
  native_placement<-any(vapply(.vi_config_components(config$native$legend),function(z)
    is.list(z)&&any(c("top","bottom","left","right","orient")%in%names(z)),logical(1)))
  long_caption<-is.character(caption)&&length(caption)==1L&&!is.na(caption)&&
    (nchar(caption)>96L||grepl("\n",caption,fixed=TRUE))
  if(position=="auto"&&isTRUE(ordinary$legend$show)&&long_caption&&!native_placement&&is.null(config$native$media))position<-"bottom"
  if(position=="bottom"){
    ordinary$legend<-list(show=TRUE,orient="horizontal",top="auto",bottom=12,left="center",right="auto")
    # Leave room for tick labels, axis title and the legend. Native user grid
    # options still take precedence over this common presentation default.
    if(length(base$grid)){
      pads<-lapply(.vi_config_components(base$grid),function(g)list(bottom=if(is.numeric(g$bottom)&&length(g$bottom)==1L)max(g$bottom,88) else 88))
      ordinary$grid<-if(length(pads)==1L&&!is.null(names(base$grid)))pads[[1L]] else pads
    }
  }
  if(position=="top")ordinary$legend<-list(show=TRUE,orient="horizontal",bottom="auto",top=72,left="center",right="auto")
  if(position%in%c("left","right")){ordinary$legend<-list(show=TRUE,orient="vertical",top="middle",bottom="auto",left="auto",right="auto");ordinary$legend[[position]]<-12}
  if(!is.null(preparation)&&position%in%c("auto","top")&&isTRUE(ordinary$legend$show)) {
    t<-.vi_config_components(preview$title)[[1L]]
    if(is.numeric(t$top)&&length(t$top)==1L&&is.numeric(t$textStyle$fontSize)&&is.numeric(t$subtextStyle$fontSize)) {
      lines<-length(strsplit(before$title$subtext,"\n",fixed=TRUE)[[1L]])
      gap<-if(is.numeric(t$itemGap))t$itemGap else 8
      ordinary$legend$top<-t$top+t$textStyle$fontSize+gap+lines*t$subtextStyle$fontSize+12
      if(length(base$grid)) {
        g<-.vi_config_components(base$grid)[[1L]]
        if(is.numeric(g$top))ordinary$grid<-list(top=max(g$top,ordinary$legend$top+preview$textStyle$fontSize+20))
      }
    }
  }
  ordinary$tooltip<-list(show=config$tooltip$show)
  if(config$tooltip$trigger!="auto")ordinary$tooltip$trigger<-config$tooltip$trigger
  if(!is.null(config$tooltip$digits))ordinary$tooltip$valueFormatter<-.vi_columns_safe(.vi_js(sprintf("function(v){return typeof v==='number'&&isFinite(v)?v.toLocaleString(undefined,{maximumFractionDigits:%d}):v;}",config$tooltip$digits)))
  if(isTRUE(config$zoom)||identical(config$zoom,"x")) {
    if(!length(base$xAxis)).vi_parameter_error("zoom","requires a Cartesian chart","Use the specialized family's native interactions")
    ordinary$dataZoom<-vi_zoom_options()$dataZoom
    for(i in seq_along(ordinary$dataZoom)) {
      if(is.null(ordinary$dataZoom[[i]]$filterMode))ordinary$dataZoom[[i]]$filterMode<-"none"
      if(identical(config$zoom,"x"))ordinary$dataZoom[[i]]$viNavLiteral<-TRUE
    }
  } else if(.vi_zoom_off(config$zoom))ordinary$dataZoom<-vi_clear()
  shared<-list();native_shared<-list();overrides<-list()
  bg<-preview$backgroundColor;fg<-preview$textStyle$color;size<-preview$textStyle$fontSize
  sub <- before$title$subtext
  if (is.character(sub) && length(sub) == 1L && !is.na(sub) && nzchar(sub) && length(base$grid)) {
    room <- .vi_caption_room(sub, size, 64)
    g <- .vi_config_components(base$grid)[[1L]]
    current <- if (is.list(ordinary$grid) && is.numeric(ordinary$grid$top) && length(ordinary$grid$top) == 1L) ordinary$grid$top else if (is.numeric(g$top) && length(g$top) == 1L) g$top else 64
    if (is.numeric(room) && room > current && (is.null(ordinary$grid) || (is.list(ordinary$grid) && !is.null(names(ordinary$grid))))) {
      if (is.null(ordinary$grid)) ordinary$grid <- list()
      ordinary$grid$top <- room
    }
  }
  for(i in seq_along(series)) {
    item<-series[[i]];prior<-if (needs_series_paint) preview_series[[i]];patch<-list(type=item$type)
    if(!is.null(item$name))patch$name<-item$name
    # Explicit palette must reach native line/scatter paint, not just root color.
    # Component and native overrides still resolve above this family patch.
    if(!is.null(config$palette)&&length(config$palette)&&item$type%in%c("line","scatter")&&is.null(core$specification$aesthetics$color_by)) {
      color<-config$palette[[((i-1L)%%length(config$palette))+1L]]
      component<-if(length(core$specification$components)>=i)core$specification$components[[i]] else NULL
      if(is.null(component$options$itemStyle$color))patch$itemStyle$color<-color
      if(item$type=="line"&&is.null(component$options$lineStyle$color))patch$lineStyle$color<-color
    }
    patch$label<-.vi_config_labels(config$labels)
    if(item$type=="bar"&&is.null(config$labels$show)&&is.null(item$label$show))patch$label$show<-nrow(chart$prepared$data)<=24L&&all(vapply(series,function(s)identical(s$type,"bar"),logical(1)))
    if(item$type=="bar"&&is.null(config$labels$position)&&is.null(item$label$position))patch$label$position<-"outside"
    # Outside marks use a range-aware reading. Supplied values stay exact.
    explicit_read<-!is.null(item$label$formatter)||!is.null(config$native_series$label$formatter)||!is.null(item$encode$label)
    series_policy<-if(length(reading$series)==length(series))reading$series[[i]] else reading$default
    if(isTRUE(patch$label$show)&&!explicit_read&&item$type%in%c("bar","line","scatter")){
      patch$label$formatter<-.vi_reading_formatter(series_policy, item$encode$y)
      if(is.null(patch$label$minMargin))patch$label$minMargin<-4
      patch$labelLayout<-.vi_label_layout(label_rows)
    }
    if(identical(item$type,"bar")&&isTRUE(patch$label$show)&&is.null(config$labels$position)&&is.null(item$label$distance))patch$label$distance<-6
    if(isTRUE(patch$label$show)&&item$type%in%c("bar","line","scatter")&&
       is.null(item$label$textBorderWidth)&&is.null(config$native_series$label$textBorderWidth)){
      patch$label$textBorderWidth<-3
      patch$label$textBorderColor<-if(is.character(bg)&&length(bg)==1L&&!is.na(bg)&&nzchar(bg))bg else "#ffffff"
    }
    if(item$type%in%c("treemap","sunburst")) {
      if(is.null(prior$label$color))patch$label$color<-fg
      if(identical(item$type,"treemap")) {
        # Treemap gives the label its full tile dimensions. An opaque label
        # background therefore hides the supplied partition's palette fill.
        if(is.null(prior$label$textBorderColor))patch$label$textBorderColor<-bg
        if(is.null(prior$label$textBorderWidth))patch$label$textBorderWidth<-3
      } else {
        if(is.null(prior$label$backgroundColor))patch$label$backgroundColor<-bg
        if(is.null(prior$label$padding))patch$label$padding<-list(2,3)
        if(is.null(prior$label$borderRadius))patch$label$borderRadius<-3
        if(is.null(prior$label$textBorderWidth))patch$label$textBorderWidth<-0
      }
    }
    if(item$type%in%c("treemap","sunburst")&&is.null(prior$levels)) {
      roots<-if(is.list(item$data)) length(item$data) else 1L
      patch$levels<-if(item$type=="treemap") .vi_treemap_levels(preview$color, bg) else .vi_sunburst_levels(preview$color, bg, .vi_hierarchy_min_angle(item$data), roots)
    }
    if(item$type=="gauge") {
      for(n in c("title","detail"))if(is.null(prior[[n]]$color))patch[[n]]<-list(color=fg)
      if(is.null(prior$axisLabel$color))patch$axisLabel$color<-fg
      if(is.null(prior$axisLabel$fontSize))patch$axisLabel$fontSize<-size
      for(n in c("axisTick","splitLine"))if(is.null(prior[[n]]$lineStyle$color))patch[[n]]<-list(lineStyle=list(color=fg))
    }
    if(!length(patch$label))patch$label<-NULL
    shared[[i]]<-patch
    component<-if(length(chart$specification$composition$series)>=i)chart$specification$composition$series[[i]] else NULL
    explicit<-if(is.null(component$options))list() else component$options
    native_shared[[i]]<-.vi_object_merge(list(type=item$type),.vi_object_merge(config$native_series,explicit))
    style<-if(nzchar(targets[[i]]))config$series[[targets[[i]]]] else NULL
    if(!is.null(style)) {
      p<-.vi_config_series(style)
      if(length(p))overrides[[length(overrides)+1L]]<-vi_series_override(i-1L,p,by="index")
    }
  }
  axis_js<-FALSE
  for(key in c("xAxis","yAxis")) if(is.list(ordinary[[key]]))
    axis_js<-axis_js||any(vapply(.vi_config_components(ordinary[[key]]),function(a)inherits(a$axisLabel$formatter,"JS_EVAL"),logical(1)))
  label_js<-any(vapply(shared,function(p)inherits(p$label$formatter,"JS_EVAL")||inherits(p$labelLayout,"JS_EVAL"),logical(1)))
  if(is.null(config$tooltip$digits)&&(label_js||axis_js)&&is.null(config$native$tooltip$formatter)&&is.null(config$native$tooltip$valueFormatter)) {
    pols<-c(list(reading$default),reading$series,unname(reading$axes))
    digs<-vapply(pols,function(p)if(is.list(p)&&is.numeric(p$digits)&&length(p$digits)==1L)p$digits else 4,numeric(1))
    fuller<-as.integer(min(15,max(max(digs)+2,6)))
    ordinary$tooltip$valueFormatter<-.vi_columns_safe(.vi_js(paste0(
      "function(v){if(typeof v!=='number'||!isFinite(v))return v;if(v===0)return Object.is(v,-0)?'-0':'0';",
      "var digits=", fuller, ";var a=Math.abs(v);if(a<1e-3||a>=1e6)return v.toExponential(Math.max(0,digits-1));",
      "var t=v.toPrecision(digits);", .vi_reading_trim_js(), "return t;}/*viHover*/"
    )))
  }
  if(is.null(base$media)&&is.null(config$native$media)&&(length(base$grid)||length(base$grid3D))) {
    authored<-chart$specification[["design_base_native"]]
    if(is.null(authored))authored<-config$native
    native_text<-authored$title$textStyle
    title_wrap<-!(is.list(native_text)&&(!is.null(native_text$width)||!is.null(native_text$overflow)))
    caption_top<-if(is.list(ordinary$grid)&&is.numeric(ordinary$grid$top)&&length(ordinary$grid$top)==1L) ordinary$grid$top else NULL
    category_layout<-NULL
    x_parts<-if(length(ordinary$xAxis)).vi_config_components(ordinary$xAxis) else list()
    orientation<-chart$specification[["orientation"]]
    # A copied automatic wrap is not an authored formatter. An explicit
    # formatter or rotation still keeps the caller's category geometry.
    wrap_only<-function(key) {
      ax<-config$native[[key]]
      if(is.null(ax))return(FALSE)
      comps<-if(is.null(names(ax)))ax else list(ax)
      any(vapply(comps,function(a) is.list(a)&&!is.null(a$axisLabel$formatter)&&grepl("viWrap",paste(as.character(a$axisLabel$formatter),collapse=""),fixed=TRUE),logical(1)))
    }
    if(length(x_parts)&&identical(x_parts[[1L]]$type,"category")&&(is.null(orientation)||orientation%in%c("vertical","horizontal"))&&is.null(config$x_axis$rotate)&&(!native_axis_formatter("xAxis")||wrap_only("xAxis"))) {
      category_layout<-list(mid=.vi_category_axis(reading$categories,620),narrow=.vi_category_axis(reading$categories,300))
    }
    y_parts<-if(length(ordinary$yAxis)).vi_config_components(ordinary$yAxis) else list()
    vm_parts<-if(length(base$visualMap)).vi_config_components(base$visualMap) else list()
    ordinary$media<-.vi_responsive_media(caption_top=caption_top,title_wrap=title_wrap,native_grid=authored$grid,has_native="grid"%in%names(authored),category_layout=category_layout,axes=length(x_parts)>0L||length(y_parts)>0L,color_bar=length(vm_parts)==1L&&is.null(config$native$visualMap)&&!identical(vm_parts[[1L]]$orient,"horizontal"))
  }
  if(length(base$visualMap)&&any(vapply(series,function(s)s$type=="heatmap",logical(1)))) {
    vm<-.vi_config_components(preview$visualMap)[[1L]]
    ordinary$visualMap<-list()
    if(is.null(vm$textStyle$color))ordinary$visualMap$textStyle$color<-fg
    if(is.null(vm$textStyle$fontSize))ordinary$visualMap$textStyle$fontSize<-size
    if(is.null(vm$text)) {
      ends<-.vi_endpoint_text(vm$min,vm$max)
      ordinary$visualMap$text<-if(is.null(ends))c(format(vm$max,digits=17,trim=TRUE),format(vm$min,digits=17,trim=TRUE)) else ends
    }
    if(!is.null(config$palette)) {
      if(length(config$palette)<2L).vi_parameter_error("palette","heatmap color mapping requires at least two colors","Use a sequential/diverging palette, or native color options explicitly")
      ordinary$visualMap$inRange<-list(color=config$palette)
    }
    if(!length(ordinary$visualMap))ordinary$visualMap<-NULL
  }
  if(length(base$grid)) {
    modern<-list(containLabel=FALSE,outerBoundsMode="same",outerBoundsContain="all")
    old<-.vi_config_components(ordinary$grid)
    grids<-.vi_config_components(base$grid)
    patches<-lapply(seq_along(grids),function(i).vi_object_merge(if(length(old)>=i)old[[i]] else list(),modern))
    ordinary$grid<-if(length(patches)==1L&&!is.null(names(base$grid)))patches[[1L]] else patches
  }
  ordinary$series<-shared
  actual_native<-chart$specification[["design_base_native"]];if(is.null(actual_native))actual_native<-config$native
  quiet<-identical(config$native$tooltip$show,FALSE)&&identical(config$native$toolbox$show,FALSE)
  y_locked<-!is.null(config$y_axis$min)||!is.null(config$y_axis$max)||.vi_axis_limit_locked(actual_native$yAxis)||.vi_axis_limit_locked(before$yAxis)
  quick<-.vi_quickstart_defaults(before,nrow(chart$prepared$data),config$zoom,actual_native,config$legend$position%in%c("auto","bottom"),quiet,legend_bottom=identical(config$legend$position,"bottom"),paper=bg,table=if(is.data.frame(chart$prepared$data))chart$prepared$data else NULL,y_locked=y_locked)
  # Existing retained selection intent needs point targets before selection keys
  # are attached by the final compiler. Explicit series/native flags still win.
  if(length(chart$specification$selection$keys)&&!identical(chart$specification$selection$mode,"none"))
    for(i in seq_along(quick$series))if(identical(series[[i]]$type,"line")&&is.null(series[[i]]$areaStyle)&&is.null(series[[i]]$showSymbol)&&is.null(config$native_series$showSymbol))quick$series[[i]]$showSymbol<-TRUE
  # Names sit on the last supplied point when a few lines share one panel.
  # Native endpoint labels use the renderer's measured gutter; caller-authored
  # grid geometry remains authoritative.
  # Explicit endLabel and labels=FALSE win. A same-length native series list
  # can replace one name; a shorter list is a structural replacement.
  line_n<-sum(vapply(series,function(s)identical(s$type,"line")&&is.null(s$areaStyle),logical(1)))
  if(line_n>=2L&&line_n<=6L&&!isFALSE(config$labels$show)) {
    for(i in seq_along(quick$series))if(identical(series[[i]]$type,"line")&&is.null(series[[i]]$areaStyle)&&is.null(series[[i]]$endLabel)&&is.null(quick$series[[i]]$endLabel))
      {quick$series[[i]]$endLabel<-list(show=TRUE,formatter="{a}",distance=8);if(is.null(series[[i]]$labelLayout))quick$series[[i]]$labelLayout<-list(moveOverlap="shiftY",hideOverlap=FALSE)}
    if(is.null(actual_native$media)) {
      hide<-lapply(quick$series,function(s)list(endLabel=list(show=TRUE),labelLayout=list(moveOverlap="shiftY",hideOverlap=FALSE)))
      hit<-FALSE
      if(length(ordinary$media))for(i in seq_along(ordinary$media))if(identical(ordinary$media[[i]]$query$maxWidth,420)) {
        ordinary$media[[i]]$option$series<-hide
        hit<-TRUE
      }
      if(!hit)quick$media<-c(quick$media,list(list(query=list(maxWidth=420),option=list(series=hide))))
    }
  }
  pure_scatter<-length(series)&&all(vapply(series,function(s)identical(s$type,"scatter"),logical(1)))
  if(pure_scatter&&!isTRUE(config$labels$show)&&is.null(actual_native$media)&&any(vapply(series,function(s)!is.null(s$encode$label),logical(1)))&&nrow(chart$prepared$data)>8L) {
   hide<-lapply(series,function(s)if(!is.null(s$encode$label))list(label=list(show=FALSE)) else list())
   hit<-FALSE
   if(length(ordinary$media))for(i in seq_along(ordinary$media))if(identical(ordinary$media[[i]]$query$maxWidth,420)&&is.null(ordinary$media[[i]]$option$series)) {
    ordinary$media[[i]]$option$series<-hide;hit<-TRUE
   }
   if(!hit)quick$media<-c(quick$media,list(list(query=list(maxWidth=420),option=list(series=hide))))
  }
  # Media entries are independent query rules, not positional components.
  # Merge presentation normally, then append navigation rules after responsive
  # layout rules so their explicit active/inactive choices remain reversible.
  has_quick_media <- length(quick$media) > 0L
  if (has_quick_media) {
    media <- c(ordinary$media,quick$media)
    # These generated rules are concatenated below. Preserve the position
    # of each media key without merging query trees that would be discarded.
    quick$media <- list()
    if (!is.null(ordinary$media)) ordinary$media <- list()
  }
  ordinary<-.vi_presentation_merge(quick,ordinary)
  # A named bottom legend still shares space with automatic native navigation.
  # Explicit native placement resolves above this generated reservation.
  if(position=="bottom"&&!is.null(quick$legend))ordinary$legend<-.vi_presentation_merge(ordinary$legend,quick$legend)
  if(has_quick_media)ordinary$media<-media
  # Presentation merge consumes vi_clear() by deleting the key. The admitted
  # chart is underneath this family, so a zoom refusal has to stay a clear here
  # or the previous navigator is inherited. Explicit native dataZoom still wins.
  if(.vi_zoom_off(config$zoom)) {
    ordinary$dataZoom<-vi_clear()
    if(length(ordinary$media)) for(i in seq_along(ordinary$media)) if(is.list(ordinary$media[[i]]$option)) ordinary$media[[i]]$option$dataZoom<-NULL
    if(is.null(config$native$media)&&length(base$media)) for(i in seq_along(base$media)) if(is.list(base$media[[i]]$option)) base$media[[i]]$option$dataZoom<-NULL
  }
  family<-vi_config_family(option=ordinary)
  if(length(native_shared))family<-vi_config_family(option=list(series=native_shared),extends=family)
  # A retained native presentation patch does not replace the admitted series
  # collection. The basis resolver deliberately treats component arrays as whole
  # arrays; supply type-only positional patches for untouched retained series here.
  # Explicit replacement/clear and structural edits still reach the same guard.
  user_native<-config$native
  own_parts<-user_native$series
  if(is.list(own_parts)&&length(own_parts)&&!inherits(own_parts,c("vi_replace","vi_clear","vi_null"))) {
    parts<-.vi_config_components(own_parts)
    if(length(parts)<length(series)) {
      parts<-c(parts,lapply(series[seq.int(length(parts)+1L,length(series))],function(s)list(type=s$type)))
      user_native$series<-parts
    }
  }
  resolved<-.vi_basis_resolve(user=user_native,family=family,reusable=vi_config_reuse("admitted-chart",base),
    theme=theme,series=if(length(overrides))overrides else NULL,allow_unknown=TRUE,validate=TRUE,option_only=option_only)
  # Native label layout moves ink only; node values and supplied positions stay
  # byte-for-byte unchanged. Authored label positions/layouts remain authoritative.
  own_series<-.vi_config_components(config$native$series)
  resolved_series<-.vi_config_components(resolved$option$series)
  for(i in seq_along(resolved_series)) {
    own<-if(length(own_series)>=i)own_series[[i]] else list()
    s<-resolved_series[[i]]
    if(identical(s$type,"graph")&&identical(s$layout,"none")&&is.null(own$label$position)&&is.null(own$labelLayout)&&is.list(s$data)) {
      xs<-vapply(s$data,function(node)if(is.numeric(node$x)&&length(node$x)==1L)node$x else NA_real_,0)
      if(length(xs)>1L&&!anyNA(xs)&&diff(range(xs))>0) {
        ids<-which(max(xs)-xs<=diff(range(xs))*.08)-1L
        resolved_series[[i]]$labelLayout<-.vi_columns_safe(.vi_js(paste0(
          'function(p){return [',paste(ids,collapse=','),'].indexOf(p.dataIndex)>=0?{x:p.rect.x-8,align:"right",hideOverlap:true}:{hideOverlap:true};}/*viInwardLabel*/')))
      }
    }
  }
  resolved$option$series<-if(is.null(names(resolved$option$series)))resolved_series else resolved_series[[1L]]
  # Query arrays have whole-rule identity: never zip an authored/generated
  # query onto an unrelated responsive rule during component resolution.
  authored_media<-config$native$media
  if(is.list(authored_media)&&!inherits(authored_media,c("vi_clear","vi_replace","vi_null")))resolved$option$media<-authored_media
  else if(is.null(authored_media)&&has_quick_media)resolved$option$media<-ordinary$media
  resolved$option<-.vi_nav_paint_option(resolved$option,.vi_nav_tone(resolved$option))
  resolved$option<-.vi_nav_overlay_zoom(resolved$option,config$native)
  # Plain Cartesian headers are measured by the shared native lifecycle at
  # the actual host width. Character-count estimates previously left a 68px
  # plot below a two-line caption on desktop. Custom/rich layouts stay authored.
  title<-resolved$option$title
  measured_header<-length(base$grid)&&length(base$xAxis)&&length(base$yAxis)&&
    is.null(actual_native$grid$top)&&is.null(actual_native$media)&&
    is.null(actual_native$title$textStyle$rich)&&is.null(actual_native$title$subtextStyle$rich)&&
    is.null(actual_native$title$textStyle$width)&&is.null(actual_native$title$subtextStyle$width)
  if(measured_header&&is.list(resolved$option$grid)&&!is.null(names(resolved$option$grid))) {
    resolved$option$grid$top<-100
    if(is.null(actual_native$toolbox$top)&&is.list(resolved$option$toolbox))resolved$option$toolbox$top<-74
  }
  replaced<-if(is.list(config$native))names(Filter(function(v)inherits(v,"vi_replace"),config$native)) else character()
  .vi_config_mapping_check(before,resolved$option,visual_domains=!is.null(chart$specification$aesthetics),visual_mapping="visualMap"%in%names(config$native),replace_merge=replaced,allow_scale=.pe_explicit_axis_type(config$native))
  resolved
}
# Position-dependent fingerprint of the inputs that determine a derived option.
# The derived option itself is not an input. design_recipe is a refresh handle.
# A cache revision must remain sensitive to repeated changes in separate fields.
# XOR folding cancels equal edits in duplicated native intent and can return a
# stale option. digest is the existing package dependency used for source hashes;
# its native SHA-256 also avoids interpreted per-word allocation on every read.
.vi_cfg_fingerprint <- function(x) {
  digest::digest(x, algo="sha256", serialize=TRUE, serializeVersion=2)
}

.vi_option_stamp <- function(x) {
  spec <- x$specification
  if (is.list(spec)) {
    spec$design_recipe <- NULL
    # NULL and the explicit vertical default both leave native axes untouched.
    # Bars records that default after design compilation; it is not an edit.
    if(identical(spec$orientation,"vertical"))spec$orientation<-NULL
    # Event handlers are published independently in widget controls. They do
    # not change the resolved native option; admission still runs at publication.
    if (is.list(spec$controls)) spec$controls$on <- NULL
  }
  .vi_cfg_fingerprint(list(prepared = x$prepared, specification = spec))
}

# A returned option must not share list spines with the stored option.
# Tuple rows are copied one level so a cell replacement cannot poison the cache.
# Atomic cells stay copy-on-write.
.vi_resolution_copy <- function(x) {
  # Ordinary option lists need a deep copy. Only the general path also
  # repairs nested data.table allocations and class-specific list layouts.
  plain <- .Call(C_pe_copy_plain_option, x)
  if (is.null(plain)) data.table::copy(x) else plain
}

.vi_root_header_media <- function(option,authored) {
  if("dataZoom"%in%names(authored)&&is.list(option$grid)&&isTRUE(option$grid$viCategoryAuto))option$grid$viCategoryAuto<-FALSE
  if(is.list(authored$grid)&&any(c("top","bottom","left","right","width","height")%in%names(authored$grid))&&is.list(option$grid)&&!is.null(names(option$grid)))option$grid$viLayoutOwned<-TRUE
  # Root authoring outranks generated responsive defaults. Keep that intent at
  # the root instead of copying it into generated queries (which otherwise
  # masquerade as caller-authored header layouts in the native fit lifecycle).
  # An explicit media array remains the caller's complete query authority.
  if(!is.list(authored)||'media'%in%names(authored)||!length(option$media))return(option)
  drop<-function(value,own) {
    if(!is.list(value)||is.null(names(value))||!is.list(own)||is.null(names(own)))return(value)
    for(key in intersect(names(value),names(own))) {
      if(is.list(value[[key]])&&!is.null(names(value[[key]]))&&is.list(own[[key]])&&!is.null(names(own[[key]]))) {
        nested<-drop(value[[key]],own[[key]])
        if(length(nested))value[key]<-list(nested)else value[key]<-NULL
      }else value[key]<-NULL
    }
    value
  }
  option$media<-lapply(option$media,function(branch) {
    for(key in intersect(c('title','legend'),names(authored)))if(is.list(branch$option[[key]])) {
      part<-drop(branch$option[[key]],authored[[key]])
      if(length(part))branch$option[key]<-list(part)else branch$option[key]<-NULL
    }
    branch
  })
  option
}

.vi_plot_option_compute <- function(x) {
  out <- if (is.null(x$specification$configuration)) .vi_plot_option_base(x) else .vi_config_resolve_chart(x,option_only=TRUE)$option
  out <- .vi_grouped_layer_overrides(out,x)
  out <- .vi_orient_option(out, x$specification[["orientation"]], if (is.null(x$specification$orientation_native)) list() else x$specification$orientation_native)
  out <- .vi_nav_apply_window(out, x$specification$navigation)
  out <- .vi_nav_strip(out)
  config <- x$specification$configuration
  # Curated compilation stores generated grid/media values in config$native.
  # Only the existing authored base may lock navigator room; treating generated
  # defaults as caller intent prevented the resolved legend/name reservation.
  authored_native <- if (is.list(config)) config$native else NULL
  if (is.list(x$specification$design_base_native)) authored_native <- x$specification$design_base_native
  out <- .vi_nav_room(out, authored_native)
  out <- .vi_nav_ensure_restore(out)
  out <- .vi_lift_dark_text(out, native = if (is.list(config)) config$native else NULL, foreground = if (is.list(config)) config$foreground else NULL)
  # Serialized time instants use UTC. Native useUTC=FALSE remains explicit intent.
  if(is.null(out$useUTC)&&any(vapply(.vi_config_components(out$xAxis),function(a)identical(a$type,"time"),logical(1))))out$useUTC<-TRUE
  out <- .vi_root_header_media(out,authored_native)
  out <- .vi_relation_present(.vi_sunburst_present(out))
  # Theme and navigator resolution can restore the hidden line-symbol default.
  # An explicit label still needs its anchor after that resolution.
  .pe_anchor_line_labels(out, if (is.list(authored_native)) authored_native else list())
}

# Attach the option just derived from this chart. Call only after the
# specification and prepared data that produced `option` are final.
# A returned chart must own its data table. The derived option stays shared
# until vi_plot_option copies it; callers do not receive that stored list.
.vi_design_cache_copy <- function(chart) {
  prepared <- chart$prepared
  if (is.list(prepared) && data.table::is.data.table(prepared$data)) {
    prepared$data <- data.table::copy(prepared$data)
  }
  spec <- chart$specification[seq_along(chart$specification)]
  names(spec) <- names(chart$specification)
  resolution <- NULL
  if (is.list(chart$resolution)) {
    resolution <- list(revision = chart$resolution$revision, option = chart$resolution$option)
  }
  extra <- setdiff(names(chart), c("prepared", "specification", "resolution"))
  out <- c(
    list(prepared = prepared, specification = spec, resolution = resolution),
    if (length(extra)) chart[extra]
  )
  class(out) <- class(chart)
  out
}

# A native chart has no prepared table. Copy the option spine so a caller
# edit cannot change the chart kept for the next repeated construction.
.vi_public_chart_copy <- function(chart) {
  if (inherits(chart, "vi_visualization")) return(.vi_design_cache_copy(chart))
  out <- chart[seq_along(chart)]
  names(out) <- names(chart)
  if (is.list(out$option)) out$option <- .vi_resolution_copy(out$option)
  class(out) <- class(chart)
  out
}

# Eight recent public constructions. A repeated chart is copied out of the
# slot. A different chart keeps its own slot, so moving among a few charts
# does not rebuild the one just left. Custom registries do not use it.
.vi_design_cache_limit <- 8L

.vi_design_cache_find <- function(key) {
  if (is.null(key) || isTRUE(.vi_cfg_env$force_resolve)) return(NULL)
  slots <- .vi_cfg_env$design_slots
  if (!is.list(slots)) return(NULL)
  for (i in seq_along(slots)) {
    hit <- slots[[i]]
    if (is.list(hit) && identical(hit$key, key) && inherits(hit$chart, c("vi_visualization", "vi_chart"))) {
      if (i != 1L) .vi_cfg_env$design_slots <- c(list(hit), slots[-i])
      return(hit)
    }
  }
  NULL
}

.vi_design_cache_get <- function(key) {
  slot <- .vi_design_cache_find(key)
  if (!is.null(slot)) .vi_public_chart_copy(slot$chart)
}

.vi_design_cache_put <- function(key, chart) {
  if (is.null(key) || isTRUE(.vi_cfg_env$force_resolve) || !inherits(chart, c("vi_visualization", "vi_chart"))) return(chart)
  slots <- .vi_cfg_env$design_slots
  if (!is.list(slots)) slots <- list()
  slots <- Filter(function(hit) is.list(hit) && !identical(hit$key, key), slots)
  slots <- c(list(list(key = key, chart = chart)), slots)
  if (length(slots) > .vi_design_cache_limit) slots <- slots[seq_len(.vi_design_cache_limit)]
  .vi_cfg_env$design_slots <- slots
  .vi_cfg_env$design_slot <- slots[[1L]]
  .vi_public_chart_copy(chart)
}

# Named Cartesian constructors finish themselves, so the key is the call
# rather than the pre-design chart. The caller stores that key and passes
# the finished chart back through .vi_design_cache_put.
.vi_public_recall <- function(family) {
  empty <- list(key = NULL, chart = NULL)
  if (isTRUE(.vi_cfg_env$force_resolve)) return(empty)
  frame <- parent.frame()
  if (!is.null(frame$registry)) return(empty)
  caller <- sys.function(-1L)
  supplied <- sort(names(match.call(definition = caller, call = sys.call(-1L))))
  args <- mget(names(formals(caller)), envir = frame)
  key <- tryCatch(.vi_cfg_fingerprint(list(family=family,supplied=supplied,args=args)),error=function(e)NULL)
  if(is.null(key))return(empty)
  # Keep the existing eight owned entries. A template key contains call intent,
  # never observations; the existing reading guard determines safe reuse.
  template <- if(family%in%c("Bars","Lines","Areas","Points"))
    .vi_cfg_fingerprint(list(family=family,supplied=setdiff(supplied,c("dt","data","title")),args=args[setdiff(names(args),c("dt","data","title"))])) else NULL
  if(!is.null(template))attr(key,"vi_template")<-template
  hit <- .vi_design_cache_get(key)
  if(!is.null(hit))return(list(key=key,chart=hit))
  data <- if(is.null(args$data))args$dt else if(is.null(args$dt))args$data else NULL
  if(is.null(template)||!is.data.frame(data)||inherits(data,"vi_prepared_data"))return(list(key=key,chart=NULL))
  slots <- .vi_cfg_env$design_slots
  if(!is.list(slots))return(list(key=key,chart=NULL))
  for(slot in slots) {
    prior <- slot$chart
    if(!identical(attr(slot$key,"vi_template"),template)||!inherits(prior,"vi_visualization")||
       !is.null(prior$specification$theme_value)||!is.null(prior$specification$configuration$native$title[["text"]]))next
    before <- .vi_update_presentation_key(prior)
    if(is.null(before))next
    candidate <- .vi_design_cache_copy(prior)
    candidate$prepared <- .vi_chart_input(data,prior$specification$x,prior$specification$y,metadata=args$metadata)
    after <- .vi_update_presentation_key(candidate)
    if(is.null(after)||!identical(before,after))next
    # Numeric observations are transported separately by the existing compiler.
    # Reuse only an encode-based option with no inline data or owned dataset.
    option <- vi_plot_option(prior)
    series <- .vi_config_components(option$series)
    if(!is.null(option$dataset)||!length(series)||!all(vapply(series,function(s)is.null(s$data)&&!is.null(s$encode),logical(1))))next
    candidate <- .vi_resolution_store(candidate,option=option)
    if(!identical(args$title,prior$specification$configuration$title))
      candidate <- vi_customize(candidate,title=args$title)
    return(list(key=key,chart=.vi_design_cache_put(key,candidate)))
  }
  list(key=key,chart=NULL)
}

# Validate the named branches of an already-resolved option. Series rows are
# included only when `series` is one of the branches.
.vi_validate_partial <- function(option, keys) {
  keep <- intersect(keys, names(option))
  if (!length(keep)) return(invisible(TRUE))
  findings <- vi_config_diagnose(option[keep], allow_unknown = TRUE)
  bad <- findings[nzchar(findings$reason), , drop = FALSE]
  if (nrow(bad)) .vi_cfg_stop("CONFIG_INVALID", paste(bad$path[[1L]], bad$reason[[1L]]))
  invisible(TRUE)
}

.vi_publication_option <- function(chart, revision) {
  cache <- .vi_cfg_env$publication_cache
  if (is.null(cache) || is.null(revision) || isTRUE(.vi_cfg_env$force_resolve))
    return(.vi_plot_option_compute(chart))
  if (is.null(cache$options)) {
    cache$options <- new.env(hash=TRUE, parent=emptyenv())
    cache$option_bytes <- 0
  }
  saved <- cache$options[[revision]]
  if (!is.null(saved)) return(.vi_resolution_copy(saved))
  option <- .vi_plot_option_compute(chart)
  bytes <- as.numeric(utils::object.size(option))
  if (cache$option_bytes + bytes <= 2*1024^2) {
    cache$options[[revision]] <- .vi_resolution_copy(option)
    cache$option_bytes <- cache$option_bytes + bytes
  }
  option
}

.vi_resolution_store <- function(chart, option = NULL) {
  if (!inherits(chart, "vi_visualization")) return(chart)
  if (isTRUE(.vi_cfg_env$force_resolve)) option <- NULL
  revision <- .vi_option_stamp(chart)
  hit <- chart$resolution
  if (is.null(option) && is.list(hit) && identical(hit$revision, revision)) return(chart)
  if (is.null(option)) {
    slot <- .vi_cfg_env$option_slot
    if (is.list(slot) && identical(slot$revision, revision)) {
      chart$resolution <- list(revision = revision, option = slot$option)
      return(chart)
    }
    option <- .vi_publication_option(chart, revision)
  }
  .vi_cfg_env$option_slot <- list(revision = revision, option = option)
  chart$resolution <- list(revision = revision, option = option)
  chart
}

.vi_configure_assign <- function(chart, config) {
  out <- chart
  out$prepared <- .vi_chart_snapshot(chart$prepared)
  out$specification$configuration <- config
  out$specification$presentation <- NULL
  out$resolution <- NULL
  out
}

#' Inspect freshly validated native options for a retained chart
#' @param x A vi_visualization, including one created by vi_create()/vi_configure().
#' @return A native option list. Scientific metadata stay on x$prepared.
#'   A stored resolution is reused only when its revision still matches the
#'   prepared data and authored specification. The copy does not share list spines
#'   with that stored option.
vi_plot_option <- function(x) .vi_chart_try({
  if (!inherits(x, "vi_visualization")) stop("Requires vi_visualization.", call. = FALSE)
  # An unconfigured chart has no stored resolution. Skip the fingerprint.
  configured <- !is.null(x$specification$configuration)
  revision <- if (configured) .vi_option_stamp(x) else NULL
  if (configured) {
    hit <- x$resolution
    if (is.list(hit) && identical(hit$revision, revision)) return(.vi_resolution_copy(hit$option))
    slot <- .vi_cfg_env$option_slot
    if (is.list(slot) && identical(slot$revision, revision)) return(.vi_resolution_copy(slot$option))
  }
  out <- .vi_publication_option(x, revision)
  if (configured) .vi_cfg_env$option_slot <- list(revision = revision, option = out)
  out
})
#' Apply or update reusable configuration on any retained chart
#'
#' With config omitted, reuses the chart's current configuration (or adopts its
#' legacy theme/style). An explicit config replaces the presentation profile.
#' Common arguments override that profile by argument presence, including NULL.
#' Data, units, scientific metadata, references and renderer controls are retained.
#' @param chart A high-level retained vi_visualization from any chart family.
#' @param config Optional vi_config() profile; NULL adopts current settings.
#' @param title TRUE generates a descriptive title, NULL/FALSE hides its main text,
#'   or one string supplies a title. Source/currentness remain visible.
#' @param theme,palette Common replacements; NULL means inherit/default.
#' @param labels Logical visibility, NULL for family default, or vi_labels().
#' @return A retained vi_visualization, freshly validated before inspection/save.
vi_configure <- function(chart,config=NULL,title=TRUE,theme=NULL,palette=NULL,labels=NULL) {
  provided<-names(match.call())
  .vi_chart_try({
  if(!inherits(chart,"vi_visualization")) .vi_parameter_error("chart","requires a retained high-level chart","Use vi_create() or an existing specialized constructor")
  if(is.null(config)) {
    config<-chart$specification$configuration
    if(is.null(config)) {
      p<-chart$specification$presentation
      config<-if(is.null(p))vi_config(title=chart$specification$title) else
        vi_config(title=chart$specification$title,theme=p$theme,native_series=p$series,native=p$options)
    }
  }
  config<-.vi_config_common(config,provided,title,theme,palette,labels)
  .vi_resolution_store(.vi_configure_assign(chart, config))
  })
}
#' Inspect the applied configuration's native diagnostics
#' @param chart A retained chart with vi_config() configuration.
#' @return The owner vi_config_report, freshly resolved. Unknown native keys are
#'   retained and reported; this report is not scientific metadata or authority.
vi_configuration_report <- function(chart) {
  if(!inherits(chart,"vi_visualization")||is.null(chart$specification$configuration))
    .vi_parameter_error("chart","has no typed configuration","Adopt one with vi_configure(chart)")
  .vi_config_resolve_chart(chart)$report
}
