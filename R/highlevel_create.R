# Codex-owned preparation-to-chart wiring. Dots performs all transformations;
# existing composition/family constructors continue scientific/mapping admission.
# This internal core is independent of the pending presentation-owner boundary.
.vi_create_chart <- function(data,x,y=NULL,type="bar",group=NULL,y_axis=NULL,
                             components=NULL,intervals=list(),data_settings=vi_data_settings(),
                             metadata=list(),x_type=NULL) {
  .vi_parameter_text(x,"x",FALSE);.vi_parameter_text(group,"group")
  if(!is.null(components)) {
    if(!is.null(y)||!is.null(y_axis)||!identical(type,"bar")||!is.null(group))
      .vi_parameter_error("components","conflicts with direct y/type/axis/group mappings",
        "Use vi_series() components alone, or direct y/type/y_axis/group arguments")
    if(!is.list(components)||!length(components)||
       !all(vapply(components,inherits,logical(1),"vi_series_component")))
      .vi_parameter_error("components","requires reusable supplied series",
        "Use list(vi_series('revenue','bar'),vi_series('rate','line',axis=1L))")
    # Revalidate saved component fields before asking Dots to prepare its mappings.
    components<-lapply(components,function(p) {
      .vi_parameter_fields(p,c("y","type","axis","name","stack","options"),"component")
      q<-vi_series(p$y,p$type,p$axis,p$name,p$stack,p$options)
      if(!identical(unclass(q),unclass(p)))
        .vi_parameter_error("components","retained fields do not match vi_series()",
          "Recreate the component with its public constructor")
      q
    })
    y<-vapply(components,`[[`,"","y")
  }
  if(!is.character(y)||!is.null(dim(y))||!length(y)||anyNA(y)||any(!nzchar(y))||anyDuplicated(y))
    .vi_parameter_error("y","requires distinct output column names",
      "Use y='revenue' or y=c('revenue','conversion'); aggregation uses statistic output names")
  if(!is.character(type)||!is.null(dim(type))||!length(type)||anyNA(type)||
      any(!type%in%c("bar","line","area","scatter"))||!length(type)%in%c(1L,length(y)))
    .vi_parameter_error("type","requires one chart type or one per y column",
      "Choose bar, line, area or scatter")
  if(!is.list(intervals)||is.data.frame(intervals))
    .vi_parameter_error("intervals","requires supplied interval components","Use list(vi_interval(...))")
  if(!is.null(group)&&(length(y)!=1L||length(intervals)||!is.null(y_axis)))
    .vi_parameter_error("group","requires one measure with its common axis and no interval components",
      "Use vi_grouped() for explicit grouped stacks, or prepare wide components for mixed axes/intervals")
  prepared<-vi_prepare_plot_data(data,x,y,series=group,metadata=metadata,settings=data_settings)
  if(is.null(x_type)) {
    v<-prepared$data[[x]]
    x_type<-if(inherits(v,c("Date","POSIXct")))"time" else if(is.character(v)||is.factor(v))"category" else "value"
  }
  .vi_parameter_choice(x_type,c("category","value","time"),"x_type")
  if(!is.null(group))return(vi_grouped(prepared,x,y,group,type=type[[1L]],x_type=x_type,theme=NULL))
  if(is.null(components)) {
    if(length(type)==1L)type<-rep(type,length(y))
    if(is.null(y_axis))y_axis<-rep(0L,length(y))
    if(!is.numeric(y_axis)||!is.null(dim(y_axis))||!is.null(attr(y_axis,"class"))||!is.null(names(y_axis))||length(y_axis)!=length(y))
      .vi_parameter_error("y_axis","requires one zero-based index per y column",
        "For revenue/rate use y_axis=c(0L,1L)")
    .vi_hl_index(y_axis,"y_axis")
    components<-lapply(seq_along(y),function(i)vi_series(y[[i]],type[[i]],axis=y_axis[[i]]))
  }
  vi_compose(prepared,x,components,intervals=intervals,x_type=x_type,theme=NULL)
}
