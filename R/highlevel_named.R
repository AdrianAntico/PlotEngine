# Working named entry points for the selected hybrid API. Composable
# vi_series/vi_create and the complete native vi_chart path remain available.
.vi_named_create <- function(data,x,y,type,style,stack,group,y_axis,title,theme,palette,
 x_label,y_label,x_min,x_max,y_min,y_max,legend,zoom,labels,font_size,background,foreground,native,series_options,metadata,controls,layers,secondary_label,x_rotate,tooltip_digits,tooltip_formatter,
 color_by=NULL,size_by=NULL,label_by=NULL,tooltip_fields=NULL,color_limits=NULL,size_limits=NULL,size_range=c(6,24),color_scale=NULL) {
  .vi_hl_named(series_options,"series_options")
  if(!is.null(tooltip_formatter))native<-.vi_object_merge(list(tooltip=list(formatter=vi_as_handler(tooltip_formatter))),native)
  config<-vi_config(title=title,theme=theme,palette=palette,font_size=font_size,
    background=background,foreground=foreground,x_axis=vi_axis(label=x_label,min=x_min,max=x_max,rotate=x_rotate),
    y_axis=vi_axis(label=y_label,min=y_min,max=y_max),secondary_axis=vi_axis(secondary_label),tooltip=vi_tooltip(digits=tooltip_digits,trigger=if(is.null(tooltip_formatter))"auto" else "item"),legend=vi_legend(legend),zoom=zoom,
    labels=if(inherits(labels,"vi_labels"))labels else vi_labels(show=labels),
    native=native,native_series=.vi_object_merge(style,series_options))
  aesthetics<-mget(.vi_aesthetic_names,envir=environment(),inherits=FALSE)
  create<-function(...)do.call(vi_create,c(list(...),aesthetics))
  if(length(layers)) {
    if(!is.null(group)).vi_parameter_error("layers","cannot combine long grouping with extra layers","Use explicit wide mappings or a grouped plot")
    axes<-if(is.null(y_axis))rep(0L,length(y)) else y_axis
    if(length(axes)!=length(y)).vi_parameter_error("y_axis","requires one axis per y","Supply one index per measure")
    stack_name<-if(isTRUE(stack))"values" else if(identical(stack,FALSE))NULL else stack
    parts<-lapply(seq_along(y),function(i)vi_series(y[[i]],type,axis=axes[[i]],stack=stack_name,options=style))
    # Constructor family styles belong to its base layers only.
    config$native_series<-series_options
    return(create(data,x,components=c(parts,layers),metadata=metadata,config=config,controls=controls))
  }
  if(!is.null(stack)&&!identical(stack,FALSE)) {
    if(!is.null(group)).vi_parameter_error("stack","grouped named stacking is not yet exposed","Use vi_grouped() or reusable vi_series() components")
    if(isTRUE(stack))stack<-"values"
    .vi_parameter_text(stack,"stack",FALSE)
    axes<-if(is.null(y_axis))rep(0L,length(y)) else y_axis
    if(length(axes)!=length(y)).vi_parameter_error("y_axis","requires one axis per y","Supply y_axis for each measure")
    parts<-lapply(seq_along(y),function(i)vi_series(y[[i]],type,axis=axes[[i]],stack=stack))
    return(create(data,x,components=parts,metadata=metadata,config=config,controls=controls))
  }
  create(data,x,y,type=type,group=group,y_axis=y_axis,metadata=metadata,config=config,controls=controls)
}

