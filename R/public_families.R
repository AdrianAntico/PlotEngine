# High-level experiences reuse the retained/native chart and renderer lifecycle.
.vi_public_chart <- function(chart) {
 if(inherits(chart,"vi_chart")&&!inherits(chart,"vi_display_chart"))class(chart)<-c("vi_display_chart",class(chart))
 chart
}
print.vi_display_chart <- function(x,...) {print(vi_render(x),...);invisible(x)}
.vi_public_finish <- function(chart,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,
 labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,
 tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,z_formatter=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list()) {
 # Repeated construction of the same supplied data and the same arguments
 # reuses the finished chart. The key is the pre-design chart plus every
 # argument this finish applies, so a different title or native edit misses.
 cache_key<-NULL
 if(inherits(chart,"vi_visualization")&&is.null(registry)&&!isTRUE(.vi_cfg_env$force_resolve)) {
  cache_key<-.vi_cfg_fingerprint(list(
    prepared=chart$prepared, specification=chart$specification,
    design=design, palette=palette, legend=legend, zoom=zoom, labels=labels,
    font_size=font_size, font_family=font_family, padding=padding,
    background=background, foreground=foreground, tooltip_digits=tooltip_digits,
    tooltip_formatter=tooltip_formatter, description=description, native=native,
    width=width, height=height, x_formatter=x_formatter, y_formatter=y_formatter,
    secondary_formatter=secondary_formatter, z_formatter=z_formatter,
    label_overlap=label_overlap, label_width=label_width,
    on_click=on_click, on_hover=on_hover
  ))
  hit<-.vi_design_cache_get(cache_key)
  if(!is.null(hit))return(hit)
 }
 if(is.null(design))design<-"nocturne"
 if(!is.null(width))chart$display$width<-width
 if(!is.null(height))chart$display$height<-height
 if(!is.null(design))chart<-vi_design_apply(chart,design,registry)
 fields<-setdiff(names(formals(.vi_public_finish)),c("chart","design","registry","width","height"))
 values<-mget(fields,envir=environment(),inherits=FALSE)
 values<-Filter(Negate(is.null),values)
 if(!length(native))values$native<-NULL
 if(length(values))chart<-do.call(vi_customize,c(list(chart=chart),values))
 if(!is.null(width))chart$display$width<-width
 if(!is.null(height))chart$display$height<-height
 chart$option<-.vi_clear_identity_ink(chart$option, drop_color=.vi_native_has_series_color(chart$presentation_native)||.vi_native_has_series_color(native))
 chart<-.vi_public_chart(chart)
 if(!is.null(cache_key))chart<-.vi_design_cache_put(cache_key,chart)
 chart
}

# One role may be passed by its original name or the short public name, not both.
.vi_role <- function(canonical, alias, role, required=TRUE) {
 if(!is.null(canonical)&&!is.null(alias)) stop(paste0("VI_ARGUMENT: supply ", role, " once"), call.=FALSE)
 chosen<-if(is.null(alias)) canonical else alias
 if(isTRUE(required)&&(is.null(chosen)||(is.character(chosen)&&(!length(chosen)||anyNA(chosen)||any(!nzchar(chosen))))))
  stop(paste0("VI_ARGUMENT: supply ", role), call.=FALSE)
 chosen
}


