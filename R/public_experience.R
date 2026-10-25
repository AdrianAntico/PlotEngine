# One-call names share the retained hybrid chart and printing lifecycle.

Bars <- function(dt,XVar,YVar,bar_width=NULL,stack=NULL,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,design=NULL,padding=NULL,font_family=NULL) {
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding)){.vi_parameter_number(padding,"padding",0);patch$grid<-list(left=padding+40,right=padding,top=padding+20,bottom=if(identical(legend,"bottom"))padding+40 else padding,containLabel=TRUE)}
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_bar(data=dt,x=XVar,y=YVar,bar_width=bar_width,stack=stack,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
 if(!is.null(design)) chart <- vi_design_apply(chart,design)
 chart
}

Lines <- function(dt,XVar,YVar,smooth=FALSE,show_symbol=TRUE,line_width=2,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,design=NULL,padding=NULL,font_family=NULL) {
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding)){.vi_parameter_number(padding,"padding",0);patch$grid<-list(left=padding+40,right=padding,top=padding+20,bottom=if(identical(legend,"bottom"))padding+40 else padding,containLabel=TRUE)}
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_line(data=dt,x=XVar,y=YVar,smooth=smooth,show_symbol=show_symbol,line_width=line_width,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
 if(!is.null(design)) chart <- vi_design_apply(chart,design)
 chart
}

Areas <- function(dt,XVar,YVar,smooth=FALSE,show_symbol=FALSE,line_width=2,opacity=.22,stack=NULL,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,design=NULL,padding=NULL,font_family=NULL) {
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding)){.vi_parameter_number(padding,"padding",0);patch$grid<-list(left=padding+40,right=padding,top=padding+20,bottom=if(identical(legend,"bottom"))padding+40 else padding,containLabel=TRUE)}
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_area(data=dt,x=XVar,y=YVar,smooth=smooth,show_symbol=show_symbol,line_width=line_width,opacity=opacity,stack=stack,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
 if(!is.null(design)) chart <- vi_design_apply(chart,design)
 chart
}

Points <- function(dt,XVar,YVar,symbol_size=8,symbol="circle",group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,color_by=NULL,size_by=NULL,color_limits=NULL,size_limits=NULL,size_range=c(6,24),color_scale=NULL,design=NULL,padding=NULL,font_family=NULL) {
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding)){.vi_parameter_number(padding,"padding",0);patch$grid<-list(left=padding+40,right=padding,top=padding+20,bottom=if(identical(legend,"bottom"))padding+40 else padding,containLabel=TRUE)}
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_scatter(data=dt,x=XVar,y=YVar,symbol_size=symbol_size,symbol=symbol,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields,color_by=color_by,size_by=size_by,color_limits=color_limits,size_limits=size_limits,size_range=size_range,color_scale=color_scale)
 if(!is.null(design)) chart <- vi_design_apply(chart,design)
 chart
}

Forest <- function(dt,label,estimate,lower,upper,id=NULL,
                      kind="supplied interval",level=NULL,reference=NULL,
                      title="Supplied effect intervals",x_label=estimate,
                      color="#2563eb",point_size=9,line_width=2,xlim=NULL,
                      metadata=list(),native=list(),controls=NULL) {
 args<-as.list(match.call())[-1L];args[["dt"]]<-NULL
 args<-c(list(data=dt),lapply(args,eval,envir=parent.frame()))
 do.call(vi_forest,args)
}

Ternary <- function(dt,a,b,c,id=NULL,labels=c(a,b,c),
                       title="Supplied compositions",color="#2563eb",point_size=11,
                       grid=TRUE,metadata=list(),native=list(),controls=NULL) {
 args<-as.list(match.call())[-1L];args[["dt"]]<-NULL
 args<-c(list(data=dt),lapply(args,eval,envir=parent.frame()))
 do.call(vi_ternary,args)
}

Surface3D <- function(dt,x,y,z,color=NULL,title=NULL,x_label=x,y_label=y,z_label=z,
                          xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list()) {
 args<-as.list(match.call())[-1L];args[["dt"]]<-NULL
 args<-c(list(data=dt),lapply(args,eval,envir=parent.frame()))
 do.call(vi_surface_3d,args)
}
