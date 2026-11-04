# Typed presentation patches use the existing retained configuration and option cache.
.pe_retained_patch <- function(chart,patch) {
 before<-if(inherits(chart,"vi_visualization"))vi_plot_option(chart) else chart$option
 option<-.vi_presentation_merge(before,patch)
 .vi_config_mapping_check(before,option)
 if(inherits(chart,'vi_chart')) {
  chart$option<-option
  chart$presentation_native<-.vi_presentation_merge(chart$presentation_native,patch)
  return(chart)
 }
 chart$specification$configuration$native<-.vi_presentation_merge(chart$specification$configuration$native,patch)
 chart$specification$design_base_native<-.vi_presentation_merge(chart$specification$design_base_native,patch)
 chart$resolution<-NULL
 .vi_resolution_store(chart,option=option)
}
.pe_layer <- function(family,values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 y<-values$y;if(!is.character(y)||length(y)!=1L||!nzchar(y))stop('Layer y requires a supplied column',call.=FALSE)
 axis<-values$axis;if(is.null(axis))axis<-0L
 if(!is.numeric(axis)||length(axis)!=1L||!is.finite(axis)||axis<0||axis!=as.integer(axis))stop('Layer axis is a native zero-based integer',call.=FALSE)
 rec<-.pe_authority()$public_api$charts[[family]];option<-list()
 for(k in setdiff(names(values),c('y','axis','id','name'))) {
  key<-rec$components[[k]];if(is.null(key))key<-k
  option[key]<-list(.pe_native(values[[k]]))
 }
 structure(list(family=family,y=y,axis=as.integer(axis),id=values$id,name=values$name,option=option),class='pe_layer')
}
.pe_patch <- function(option,values,components) {
 root<-common<-list();axes<-targeted<-list();ss<-.vi_config_components(option$series)
 provided<-names(values)[!vapply(values,identical,logical(1),.pe_missing)]
 for(k in setdiff(provided,c('data','x','y','y_axis','group','keys','selection_group','layers','theme','width','height','chart','view','timeout'))) {
  v<-values[[k]]
  if(k%in%c('AxisStyle','SeriesStyle')) {
   if(is.null(v))stop(k,' needs a typed target; clear an explicit leaf instead',call.=FALSE)
   items<-if(inherits(v,'pe_configuration'))list(v) else v
   if(!is.list(items)||!all(vapply(items,inherits,logical(1),'pe_configuration')))stop(k,' needs typed configuration objects',call.=FALSE)
   if(k=='AxisStyle')axes<-c(axes,items) else targeted<-c(targeted,items)
  } else if(k%in%names(.pe_authority()$public_api$root_components)) {
   root[.pe_authority()$public_api$root_components[[k]]]<-list(.pe_native(v))
  } else if(k%in%names(components))common[components[[k]]]<-list(.pe_native(v))
  else if(k%in%names(.pe_authority()$nodes$EChartsOption$keys))root[k]<-list(.pe_native(v))
  else common[k]<-list(.pe_native(v))
 }
 entries<-lapply(ss,function(s)list(type=s$type));changed<-logical(length(ss))
 for(i in seq_along(ss)) {
  n<-.pe_authority()$series_types[[ss[[i]]$type]];allowed<-names(.pe_authority()$nodes[[n]]$keys)
  patch<-common[intersect(names(common),allowed)]
  if(length(patch)){entries[[i]]<-.vi_object_merge(entries[[i]],patch);changed[[i]]<-TRUE}
 }
 for(config in targeted) {
  if(!identical(attr(config,'pe_constructor'),'SeriesStyle'))stop('Use SeriesStyle(...)',call.=FALSE)
  target<-config$series;hits<-which(vapply(ss,function(x)identical(x$id,target),logical(1)))
  if(!length(hits))hits<-which(vapply(ss,function(x)identical(x$name,target),logical(1)))
  if(length(hits)!=1L)stop('SeriesStyle target is absent or ambiguous; use an exact id',call.=FALSE)
  i<-hits[[1L]];patch<-.pe_native(config);n<-.pe_authority()$series_types[[ss[[i]]$type]];bad<-setdiff(names(patch),names(.pe_authority()$nodes[[n]]$keys))
  if(length(bad))stop('SeriesStyle properties not applicable: ',paste(bad,collapse=', '),call.=FALSE)
  entries[[i]]<-.vi_object_merge(entries[[i]],patch);changed[[i]]<-TRUE
 }
 if(any(changed)) {
  for(i in which(changed))if(!is.null(ss[[i]]$id))entries[[i]]$id<-ss[[i]]$id
  # Positional placeholders remain when a native component has no authored id.
  root$series<-entries
 }
 for(config in axes) {
  if(!identical(attr(config,'pe_constructor'),'AxisStyle'))stop('Use AxisStyle(...)',call.=FALSE)
  axis<-config$axis;if(is.null(axis))axis<-'y';index<-config$index;if(is.null(index))index<-0L
  key<-switch(axis,x='xAxis',y='yAxis',radius='radiusAxis',angle='angleAxis',single='singleAxis',parallel='parallelAxis',NULL)
  if(is.null(key))stop('Unknown axis target',call.=FALSE)
  original<-.vi_config_components(option[[key]]);i<-as.integer(index)+1L
  if(i>length(original))stop('AxisStyle index does not exist',call.=FALSE)
  if(is.null(root[[key]]))root[[key]]<-lapply(original,function(a)list(type=a$type))
  if(!is.null(original[[i]]$id))root[[key]][[i]]$id<-original[[i]]$id
  root[[key]][[i]]<-.vi_object_merge(root[[key]][[i]],.pe_native(config))
 }
 root
}
.pe_construct <- function(family,values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 data<-values$data;x<-values$x;y<-values$y
 if(inherits(data,c('vi_chart','vi_visualization','htmlwidget')))stop(family,' creates a new chart; use Update for existing charts',call.=FALSE)
 if(!is.character(x)||length(x)!=1L||!is.character(y)||!length(y)||anyDuplicated(y))stop('x/y require distinct supplied column names',call.=FALSE)
 axes<-values$y_axis;if(length(axes)==1L)axes<-rep(axes,length(y))
 if(length(axes)!=length(y)||anyNA(axes)||any(axes<0)||any(axes!=as.integer(axes)))stop('y_axis needs native zero-based integer indexes',call.=FALSE)
 layers<-values$layers;if(is.null(layers))layers<-list()
 if(!is.list(layers)||!all(vapply(layers,inherits,logical(1),'pe_layer')))stop('layers require typed layer constructors',call.=FALSE)
 encoded<-lapply(layers,function(l){type<-switch(l$family,LineLayer='line',BarLayer='bar',AreaLayer='area',ScatterLayer='scatter',EffectScatterLayer='scatter');opt<-l$option;if(!is.null(l$id))opt$id<-l$id;vi_series(l$y,type=type,axis=l$axis,name=l$name,options=opt)})
 fn<-switch(family,Lines=vi_line,Bars=vi_bar,Areas=vi_area,Points=vi_scatter)
 args<-list(data=data,x=x,y=y,y_axis=as.integer(axes),layers=encoded)
 if(!is.null(values$group))args$group<-values$group
 if(!is.null(values$selection_group))args$controls<-vi_controls(group=values$selection_group,connect=FALSE)
 chart<-do.call(fn,args);chart<-vi_design_apply(chart,values$theme)
 if(!is.null(values$keys))chart<-vi_selection(chart,keys=values$keys)
 patch<-.pe_patch(PlotOption(chart),values,.pe_authority()$public_api$charts[[family]]$components)
 if(length(patch))chart<-.pe_retained_patch(chart,patch)
 chart$display$width<-values$width;chart$display$height<-values$height
 chart
}
.pe_update <- function(chart,values) {
 components<-list();for(rec in .pe_authority()$public_api$charts)components<-modifyList(components,rec$components)
 if(inherits(chart,'vi_proxy')) {
  if(is.null(chart$chart))stop('Update requires acknowledged retained live context',call.=FALSE)
  patch<-.pe_patch(vi_plot_option(chart$chart),values,components)
  return(vi_patch(chart,patch))
 }
 patch<-.pe_patch(PlotOption(chart),values,components)
 if(length(patch)).pe_retained_patch(chart,patch) else chart
}
Save <- function(chart,path,overwrite=FALSE)vi_save(chart,path,overwrite=overwrite)
Open <- function(path)vi_open(path)
Export <- function(chart,path)vi_export(chart,path)
PlotOption <- function(chart)if(inherits(chart,"vi_visualization"))vi_plot_option(chart) else chart$option
Live <- function(id,session,chart=NULL)vi_proxy(id,session,chart)
State <- function(chart)vi_state(chart)
Output <- function(id,width='100%',height='400px')plotengineOutput(id,width=width,height=height)
Render <- function(expr,env=parent.frame(),quoted=FALSE) {if(!quoted)expr<-substitute(expr);renderVisualizationintelligence(expr,env=env,quoted=TRUE)}