#' Create a supplied-cell Heatmap with chart-aware presentation
#' @param dt,data A supplied table; choose the traditional or familiar data name.
#' @param XVar,YVar,ZVar,x,y,value Supplied categorical x/y and numeric value columns; choose one naming style.
#' @param domain Optional ordered display bounds; no clustering, imputation or normalization is calculated.
#' @param theme,design,registry Existing theme value or design; ordinary calls require no registration.
#' @param cell_border_width,cell_border_color Optional native cell border presentation.
#' @param labels Display supplied values. Omission uses sparse labels and native overlap hiding.
#' @param native Explicit ECharts presentation overrides retain priority.
#' @param title,palette,legend,zoom,font_size,font_family,padding,background,foreground,tooltip_digits,tooltip_formatter,description,on_click,on_hover,x_formatter,y_formatter,secondary_formatter,label_overlap,label_width,width,height Existing shared presentation options; see vi_customize.
#' @return An editable retained VI chart; save with vi_save and reopen with vi_open.
Heatmap <- function(dt=NULL,XVar=NULL,YVar=NULL,ZVar=NULL,title=NULL,domain=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,x=NULL,y=NULL,value=NULL,theme=NULL,cell_border_width=.5,cell_border_color=NULL,group=NULL,display=NULL) {
 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 if(!is.null(value)){if(!is.null(ZVar))stop("VI_ARGUMENT: supply ZVar or value, not both",call.=FALSE);ZVar<-value}
 presented<-.vi_present_groups(series=FALSE, roles=c("XVar","YVar","ZVar"))
 if(!is.null(presented))return(presented)
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}
 .vi_parameter_number(cell_border_width,"cell_border_width",0)
 if(!is.null(cell_border_color)).vi_hl_text(cell_border_color,"cell_border_color",FALSE)
 count<-if(inherits(dt,"vi_prepared_data"))nrow(dt$data) else nrow(dt)
 if(is.null(height)){tab<-if(is.data.frame(dt))dt else dt$data;height<-max(480,min(760,280+length(unique(tab[[YVar]]))*26))}
 chart<-vi_heatmap(dt,XVar,YVar,ZVar,title=title,domain=domain,labels=if(is.null(labels))count<=100L else isTRUE(labels),series_options=list(itemStyle=Filter(Negate(is.null),list(borderWidth=cell_border_width,borderColor=cell_border_color)),emphasis=list(itemStyle=list(borderWidth=2,borderColor="#94a3b8"))))
 native<-.vi_presentation_merge(list(grid=list(top=85,bottom=110,left=70,right=35,containLabel=TRUE),tooltip=list(trigger="item",confine=TRUE),visualMap=list(orient="horizontal",left="center",bottom=18,itemWidth=14,itemHeight=150)),native)
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design", "registry", "palette", "legend", "zoom", "labels", "font_size", "font_family", "padding", "background", "foreground", "tooltip_digits", "tooltip_formatter", "description", "on_click", "on_hover", "x_formatter", "y_formatter", "secondary_formatter", "label_overlap", "label_width", "width", "height", "native"),envir=environment(),inherits=FALSE)))
}

Candles <- function(dt=NULL,XVar=NULL,Open="open",Close="close",Low="low",High="high",title=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),viewport=NULL,data=NULL,x=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data");XVar<-.vi_role(XVar,x,"x")
 presented<-.vi_present_groups(series=FALSE, roles=c("XVar","Open","Close","Low","High"))
 if(!is.null(presented))return(presented)
 chart<-vi_candlestick(dt,XVar,open=Open,close=Close,low=Low,high=High,title=title)
 if(is.null(height)) {
  n<-if(is.data.frame(dt)) nrow(dt) else if(is.list(dt)&&is.data.frame(dt$data)) nrow(dt$data) else NA_integer_
  if(is.numeric(n)&&length(n)==1L&&is.finite(n)) height<-if(n<=12L) 520L else 580L
 }
 chart<-do.call(.vi_public_finish,c(list(chart=chart),mget(c("design", "registry", "palette", "legend", "zoom", "labels", "font_size", "font_family", "padding", "background", "foreground", "tooltip_digits", "tooltip_formatter", "description", "on_click", "on_hover", "x_formatter", "y_formatter", "secondary_formatter", "label_overlap", "label_width", "width", "height", "native"),envir=environment(),inherits=FALSE)))
 if(!is.null(viewport)) chart<-.vi_public_viewport(chart,viewport)
 chart
}

Funnel <- function(dt=NULL,LabelVar=NULL,ValueVar=NULL,title=NULL,sort="none",design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,label=NULL,value=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data");LabelVar<-.vi_role(LabelVar,label,"label");ValueVar<-.vi_role(ValueVar,value,"value")
 presented<-.vi_present_groups(series=FALSE, roles=c("LabelVar","ValueVar"))
 if(!is.null(presented))return(presented)
 chart<-vi_funnel(dt,LabelVar,ValueVar,title=title,sort=sort)
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design", "registry", "palette", "legend", "zoom", "labels", "font_size", "font_family", "padding", "background", "foreground", "tooltip_digits", "tooltip_formatter", "description", "on_click", "on_hover", "x_formatter", "y_formatter", "secondary_formatter", "label_overlap", "label_width", "width", "height", "native"),envir=environment(),inherits=FALSE)))
}

