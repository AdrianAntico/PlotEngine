# One-call names share the retained hybrid chart and printing lifecycle.

Bars <- function(dt=NULL,XVar=NULL,YVar=NULL,bar_width=NULL,stack=NULL,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,design=NULL,padding=NULL,font_family=NULL,registry=NULL,width=NULL,height=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,orientation=c("vertical","horizontal"),description=NULL,data=NULL,x=NULL,y=NULL,viewport=NULL,display=NULL) {
 .vi_repeat<-.vi_public_recall("Bars")
 if(!is.null(.vi_repeat$chart))return(.vi_repeat$chart)
 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 presented<-.vi_present_groups();if(!is.null(presented))return(presented)
 if(!missing(theme)) {resolved<-.vi_public_theme(theme,design,registry);theme<-resolved$theme;design<-resolved$design;registry<-resolved$registry}

 orientation<-match.arg(orientation)
 physical_native<-NULL
 if(orientation=="horizontal") {
  if(is.null(x_label))x_label<-if(length(YVar)>1L)"Value" else YVar
  if(is.null(y_label))y_label<-XVar
  z<-x_label;x_label<-y_label;y_label<-z
  z<-x_min;x_min<-y_min;y_min<-z;z<-x_max;x_max<-y_max;y_max<-z
  physical_native<-native;native<-list()
 }
 if(is.null(design)&&missing(theme))design<-"nocturne"
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding))patch$grid<-.vi_display_grid(padding,identical(legend,"bottom"))
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_bar(data=dt,x=XVar,y=YVar,bar_width=bar_width,stack=stack,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
 if(!is.null(design)) chart <- vi_design_apply(chart,design,registry)
 chart$specification$orientation<-orientation
 chart$specification$orientation_native<-physical_native
 if(!is.null(width))chart$display$width<-width
 if(!is.null(height))chart$display$height<-height
 if(!is.null(on_click))chart<-vi_customize(chart,on_click=on_click)
 if(!is.null(on_hover))chart<-vi_customize(chart,on_hover=on_hover)
 extra<-Filter(Negate(is.null),mget(c("font_family","x_formatter","y_formatter","secondary_formatter","label_overlap","label_width","description"),envir=environment(),inherits=FALSE))
 if(length(extra)){if(length(native))extra$native<-native;chart<-do.call(vi_customize,c(list(chart=chart),extra))}
 if(!is.null(viewport))chart<-.vi_public_viewport(chart,viewport)
 .vi_design_cache_put(.vi_repeat$key, chart)
}

Lines <- function(dt=NULL,XVar=NULL,YVar=NULL,smooth=TRUE,show_symbol=NULL,line_width=2,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,design=NULL,padding=NULL,font_family=NULL,registry=NULL,width=NULL,height=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,description=NULL,data=NULL,x=NULL,y=NULL,viewport=NULL,display=NULL) {
 .vi_repeat<-.vi_public_recall("Lines")
 if(!is.null(.vi_repeat$chart))return(.vi_repeat$chart)
 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 presented<-.vi_present_groups();if(!is.null(presented))return(presented)
 if(!missing(theme)) {resolved<-.vi_public_theme(theme,design,registry);theme<-resolved$theme;design<-resolved$design;registry<-resolved$registry}

 if(is.null(design)&&missing(theme))design<-"nocturne"
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding))patch$grid<-.vi_display_grid(padding,identical(legend,"bottom"))
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_line(data=dt,x=XVar,y=YVar,smooth=smooth,show_symbol=show_symbol,line_width=line_width,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
 if(missing(line_width)&&is.null(series_options$lineStyle$width)&&!is.null(design))chart<-.vi_theme_default_stroke(chart,length(YVar))
 if(!is.null(design)) chart <- vi_design_apply(chart,design,registry)
 if(!is.null(width))chart$display$width<-width
 if(!is.null(height))chart$display$height<-height
 if(!is.null(on_click))chart<-vi_customize(chart,on_click=on_click)
 if(!is.null(on_hover))chart<-vi_customize(chart,on_hover=on_hover)
 extra<-Filter(Negate(is.null),mget(c("font_family","x_formatter","y_formatter","secondary_formatter","label_overlap","label_width","description"),envir=environment(),inherits=FALSE))
 if(length(extra)){if(length(native))extra$native<-native;chart<-do.call(vi_customize,c(list(chart=chart),extra))}
 if(!is.null(viewport))chart<-.vi_public_viewport(chart,viewport)
 .vi_design_cache_put(.vi_repeat$key, chart)
}

