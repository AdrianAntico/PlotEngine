.vi_display_grid <- function(padding,legend_bottom=FALSE) {
 if(!is.numeric(padding)||!length(padding)%in%c(1L,4L)||anyNA(padding)||any(!is.finite(padding))||any(padding<0))stop("INVALID_CHART_SPEC: padding requires one or four nonnegative finite numbers",call.=FALSE)
 p<-rep(padding,length.out=4L)
 list(left=p[[4L]]+40,right=p[[2L]],top=p[[1L]]+20,bottom=p[[3L]]+if(legend_bottom)40 else 0,containLabel=FALSE,outerBoundsMode="same",outerBoundsContain="all")
}
.vi_description_option <- function(description) {
  .vi_parameter_text(description,"description")
  list(aria=list(enabled=TRUE,label=list(enabled=TRUE,description=if(is.null(description))vi_null() else description)))
}
#' Customize ordinary chart presentation without nested option lists
#'
#' Only supplied arguments change. Existing native settings, callbacks and
#' mappings remain; advanced native patches stay available explicitly.
#' @param chart A retained VI chart.
#' @param series One exact rendered series name or stable id; ambiguity refuses VI_SERIES.
#' @param line_type solid, dashed or dotted for the targeted line.
#' @param fill_opacity Area fill alpha from zero to one; optionally target one series.
#' @param area_gradient Logical native vertical fade for existing area series; explicit native paint remains available.
#' @param title,theme,palette Common display settings.
#' @param x_label,y_label,secondary_label Axis titles.
#' @param x_rotate Optional x tick-label rotation.
#' @param x_min,x_max,y_min,y_max Optional explicit display bounds.
#' @param legend auto, top, bottom, left, right or none.
#' @param zoom NULL adapts, TRUE or "x" requests horizontal navigation, "y" vertical,
#'   "both" or c("x","y") both directions, FALSE or "none" removes it.
#' @param labels Logical display switch or vi_labels().
#' @param font_size,background,foreground Base typography and colors.
#' @param tooltip_digits Optional displayed decimal precision (does not round supplied values).
#' @param tooltip_formatter Explicit JavaScript formatter; NULL removes a prior native formatter.
#' @param color_by,size_by,label_by,tooltip_fields Supplied column mappings; explicit NULL removes one.
#' @param color_limits,size_limits,size_range,color_scale Native display scale settings.
#' @param description Caller-authored accessible chart description. NULL restores native generation; this is not a full accessibility audit.
#' @param native Optional advanced native root override, merged with existing native intent.
#' @return A new retained chart. This alone does not update a live browser.
#' @param padding Display margins in pixels: one value or top, right, bottom, left.
#' @param font_family Display font family.
#' @param on_click,on_hover JavaScript event handlers; explicit NULL removes the named handler.
#' @param x_formatter,y_formatter,z_formatter Axis label template or JavaScript; NULL clears it.
#' @param z_label,z_min,z_max 3D vertical axis display title and bounds.
#' @param label_overlap Hide overlapping native labels where supported.
#' @param symbol_size Finite nonnegative marker size for existing Cartesian line/scatter series.
#' @param show_symbol Logical marker visibility for existing Cartesian line series.
#' @param line_width Finite nonnegative stroke width for existing Cartesian line series.
#' @param label_width Maximum mark label width in pixels; supplied labels stay intact.
vi_customize <- function(chart,title=NULL,theme=NULL,palette=NULL,x_label=NULL,y_label=NULL,
 secondary_label=NULL,x_rotate=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,
 legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,
 tooltip_digits=NULL,tooltip_formatter=NULL,native=NULL,color_by=NULL,size_by=NULL,label_by=NULL,tooltip_fields=NULL,
 color_limits=NULL,size_limits=NULL,size_range=NULL,color_scale=NULL,description=NULL,padding=NULL,font_family=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,z_formatter=NULL,z_label=NULL,z_min=NULL,z_max=NULL,label_overlap=NULL,label_width=NULL,symbol_size=NULL,show_symbol=NULL,line_width=NULL,series=NULL,line_type=NULL,fill_opacity=NULL,area_gradient=NULL) {
 if(inherits(chart,"vi_board")) {
  settings<-as.list(match.call(expand.dots=FALSE))[-1L];settings$chart<-NULL
  values<-lapply(settings,eval,envir=parent.frame())
  out<-chart
  for(i in seq_along(chart$panels))out<-do.call(vi_edit_view,c(list(display=out,view=if(is.null(chart$layout_options))list(i) else chart$layout_options$ids[i]),values))
  return(out)
 }

  provided<-names(match.call())
  if(inherits(chart,"vi_proxy")) {
    fields<-intersect(provided,setdiff(names(formals(vi_customize)),"chart"))
    return(do.call(vi_update,c(list(proxy=chart),mget(fields,envir=environment(),inherits=FALSE))))
  }
  if(inherits(chart,c("plotengine","vi_board","vi_tabs","vi_sections","vi_chart_layout"))) {
    fields<-intersect(provided,setdiff(names(formals(vi_customize)),"chart"))
    values<-mget(fields,envir=environment(),inherits=FALSE)
    fn<-function(x)do.call(vi_customize,c(list(chart=x),values))
    if(inherits(chart,"plotengine"))return(.vi_widget_transform(chart,fn))
    if(inherits(chart,"vi_chart_layout")){chart$plots<-lapply(chart$plots,fn);return(chart)}
    if(inherits(chart,"vi_tabs")){chart$widgets<-lapply(chart$widgets,function(w)do.call(vi_customize,c(list(chart=w),values)));return(chart)}
    return(.vi_display_map(chart,function(w)do.call(vi_customize,c(list(chart=w),values))))
  }
  if(inherits(chart,"vi_visualization")&&identical(chart$specification[["orientation"]],"horizontal")) {
    supplied<-intersect(provided,setdiff(names(formals(vi_customize)),"chart"))
    args<-mget(supplied,envir=environment(),inherits=FALSE)
    chart$specification$orientation<-NULL
    if("native"%in%supplied){chart$specification$orientation_native<-.vi_object_merge(if(is.null(chart$specification$orientation_native))list() else chart$specification$orientation_native,native);args$native<-NULL}
    swap<-c(x_formatter="y_formatter",y_formatter="x_formatter",x_label="y_label",y_label="x_label",x_min="y_min",y_min="x_min",x_max="y_max",y_max="x_max")
    at<-match(names(args),names(swap));names(args)[!is.na(at)]<-unname(swap[at[!is.na(at)]])
    out<-do.call(vi_customize,c(list(chart=chart),args));out$specification$orientation<-"horizontal";return(.vi_resolution_store(out))
  }
  if(!inherits(chart,c("vi_visualization","vi_chart")))stop("VI_CUSTOMIZE: use a retained VI chart, widget or display",call.=FALSE)
  if("theme"%in%provided) {
    resolved<-.vi_public_theme(theme)
    if(!is.null(resolved$design)) {chart<-vi_design_apply(chart,resolved$design,resolved$registry);provided<-setdiff(provided,"theme")}
  }
  if(any(c("fill_opacity","area_gradient")%in%provided)) {
    .vi_parameter_number(fill_opacity,"fill_opacity",0,1)
    if("area_gradient"%in%provided).vi_parameter_flag(area_gradient,"area_gradient")
    option<-if(inherits(chart,"vi_visualization"))vi_plot_option(chart) else chart$option
    hits<-which(vapply(option$series,function(s)identical(s$type,"line")&&!is.null(s$areaStyle),logical(1)))
    if("series"%in%provided){target<-which(vapply(option$series,function(s)identical(s$id,series),logical(1)));if(!length(target))target<-which(vapply(option$series,function(s)identical(s$name,series),logical(1)));if(length(target)!=1L)stop("VI_SERIES: missing or ambiguous target",call.=FALSE);hits<-intersect(hits,target)}
    if(!length(hits))stop("VI_STYLE: fill settings require an existing area series",call.=FALSE)
    patches<-lapply(seq_along(option$series),function(i){s<-option$series[[i]];p<-Filter(Negate(is.null),list(id=s$id,name=s$name,type=s$type));if(i%in%hits){a<-list();if("fill_opacity"%in%provided)a$opacity<-fill_opacity;if("area_gradient"%in%provided){color<-s$lineStyle$color;if(is.null(color))color<-s$itemStyle$color;if(is.null(color))color<-option$color[[(i-1)%%length(option$color)+1L]];if(!is.character(color))stop("VI_STYLE: use native areaStyle for custom paint",call.=FALSE);a$color<-if(isTRUE(area_gradient)).vi_area_gradient(color) else color};p$areaStyle<-a};p})
    native<-.vi_presentation_merge(list(series=patches),if(is.null(native))list() else native);provided<-union(setdiff(provided,c("fill_opacity","area_gradient")),"native")
  }
  if("series"%in%provided) {
    .vi_hl_text(series,"series",FALSE)
    option<-if(inherits(chart,"vi_visualization"))vi_plot_option(chart) else chart$option
    hits<-which(vapply(option$series,function(s)identical(s$id,series),logical(1)))
    if(!length(hits))hits<-which(vapply(option$series,function(s)identical(s$name,series),logical(1)))
    if(length(hits)!=1L)stop("VI_SERIES: missing or ambiguous target; supply an exact stable id",call.=FALSE)
    at<-hits[[1L]];item<-option$series[[at]];patch<-list()
    for(n in intersect(provided,c("line_width","line_type","show_symbol","symbol_size"))) {
      value<-get(n)
      if(n%in%c("line_width","line_type","show_symbol")&&!identical(item$type,"line"))stop("VI_SERIES: line settings require a line series",call.=FALSE)
      if(n=="line_type"){.vi_parameter_choice(value,c("solid","dashed","dotted"),n);patch$lineStyle$type<-value}
      else if(n=="show_symbol"){.vi_parameter_flag(value,n);patch$showSymbol<-value}
      else {.vi_parameter_number(value,n,0);if(n=="line_width")patch$lineStyle$width<-value else patch$symbolSize<-value}
    }
    # Existing native identity override; no positional array holes or table copies.
    if(length(patch)) {
      if(!is.null(item$id))patch$id<-item$id else patch$name<-item$name
      # Resolve existing positional intent before storing an exact style change.
      full<-lapply(option$series,function(s)Filter(Negate(is.null),list(id=s$id,name=s$name,type=s$type)))
      full[[at]]<-.vi_object_merge(full[[at]],patch)
      native<-.vi_presentation_merge(if(is.null(native))list() else native,list(series=full))
      provided<-union(provided,"native")
    }
    provided<-setdiff(provided,c("series","line_width","line_type","show_symbol","symbol_size"))
  } else if("line_type"%in%provided)stop("VI_SERIES: use series= with line_type",call.=FALSE)
  if("native"%in%provided&&inherits(chart,"vi_visualization")&&is.list(native$series)&&length(native$series)&&
     !(isTRUE(attr(chart,"vi_design_hold")) && isTRUE(attr(chart,"vi_design_single_series"))) &&
     !inherits(native$series,c("vi_replace","vi_clear","vi_null"))) {
    current<-.vi_config_components(vi_plot_option(chart)$series)
    parts<-.vi_config_components(native$series)
    if(length(parts)<length(current)) {
      # Keep the admitted component slots in authored intent before it is merged
      # into generated design arrays. Type-only untouched slots inherit paint
      # from the active design; no generated color is frozen as caller intent.
      parts<-c(parts,lapply(current[seq.int(length(parts)+1L,length(current))],function(s)list(type=s$type)))
      native$series<-parts
    }
  }
  values<-mget(setdiff(names(formals(vi_customize)),"chart"),envir=environment(),inherits=FALSE)
  aesthetic_fields<-intersect(provided,.vi_aesthetic_names)
  if(inherits(chart,"vi_chart")&&length(aesthetic_fields))stop("VI_AESTHETICS: use a retained data chart for column mappings",call.=FALSE)
  if(length(aesthetic_fields))for(n in aesthetic_fields)chart$specification$aesthetics[n]<-list(values[[n]])
  for(event in intersect(provided,c("on_click","on_hover"))) {
    control<-if(inherits(chart,"vi_chart"))vi_as_controls(chart$controls) else vi_as_controls(chart$specification$controls)
    name<-if(event=="on_click")"click" else "mouseover"
    control$on<-Filter(function(x)!identical(x$event,name),control$on)
    if(!is.null(values[[event]]))control$on<-c(control$on,list(vi_on(name,values[[event]])))
    if(inherits(chart,"vi_chart"))chart$controls<-control else chart$specification$controls<-control
  }
  provided<-setdiff(provided,c("on_click","on_hover"))
  # Event-only edits change controls, not data/configuration. Do not copy the
  # supplied frame or recompile a complete native option just to bind a handler.
  if(!length(setdiff(provided,c("","chart"))))return(chart)
  if(inherits(chart,"vi_chart"))return(.vi_native_customize(chart,values,intersect(provided,names(values))))
  # A named ramp edits the existing generated heatmap scale. Keep an authored
  # native scale above this preference, exactly as for ordinary series colors.
  if("palette"%in%provided&&identical(chart$specification$family,"heatmap")&&
     is.null(chart$specification$design_base_native$visualMap$inRange$color)&&is.null(native$visualMap$inRange$color)) {
    native<-.vi_presentation_merge(if(is.null(native))list() else native,list(visualMap=list(inRange=list(color=palette))))
    values$native<-native;provided<-union(provided,"native")
  }
  if("palette"%in%provided&&!is.null(chart$specification$theme_value)&&is.null(native$visualMap$inRange$color)) {
    native<-.vi_presentation_merge(if(is.null(native))list() else native,list(visualMap=list(inRange=list(color=palette))))
    values$native<-native;provided<-union(provided,"native")
  }
  config<-.vi_customize_config(chart,values,provided)
  # Theme application retains the resolved axis names in native presentation.
  # Later named edits must refresh those generated leaves as well as the config.
  # Only caller-authored native leaves in the existing base keep higher priority.
  axis_edits<-c(x_label="xAxis.name",y_label="yAxis.name",x_min="xAxis.min",x_max="xAxis.max",y_min="yAxis.min",y_max="yAxis.max")
  if(isTRUE(chart$specification$kind%in%c("cartesian","grouped"))&&!is.null(chart$specification$design_base_native))for(field in intersect(names(axis_edits),provided)) {
    parts<-strsplit(axis_edits[[field]],".",fixed=TRUE)[[1L]];key<-parts[[1L]];slot<-parts[[2L]]
    authored<-chart$specification$design_base_native
    if("native"%in%provided)authored<-.vi_presentation_merge(authored,values$native)
    pinned<-.vi_config_components(authored[[key]])
    if(length(pinned)&&!is.null(pinned[[1L]][[slot]]))next
    axes<-.vi_config_components(config$native[[key]])
    if(!length(axes))next
    axes[[1L]][slot]<-list(values[[field]])
    config$native[[key]]<-axes
  }
  out<-.vi_configure_assign(chart,config)
  # design_apply installs the final authored base before this call and asks
  # not to merge it again. A later customize merges the new explicit patch
  # into that base before the single validation, so the stored option matches
  # the chart that is returned.
  base_fields<-c("font_family","padding","description","tooltip_formatter","native","zoom","legend","x_formatter","y_formatter","secondary_formatter","z_formatter","z_label","z_min","z_max","label_overlap","label_width","symbol_size","show_symbol","line_width")
  if(!is.null(chart$specification[["design_base_native"]])&&!isTRUE(attr(chart,"vi_design_hold"))&&any(base_fields%in%provided)) {
   patch_fields<-c("x_formatter","y_formatter","secondary_formatter","z_formatter","z_label","z_min","z_max","label_overlap","label_width","symbol_size","show_symbol","line_width")
   explicit<-if(any(patch_fields%in%provided)).vi_presentation_patch(vi_plot_option(chart),values,provided) else list()
   if("font_family"%in%provided){
    font<-if(is.null(values$font_family))vi_null() else values$font_family
    fields<-list(textStyle=list(fontFamily=font))
    for(key in c("xAxis","yAxis"))fields[[key]]<-list(axisLabel=list(fontFamily=font),nameTextStyle=list(fontFamily=font))
    explicit<-.vi_presentation_merge(explicit,fields)
   }
   if("padding"%in%provided&&!is.null(values$padding)){explicit$grid<-.vi_display_grid(values$padding,out$specification$configuration$legend$position=="bottom")}
   if("description"%in%provided)explicit<-.vi_object_merge(explicit,.vi_description_option(values$description))
   if("tooltip_formatter"%in%provided)explicit$tooltip$formatter<-if(is.null(values$tooltip_formatter))vi_null() else vi_as_handler(values$tooltip_formatter)
   if("native"%in%provided)explicit<-.vi_presentation_merge(explicit,values$native)
   out$specification$design_base_native<-.vi_presentation_merge(chart$specification$design_base_native,explicit)
   # Rebuild generated width branches when their retained inputs change.
   # Later authored header/grid intent must outrank old responsive defaults,
   # just as a later explicit zoom switch outranks an automatic navigator.
   # Typography inside an existing title does not move the responsive layout.
   # Width, placement and grid edits still rebuild those generated branches.
   title_node<-values$native$title
   title_layout<-is.list(title_node)&&any(c("top","bottom","left","right","width","height","overflow","padding","itemGap")%in%names(title_node))
   style_layout<-is.list(title_node$textStyle)&&any(c("width","height","overflow")%in%names(title_node$textStyle))
   layout_native<-"native"%in%provided&&(title_layout||style_layout||"grid"%in%names(values$native))
   # A partial native series array replaces generated theme leaves in config.
   # Reapply the existing retained design recipe after recording authored intent,
   # so untouched series retain their theme through live edits and reopening.
   series_native<-"native"%in%provided&&"series"%in%names(values$native)
   if(any(c("zoom","padding","legend")%in%provided)||layout_native||series_native)out<-.vi_design_refresh(out)
  }
  if("zoom"%in%provided&&is.list(out$specification$navigation)) {
   if(.vi_zoom_off(values$zoom)) out$specification$navigation<-NULL else {
    keep<-if(isTRUE(values$zoom)||identical(values$zoom,"x"))"x" else if(identical(values$zoom,"y"))"y" else if(identical(values$zoom,"both")||(is.character(values$zoom)&&length(values$zoom)&&all(values$zoom%in%c("x","y"))))c("x","y") else NULL
    if(!is.null(keep)) {
     nav<-out$specification$navigation
     if(is.list(nav$window))nav$window<-nav$window[intersect(names(nav$window),keep)]
     nav$force<-intersect(nav$force,keep)
     out$specification$navigation<-if(!length(nav$window)&&!length(nav$force))NULL else nav
    }
   }
  }
  # Refresh only after simultaneous native/font intent has entered the base.
  # This rebuilds theme defaults without discarding the caller's explicit patch.
  if(!is.null(chart$specification$design_recipe)&&!isTRUE(attr(chart,"vi_design_hold"))&&
     any(c("background","foreground","font_size","palette")%in%provided))out<-.vi_design_refresh(out)
  # A one-branch edit reuses the previous resolved option. Every other edit
  # still runs the full schema merge, and the changed branch is validated.
  edited<-.vi_customize_patch(chart$resolution, out, provided, values)
  if(is.list(edited))return(.vi_resolution_store(out, option=edited))
  .vi_resolution_store(out)
}