Gauge <- function(dt=NULL,ValueVar=NULL,min=NULL,max=NULL,LabelVar=NULL,title=NULL,columns=3,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,value=NULL,label=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data");ValueVar<-.vi_role(ValueVar,value,"value");LabelVar<-.vi_role(LabelVar,label,"label",required=FALSE)
 if(is.null(min)||is.null(max)) stop("VI_ARGUMENT: supply min and max", call.=FALSE)
 if(is.data.frame(dt)&&nrow(dt)>1L) {
  settings<-mget(.vi_public_settings,envir=environment(),inherits=FALSE)
  return(vi_board(lapply(seq_len(nrow(dt)),function(i)do.call(.vi_public_finish,c(list(chart=vi_gauge(dt[i,,drop=FALSE],ValueVar,min,max,label=LabelVar,title=title)),settings))),columns=columns))
 }
 chart<-vi_gauge(dt,ValueVar,min,max,label=LabelVar,title=title)
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design", "registry", "palette", "legend", "zoom", "labels", "font_size", "font_family", "padding", "background", "foreground", "tooltip_digits", "tooltip_formatter", "description", "on_click", "on_hover", "x_formatter", "y_formatter", "secondary_formatter", "label_overlap", "label_width", "width", "height", "native"),envir=environment(),inherits=FALSE)))
}

.vi_diagnostic_table <- function(dt) {
 if(is.data.frame(dt)) return(dt)
 if(is.list(dt)&&is.data.frame(dt$data)) return(dt$data)
 NULL
}
.vi_finite_numbers <- function(x) {
 if(is.null(x)) return(numeric())
 if(is.factor(x)) x <- as.character(x)
 if(!is.numeric(x)) return(numeric())
 x[is.finite(x)]
}
.vi_series_has_mark <- function(series) {
 if(!is.list(series)||!length(series)) return(FALSE)
 parts <- if(is.null(names(series))) series else list(series)
 any(vapply(parts, function(s) is.list(s)&&!is.null(s$markLine), logical(1)))
}
.vi_axis_bounded <- function(axis) {
 if(!is.list(axis)||!length(axis)) return(FALSE)
 node <- if(is.null(names(axis))) axis[[1L]] else axis
 is.list(node)&&(!is.null(node$min)||!is.null(node$max))
}
.vi_bound_from_ticks <- function(ticks, unit_exp) {
 ticks <- as.integer(round(ticks))
 if (unit_exp >= 0) return(ticks * 10^unit_exp)
 places <- as.integer(-unit_exp)
 sign <- if (ticks < 0) "-" else ""
 body <- abs(ticks)
 scale <- 10^places
 if (body >= scale) {
  as.numeric(sprintf("%s%d.%0*d", sign, body %/% scale, places, body %% scale))
 } else {
  as.numeric(sprintf("%s0.%0*d", sign, places, body))
 }
}
# Display padding only. Two significant figures, expanded away from the data,
# so the axis label is a short decimal. This is not an interval.
.vi_short_outward <- function(value, lower) {
 if (!is.finite(value) || value == 0) return(0)
 unit_exp <- floor(log10(abs(value))) - 1
 scaled <- value / 10^unit_exp
 ticks <- if (isTRUE(lower)) floor(scaled + 1e-8) else ceiling(scaled - 1e-8)
 snapped <- .vi_bound_from_ticks(ticks, unit_exp)
 if (isTRUE(lower) && snapped > value) ticks <- ticks - 1
 if (!isTRUE(lower) && snapped < value) ticks <- ticks + 1
 .vi_bound_from_ticks(ticks, unit_exp)
}
# Presentation only. The residual origin is the constant 0, not a fitted line.
# Calibration and ROC axes use the unit square only when every finite supplied
# coordinate is already inside it.
.vi_diagnostic_presentation <- function(dt, x, y, kind, native) {
 if(is.null(native)) native <- list()
 presentation <- list()
 if(identical(kind,"residuals")&&!.vi_series_has_mark(native$series)) {
  presentation$series <- list(list(markLine=list(silent=TRUE, symbol="none", label=list(show=FALSE), lineStyle=list(type="dashed", width=1.25), data=list(list(yAxis=0)))))
  if(!.vi_axis_bounded(native$yAxis)) {
   table <- .vi_diagnostic_table(dt)
   ys <- if(!is.null(table)&&x%in%names(table)&&y%in%names(table)) .vi_finite_numbers(table[[y]]) else numeric()
   if(length(ys)) {
    lo <- min(min(ys), 0); hi <- max(max(ys), 0); span <- hi-lo
    if(!is.finite(span)||span==0) span <- 1
    presentation$yAxis <- list(min=.vi_short_outward(lo-span*0.06, TRUE), max=.vi_short_outward(hi+span*0.06, FALSE))
   }
  }
 }
 if(kind%in%c("calibration","roc")) {
  table <- .vi_diagnostic_table(dt)
  if(!is.null(table)&&x%in%names(table)&&y%in%names(table)) {
   vals <- c(.vi_finite_numbers(table[[x]]), .vi_finite_numbers(table[[y]]))
   if(length(vals)&&all(vals>=0&vals<=1)) {
    if(!.vi_axis_bounded(native$xAxis)) presentation$xAxis <- list(min=0, max=1)
    if(!.vi_axis_bounded(native$yAxis)) presentation$yAxis <- list(min=0, max=1)
   }
  }
 }
 if(!length(presentation)) return(native)
 .vi_presentation_merge(presentation, native)
}
Diagnostics <- function(dt=NULL,XVar=NULL,YVar=NULL,kind="residuals",title=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,x=NULL,y=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 chart<-vi_diagnostic(dt,XVar,YVar,kind=kind,title=title)
 native<-.vi_diagnostic_presentation(dt,XVar,YVar,kind,native)
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design", "registry", "palette", "legend", "zoom", "labels", "font_size", "font_family", "padding", "background", "foreground", "tooltip_digits", "tooltip_formatter", "description", "on_click", "on_hover", "x_formatter", "y_formatter", "secondary_formatter", "label_overlap", "label_width", "width", "height", "native"),envir=environment(),inherits=FALSE)))
}

