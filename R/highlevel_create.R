# Revalidate reusable components before inspecting their mappings.
.vi_create_components <- function(components) {
  if(!is.list(components)||!length(components)||
     !all(vapply(components,inherits,logical(1),"vi_series_component")))
    .vi_parameter_error("components","requires reusable supplied series","Use list(vi_series(...),...)")
out<-lapply(components,function(p) {
      .vi_parameter_fields(p,c("y","type","axis","name","stack","options","native_y","stackStrategy"),"component")
      q<-vi_series(p$y,p$type,p$axis,p$name,p$stack,p$options,native_y=p$native_y,stackStrategy=p$stackStrategy)
      if(!identical(unclass(q),unclass(p)))
        .vi_parameter_error("components","retained fields do not match vi_series()",
          "Recreate the component with its public constructor")
      q
    })
  out
}

# Codex-owned preparation-to-chart wiring. Dots performs all transformations;
# existing composition/family constructors continue scientific/mapping admission.
# This internal core is independent of the pending presentation-owner boundary.
.vi_create_chart <- function(data,x,y=NULL,type="bar",group=NULL,y_axis=NULL,
                             components=NULL,intervals=list(),data_settings=vi_data_settings(),
                             metadata=list(),x_type=NULL,compile=TRUE,stack=NULL) {
  .vi_parameter_text(x,"x",FALSE);.vi_parameter_text(group,"group")
  y_axis<-.vi_axis_indices(y_axis,"y_axis")
  if(identical(stack,FALSE))stack<-NULL
  if(isTRUE(stack))stack<-"values"
  .vi_parameter_text(stack,"stack")
  if(!is.null(stack)&&!is.null(components)).vi_parameter_error("stack","conflicts with component stack settings","Set stack on each vi_layer() or use direct y mappings")
  if(!is.null(components)) {
    if(!is.null(y)||!is.null(y_axis)||!identical(type,"bar")||!is.null(group))
      .vi_parameter_error("components","conflicts with direct y/type/axis/group mappings",
        "Use vi_series() components alone, or direct y/type/y_axis/group arguments")
    if(!is.list(components)||!length(components)||
       !all(vapply(components,inherits,logical(1),"vi_series_component")))
      .vi_parameter_error("components","requires reusable supplied series",
        "Use list(vi_series('revenue','bar'),vi_series('rate','line',axis=1L))")
    components<-.vi_create_components(components)
    y<-vapply(components,`[[`,"","y")
  }
  if(!is.character(y)||!is.null(dim(y))||!length(y)||anyNA(y)||any(!nzchar(y))||(anyDuplicated(y)&&is.null(components)))
    .vi_parameter_error("y",paste0("requires nonempty distinct output column names; repeated: ",paste(unique(y[duplicated(y)]),collapse=", ")),
      "Select existing supplied columns; use typed layers for independent series sharing a column")
  if(!is.character(type)||!is.null(dim(type))||!length(type)||anyNA(type)||
      any(!type%in%c("bar","line","area","scatter"))||!length(type)%in%c(1L,length(y)))
    .vi_parameter_error("type","requires one chart type or one per y column",
      "Choose bar, line, area or scatter")
  if(!is.list(intervals)||is.data.frame(intervals))
    .vi_parameter_error("intervals","requires supplied interval components","Use list(vi_interval(...))")
  if(!is.null(group)&&(length(y)!=1L||length(intervals)||(!is.null(y_axis)&&length(y_axis)!=1L)))
    .vi_parameter_error("group","requires one measure with one common native axis and no interval components",
      "Use vi_grouped() for explicit grouped stacks, or prepare wide components for mixed axes/intervals")
  prepared<-.vi_chart_input(data,x,unique(y),group,metadata,data_settings)
  if(is.null(x_type)) {
    v<-prepared$data[[x]]
    x_type<-if(inherits(v,c("Date","POSIXct")))"time" else if(is.character(v)||is.factor(v))"category" else "value"
  }
  .vi_parameter_choice(x_type,c("category","value","time"),"x_type")
  if(!is.null(group))return(.vi_extended_chart(prepared,list(kind="grouped",x=x,y=y,y_axis=if(is.null(y_axis))0L else as.integer(y_axis),group=group,type=type[[1L]],x_type=x_type,stack=!is.null(stack),stack_name=stack,series_options=list(),title=NULL,options=list(),controls=NULL),owned=TRUE,compile=compile))
  if(is.null(components)) {
    if(length(type)==1L)type<-rep(type,length(y))
    if(is.null(y_axis))y_axis<-rep(0L,length(y))
    if(!is.numeric(y_axis)||!is.null(dim(y_axis))||!is.null(attr(y_axis,"class"))||!is.null(names(y_axis))||length(y_axis)!=length(y))
      .vi_parameter_error("y_axis","requires one zero-based index per y column",
        "For revenue/rate use y_axis=c(0L,1L)")
    .vi_hl_index(y_axis,"y_axis")
    components<-lapply(seq_along(y),function(i)vi_series(y[[i]],type[[i]],axis=y_axis[[i]],stack=stack))
  }
  .vi_extended_chart(prepared,list(kind="cartesian",x=x,y=y,type=vapply(components,function(p).vi_component_base_type(p$type),""),y_axis=vapply(components,`[[`,0L,"axis"),x_type=x_type,title=NULL,options=list(),controls=NULL,composition=list(series=unname(components),intervals=unname(intervals))),owned=TRUE,compile=compile)
}


