.vi_description_option <- function(description) {
  .vi_parameter_text(description,"description")
  list(aria=list(enabled=TRUE,label=list(enabled=TRUE,description=if(is.null(description))vi_null() else description)))
}
#' Customize ordinary chart presentation without nested option lists
#'
#' Only supplied arguments change. Existing native settings, callbacks and
#' mappings remain; advanced native patches stay available explicitly.
#' @param chart A retained VI chart.
#' @param title,theme,palette Common display settings.
#' @param x_label,y_label,secondary_label Axis titles.
#' @param x_rotate Optional x tick-label rotation.
#' @param x_min,x_max,y_min,y_max Optional explicit display bounds.
#' @param legend auto, top, bottom, left, right or none.
#' @param zoom Optional Cartesian zoom switch.
#' @param labels Logical display switch or vi_labels().
#' @param font_size,background,foreground Base typography and colors.
#' @param tooltip_digits Optional displayed decimal precision (does not round supplied values).
#' @param tooltip_formatter Explicit JavaScript formatter; NULL removes a prior native formatter.
#' @param color_by,size_by,label_by,tooltip_fields Supplied column mappings; explicit NULL removes one.
#' @param color_limits,size_limits,size_range,color_scale Native display scale settings.
#' @param description Caller-authored accessible chart description. NULL restores native generation; this is not a full accessibility audit.
#' @param native Optional advanced native root override, merged with existing native intent.
#' @return A new retained chart. This alone does not update a live browser.
#' @export
vi_customize <- function(chart,title=NULL,theme=NULL,palette=NULL,x_label=NULL,y_label=NULL,
 secondary_label=NULL,x_rotate=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,
 legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,
 tooltip_digits=NULL,tooltip_formatter=NULL,native=NULL,color_by=NULL,size_by=NULL,label_by=NULL,tooltip_fields=NULL,
 color_limits=NULL,size_limits=NULL,size_range=NULL,color_scale=NULL,description=NULL) {
  provided<-names(match.call())
  values<-mget(setdiff(names(formals(vi_customize)),"chart"),envir=environment(),inherits=FALSE)
  aesthetic_fields<-intersect(provided,.vi_aesthetic_names)
  if(inherits(chart,"vi_chart")&&length(aesthetic_fields))stop("VI_AESTHETICS: use a retained data chart for column mappings",call.=FALSE)
  if(length(aesthetic_fields))for(n in aesthetic_fields)chart$specification$aesthetics[n]<-list(values[[n]])
  if(inherits(chart,"vi_chart"))return(.vi_native_customize(chart,values,intersect(provided,names(values))))
  vi_configure(chart,config=.vi_customize_config(chart,values,provided))
}

.vi_customize_config <- function(chart,values,provided) {
  labels<-legend<-tooltip_digits<-tooltip_formatter<-description<-native<-NULL
  list2env(values,envir=environment())
  if(!inherits(chart,"vi_visualization"))stop("VI_CUSTOMIZE: use a retained chart",call.=FALSE)
  config<-chart$specification$configuration
  if(is.null(config)){chart<-vi_configure(chart);config<-chart$specification$configuration}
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
  patch<-config$native
  if("description"%in%provided)patch<-.vi_object_merge(patch,.vi_description_option(description))
  if("tooltip_formatter"%in%provided)patch<-.vi_object_merge(patch,list(tooltip=list(formatter=if(is.null(tooltip_formatter))vi_null() else vi_as_handler(tooltip_formatter))))
  if("native"%in%provided){.vi_hl_named(native,"native");patch<-.vi_object_merge(patch,native)}
  if(any(c("tooltip_formatter","description","native")%in%provided))changes$native<-patch
  if(length(changes))config<-do.call(vi_config_update,c(list(config=config),changes))
  config
}