Boxes <- function(dt=NULL,LabelVar=NULL,Lower=NULL,Q1=NULL,Median=NULL,Q3=NULL,Upper=NULL,title="Supplied box summaries",id=NULL,outliers=NULL,outlier_id=NULL,outlier_value="value",design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,label=NULL,lower=NULL,q1=NULL,median=NULL,q3=NULL,upper=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data");LabelVar<-.vi_role(LabelVar,label,"label")
 Lower<-.vi_role(Lower,lower,"lower");Q1<-.vi_role(Q1,q1,"q1");Median<-.vi_role(Median,median,"median");Q3<-.vi_role(Q3,q3,"q3");Upper<-.vi_role(Upper,upper,"upper")
 presented<-.vi_present_groups(series=FALSE, roles=c("LabelVar","Lower","Q1","Median","Q3","Upper"))
 if(!is.null(presented))return(presented)
 if(missing(id)) id<-LabelVar
 if(missing(outlier_id)) outlier_id<-id
 z<-.vi_scientific_input(dt,c(Lower,Q1,Median,Q3,Upper),list());.vi_columns(z$data,LabelVar)
 values<-lapply(seq_len(nrow(z$data)),function(i)as.list(unname(vapply(c(Lower,Q1,Median,Q3,Upper),function(n)z$data[[n]][i],numeric(1)))))
 series<-list(list(type="boxplot",name="Supplied summary",data=values,boxWidth=list(8,42),itemStyle=list(borderWidth=1.5),emphasis=list(focus="self")))
 if(!is.null(outliers)) {
  geometry<-vi_prepare_box_geometry(z$data,keys=id,lower=Lower,q1=Q1,median=Median,q3=Q3,upper=Upper,outliers=outliers,outlier_keys=outlier_id,outlier_value=outlier_value,metadata=z$metadata)
  index<-geometry$metadata$geometry$outliers$category_index
  series<-c(series,list(list(type="scatter",name="Supplied outliers",symbolSize=9,data=lapply(seq_along(index),function(i)list(index[i],geometry$tables$outliers[[outlier_value]][i])))))
  z$metadata<-geometry$metadata
 }
 chart<-vi_chart(list(title=list(text=title),tooltip=list(trigger="item",confine=TRUE),xAxis=list(type="category",data=as.list(as.character(z$data[[LabelVar]]))),yAxis=list(type="value"),series=series),metadata=z$metadata)
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}