#' Create a polished chart directly from tabular or prepared data
#'
#' Retain is the default: no sorting, aggregation, missing-value replacement or
#' fitting. Explicit aggregate mode delegates to the data owner's validated
#' unweighted summaries. Common presentation arguments override a reusable config
#' only when supplied. All configuration is reapplied and validated on read/save.
#' @param data A data.table/data.frame or prepared analytical envelope.
#' @param x One primary-table column name.
#' @param y One or more distinct numeric output columns. NULL uses components.
#' @param type bar, line, area or scatter; one type or one per y column.
#' @param group Optional explicit long-series grouping column.
#' @param y_axis left/right names or native zero-based axis indexes, one per y. Unknown/unlike units
#'   are retained as supplied; analytical unit compatibility belongs upstream.
#' @param stack NULL/FALSE for unstacked; TRUE or a name explicitly stacks direct bar/line/area measures or long bar/area groups. Component stacks are set on their layers.
#' @param layers Discoverable alias for components; cannot be combined with components.
#' @param components Optional list of vi_series() components instead of y/type/axes.
#' @param intervals Optional list of vi_interval() supplied uncertainty components.
#' @param mode retain or aggregate. Aggregation keys are the explicitly mapped
#'   x and group columns; use data_settings for named output statistics.
#' @param method Optional owner-supported summary method for each mapped y.
#'   Aggregate mode requires method and missing; no statistical fitting occurs.
#' @param missing Explicit reject, omit or propagate aggregation policy.
#' @param data_settings Optional reusable vi_data_settings(). Conflicts with any
#'   explicitly supplied mode/method/missing argument, including explicit NULL.
#' @param metadata Explicit source/units/roles metadata, admitted by the data owner.
#'   Prepared envelopes cannot have their metadata silently replaced.
#' @param x_type Optional category, value or time; NULL follows the supplied R
#'   column type without parsing. Explicit numeric time uses native Unix milliseconds.
#' @param title TRUE generates a descriptive title, NULL/FALSE hides main text,
#'   or one string supplies a title. Source/currentness remain visible.
#' @param theme,palette Common profile overrides; see vi_config().
#' @param labels Logical visibility, NULL for family defaults, or vi_labels().
#' @param config A reusable vi_config() profile.
#' @param controls Optional owned vi_controls() renderer settings.
#' @param color_by,size_by,label_by Supplied column names for native color, scatter size and labels.
#' @param tooltip_fields Optional supplied columns shown by the native tooltip.
#' @param color_limits,size_limits Optional explicit display domains, avoiding extent inference.
#' @param size_range Minimum/maximum scatter diameter in pixels.
#' @param color_scale Optional native color scale/palette.
#' @return A vi_visualization, compatible with vi_widget(), vi_layout(), annotations,
#'   saved HTML and RDS readback. Keep its prepared metadata for analytical use.
vi_create <- function(data,x,y=NULL,type="bar",group=NULL,y_axis=NULL,components=NULL,
                      intervals=list(),mode="retain",method=NULL,missing=NULL,
                      data_settings=NULL,metadata=list(),x_type=NULL,title=TRUE,
                      theme=NULL,palette=NULL,labels=NULL,config=vi_config(),controls=NULL,layers=NULL,color_by=NULL,size_by=NULL,label_by=NULL,tooltip_fields=NULL,
                      color_limits=NULL,size_limits=NULL,size_range=c(6,24),color_scale=NULL,stack=NULL) {
  provided<-names(match.call())
  if(!is.null(layers)) {
    if(!is.null(components)) .vi_parameter_error("layers","conflicts with components","Choose layers or components")
    components<-layers
  }
  .vi_chart_try({
    if(!is.null(data_settings)&&any(c("mode","method","missing")%in%provided))
      .vi_parameter_error("data_settings","conflicts with direct data-policy arguments","Choose a settings object or direct mode/method/missing controls")
    if(!is.null(components)) {
      if("type"%in%provided).vi_parameter_error("components","conflicts with direct type","Choose explicit components or y/type/y_axis mappings")
      components<-.vi_create_components(components)
    }
    if(is.null(data_settings)) {
      mapped<-if(is.null(components))y else vapply(components,`[[`,"","y")
      statistics<-if(is.null(method))NULL else lapply(mapped,function(n)list(column=n,method=method))
      if(!is.null(statistics))names(statistics)<-mapped
      data_settings<-vi_data_settings(mode=mode,by=if(identical(mode,"aggregate"))c(x,group) else NULL,
        statistics=statistics,missing=missing)
    }
    config<-.vi_config_common(config,provided,title,theme,palette,labels)
    chart<-.vi_create_chart(data,x,y,type,group,y_axis,components,intervals,data_settings,metadata,x_type,compile=FALSE,stack=stack)
    chart$specification$controls<-controls
    chart$specification$aesthetics<-mget(.vi_aesthetic_names,envir=environment(),inherits=FALSE)
    chart$specification$configuration<-config
    vi_chart(vi_plot_option(chart),controls)
    chart
  })
}