Areas <- function(dt=NULL,XVar=NULL,YVar=NULL,smooth=TRUE,show_symbol=FALSE,line_width=2,opacity=.55,stack=NULL,group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,design=NULL,padding=NULL,font_family=NULL,registry=NULL,width=NULL,height=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,description=NULL,data=NULL,x=NULL,y=NULL,fill_opacity=NULL,area_gradient=NULL,viewport=NULL,display=NULL) {
 .vi_repeat<-.vi_public_recall("Areas")
 if(!is.null(.vi_repeat$chart))return(.vi_repeat$chart)
 if(!is.null(fill_opacity)){if(!missing(opacity))stop("VI_ARGUMENT: supply opacity or fill_opacity, not both",call.=FALSE);.vi_parameter_number(fill_opacity,"fill_opacity",0,1);opacity<-fill_opacity}
 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 presented<-.vi_present_groups();if(!is.null(presented))return(presented)
 if(!missing(theme)) {resolved<-.vi_public_theme(theme,design,registry);theme<-resolved$theme;design<-resolved$design;registry<-resolved$registry}

 if(is.null(design)&&missing(theme))design<-"nocturne"
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding))patch$grid<-.vi_display_grid(padding,identical(legend,"bottom"))
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_area(data=dt,x=XVar,y=YVar,smooth=smooth,show_symbol=show_symbol,line_width=line_width,opacity=opacity,stack=stack,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields)
 if(missing(line_width)&&is.null(series_options$lineStyle$width)&&!is.null(design))chart<-.vi_theme_default_stroke(chart,length(YVar))
 if(!is.null(design)) chart <- vi_design_apply(chart,design,registry)
 if(!is.null(width))chart$display$width<-width
 if(!is.null(height))chart$display$height<-height
 if(!is.null(on_click))chart<-vi_customize(chart,on_click=on_click)
 if(!is.null(on_hover))chart<-vi_customize(chart,on_hover=on_hover)
 extra<-Filter(Negate(is.null),mget(c("font_family","x_formatter","y_formatter","secondary_formatter","label_overlap","label_width","description"),envir=environment(),inherits=FALSE))
 if(length(extra)){if(length(native))extra$native<-native;chart<-do.call(vi_customize,c(list(chart=chart),extra))}
 if(!is.null(area_gradient))chart<-vi_customize(chart,area_gradient=area_gradient,native=native)
 if(!is.null(viewport))chart<-.vi_public_viewport(chart,viewport)
 .vi_design_cache_put(.vi_repeat$key, chart)
}

Points <- function(dt=NULL,XVar=NULL,YVar=NULL,symbol_size=12,symbol="circle",group=NULL,y_axis=NULL,title=TRUE,theme="report",palette=NULL,x_label=NULL,y_label=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,legend="auto",zoom=NULL,labels=NULL,font_size=NULL,background=NULL,foreground=NULL,native=list(),series_options=list(),metadata=list(),controls=NULL,layers=list(),secondary_label=NULL,x_rotate=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,color_by=NULL,size_by=NULL,color_limits=NULL,size_limits=NULL,size_range=c(6,24),color_scale=NULL,design=NULL,padding=NULL,font_family=NULL,registry=NULL,width=NULL,height=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,description=NULL,data=NULL,x=NULL,y=NULL,viewport=NULL,display=NULL) {
 .vi_repeat<-.vi_public_recall("Points")
 if(!is.null(.vi_repeat$chart))return(.vi_repeat$chart)
 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 presented<-.vi_present_groups();if(!is.null(presented))return(presented)
 if(missing(symbol_size)) {
  observed_rows<-nrow(if(inherits(dt,"vi_prepared_data"))dt$data else dt)
  if(length(observed_rows)==1L&&!is.na(observed_rows)&&observed_rows>48L)symbol_size<-9
 }
 if(!missing(theme)) {resolved<-.vi_public_theme(theme,design,registry);theme<-resolved$theme;design<-resolved$design;registry<-resolved$registry}

 if(is.null(design)&&missing(theme))design<-"nocturne"
 if(!length(metadata)&&!inherits(dt,"vi_prepared_data")) {
  if(is.null(x_label))x_label<-XVar
  if(is.null(y_label))y_label<-if(length(YVar)>1L)"Value" else YVar
 }
 if(!is.null(padding)||!is.null(font_family)) {
  patch<-list()
  if(!is.null(padding))patch$grid<-.vi_display_grid(padding,identical(legend,"bottom"))
  if(!is.null(font_family)){.vi_hl_text(font_family,"font_family",FALSE);patch$textStyle$fontFamily<-font_family}
  native<-.vi_object_merge(patch,native)
 }
 chart <- vi_scatter(data=dt,x=XVar,y=YVar,symbol_size=symbol_size,symbol=symbol,group=group,y_axis=y_axis,title=title,theme=theme,palette=palette,x_label=x_label,y_label=y_label,x_min=x_min,x_max=x_max,y_min=y_min,y_max=y_max,legend=legend,zoom=zoom,labels=labels,font_size=font_size,background=background,foreground=foreground,native=native,series_options=series_options,metadata=metadata,controls=controls,layers=layers,secondary_label=secondary_label,x_rotate=x_rotate,tooltip_digits=tooltip_digits,tooltip_formatter=tooltip_formatter,label_by=label_by,tooltip_fields=tooltip_fields,color_by=color_by,size_by=size_by,color_limits=color_limits,size_limits=size_limits,size_range=size_range,color_scale=color_scale)
 if(!is.null(design)) chart <- vi_design_apply(chart,design,registry)
 if(!is.null(width))chart$display$width<-width
 if(!is.null(height))chart$display$height<-height
 if(!is.null(on_click))chart<-vi_customize(chart,on_click=on_click)
 if(!is.null(on_hover))chart<-vi_customize(chart,on_hover=on_hover)
 extra<-Filter(Negate(is.null),mget(c("font_family","x_formatter","y_formatter","secondary_formatter","label_overlap","label_width","description"),envir=environment(),inherits=FALSE))
 if(length(extra)){if(length(native))extra$native<-native;chart<-do.call(vi_customize,c(list(chart=chart),extra))}
 if(!is.null(viewport))chart<-.vi_public_viewport(chart,viewport)
 .vi_design_cache_put(.vi_repeat$key, chart)
}