Scene <- function(nodes,relationships=NULL,groups=NULL,annotations=NULL,title=NULL,layout=NULL,route="orthogonal",selection="multiple",node_width=48,node_height=6,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),relationship_id=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 if(!is.null(relationship_id)&&is.data.frame(relationships)){.vi_columns(relationships,relationship_id);relationships<-data.table::copy(relationships);relationships$id<-relationships[[relationship_id]]}
 if(identical(layout,"none"))layout<-"supplied"
 if(!is.null(layout)&&layout%in%c("force","circular")) {
  if(inherits(nodes,c("vi_relationship_frames","vi_relationship_frame","vi_supplied_frames"))||!is.null(groups)||!is.null(annotations)||!identical(node_width,48)||!identical(node_height,6))stop("VI_SCENE_LAYOUT: native force/circular currently accept plain nodes and relationships without custom scene groups, annotations or node dimensions",call.=FALSE)
  if(is.null(relationships))relationships<-data.table::data.table(source=character(),target=character())
  chart<-vi_network(vi_prepare_network(nodes,relationships),label=if("label"%in%names(nodes))"label" else NULL,layout=layout,series_options=list(selectedMode=if(selection=="none")FALSE else selection),title=title,relationship_id=if(!is.null(relationship_id))"id" else NULL)
  return(do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE))))
 }
 if(is.data.frame(relationships)&&!"id"%in%names(relationships)){relationships<-as.data.frame(relationships);relationships$id<-paste0("relationship-",seq_len(nrow(relationships)))}
 chart<-if(inherits(nodes,c("vi_relationship_frames","vi_relationship_frame","vi_supplied_frames")))vi_process_scene(nodes,title=title,layout=layout,route=route,selection=selection,annotations=annotations,node_width=node_width,node_height=node_height) else vi_scene(nodes,edges=relationships,groups=groups,annotations=annotations,title=title,layout=layout,selection=selection,style=list(route=route,node_width=node_width,node_height=node_height))
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}

#' Supplied coordinates on parallel axes
#'
#' Each selected variable keeps its own axis and its supplied range. No shared scale,
#' normalization, or summary is computed. A missing coordinate is refused because the
#' native lines would otherwise bridge the gap.
#' @param data A table of supplied observations.
#' @param variables Two or more numeric columns, in axis order.
#' @param id Optional identity column. Hover names it. It is not an axis.
#' @param group Optional cohort column. Each supplied label becomes one series.
#' @param labels One display name per variable. Defaults to the column names.
#' @param line_width,opacity Line presentation. Defaults adapt to how many lines share the axes. An explicit value stays.
#' @param native Explicit ECharts fields merge after the theme. `vi_parallel()` still replaces an unnamed axis array.
#' @return An editable chart. Save with vi_save and reopen with vi_open.
Parallel <- function(data=NULL,variables=NULL,id=NULL,group=NULL,title=NULL,labels=NULL,line_width=1.5,opacity=0.45,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),dt=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 if(!is.null(data)&&!is.null(dt)) stop("VI_ARGUMENT: supply data once", call.=FALSE)
 if(is.null(data)) data<-dt
 data<-.vi_role(data,NULL,"data")
 variables<-.vi_role(variables,NULL,"variables")
 presented<-.vi_present_groups(series=TRUE, roles="variables")
 if(!is.null(presented))return(presented)
 if(missing(labels)) labels<-variables
 chart<-vi_parallel(data,variables,id=id,group=group,title=title,labels=labels,line_width=line_width,opacity=opacity)
 settings<-mget(.vi_public_settings,envir=environment(),inherits=FALSE)
 settings$labels<-NULL
 chart<-do.call(.vi_public_finish,c(list(chart=chart),settings))
 if(is.null(native$media)) chart<-.vi_parallel_sync_narrow_names(chart)
 chart
}

Transitions <- function(states,transitions,holding=NULL,populations=NULL,focus=NULL,display=c("board","tabs","single","grid","sections"),columns=2,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 display<-match.arg(display)
 if(display=="single") {
  if(!is.null(holding)||!is.null(populations))stop("VI_TRANSITION: holding/population observations require a board display",call.=FALSE)
  return(do.call(TransitionGraph,c(list(states=states,transitions=transitions,focus=focus,source="from",target="to"),mget(.vi_public_settings,envir=environment(),inherits=FALSE))))
 }
 views<-vi_transition_views(states,transitions,holding,populations,focus)
 settings<-mget(.vi_public_settings,envir=environment(),inherits=FALSE)
 views<-lapply(views,function(chart)do.call(.vi_public_finish,c(list(chart=chart),settings)))
 if(display=="tabs")vi_tabs(views,titles=names(views)) else if(display=="sections")vi_sections(views,titles=names(views)) else {
  panels<-views
  if(is.numeric(height)&&length(height)==1L&&is.finite(height)&&height>0) panels<-lapply(views,function(chart)vi_panel(chart,height=paste0(height,"px")))
  vi_board(panels,columns=columns)
 }
}

