.vi_trial_settings<-function(smooth,show_symbol,opacity,line_width) {
  if(!is.logical(smooth)||length(smooth)!=1L||is.na(smooth))stop("smooth must be TRUE/FALSE")
  if(!is.logical(show_symbol)||length(show_symbol)!=1L||is.na(show_symbol))stop("show_symbol must be TRUE/FALSE")
  if(!is.numeric(opacity)||length(opacity)!=1L||!is.finite(opacity)||opacity<0||opacity>1)stop("opacity must be in [0,1]")
  if(!is.numeric(line_width)||length(line_width)!=1L||!is.finite(line_width)||line_width<0)stop("line_width must be finite and nonnegative")
  invisible(TRUE)
}
# Experimental public API candidates. Source AFTER loading installed VI.
# No renderer, resolver, statistical implementation, or dependencies are replaced.
# All three surfaces use the SAME admission/compiler. They are not package exports.
.vi_trial_core <- function(data,x,y,type,group=NULL,secondary=NULL,stack=NULL,
    title=TRUE,theme="report",palette=NULL,labels=FALSE,smooth=FALSE,
    show_symbol=FALSE,opacity=.25,line_width=2,x_label=NULL,y_label=NULL,
    secondary_label=NULL,x_rotate=0,y_min=NULL,y_max=NULL,zoom=FALSE,
    tooltip_digits=NULL,legend="auto",font_size=14,background=NULL,
    native=list(),metadata=list(),data_settings=NULL,intervals=list(),controls=NULL,components=NULL) {
  if(!is.character(y)||!length(y))stop("Choose one or more y column names")
  .vi_trial_settings(smooth,show_symbol,opacity,line_width)
  if(length(type)==1L)type<-rep(type,length(y))
  if(length(type)!=length(y)||any(!type%in%c("bar","line","area","scatter")))stop("Use bar/line/area/scatter, one per y")
  if(length(setdiff(secondary,y)))stop("secondary names must select y columns")
  axis<-as.integer(y%in%secondary)
  if(is.null(components))components<-lapply(seq_along(y),function(i) {
    o<-if(type[i]%in%c("line","area"))list(smooth=smooth,showSymbol=show_symbol,lineStyle=list(width=line_width)) else list()
    if(type[i]=="area")o$areaStyle<-list(opacity=opacity)
    vi_series(y[i],type[i],axis=axis[i],stack=stack,options=o)
  })
  cfg<-vi_config(theme=theme,palette=palette,labels=vi_labels(show=labels),font_size=font_size,
    background=background,x_axis=vi_axis(x_label,rotate=x_rotate),
    y_axis=vi_axis(y_label,min=y_min,max=y_max),secondary_axis=vi_axis(secondary_label),
    legend=vi_legend(legend),tooltip=vi_tooltip(digits=tooltip_digits),zoom=zoom,native=native)
  args<-list(data=data,x=x,title=title,config=cfg,metadata=metadata,intervals=intervals,controls=controls)
  if(!is.null(data_settings))args$data_settings<-data_settings
  if(is.null(group))args$components<-components else {
    if(length(y)!=1L||length(secondary)||!is.null(stack))stop("Grouped trial charts need one measure and no secondary/stack; use explicit components for wide composition")
    args$y<-y;args$type<-type;args$group<-group
    cfg$native_series<-components[[1]]$options;args$config<-cfg
  }
  do.call(vi_create,args)
}
# A: named constructors with meaningful, autocompletable common arguments.
.vi_trial_named <- function(type) {
  f<-function(data,x,y,group=NULL,secondary=NULL,stack=NULL,
    title=TRUE,theme="report",palette=NULL,labels=FALSE,smooth=FALSE,
    show_symbol=FALSE,opacity=.25,line_width=2,x_label=NULL,y_label=NULL,
    secondary_label=NULL,x_rotate=0,y_min=NULL,y_max=NULL,zoom=FALSE,
    tooltip_digits=NULL,legend="auto",font_size=14,background=NULL,
    native=list(),metadata=list(),data_settings=NULL,intervals=list(),controls=NULL) {
      a<-as.list(environment());a$type<-chart_type;do.call(.vi_trial_core,a)
  }
  environment(f)<-list2env(list(chart_type=type),parent=environment())
  drop<-if(type%in%c("bar","scatter"))c("smooth","show_symbol","opacity","line_width") else if(type=="line")"opacity" else character()
  formals(f)<-formals(f)[setdiff(names(formals(f)),drop)]
  f
}
.vi_trial_layer <- function(type) {
  f<-function(y,data=NULL,axis=0L,stack=NULL,
    smooth=FALSE,show_symbol=FALSE,opacity=.25,line_width=2) {
  .vi_trial_settings(smooth,show_symbol,opacity,line_width)
  # Reuse existing series validation now, rather than deferring obvious errors.
  vi_series(y,type,axis=axis,stack=stack)
  structure(list(y=y,data=data,type=type,axis=axis,stack=stack,smooth=smooth,
    show_symbol=show_symbol,opacity=opacity,line_width=line_width),class="vi_trial_layer")
}
  environment(f)<-list2env(list(type=type,smooth=FALSE,show_symbol=FALSE,opacity=.25,line_width=2),parent=environment())
  drop<-if(type%in%c("bar","scatter"))c("smooth","show_symbol","opacity","line_width") else if(type=="line")"opacity" else character()
  formals(f)<-formals(f)[setdiff(names(formals(f)),drop)]
  f
}
# Reusable, explicit overlay of independent retained charts. No join/reshape/statistic.
.vi_trial_overlay <- function(charts,title=NULL) {
  if(!is.list(charts)||length(charts)<2L||!all(vapply(charts,inherits,TRUE,"vi_visualization")))stop("Overlay needs at least two retained charts")
  # Scope the prototype to value x; categories need an explicit union/order contract.
  opts<-lapply(charts,function(z)vi_widget(z)$x$option)
  if(any(!vapply(opts,function(o)identical(if(!is.null(o$xAxis$type))o$xAxis$type else o$xAxis[[1L]]$type,"value"),TRUE)))stop("Independent-dataset overlay currently needs numeric value x; category union is not implicit")
  units<-unlist(lapply(charts,function(z)lapply(z$specification$y,function(y)getFromNamespace(".vi_plot_unit","VisualizationIntelligence")(z$prepared,y))),recursive=FALSE)
  needed<-sum(vapply(charts,function(z)length(z$specification$y),0L))
  if(length(units)!=needed||any(vapply(units,is.null,TRUE))||length(unique(unlist(units)))!=1L)stop("Independent overlay needs explicit identical units for every mapped measure")
  roots<-lapply(opts,function(o){o[c("dataset","series","title","legend")]<-NULL;o})
  if(any(!vapply(roots,identical,TRUE,roots[[1]])))stop("Overlay constituents need identical axes/root presentation; set shared labels/bounds explicitly")
  legends<-lapply(opts,function(o){l<-o$legend;if(is.null(names(l)))lapply(l,function(z){z$data<-NULL;z}) else {l$data<-NULL;l}})
  if(any(!vapply(legends,identical,TRUE,legends[[1]])))stop("Overlay constituents need identical legend settings")
  for(z in charts) {
    if(!is.null(z$specification$controls))stop("Independent overlay does not yet remap event/control targets; use a board or native option access")
    if(length(z$specification$notes)||length(z$specification$composition$intervals))stop("Independent overlay does not yet remap supplied annotations or intervals")
  }
  allowed_root<-c("dataset","series","title","legend","tooltip","xAxis","yAxis","grid","color","backgroundColor","textStyle","animation","animationDuration","animationDurationUpdate","animationEasing","animationEasingUpdate","aria")
  for(o in opts) {
    if(length(setdiff(names(o),allowed_root)))stop("Overlay root components with possible series/index targets need explicit remapping; use a board or native options")
    if(any(vapply(o$series,function(s)any(c("id","datasetId","xAxisId","yAxisId")%in%names(s)),TRUE)))stop("Overlay explicit series/dataset/axis ids need qualified remapping")
    callbacks<-function(x)inherits(x,"JS_EVAL")||(is.list(x)&&any(vapply(x,callbacks,TRUE)))
    if(callbacks(o))stop("Overlay JavaScript callbacks may capture series identities; use a board or native options until remapping is qualified")
  }
  for(o in opts)for(series in o$series)if(any(c("markLine","markPoint","markArea","universalTransition")%in%names(series)))stop("Independent overlay does not yet remap series references")
  structure(list(charts=charts,title=title),class="vi_trial_overlay")
}
.vi_trial_chart <- function(data,x,layers,group=NULL,title=TRUE,theme="report",
    palette=NULL,labels=FALSE,x_label=NULL,y_label=NULL,secondary_label=NULL,
    x_rotate=0,y_min=NULL,y_max=NULL,zoom=FALSE,tooltip_digits=NULL,
    legend="auto",font_size=14,background=NULL,native=list(),metadata=list(),
    data_settings=NULL,intervals=list(),controls=NULL) {
  if(!is.list(layers)||!length(layers)||!all(vapply(layers,inherits,TRUE,"vi_trial_layer")))stop("layers needs Bars/Lines/Areas/Points components")
  layers<-lapply(layers,function(l){
    fields<-c("y","data","type","axis","stack","smooth","show_symbol","opacity","line_width")
    if(!identical(sort(names(l)),sort(fields)))stop("Layer fields changed; reconstruct with its public layer constructor")
    .vi_trial_settings(l$smooth,l$show_symbol,l$opacity,l$line_width)
    if(l$type%in%c("bar","scatter")&&(l$smooth||l$show_symbol||l$opacity!=.25||l$line_width!=2))stop("Bar/scatter layer has unrepresented line/area style fields; reconstruct it")
    if(l$type=="line"&&l$opacity!=.25)stop("Line layer has an unrepresented area opacity; use Areas")
    factory<-.vi_trial_layer(l$type)
    do.call(factory,unclass(l)[intersect(names(formals(factory)),fields)])
  })
  if(any(vapply(layers,function(l)!is.null(l$data),TRUE))) {
    if(length(group)||length(intervals)||!is.null(data_settings))stop("Independent datasets need retained, ungrouped layers; prepare explicitly")
    if(any(vapply(layers,function(l)l$axis!=0L||!is.null(l$stack),TRUE)))stop("Independent overlay currently uses one common value axis and no stacking; use native mapping for separate axes")
    charts<-lapply(layers,function(l).vi_trial_core(if(is.null(l$data))data else l$data,x,l$y,l$type,
      title=title,theme=theme,palette=palette,labels=labels,x_label=x_label,y_label=y_label,
      secondary_label=secondary_label,x_rotate=x_rotate,y_min=y_min,y_max=y_max,
      zoom=zoom,tooltip_digits=tooltip_digits,legend=legend,font_size=font_size,
      background=background,native=native,metadata=metadata,controls=controls,
      smooth=l$smooth,show_symbol=l$show_symbol,opacity=l$opacity,line_width=l$line_width))
    return(.vi_trial_overlay(charts,if(is.character(title))title else NULL))
  }
  # Keep component settings: unequal styles cannot silently inherit first layer.
  y<-vapply(layers,`[[`,"","y");types<-vapply(layers,`[[`,"","type")
  if(anyDuplicated(y))stop("Trial Chart currently requires distinct measure columns; use independent datasets for repeated names")
  a<-as.list(environment());a$layers<-NULL;a$types<-NULL;a$type<-types;a$y<-y
  a$secondary<-y[vapply(layers,`[[`,0L,"axis")==1L]
  if(any(!vapply(layers,function(l)l$axis%in%c(0L,1L),TRUE)))stop("Trial named secondary mapping supports axes 0/1; native option access supports more")
  a$smooth<-FALSE;a$show_symbol<-FALSE;a$opacity<-.25;a$line_width<-2
  if(!is.null(group)) {
    if(length(layers)!=1L)stop("Grouped chart needs one layer")
    l<-layers[[1]]
    a$stack<-l$stack;a$smooth<-l$smooth;a$show_symbol<-l$show_symbol;a$opacity<-l$opacity;a$line_width<-l$line_width
    return(do.call(.vi_trial_core,a))
  }
  a$components<-lapply(seq_along(layers),function(i) {
    l<-layers[[i]];o<-if(l$type%in%c("line","area"))list(smooth=l$smooth,showSymbol=l$show_symbol,lineStyle=list(width=l$line_width)) else list()
    if(l$type=="area")o$areaStyle<-list(opacity=l$opacity)
    vi_series(l$y,l$type,axis=l$axis,stack=l$stack,options=o)
  })
  do.call(.vi_trial_core,a)
}
.vi_trial_mixed <- function(data,x,bar,line,area=NULL,secondary=NULL,title=TRUE,
    theme="report",metadata=list(),zoom=FALSE) {
  .vi_trial_core(data,x,c(bar,line,area),c(rep("bar",length(bar)),rep("line",length(line)),rep("area",length(area))),
    secondary=secondary,title=title,theme=theme,metadata=metadata,zoom=zoom)
}
# Faceting splits explicit caller-supplied partitions; no hidden preparation.
.vi_trial_facets <- function(partitions,draw,columns=2L) {
  if(!is.list(partitions)||!length(partitions)||!is.function(draw))stop("Supply explicit partitions and a chart constructor")
  if(!is.null(names(partitions))&&(any(!nzchar(names(partitions)))||anyDuplicated(names(partitions))))stop("Facet names must be distinct nonempty group identities")
  plots<-lapply(seq_along(partitions),function(i){chart<-draw(partitions[[i]]);if(!is.null(names(partitions)))vi_configure(chart,title=names(partitions)[[i]]) else chart})
  vi_layout(plots,ncol=columns)
}
vi_trial_widget <- function(x) {
  if(inherits(x,"htmlwidget"))return(x)
  if(inherits(x,"vi_chart_layout"))return(vi_layout_widget(x))
  if(!inherits(x,"vi_trial_overlay"))return(vi_widget(x))
  # Revalidate every retained constituent on read. Fields/rows remain independent.
  .vi_trial_overlay(x$charts,x$title)
  opts<-lapply(x$charts,function(z)vi_widget(z)$x$option);base<-opts[[1]]
  datasets<-list();series<-list()
  for(i in seq_along(opts)) {
    o<-opts[[i]]
    ds<-o$dataset;if(!is.null(ds$source))ds<-list(ds)
    offset<-length(datasets);datasets<-c(datasets,ds)
    for(s in o$series) {s$name<-paste0(if(is.null(names(x$charts)))paste("Layer",i) else names(x$charts)[i],": ",s$name)
      s$datasetIndex<-as.integer((if(is.null(s$datasetIndex))0L else s$datasetIndex)+offset);series[[length(series)+1L]]<-s}
  }
  base$dataset<-datasets;base$series<-series
  if(is.null(names(base$legend)))base$legend[[1L]]$data<-lapply(series,`[[`,"name") else base$legend$data<-lapply(series,`[[`,"name")
  component<-function(z)if(is.null(names(z)))z[[1L]] else z
  main<-component(base$title)
  main$subtext<-paste(unique(vapply(opts,function(o){t<-component(o$title);if(is.null(t$subtext))"" else t$subtext},"")),collapse=" | ")
  if(!is.null(x$title))main$text<-x$title
  base$title<-list(main)
  # Complete native options must pass the owned resolver before rendering.
  resolved<-vi_resolve_config(defaults=FALSE,user=base)$option
  vi_render(vi_chart(resolved,controls=x$charts[[1]]$specification$controls))
}
vi_trial_save <- function(x,file) {
  if(inherits(x,"vi_chart_layout"))return(vi_save(x,file))
  htmlwidgets::saveWidget(vi_trial_widget(x),file,selfcontained=FALSE)
}
vi_api_candidates <- function() {
  parent<-environment();a<-new.env(parent=parent);b<-new.env(parent=parent);c<-new.env(parent=parent)
  for(e in list(a,c)) {
    e$Bar<-.vi_trial_named("bar");e$Line<-.vi_trial_named("line");e$Area<-.vi_trial_named("area");e$Scatter<-.vi_trial_named("scatter")
    e$Mixed<-.vi_trial_mixed;e$Overlay<-.vi_trial_overlay;e$Facets<-.vi_trial_facets
  }
  for(e in list(b,c)) {
    e$Chart<-.vi_trial_chart;e$Bars<-.vi_trial_layer("bar");e$Lines<-.vi_trial_layer("line");e$Areas<-.vi_trial_layer("area");e$Points<-.vi_trial_layer("scatter");e$Facets<-.vi_trial_facets
  }
  for(e in list(a,b,c))e$Native<-function(option,controls=NULL)vi_render(vi_chart(vi_resolve_config(user=option)$option,controls=controls))
  list(named=a,layers=b,hybrid=c)
}