Forest <- function(dt=NULL,label,estimate,lower,upper,id=NULL,
                      kind="supplied interval",level=NULL,reference=NULL,
                      title="Supplied effect intervals",x_label=estimate,
                      color="#2563eb",point_size=9,line_width=2,xlim=NULL,
                      metadata=list(),native=list(),controls=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,data=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data")
 .vi_repeat<-.vi_public_recall("Forest")
 if(!is.null(.vi_repeat$chart))return(.vi_repeat$chart)
 presented<-.vi_present_groups(series=FALSE, roles=c("label","estimate","lower","upper"))
 if(!is.null(presented))return(presented)
 supplied<-setdiff(names(match.call()),c("","dt","data"))
 if(!is.null(theme))supplied<-union(supplied,c("design","registry"))
 values<-mget(supplied,envir=environment(),inherits=FALSE)
 core<-values[intersect(names(values),names(formals(vi_forest)))]
 core$data<-dt
 chart<-do.call(vi_forest,core)
 if(is.null(height)&&(is.data.frame(dt)||is.matrix(dt))) height<-max(440L, min(780L, as.integer(160+nrow(dt)*52)))
 settings<-values[intersect(names(values),.vi_public_settings)]
 if(!is.null(height)) settings$height<-height
 chart<-do.call(.vi_public_finish,c(list(chart=chart),settings))
 .vi_design_cache_put(.vi_repeat$key, chart)
}

Ternary <- function(dt=NULL,a,b,c,id=NULL,labels=c(a,b,c),
                       title="Supplied compositions",color="#2563eb",point_size=11,
                       grid=TRUE,metadata=list(),native=list(),controls=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,data=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data")
 presented<-.vi_present_groups(series=FALSE,roles=c("a","b","c"))
 if(!is.null(presented))return(presented)
 supplied<-setdiff(names(match.call()),c("","dt","data"))
 if(!is.null(theme))supplied<-union(supplied,c("design","registry"))
 values<-mget(supplied,envir=environment(),inherits=FALSE)
 core<-values[intersect(names(values),names(formals(vi_ternary)))]
 core$data<-dt
 chart<-do.call(vi_ternary,core)
 if(is.null(height)&&(is.data.frame(dt)||is.matrix(dt))&&nrow(dt)<=12L) height<-720
 settings<-values[intersect(names(values),setdiff(.vi_public_settings,"labels"))]
 if(!is.null(height)) settings$height<-height
 do.call(.vi_public_finish,c(list(chart=chart),settings))
}

Surface3D <- function(dt=NULL,x,y,z,color=NULL,title=NULL,x_label=x,y_label=y,z_label=z,
                          xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list(),design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,z_formatter=NULL,camera_distance=180,data=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data")
 supplied<-setdiff(names(match.call()),c("","dt","data"))
 if(!is.null(theme))supplied<-union(supplied,c("design","registry"))
 values<-mget(supplied,envir=environment(),inherits=FALSE)
 core<-values[intersect(names(values),names(formals(vi_surface_3d)))]
 .vi_parameter_number(camera_distance,"camera_distance",40,480)
 core$native<-.vi_object_merge(list(grid3D=list(viewControl=list(distance=camera_distance))),native)
 core$data<-dt
 chart<-do.call(vi_surface_3d,core)
 settings<-values[intersect(names(values),c(.vi_public_settings,"z_formatter"))]
 do.call(.vi_public_finish,c(list(chart=chart),settings))
}