Evolution <- function(dt=NULL,XVar=NULL,YVar=NULL,time=NULL,keys=NULL,scenario=NULL,type=c("line","bar","area","scatter"),layers=list(),interval=1000,loop=FALSE,autoplay=FALSE,playback_group=NULL,frame_registry=NULL,index=1L,navigation="auto",frame_order="time",selection=TRUE,title=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),holding=NULL,emphasize=c("none","change"),data=NULL,x=NULL,y=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 time<-.vi_role(time,NULL,"time");keys<-.vi_role(keys,NULL,"keys")
 type<-match.arg(type);emphasize<-match.arg(emphasize);settings<-mget(.vi_public_settings,envir=environment(),inherits=FALSE)
 # A short scatter ensemble is unreadable without the supplied identity on each mark.
 label_key<-if(identical(type,"scatter")&&is.character(keys)&&length(keys)==1L&&!isFALSE(labels)&&is.data.frame(dt)&&keys%in%names(dt)) keys else NULL
 if(!is.null(label_key)&&length(unique(dt[[label_key]]))>24L) label_key<-NULL
 builder<-local({xx<-XVar;yy<-YVar;tt<-type;ll<-layers;ss<-settings;ids<-keys;select<-selection;heading<-title;mark<-label_key
  function(frame){fn<-switch(tt,line=vi_line,bar=vi_bar,area=vi_area,scatter=vi_scatter);chart<-if(is.null(mark)) fn(frame,xx,yy,layers=ll,title=heading) else fn(frame,xx,yy,layers=ll,title=heading,label_by=mark);chart<-do.call(.vi_public_finish,c(list(chart=chart),ss));if(isTRUE(select))chart<-vi_selection(chart,ids,scope="entity");chart}})
 vi_evolution(builder,dt,time=time,keys=keys,scenario=scenario,interval=interval,loop=loop,autoplay=autoplay,playback_group=playback_group,frame_registry=frame_registry,index=index,navigation=navigation,frame_order=frame_order,holding=holding,emphasize=emphasize)
}

.vi_public_settings <- c("design", "registry", "palette", "legend", "zoom", "labels", "font_size", "font_family", "padding", "background", "foreground", "tooltip_digits", "tooltip_formatter", "description", "on_click", "on_hover", "x_formatter", "y_formatter", "secondary_formatter", "label_overlap", "label_width", "width", "height", "native")

Display <- function(...,columns=NULL,height="auto",design=NULL,registry=NULL,link=NULL,link_mode=c("selection","all"),gap="18px",
                    layout=NULL,widths=NULL,breakpoints=list(),ids=NULL,min_column=280,row_height=220,aspects=list(),theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 charts<-list(...)
 if(length(charts)==1L&&is.list(charts[[1L]])&&!inherits(charts[[1L]],c("vi_visualization","vi_chart","htmlwidget","vi_board","vi_tabs","vi_sections")))charts<-charts[[1L]]
 if(is.null(ids)&&!is.null(names(charts))&&all(nzchar(names(charts))))ids<-names(charts)
 if(!is.null(design))charts<-lapply(charts,function(c)vi_design_apply(c,design=design,registry=registry))
 if(is.numeric(gap))gap<-paste0(gap,"px")
 if(is.numeric(min_column))min_column<-paste0(min_column,"px")
 panels<-lapply(charts,function(c){
  h<-if(identical(height,"auto"))"auto" else if(is.numeric(height))paste0(height,"px") else height
  vi_panel(c,height=h)
 })
 vi_board(panels,columns=columns,link=link,link_mode=match.arg(link_mode),gap=gap,min_column=min_column,
          layout=layout,widths=widths,breakpoints=breakpoints,ids=ids,row_height=row_height,adaptive=TRUE,aspects=aspects)
}

