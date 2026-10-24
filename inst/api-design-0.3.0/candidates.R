# Disposable working candidates, not package exports or a shared owner contract.
# All use the SAME qualified0.2.0 data helpers, constructors, themes and renderer.
trial_error <- function(field,message,hint) stop(structure(list(message=paste0(field,": ",message,". ",hint),call=NULL,field=field,hint=hint),class=c("trial_parameter_error","error","condition")))
trial_text <- function(x,field,nullable=TRUE) {
 if(is.null(x)&&nullable)return(invisible(x))
 if(!is.character(x)||length(x)!=1L||is.na(x)||!nzchar(x))trial_error(field,"requires one nonempty string","Use a quoted column name or label")
 invisible(x)
}
trial_axis <- function(label=NULL,rotate=0,grid=TRUE) {
 trial_text(label,"axis label");if(!is.numeric(rotate)||length(rotate)!=1L||!is.finite(rotate)||abs(rotate)>90)trial_error("rotate","must be between -90 and90","Use rotate=30")
 if(!is.logical(grid)||length(grid)!=1L||is.na(grid))trial_error("grid","requires TRUE or FALSE","Use grid=FALSE to hide grid lines")
 structure(list(label=label,rotate=rotate,grid=grid),class="trial_axis")
}
trial_legend <- function(position=c("auto","top","bottom","left","right","none")) structure(list(position=match.arg(position)),class="trial_legend")
trial_tooltip <- function(show=TRUE,digits=NULL) {
 if(!is.logical(show)||length(show)!=1L||is.na(show))trial_error("tooltip show","requires TRUE or FALSE","Use show=FALSE")
 if(!is.null(digits)&&(!is.numeric(digits)||length(digits)!=1L||!is.finite(digits)||digits!=floor(digits)||digits<0||digits>12))trial_error("tooltip digits","requires an integer0..12","This changes display only,not supplied values")
 structure(list(show=show,digits=digits),class="trial_tooltip")
}
trial_style <- function(color=NULL,width=2,dash=c("solid","dashed","dotted"),symbol=c("circle","rect","diamond","none")) {
 trial_text(color,"series color");if(!is.numeric(width)||length(width)!=1L||!is.finite(width)||width<=0)trial_error("series width","must be positive","Use width=3")
 structure(list(color=color,width=width,dash=match.arg(dash),symbol=match.arg(symbol)),class="trial_style")
}
trial_data <- function(group=NULL,action=c("retain","aggregate"),method=NULL,missing=NULL,by=NULL,units=NULL,source=NULL) {
 action<-match.arg(action);trial_text(group,"group");trial_text(method,"method");trial_text(missing,"missing")
 if(action=="retain"&&(!is.null(method)||!is.null(by)||!is.null(missing)))trial_error("data action","retain conflicts with aggregation controls","Choose action='aggregate' with method and missing,or remove those controls")
 if(action=="aggregate"&&(is.null(method)||is.null(missing)))trial_error("aggregate","requires an explicit method and missing policy","For example method='sum',missing='reject'")
 structure(list(group=group,action=action,method=method,missing=missing,by=by,units=units,source=source),class="trial_data")
}
trial_config <- function(title=TRUE,theme="report",palette=NULL,font_size=12,background=NULL,foreground=NULL,
                         x_axis=trial_axis(),y_axis=trial_axis(),secondary_axis=trial_axis(),
                         legend=trial_legend(),tooltip=trial_tooltip(),labels=NULL,zoom=FALSE,
                         series=list(),native_series=list()) {
 out<-structure(list(title=title,theme=theme,palette=palette,font_size=font_size,background=background,foreground=foreground,
  x_axis=x_axis,y_axis=y_axis,secondary_axis=secondary_axis,legend=legend,tooltip=tooltip,labels=labels,zoom=zoom,series=series,native_series=native_series),class="trial_config")
 trial_validate_config(out);out
}
trial_validate_config <- function(x) {
 if(!inherits(x,"trial_config"))trial_error("config","requires trial_config()","Use the configuration constructor for autocomplete")
 allowed<-names(formals(trial_config));if(!identical(sort(names(x)),sort(allowed)))trial_error("config","unknown or missing setting","Recreate with trial_config()")
 if(!is.logical(x$title))trial_text(x$title,"title");if(!x$theme%in%c("report","midnight","paper","presentation"))trial_error("theme","unknown preset","Choose report,midnight,paper or presentation")
 if(!is.numeric(x$font_size)||length(x$font_size)!=1L||!is.finite(x$font_size)||x$font_size<8||x$font_size>72)trial_error("font_size","requires a finite number8..72","Use font_size=14")
 for(n in c("background","foreground"))trial_text(x[[n]],n)
 if(!is.null(x$palette)&&(!is.character(x$palette)||!length(x$palette)||anyNA(x$palette)))trial_error("palette","requires explicit colors","Use c('#1763b1','#d87913')")
 for(n in c("x_axis","y_axis","secondary_axis"))if(!inherits(x[[n]],"trial_axis"))trial_error(n,"requires trial_axis()","Ordinary axis settings need no native ECharts object")
 if(!inherits(x$legend,"trial_legend")||!inherits(x$tooltip,"trial_tooltip"))trial_error("presentation","requires legend/tooltip objects","Use trial_legend() and trial_tooltip()")
 for(n in c("labels","zoom"))if(!(n=="labels"&&is.null(x[[n]]))&&(!is.logical(x[[n]])||length(x[[n]])!=1L||is.na(x[[n]])))trial_error(n,"requires TRUE or FALSE","Use a logical value")
 if(!is.list(x$series)||length(x$series)&& (is.null(names(x$series))||anyDuplicated(names(x$series))||!all(vapply(x$series,inherits,logical(1),"trial_style"))))trial_error("series","requires uniquely named styles","Use list(actual=trial_style(...))")
 if(!is.list(x$native_series)||length(x$native_series)&& (is.null(names(x$native_series))||anyDuplicated(names(x$native_series))))trial_error("native_series","requires named native fields","Advanced presentation passes through the same family/series admission")
 invisible(x)
}
trial_update <- function(config,...) {
 trial_validate_config(config);changes<-list(...);if(is.null(names(changes))||any(!nzchar(names(changes)))||anyDuplicated(names(changes))||any(!names(changes)%in%names(config)))trial_error("configuration update","requires distinct known named settings","Use trial_update(config,title='Local title')")
 for(n in names(changes))config[n]<-changes[n]
 trial_validate_config(config);config
}
trial_prepare <- function(data,x,y,settings) {
 if(!inherits(settings,"trial_data"))trial_error("data settings","requires trial_data()","Choose retain or explicit aggregation")
 if(inherits(data,"vi_prepared_data")) {
  if(settings$action!="retain"||!is.null(settings$units)||!is.null(settings$source))trial_error("prepared data","cannot silently aggregate or replace metadata","Transform raw values through the owner data helpers first")
  vi_validate_data(data);return(data)
 }
 if(settings$action=="aggregate") {
  keys<-if(is.null(settings$by))c(x,settings$group) else settings$by
  if(!setequal(keys,c(x,settings$group)))trial_error("aggregation keys","must preserve x and plotted group for these trials","Prepare extra dimensions explicitly; they cannot be silently joined")
  statistics<-setNames(lapply(y,function(column)list(column=column,method=settings$method)),y)
  p<-vi_group_statistics(data,by=keys,statistics=statistics,missing=settings$missing,units=settings$units,source=settings$source)
 } else {
  units<-if(is.null(settings$units))list() else lapply(names(settings$units),function(n)list(ref=vi_ref(n),unit=unname(settings$units[[n]])))
  p<-vi_prepare_data(data,metadata=list(units=units,source=settings$source))
 }
 if(!is.null(settings$group)) {
  meta<-p$metadata;meta$roles$group<-vi_ref(settings$group);p<-vi_prepare_data(p$data,meta,p$tables)
 }
 p
}
trial_backend <- function(data,x,y,kind,data_settings,types=NULL,axes=NULL,config) {
 trial_validate_config(config)
 p<-trial_prepare(data,x,y,data_settings)
 title<-if(isTRUE(config$title)){if(kind=="sankey")"Supplied flow connections" else paste0(toupper(substr(y[[1]],1,1)),substring(y[[1]],2),if(length(y)>1L)" and supplied measures" else ""," by ",x)} else if(identical(config$title,FALSE))NULL else config$title
 theme<-vi_theme(config$theme,palette=config$palette,font_size=config$font_size,background=config$background,foreground=config$foreground)
 if(kind=="sankey")chart<-vi_sankey(p,weight=y,label=x,title=title,theme=theme,series_options=config$native_series) else {
  xt<-if(inherits(p$data[[x]],c("Date","POSIXct")))"time" else if(is.character(p$data[[x]])||is.factor(p$data[[x]]))"category" else "value"
  if(is.null(types))types<-rep(kind,length(y));if(length(types)==1L)types<-rep(types,length(y));if(is.null(axes))axes<-rep(0L,length(y))
  if(!is.null(data_settings$group)) {
   if(length(y)!=1L)trial_error("grouped mapping","these trials use one measure","Prepare a long measure/series mapping explicitly")
   chart<-vi_grouped(p,x,y,group=data_settings$group,type=types[[1]],x_type=xt,title=title,theme=theme,series_options=config$native_series)
  } else {
   components<-lapply(seq_along(y),function(i)vi_series(y[[i]],types[[i]],axis=axes[[i]],options=config$native_series))
   chart<-vi_compose(p,x,components,x_type=xt,title=title,theme=theme)
  }
 }
 structure(list(chart=chart,config=config),class="trial_chart")
}
trial_option <- function(x) {
 cfg<-x$config;trial_validate_config(cfg);o<-vi_plot_option(x$chart)
 # Front-end compilation of ordinary leaf settings only; no alternative native merge engine.
 for(key in c("xAxis","yAxis"))if(length(o[[key]]))for(i in seq_along(o[[key]])) {
  axis<-if(key=="xAxis")cfg$x_axis else if(i==1L)cfg$y_axis else cfg$secondary_axis
  if(!is.null(axis$label))o[[key]][[i]]$name<-axis$label
  o[[key]][[i]]$axisLabel$rotate<-axis$rotate;o[[key]][[i]]$splitLine$show<-axis$grid
 }
 position<-cfg$legend$position;o$legend$show<-if(position=="auto")length(o$series)>1L else position!="none"
 if(position=="bottom"){o$legend$top<-NULL;o$legend$bottom<-12;o$legend$left<-"center"}
 if(position%in%c("left","right")){o$legend$orient<-"vertical";o$legend$top<-"middle";o$legend[[position]]<-12}
 o$tooltip$show<-cfg$tooltip$show
 if(!is.null(cfg$tooltip$digits))o$tooltip$valueFormatter<-htmlwidgets::JS(sprintf("function(v){return typeof v==='number'&&isFinite(v)?v.toLocaleString(undefined,{maximumFractionDigits:%d}):v;}",cfg$tooltip$digits))
 for(i in seq_along(o$series)) {
  q<-o$series[[i]];if(!is.null(cfg$labels))q$label$show<-cfg$labels else if(q$type=="bar")q$label$show<-TRUE
  style<-if(is.null(q$name))NULL else cfg$series[[q$name]]
  if(!is.null(style)) {
   if(!is.null(style$color)){q$itemStyle$color<-style$color;q$lineStyle$color<-style$color}
   q$lineStyle$width<-style$width;q$lineStyle$type<-style$dash;q$symbol<-style$symbol
  }
  o$series[[i]]<-q
 }
 if(cfg$zoom)o$dataZoom<-vi_zoom_options()$dataZoom
 o
}
trial_widget <- function(x) vi_render(vi_chart(trial_option(x)),vi_data_payload(x$chart$prepared),width="100%",height=720)
trial_save <- function(x,file) htmlwidgets::saveWidget(trial_widget(x),file,selfcontained=FALSE)