.vi_axis_write <- function(option, key, field, value) {
  axis <- option[[key]]
  if (!is.list(axis)) return(NULL)
  if (is.null(names(axis))) {
    if (!length(axis) || !is.list(axis[[1L]]) || is.null(names(axis[[1L]]))) return(NULL)
    axis[[1L]][[field]] <- value
    option[[key]] <- axis
  } else {
    axis[[field]] <- value
    option[[key]] <- axis
  }
  option
}

# NULL means this edit is not a one-branch change. The caller resolves fully.
.vi_customize_patch <- function(prior, chart, provided, values) {
  if (isTRUE(.vi_cfg_env$force_resolve) || !is.list(prior) || !is.list(prior$option)) return(NULL)
  fields <- setdiff(provided, c("", "chart"))
  # Multi-field theme applications always rebuild the option below.
  if (!length(fields) || !all(fields %in% c("title","tooltip_digits","native","x_min","x_max","y_min","y_max"))) return(NULL)
  opt <- .vi_resolution_copy(prior$option)
  if (identical(fields, "title")) {
    text <- values$title
    if (is.null(text) || identical(text, FALSE)) text <- ""
    else if (!(is.character(text) && length(text) == 1L && !is.na(text))) return(NULL)
    opt$title$text <- text
    .vi_validate_partial(opt, "title")
    return(opt)
  }
  axis_fields <- c(x_min = "xAxis", x_max = "xAxis", y_min = "yAxis", y_max = "yAxis")
  if (length(fields) && all(fields %in% names(axis_fields))) {
    for (field in fields) {
      value <- values[[field]]
      if (!is.numeric(value) || length(value) != 1L || !is.finite(value)) return(NULL)
      key <- unname(axis_fields[[field]])
      slot <- if (endsWith(field, "min")) "min" else "max"
      opt <- .vi_axis_write(opt, key, slot, value)
      if (is.null(opt)) return(NULL)
    }
    .vi_validate_partial(opt, unique(unname(axis_fields[fields])))
    return(opt)
  }
  if (identical(fields, "tooltip_digits")) {
    digits <- values$tooltip_digits
    if (!is.numeric(digits) || length(digits) != 1L || !is.finite(digits) || digits < 0) return(NULL)
    opt$tooltip$valueFormatter <- .vi_columns_safe(.vi_js(sprintf(
      "function(v){return typeof v==='number'&&isFinite(v)?v.toLocaleString(undefined,{maximumFractionDigits:%d}):v;}",
      digits
    )))
    .vi_validate_partial(opt, "tooltip")
    return(opt)
  }
  if (!identical(fields, "native") || !is.list(values$native)) return(NULL)
  native <- values$native
  if (identical(names(native), "series") && is.list(native$series) && is.null(names(native$series)) && length(native$series) == 1L) {
    item <- native$series[[1L]]
    color <- item$itemStyle$color
    if (is.list(item) && identical(names(item), "itemStyle") && is.list(item$itemStyle) && identical(names(item$itemStyle), "color") &&
        is.character(color) && length(color) == 1L && !is.na(color) && nzchar(color)) {
      series <- opt$series
      if (is.null(names(series))) {
        if (!length(series) || !is.list(series[[1L]])) return(NULL)
        if (is.null(series[[1L]]$itemStyle)) series[[1L]]$itemStyle <- list()
        series[[1L]]$itemStyle$color <- color
        leaf <- list(series = list(list(type = series[[1L]]$type, itemStyle = series[[1L]]$itemStyle)))
      } else {
        if (is.null(series$itemStyle)) series$itemStyle <- list()
        series$itemStyle$color <- color
        leaf <- list(series = list(type = series$type, itemStyle = series$itemStyle))
      }
      opt$series <- series
      .vi_validate_partial(leaf, "series")
      return(opt)
    }
  }
  if (identical(names(native), "title") && is.list(native$title) && identical(names(native$title), "textStyle") &&
      is.list(native$title$textStyle) && identical(names(native$title$textStyle), "fontSize")) {
    size <- native$title$textStyle$fontSize
    if (!is.numeric(size) || length(size) != 1L || !is.finite(size)) return(NULL)
    if (!is.list(opt$title$textStyle)) opt$title$textStyle <- list()
    opt$title$textStyle$fontSize <- size
    .vi_validate_partial(opt, "title")
    return(opt)
  }
  NULL
}