Pie <- function(dt=NULL,LabelVar=NULL,ValueVar=NULL,hole=0,rose=FALSE,title=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,label=NULL,value=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data");LabelVar<-.vi_role(LabelVar,label,"label");ValueVar<-.vi_role(ValueVar,value,"value")
 presented<-.vi_present_groups(series=FALSE, roles=c("LabelVar","ValueVar"))
 if(!is.null(presented))return(presented)
 z<-.vi_scientific_input(dt,ValueVar,list());.vi_columns(z$data,LabelVar)
 .vi_parameter_number(hole,"hole",0,90)
 if(!identical(rose,FALSE)&&!rose%in%c("radius","area"))stop("rose must be FALSE, radius or area",call.=FALSE)
 if(is.null(height))height<-560
 if(is.null(title))title<-paste0(toupper(substr(ValueVar,1,1)),substr(ValueVar,2,nchar(ValueVar))," by ",LabelVar)
 outside<-nrow(z$data)<=6L
 series<-list(type="pie",id="vi:pie",radius=c(paste0(hole,"%"),"72%"),center=c("50%","46%"),avoidLabelOverlap=TRUE,
  itemStyle=list(borderWidth=if(hole>0)3 else 2,borderRadius=if(hole>0)8 else 4),
  label=list(show=outside,position="outside",formatter="{b}\n{c}",fontWeight=if(outside)"600" else "500",fontSize=if(outside)13 else 11),
  labelLine=list(show=outside,length=12,length2=10),labelLayout=list(hideOverlap=TRUE),
  emphasis=list(focus="self",scale=TRUE,scaleSize=6),
  data=lapply(seq_len(nrow(z$data)),function(i)list(name=as.character(z$data[[LabelVar]][i]),value=z$data[[ValueVar]][i])))
 if(!identical(rose,FALSE))series$roseType<-rose
 root<-list(title=list(text=title),legend=list(type="scroll",bottom=8,left="center",show=!outside),tooltip=list(trigger="item",confine=TRUE,formatter="{b}: {c}"),toolbox=list(show=TRUE,right=20,top=18,itemSize=15,feature=list(saveAsImage=list(title="Save image",pixelRatio=2),dataView=list(show=TRUE,readOnly=TRUE,title="Data",lang=list("Data","Close","Refresh")),restore=list(title="Reset view"))),aria=list(enabled=TRUE,decal=list(show=FALSE)),series=list(series))
 if(is.null(native$media)&&!isFALSE(labels)&&!identical(legend,"none")&&!isFALSE(legend)) {
  narrow_label<-if(!identical(rose,FALSE)) list(show=TRUE,position="outside",formatter="{b}\n{c}",fontSize=11) else list(show=TRUE,position="inside",formatter="{c}",fontSize=14,fontWeight="600")
  narrow_line<-if(!identical(rose,FALSE)) list(show=TRUE,length=8,length2=6) else list(show=FALSE)
  # The 420 query stays last so a phone-width card uses inside values.
  # A wider card keeps the supplied name outside a smaller pie.
  queries<-list()
  if(identical(rose,FALSE)) queries[[length(queries)+1L]]<-list(query=list(maxWidth=640),option=list(series=list(list(radius=c(paste0(hole,"%"),"54%"),center=c("50%","50%"),label=list(fontSize=12,width=84,overflow="break"),labelLine=list(length=6,length2=6)))))
  queries[[length(queries)+1L]]<-list(query=list(maxWidth=420),option=list(title=list(textStyle=list(width=240,overflow="break"),subtextStyle=list(width=240,overflow="break")),series=list(.vi_object_merge(list(label=narrow_label,labelLine=narrow_line),if(identical(rose,FALSE))list(radius=c(paste0(hole,"%"),"72%"),center=c("50%","52%")) else list())),legend=list(show=TRUE,type="scroll")))
  root$media<-queries
 }
 chart<-vi_chart(root,metadata=z$metadata)
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}

#' Supplied additive hierarchy
#'
#' `roots` must name every parentless id. `additive=TRUE` keeps explicit parent
#' values. Child mass may not exceed the supplied parent. Sibling order is the
#' supplied row order.
#' @param nodes A table with id, parent and value, or an existing prepared hierarchy.
#' @param roots Explicit parentless ids. Required unless `nodes` is already prepared.
#' @param label Optional display-name column. The id remains the identity.
#' @return An editable chart. Save with vi_save and reopen with vi_open.
Treemap <- function(nodes=NULL,roots=NULL,label=NULL,title=NULL,additive=TRUE,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 nodes<-.vi_role(nodes,data,"data")
 if(!inherits(nodes,"vi_prepared_data")) {
  if(is.null(roots)) stop("VI_HIERARCHY: supply explicit roots equal to the parentless ids",call.=FALSE)
  nodes<-vi_prepare_hierarchy(nodes,roots=roots,additive=additive)
 }
 chart<-vi_treemap(nodes,label=label,title=title)
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}
#' @rdname Treemap
Sunburst <- function(nodes=NULL,roots=NULL,label=NULL,title=NULL,additive=TRUE,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 nodes<-.vi_role(nodes,data,"data")
 if(!inherits(nodes,"vi_prepared_data")) {
  if(is.null(roots)) stop("VI_HIERARCHY: supply explicit roots equal to the parentless ids",call.=FALSE)
  nodes<-vi_prepare_hierarchy(nodes,roots=roots,additive=additive)
 }
 chart<-vi_sunburst(nodes,label=label,title=title)
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}