#' Create ordinary plots directly from supplied data and variable names
#'
#' Named entry points for the selected hybrid API. Supply a
#' data.frame/data.table or an existing prepared envelope; no preparation object,
#' unit declaration, sorting, aggregation or scientific validation is required.
#' Use vi_create() with vi_series() components for mixed types and multiple axes,
#' and vi_chart()/vi_render() for complete native ECharts options. API selection
#' is selected. Rendering uses structural safeguards and the owned serializer.
#' @param data Supplied tabular data or prepared envelope; upstream owns validity.
#' @param x,y Column names; y may contain multiple measures.
#' @param bar_width Optional nonnegative native bar width in pixels.
#' @param stack NULL/FALSE for unstacked; TRUE or a name for a named stack.
#' @param smooth,show_symbol Logical line presentation controls.
#' @param line_width Nonnegative line width in pixels.
#' @param opacity Area fill opacity from zero to one.
#' @param symbol_size Nonnegative point size in pixels.
#' @param symbol Native ECharts symbol name.
#' @param layers Additional vi_layer()/vi_series() components for mixed charts.
#' @param secondary_label Optional secondary value-axis title.
#' @param x_rotate Optional x tick-label rotation.
#' @param tooltip_digits Optional displayed precision; supplied values remain exact.
#' @param tooltip_formatter Optional explicit JavaScript formatter.
#' @param color_by,size_by,label_by Supplied columns for point color, size and readable labels.
#' @param tooltip_fields Optional supplied columns for the native tooltip.
#' @param color_limits,size_limits Optional explicit display domains.
#' @param size_range Point size range in pixels.
#' @param color_scale Optional display colors.
#' @param group Optional long-series grouping column.
#' @param y_axis Optional zero-based axis index per measure.
#' @param title TRUE for generated title, FALSE/NULL to hide it, or literal text.
#' @param theme Reusable theme or report, paper, midnight or presentation preset.
#' @param palette Optional display colors.
#' @param x_label,y_label Optional literal axis titles.
#' @param x_min,x_max,y_min,y_max Optional explicit display bounds.
#' @param legend auto, top, bottom, left, right or none.
#' @param zoom Optional Cartesian zoom switch.
#' @param labels Optional logical labels switch or vi_labels() settings.
#' @param font_size Optional base text size.
#' @param background,foreground Optional display colors.
#' @param native Native root presentation options; JavaScript callbacks are kept.
#' @param series_options Native series presentation options overriding named defaults.
#' @param metadata Optional upstream metadata, retained without analytical rescans.
#' @param controls Optional existing vi_controls() renderer/event settings.
#' @return A retained vi_visualization. vi_widget() defaults to efficient column
#' arrays for ordinary tables, preserving the legacy object-row representation
#' automatically when JavaScript callbacks are present. This is not a live update.
#' @name vi_named
#' @export
vi_bar <- function(data,x,y,bar_width=NULL,stack=NULL,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL) .vi_chart_try({
  .vi_parameter_number(bar_width,"bar_width",0)
  .vi_named_create(data,x,y,"bar",if(is.null(bar_width))list() else list(barWidth=bar_width),stack,group,y_axis,title,theme,palette,x_label,y_label,x_min,x_max,y_min,y_max,legend,zoom,labels,font_size,background,foreground,native,series_options,metadata,controls,layers,secondary_label,x_rotate,tooltip_digits,tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
})

#' @rdname vi_named
#' @export
vi_line <- function(data,x,y,smooth=FALSE,show_symbol=TRUE,line_width=2,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL) .vi_chart_try({
  .vi_parameter_flag(smooth,"smooth");.vi_parameter_flag(show_symbol,"show_symbol");.vi_parameter_number(line_width,"line_width",0)
  .vi_named_create(data,x,y,"line",list(smooth=smooth,showSymbol=show_symbol,lineStyle=list(width=line_width)),NULL,group,y_axis,title,theme,palette,x_label,y_label,x_min,x_max,y_min,y_max,legend,zoom,labels,font_size,background,foreground,native,series_options,metadata,controls,layers,secondary_label,x_rotate,tooltip_digits,tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
})

#' @rdname vi_named
#' @export
vi_area <- function(data,x,y,smooth=FALSE,show_symbol=FALSE,line_width=2,opacity=.22,stack=NULL,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL) .vi_chart_try({
  .vi_parameter_flag(smooth,"smooth");.vi_parameter_flag(show_symbol,"show_symbol");.vi_parameter_number(line_width,"line_width",0);.vi_parameter_number(opacity,"opacity",0,1)
  .vi_named_create(data,x,y,"area",list(smooth=smooth,showSymbol=show_symbol,lineStyle=list(width=line_width),areaStyle=list(opacity=opacity)),stack,group,y_axis,title,theme,palette,x_label,y_label,x_min,x_max,y_min,y_max,legend,zoom,labels,font_size,background,foreground,native,series_options,metadata,controls,layers,secondary_label,x_rotate,tooltip_digits,tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
})

#' @rdname vi_named
#' @export
vi_scatter <- function(data,x,y,symbol_size=8,symbol="circle",group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,color_by=NULL,size_by=NULL,color_limits=NULL,size_limits=NULL,size_range=c(6,24),color_scale=NULL) .vi_chart_try({
  .vi_parameter_number(symbol_size,"symbol_size",0);.vi_parameter_text(symbol,"symbol",FALSE)
  .vi_named_create(data,x,y,"scatter",list(symbolSize=symbol_size,symbol=symbol),NULL,group,y_axis,title,theme,palette,x_label,y_label,x_min,x_max,y_min,y_max,legend,zoom,labels,font_size,background,foreground,native,series_options,metadata,controls,layers,secondary_label,x_rotate,tooltip_digits,tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields,color_by=color_by,size_by=size_by,color_limits=color_limits,size_limits=size_limits,size_range=size_range,color_scale=color_scale)
})