.vi_customize_config <- function(chart,values,provided) {
  labels<-legend<-tooltip_digits<-tooltip_formatter<-description<-native<-NULL
  list2env(values,envir=environment())
  if(!inherits(chart,"vi_visualization"))stop("VI_CUSTOMIZE: use a retained chart",call.=FALSE)
  config<-chart$specification$configuration
  # Adopting the default profile must not resolve the option. The caller
  # validates the finished profile once.
  if(is.null(config)){
    p<-chart$specification$presentation
    config<-if(is.null(p)) vi_config(title=chart$specification$title) else
      vi_config(title=chart$specification$title,theme=p$theme,native_series=p$series,native=p$options)
    config<-.vi_config_validate(config)
    chart$specification$configuration<-config
    chart$specification$presentation<-NULL
  }
  changes<-list()
  for(n in intersect(provided,c("title","theme","palette","zoom","font_size","background","foreground")))changes[n]<-list(get(n))
  if("labels"%in%provided)changes$labels<-if(inherits(labels,"vi_labels"))labels else vi_labels(show=labels)
  if("legend"%in%provided)changes$legend<-vi_legend(legend)
  axis<-function(prior,fields) {
    args<-unclass(prior)
    for(n in intersect(names(fields),provided))args[fields[[n]]]<-list(get(n,envir=parent.frame()))
    do.call(vi_axis,args)
  }
  if(any(c("x_label","x_rotate","x_min","x_max")%in%provided))changes$x_axis<-axis(config$x_axis,c(x_label="label",x_rotate="rotate",x_min="min",x_max="max"))
  if(any(c("y_label","y_min","y_max")%in%provided))changes$y_axis<-axis(config$y_axis,c(y_label="label",y_min="min",y_max="max"))
  if("secondary_label"%in%provided)changes$secondary_axis<-axis(config$secondary_axis,c(secondary_label="label"))
  if("tooltip_digits"%in%provided){args<-unclass(config$tooltip);args["digits"]<-list(tooltip_digits);changes$tooltip<-do.call(vi_tooltip,args)}
  if("tooltip_formatter"%in%provided&&!is.null(tooltip_formatter)&&identical(config$tooltip$trigger,"auto")) {args<-unclass(if(is.null(changes$tooltip))config$tooltip else changes$tooltip);args$trigger<-"item";changes$tooltip<-do.call(vi_tooltip,args)}
  # Formatters and label geometry need the current option. A title, theme,
  # palette, or native edit does not, and must not resolve the chart to find that out.
  needs_presented<-any(c("x_formatter","y_formatter","secondary_formatter","z_formatter","z_label","z_min","z_max","label_overlap","label_width","symbol_size","show_symbol","line_width")%in%provided)
  presented<-if(needs_presented) vi_plot_option(chart) else list()
  patch<-.vi_presentation_merge(config$native,.vi_presentation_patch(presented,values,provided))
  if("padding"%in%provided&&!is.null(values$padding))patch<-.vi_object_merge(patch,list(grid=.vi_display_grid(values$padding,config$legend$position=="bottom")))
  if("font_family"%in%provided){.vi_hl_text(values$font_family,"font_family");patch<-.vi_object_merge(patch,list(textStyle=list(fontFamily=if(is.null(values$font_family))vi_null() else values$font_family)))}
  if("font_family"%in%provided) {
    option<-vi_plot_option(chart)
    for(key in intersect(c("xAxis","yAxis"),names(option))) {
      axes<-.vi_config_components(option[[key]]);prior<-.vi_config_components(patch[[key]])
      patch[[key]]<-lapply(seq_along(axes),function(i){a<-if(length(prior)>=i)prior[[i]] else list();a$axisLabel$fontFamily<-if(is.null(values$font_family))vi_null() else values$font_family;a$nameTextStyle$fontFamily<-if(is.null(values$font_family))vi_null() else values$font_family;a})
    }
  }
  if("description"%in%provided)patch<-.vi_object_merge(patch,.vi_description_option(description))
  if("tooltip_formatter"%in%provided)patch<-.vi_object_merge(patch,list(tooltip=list(formatter=if(is.null(tooltip_formatter))vi_null() else vi_as_handler(tooltip_formatter))))
  if("native"%in%provided){.vi_hl_named(native,"native");patch<-.vi_presentation_merge(patch,native)}
  if(any(c("tooltip_formatter","description","native","padding","font_family","x_formatter","y_formatter","secondary_formatter","z_formatter","z_label","z_min","z_max","label_overlap","label_width","symbol_size","show_symbol","line_width")%in%provided))changes$native<-patch
  if(length(changes))config<-do.call(vi_config_update,c(list(config=config),changes))
  config
}