Histogram <- function(dt=NULL,Lower=NULL,Upper=NULL,Count=NULL,closure="unspecified",ClosureVar=NULL,title="Supplied histogram",design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,lower=NULL,upper=NULL,count=NULL,group=NULL,display=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt,data,"data");Lower<-.vi_role(Lower,lower,"lower");Upper<-.vi_role(Upper,upper,"upper");Count<-.vi_role(Count,count,"count")
 presented<-.vi_present_groups(series=FALSE, roles=c("Lower","Upper","Count","closure","ClosureVar"))
 if(!is.null(presented))return(presented)
 z<-.vi_scientific_input(dt,c(Lower,Upper,Count),list())
 if(length(z$metadata$uncertainty))stop("Histogram: supplied interval annotations require their explicit geometry adapter",call.=FALSE)
 closures<-if(is.null(ClosureVar))rep(closure,nrow(z$data)) else { .vi_columns(z$data,ClosureVar);z$data[[ClosureVar]] }
 # One mapped geometry table, reusing the maintained histogram painter. No bins,
 # counts, normalization, sampling or transformations are computed.
 geometry<-data.table::data.table(lower=z$data[[Lower]],upper=z$data[[Upper]],count=z$data[[Count]],closure=closures)
 meta<-list(shape="histogram",source=z$metadata$source,currentness=z$metadata$currentness)
 prepared<-vi_data_snapshot(geometry,meta)
 option<-.vi_histogram_option(prepared,list(group=NULL,title=title,options=list()))
 chart<-vi_chart(option,metadata=z$metadata)
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}

SurfaceViews <- function(dt=NULL,XVar=NULL,YVar=NULL,ZVar=NULL,at_x=NULL,at_y=NULL,x_values=NULL,y_values=NULL,domain=NULL,columns=2,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,x=NULL,y=NULL,z=NULL,group=NULL,display=NULL,title=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 ZVar<-.vi_role(ZVar,z,"z")
 presented<-.vi_present_groups(series=FALSE,roles=c("XVar","YVar","ZVar"))
 if(!is.null(presented))return(presented)
 views<-vi_surface_views(dt,XVar,YVar,ZVar,x_values=x_values,y_values=y_values,at_x=at_x,at_y=at_y,domain=domain)
 # Omitted height uses a taller instrument so a small grid can grow. An explicit height wins.
 instrument<-is.numeric(columns)&&length(columns)==1L&&!is.na(columns)&&columns==2
 if(is.null(height)&&isTRUE(instrument)) height<-720
 settings<-mget(.vi_public_settings,envir=environment(),inherits=FALSE)
 finished<-lapply(views,function(chart)do.call(.vi_public_finish,c(list(chart=chart),settings)))
 if(!is.null(title)) finished[["surface"]]<-vi_customize(finished[["surface"]],title=title)
 if(!isTRUE(instrument)) return(vi_board(finished,columns=columns))
 px<-function(fraction,floor_px,fallback) {
  n<-NA_real_
  if(is.numeric(height)&&length(height)==1L&&is.finite(height)) n<-height
  else if(is.character(height)&&length(height)==1L) n<-suppressWarnings(as.numeric(sub("px$","",height)))
  if(!is.finite(n)) return(paste0(fallback,"px"))
  paste0(max(floor_px,as.integer(round(n*fraction))),"px")
 }
 vi_board(list(
  vi_panel(finished[["surface"]],row=1L,col=1L,colspan=2L,height=px(0.78,360L,480L)),
  vi_panel(finished[["x_section"]],row=2L,col=1L,height=px(0.42,200L,230L)),
  vi_panel(finished[["y_section"]],row=2L,col=2L,height=px(0.42,200L,230L))
 ),columns=2L,gap="0px",frame="instrument")
}

Vectors <- function(dt=NULL,XVar=NULL,YVar=NULL,XEnd=NULL,YEnd=NULL,id=NULL,title="Supplied vectors",design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),data=NULL,x=NULL,y=NULL,xend=NULL,yend=NULL,group=NULL,display=NULL,theme=NULL,aspect="equal") {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 mapped<-.vi_mapping_aliases(dt,XVar,YVar,data,x,y);dt<-mapped$dt;XVar<-mapped$XVar;YVar<-mapped$YVar
 XEnd<-.vi_role(XEnd,xend,"xend");YEnd<-.vi_role(YEnd,yend,"yend")
 presented<-.vi_present_groups(series=FALSE,roles=c("XVar","YVar","XEnd","YEnd"))
 if(!is.null(presented))return(presented)
 chart<-vi_vector_field(dt,XVar,YVar,XEnd,YEnd,id=id,title=title,native=native,aspect=aspect)
 if(is.null(height)&&(is.data.frame(dt)||is.matrix(dt))&&nrow(dt)<=12L) height<-720
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}