.pe_display_engine <- Display
Display <- function(charts,columns=NULL,layout=NULL,widths=NULL,breakpoints=list(),ids=NULL,gap=18,min_column=280,row_height=220,aspects=list(),theme=NULL,height="auto") {
 if(!is.list(charts))charts<-list(charts)
 do.call(.pe_display_engine,c(charts,list(columns=columns,layout=layout,widths=widths,breakpoints=breakpoints,ids=ids,gap=gap,min_column=min_column,row_height=row_height,aspects=aspects,theme=theme,height=height)))
}
Panel <- function(chart,row=NULL,col=NULL,rowspan=1L,colspan=1L,height='auto')vi_panel(chart,row=row,col=col,rowspan=rowspan,colspan=colspan,height=height)

.pe_construct_family <- function(family,values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 data<-values$data
 if(inherits(data,c('vi_visualization','htmlwidget')))stop('Construct from supplied observations; use Update for retained charts',call.=FALSE)
 engine<-.pe_family_engines[[family]]
 if(is.null(engine))stop('Family migration is not yet implemented: ',family,call.=FALSE)
 roles<-names(.pe_authority()$public_api$family_roles[[family]])
 args<-values[intersect(names(values),roles)]
 args<-Filter(Negate(is.null),args)
 remap<-switch(family,Candles=c(open='Open',close='Close',low='Low',high='High'),Boxes=c(q1='q1',q3='q3'),NULL)
 if(length(remap))for(k in intersect(names(args),names(remap)))names(args)[names(args)==k]<-remap[[k]]
 accepted<-names(formals(engine))
 for(k in intersect(c('group','theme','width','height'),accepted))if(!is.null(values[[k]]))args[k]<-list(values[[k]])
 if(family%in%c('Treemap','Sunburst','Network','Scene','Chord'))args$nodes<-data else if(family=='Transitions')args$states<-data else args$data<-data
 chart<-do.call(engine,args)
 if(family%in%c('Points3D','Path3D','Vectors3D'))chart<-.vi_public_finish(chart,design=values$theme,width=values$width,height=values$height)
 if(!is.null(values$keys))chart<-vi_selection(chart,keys=values$keys)
 remaining<-values[setdiff(names(values),roles)]
 patch<-.pe_patch(PlotOption(chart),remaining,.pe_authority()$public_api$charts[[family]]$components)
 if(length(patch))chart<-.pe_retained_patch(chart,patch)
 chart
}