# A: explicit ordinary named parameters. Reuse uses idiomatic named lists/do.call.
a_plot <- function(data,x,y,kind="bar",group=NULL,action="retain",method=NULL,missing=NULL,units=NULL,source=NULL,
                    types=NULL,axes=NULL,title=TRUE,theme="report",palette=NULL,font_size=12,background=NULL,foreground=NULL,
                    x_label=NULL,y_label=NULL,secondary_label=NULL,x_rotate=0,grid=TRUE,
                    legend_position="auto",tooltip=TRUE,tooltip_digits=NULL,labels=NULL,zoom=FALSE,
                    series_colors=NULL,series_widths=NULL,series_dashes=NULL,series_symbols=NULL,native_series=list()) {
 settings<-trial_data(group,action,method,missing,units=units,source=source)
 names<-unique(c(names(series_colors),names(series_widths),names(series_dashes),names(series_symbols)))
 styles<-setNames(lapply(names,function(n)trial_style(if(n%in%names(series_colors))series_colors[[n]] else NULL,if(n%in%names(series_widths))series_widths[[n]] else 2,if(n%in%names(series_dashes))series_dashes[[n]] else "solid",if(n%in%names(series_symbols))series_symbols[[n]] else "circle")),names)
 cfg<-trial_config(title,theme,palette,font_size,background,foreground,trial_axis(x_label,x_rotate,grid),trial_axis(y_label,grid=grid),trial_axis(secondary_label,grid=grid),trial_legend(legend_position),trial_tooltip(tooltip,tooltip_digits),labels,zoom,styles,native_series)
 trial_backend(data,x,y,kind,settings,types,axes,cfg)
}
# B: small constructor and reusable typed configuration. One path per setting.
b_plot <- function(data,x,y,kind="bar",data_settings=trial_data(),types=NULL,axes=NULL,config=trial_config()) trial_backend(data,x,y,kind,data_settings,types,axes,config)
# C: common direct arguments; typed config for deeper presentation. Explicit local
# arguments win over the reusable config, including explicit NULL title removal.
c_plot <- function(data,x,y,kind="bar",group=NULL,action="retain",method=NULL,missing=NULL,units=NULL,source=NULL,
                    types=NULL,axes=NULL,title=NULL,theme=NULL,palette=NULL,labels=NULL,config=trial_config()) {
 changes<-list();if(!missing(title))changes["title"]<-list(title);if(!missing(theme))changes["theme"]<-list(theme);if(!missing(palette))changes["palette"]<-list(palette);if(!missing(labels))changes["labels"]<-list(labels)
 if(length(changes))config<-do.call(trial_update,c(list(config=config),changes))
 trial_backend(data,x,y,kind,trial_data(group,action,method,missing,units=units,source=source),types,axes,config)
}
