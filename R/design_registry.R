.vi_area_gradient <- function(color) {
 if(!is.character(color)||length(color)!=1L||!grepl("^#[0-9A-Fa-f]{6}$",color))return(color)
 rgb<-grDevices::col2rgb(color)[,1]
 list(type="linear",x=0,y=0,x2=0,y2=1,colorStops=list(list(offset=0,color=color),list(offset=1,color=paste0("rgba(",paste(rgb,collapse=","),",0)"))))
}
# Explicit immutable values; registries never live in a package/global environment.
.vi_portable <- function(x,path="definition") {
 if(is.null(x) || (typeof(x)=="list" && .Call(C_pe_portable_design,x)))return(invisible(TRUE))
 if(is.function(x)||is.environment(x)||inherits(x,c("JS_EVAL","data.frame"))||isS4(x))
  stop(path,": portable definitions contain JSON values, not code or data tables",call.=FALSE)
 if(is.list(x)) {
  if(!is.null(names(x))&&(anyNA(names(x))||any(!nzchar(names(x)))||anyDuplicated(names(x))))stop(path,": object names must be unique",call.=FALSE)
  for(i in seq_along(x)).vi_portable(x[[i]],paste0(path,"/",i))
 } else if(!(is.character(x)||is.logical(x)||is.numeric(x))||anyNA(x)||
           (is.numeric(x)&&any(!is.finite(x)))||!is.null(attributes(x)))
  stop(path,": use finite plain JSON values; explicit NULL is supported",call.=FALSE)
 invisible(TRUE)
}
vi_design_registry <- function() list(contract="plotengine.designs",version="1.0",entries=list())
.vi_validate_registry <- function(registry) {
 .vi_portable(registry)
 if(!identical(registry$contract,"plotengine.designs")||!identical(registry$version,"1.0")||!is.list(registry$entries))stop("Unsupported design registry",call.=FALSE)
 for(n in names(registry$entries)) {
  z<-registry$entries[[n]]
  if(!identical(z$name,n)||!z$kind%in%c("theme","style","preset","project","user")||is.null(z$version)||!is.list(z$settings)||!is.list(z$native))stop("Malformed design entry: ",n,call.=FALSE)
 }
 invisible(registry)
}
# Cache only successful validations, keyed by the complete serialized value.
.vi_registry_check <- local({
 validated <- list()
 function(registry) {
  if (exists(".pe_curated_registry", inherits=TRUE) && identical(registry, .pe_curated_registry)) return(invisible(registry))
  # In a derived theme the bundled entries have already passed this same check.
  # Preserve the full validation route for unusual containers and duplicate names.
  original <- registry
  entries <- if (is.list(registry) && !is.object(registry)) registry$entries
  if (exists(".pe_curated_registry", inherits=TRUE) && is.list(registry) &&
      !is.object(registry) && is.list(entries) && !is.object(entries) &&
      identical(names(attributes(entries)), "names") &&
      !anyNA(names(entries)) && all(nzchar(names(entries))) && !anyDuplicated(names(entries))) {
    known <- .pe_curated_registry$entries
    keep <- !vapply(names(entries), function(name)
      !is.null(known[[name]]) && identical(entries[[name]], known[[name]],
        num.eq=FALSE, single.NA=FALSE), logical(1))
    registry$entries <- entries[keep]
  }
  key <- serialize(registry, NULL, version=3L)
  if (!any(vapply(validated, identical, logical(1), key))) {
   .vi_validate_registry(registry)
   validated <<- head(c(list(key), validated), 8L)
  }
  invisible(original)
 }
})
vi_design_register <- function(registry,name,settings=list(),native=list(),
 kind=c("preset","theme","style","project","user"),version="1.0",replace=FALSE,extends=NULL) {
 .vi_registry_check(registry);.vi_hl_text(name,"name",FALSE);.vi_hl_text(version,"version",FALSE)
 if(!is.null(extends)) {
  parent<-vi_design_inspect(registry,extends)
  if(missing(kind))kind<-parent$kind
  settings<-.vi_object_merge(parent$settings,settings);native<-.vi_object_merge(parent$native,native)
 }
 kind<-match.arg(kind);.vi_hl_named(settings,"settings");.vi_hl_named(native,"native")
 .vi_portable(settings);.vi_portable(native)
 if(name%in%names(registry$entries)&&!isTRUE(replace))stop("Design already registered; explicit replace=TRUE is required",call.=FALSE)
 # Validate semantic settings once, without chart/data construction.
 do.call(vi_design,settings)
 registry$entries[[name]]<-list(name=name,kind=kind,version=version,settings=settings,native=native)
 registry$entries<-registry$entries[sort(names(registry$entries),method="radix")]
 registry
}
vi_design_inspect <- function(registry,name=NULL) {
 .vi_registry_check(registry)
 if(is.null(name))return(registry$entries)
 if(!name%in%names(registry$entries))stop("Unknown design: ",name,". Supported designs: ",paste(names(registry$entries),collapse=", "),call.=FALSE)
 registry$entries[[name]]
}
vi_design_export <- function(registry,path=NULL) {
 .vi_registry_check(registry)
 text<-jsonlite::toJSON(registry,auto_unbox=TRUE,null="null",digits=17,pretty=FALSE)
 if(!is.null(path)) {
  if(file.exists(path))stop("Design export refuses an existing file",call.=FALSE)
  writeLines(text,path,useBytes=TRUE)
 }
 as.character(text)
}
vi_design_import <- function(text=NULL,path=NULL) {
 if(!is.null(path)) {if(!is.null(text))stop("Choose JSON text or path",call.=FALSE);text<-paste(readLines(path,warn=FALSE,encoding="UTF-8"),collapse="\n")}
 if(length(text)!=1L||!is.character(text))stop("Supply JSON text",call.=FALSE)
 registry<-jsonlite::fromJSON(text,simplifyVector=FALSE)
 # Normalize JSON arrays for scalar/vector semantic settings at their consumer.
 .vi_registry_check(registry)
 for(z in registry$entries)do.call(vi_design,z$settings)
 registry
}
vi_design <- function(mode=c("light","dark"),colors=NULL,
 harmony=c("preferred","monochromatic","analogous","complementary","contrasting"),
 fill=c("flat","gradient"),style=c("professional","minimal","presentation","scientific"),
 font_family=NULL,font_size=NULL,contrast=c("standard","high"),
 spacing=c("normal","compact","roomy"),labels=c("auto","none","all"),
 interaction=c("interactive","quiet"),native=list()) {
 mode<-match.arg(mode);harmony<-match.arg(harmony);fill<-match.arg(fill);style<-match.arg(style)
 contrast<-match.arg(contrast);spacing<-match.arg(spacing);labels<-match.arg(labels);interaction<-match.arg(interaction)
 if(is.list(colors))colors<-unlist(colors,use.names=FALSE)
 if(!is.null(colors)){if(!is.character(colors)||!length(colors))stop("colors must be a color vector",call.=FALSE);grDevices::col2rgb(colors)}
 if(!is.null(font_size)).vi_parameter_number(font_size,"font_size",8,72)
 .vi_hl_text(font_family,"font_family");.vi_hl_named(native,"native")
 list(mode=mode,colors=colors,harmony=harmony,fill=fill,style=style,font_family=font_family,font_size=font_size,
 contrast=contrast,spacing=spacing,labels=labels,interaction=interaction,native=native)
}
.vi_design_palette <- function(design) {
 colors<-design$colors
 if(is.null(colors)||identical(design$harmony,"preferred"))return(colors)
 hsv<-grDevices::rgb2hsv(grDevices::col2rgb(colors[[1L]]),maxColorValue=255);h<-hsv[1L];s<-hsv[2L];v<-hsv[3L]
 offsets<-switch(design$harmony,monochromatic=rep(0,5),analogous=c(-1,-.5,0,.5,1)/6,
 complementary=c(0,.5,0,.5,0),contrasting=c(0,.4,.8,.2,.6))
 sat<-if(design$harmony=="monochromatic")seq(.25,max(.45,s),length.out=5) else rep(max(.4,s),5)
 grDevices::hsv((h+offsets)%%1,sat,max(.55,v))
}
vi_design_apply <- function(chart,design=vi_design(),registry=NULL,native=list()) {
 if(inherits(chart,"pe_reader_panel"))return(chart)
 if(inherits(chart,"vi_visualization")&&identical(chart$specification[["orientation"]],"horizontal")) {
  chart$specification$orientation<-NULL
  out<-vi_design_apply(chart,design,registry,native);out$specification$orientation<-"horizontal";return(.vi_resolution_store(out))
 }
 if(inherits(chart,"vi_proxy"))return(.vi_proxy_restyle(chart,design=design,registry=registry,native=native))
 if(inherits(design,"vi_theme_ref")) {
  if(!is.null(registry))stop("VI_THEME: a theme value already carries its registry",call.=FALSE)
  registry<-design$registry;design<-design$name
 }
 reference<-design
 if(is.character(design)) {
  if(is.null(registry))registry<-vi_designs()
  entry<-vi_design_inspect(registry,design)
  authored<-entry$settings
  if(entry$kind=="theme") {
   if(is.null(authored$colors)&&!is.null(entry$native$color))authored$colors<-unlist(entry$native$color,use.names=FALSE)
   if(is.null(authored$font_family))authored$font_family<-entry$native$textStyle$fontFamily
   if(is.null(authored$font_size))authored$font_size<-entry$native$textStyle$fontSize
  }
  design<-do.call(vi_design,authored)
  if(entry$kind!="theme") {
   design$native<-.vi_object_merge(entry$native,design$native)
   .vi_hl_named(design$native,"native")
  }
 } else design<-do.call(vi_design,design)
 .vi_hl_named(native,"native")
 if(inherits(chart,"vi_tabs")) {
  chart$widgets<-lapply(chart$widgets,vi_design_apply,design=reference,registry=registry,native=native);return(chart)
 }
 if(inherits(chart,c("vi_board","vi_sections")))return(.vi_display_map(chart,function(w)vi_design_apply(w,reference,registry,native=native)))
 if(inherits(chart,"plotengine"))return(.vi_widget_transform(chart,function(x)vi_design_apply(x,reference,registry,native=native)))

 option<-if(inherits(chart,"vi_visualization"))vi_plot_option(chart) else chart$option
 if(!is.list(option))stop("Use a retained or native VI chart",call.=FALSE)
 config<-if(inherits(chart,"vi_visualization"))chart$specification$configuration else NULL
 if(inherits(chart,"vi_chart")&&is.character(chart$presentation_native$color)){design$colors<-chart$presentation_native$color;design$harmony<-"preferred"}
 if(!is.null(config$palette))design$colors<-config$palette
 if(!is.null(config$palette))design$harmony<-"preferred"
 if(!is.null(config$font_size))design$font_size<-config$font_size
 if(exists("entry",inherits=FALSE)&&entry$kind=="theme") {
  if(is.null(config$background)&&is.null(design$native$backgroundColor)&&!is.null(entry$native$backgroundColor))design$native$backgroundColor<-entry$native$backgroundColor
 }
 dark<-design$mode=="dark"
 if(is.null(design$font_family))design$font_family<-if(design$style=="scientific")"Georgia, serif" else "system-ui, sans-serif"
 fg<-if(!is.null(config$foreground))config$foreground else if(design$contrast=="high"){if(dark)"#ffffff" else "#000000"} else if(dark)"#f1f5f9" else "#14253d"
 if(is.null(config$foreground)&&exists("entry",inherits=FALSE)&&entry$kind=="theme"&&!is.null(entry$native$textStyle$color))fg<-entry$native$textStyle$color
 patch<-list(backgroundColor=if(!is.null(config$background))config$background else if(dark)"#0f172a" else "#ffffff",
  textStyle=list(color=fg),title=list(width="92%",textStyle=list(color=fg,overflow="break",lineHeight=20,textShadowBlur=0,textShadowColor="transparent",textShadowOffsetX=0,textShadowOffsetY=0),subtextStyle=list(color=if(dark)"#e2e8f0" else "#52657a",overflow="break",lineHeight=16)),
  legend=list(textStyle=list(color=fg)),tooltip=list(backgroundColor=if(dark)"#172337" else "#ffffff",textStyle=list(color=fg)),
  toolbox=list(show=TRUE,right=20,top=18,itemSize=15,feature=list(saveAsImage=list(title="Save image",pixelRatio=2))))
 # Generated wrapping follows the resolved theme font; authored metrics are
 # merged later and remain authoritative.
 if(exists("entry",inherits=FALSE)&&entry$kind=="theme") {
  face<-entry$native$title$textStyle
  if(is.numeric(face$fontSize)&&length(face$fontSize)==1L&&is.finite(face$fontSize))
   patch$title$textStyle$lineHeight<-if(is.null(face$lineHeight))face$fontSize*1.2 else face$lineHeight
 }
 paper<-if(!is.null(config$background))config$background else if(dark)"#0f172a" else "#ffffff"
 if(is.character(design$native$backgroundColor)&&length(design$native$backgroundColor)==1L&&!is.na(design$native$backgroundColor)&&nzchar(design$native$backgroundColor))paper<-design$native$backgroundColor
 if(is.list(native)&&is.character(native$backgroundColor)&&length(native$backgroundColor)==1L&&!is.na(native$backgroundColor)&&nzchar(native$backgroundColor))paper<-native$backgroundColor
 if(!is.null(design$font_family)) {
  patch$textStyle$fontFamily<-design$font_family
  patch$title$textStyle$fontFamily<-design$font_family;patch$title$subtextStyle$fontFamily<-design$font_family
  patch$legend$textStyle$fontFamily<-design$font_family;patch$tooltip$textStyle$fontFamily<-design$font_family
 }
 if(is.null(design$font_family)&&design$style=="scientific")patch$textStyle$fontFamily<-"Georgia, serif"
 size<-if(!is.null(design$font_size))design$font_size else if(design$style=="presentation")18 else 13
 patch$textStyle$fontSize<-size
 if(design$contrast=="high")patch$textStyle$color<-fg
 palette<-.vi_design_palette(design)
 if(design$fill=="gradient") {
  if(is.null(palette))palette<-if(is.character(option$color))option$color else c("#1d4e89","#e07a2f","#0e8f7a")
  patch$color<-lapply(palette,.vi_bar_gradient)
 } else if(!is.null(palette))patch$color<-unname(palette)
 part_types<-vapply(.vi_config_components(option$series),function(s) if(is.character(s$type)) s$type else "", "")
 if(length(palette)&&any(part_types %in% c("pie","funnel","gauge","treemap","sunburst","sankey","graph"))) patch$color<-as.list(unname(palette))
 if(!is.null(option$grid3D))patch$toolbox$show<-FALSE
 if(inherits(chart,"vi_chart")&&length(option$toolbox))patch$toolbox<-.vi_object_merge(patch$toolbox,option$toolbox)
 patch$animation<-design$interaction=="interactive"
 patch$tooltip$show<-design$interaction=="interactive"
 if(design$interaction=="quiet"){patch$dataZoom<-vi_clear();patch$toolbox<-list(show=FALSE)}
 gap<-switch(design$spacing,compact=24,roomy=64,normal=44)
 if(!is.null(option$grid3D))patch$grid3D<-list(axisLabel=list(color=fg,fontSize=size),nameTextStyle=list(color=fg,fontSize=size))
 if(!is.null(option$grid)){
  top<-.vi_caption_room(if(is.list(option$title))option$title$subtext else NULL,size,gap+20)
  if(!identical(design$interaction,"quiet"))top<-max(top,126)
  patch$grid<-list(left=gap,right=gap,top=top,bottom=gap,containLabel=FALSE,outerBoundsMode="same",outerBoundsContain="all")
  cmap<-Filter(function(m)identical(m$id,"vi-color")&&!isFALSE(m$show),.vi_config_components(option$visualMap))
  native_grid<-if(is.list(config))config$native$grid else NULL
  if(length(cmap)) {
   if(identical(cmap[[1L]]$orient,"vertical")) { if(is.null(native_grid$right))patch$grid$right<-max(patch$grid$right,136) }
   else if(is.null(native_grid$bottom))patch$grid$bottom<-max(patch$grid$bottom,112)
  }
  transition_matrix<-any(vapply(.vi_config_components(option$series),function(s) is.list(s)&&identical(s$id,"transitions"),logical(1)))
  if(isTRUE(transition_matrix)) {
   for(key in c("left","right","bottom")) if(is.numeric(option$grid[[key]])&&length(option$grid[[key]])==1L) patch$grid[[key]]<-option$grid[[key]]
   if(is.numeric(option$grid$top)&&length(option$grid$top)==1L&&is.numeric(patch$grid$top)&&length(patch$grid$top)==1L) patch$grid$top<-max(option$grid$top, patch$grid$top)
  }
 }
 axis<-list(axisLabel=list(fontSize=size,hideOverlap=TRUE),splitLine=list(show=design$style!="minimal"))
 axis$axisLabel$color<-fg;axis$nameTextStyle<-list(color=fg,fontSize=size);axis$nameGap<-40
 axis$axisLine<-list(lineStyle=list(color=if(design$contrast=="high"){if(dark)"#e2e8f0" else "#334155"} else "#94a3b8"))
 axis$splitLine$lineStyle<-list(color=if(dark)"#4b6078" else "#e2e8f0",type=if(design$style=="scientific")"solid" else "dashed")
 if(design$style=="presentation")patch$legend$itemGap<-22
 if(design$style=="minimal")patch$legend$itemGap<-8
 if(!is.null(design$font_family)){axis$axisLabel$fontFamily<-design$font_family;axis$nameTextStyle$fontFamily<-design$font_family}
 for(key in intersect(c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D"),names(option))) {
  prior_axis<-option[[key]];single<-!is.null(names(prior_axis))
  axis$nameGap<-if(identical(key,"yAxis")&&any(vapply(.vi_config_components(option$series),function(s)identical(s$type,"heatmap"),logical(1))))64 else if(endsWith(key,"3D"))18 else if(startsWith(key,"x"))48 else 40
  paint_axis<-function(a) {
   # The full generated unit qualifier stays visible, but a rotated one-line
   # compound name can make native outerBounds collapse the value plot.
   # Only generated defaults are painted here; the authored base/native axis
   # is overlaid afterward by the existing design lifecycle.
   if(identical(key,"yAxis")&&isTRUE(a$type%in%c("value","log"))&&
      is.character(a$name)&&length(a$name)==1L&&!is.na(a$name)&&endsWith(a$name," (unit unspecified)"))
    a$name<-sub(" (unit unspecified)","\n(unit unspecified)",a$name,fixed=TRUE)
   ink<-axis;gap<-.vi_theme_calendar_gap(a)
   if(!is.null(gap))ink$nameGap<-gap
   .vi_object_merge(a,ink)
  }
  patch[[key]]<-if(single)paint_axis(prior_axis) else lapply(prior_axis,paint_axis)
 }
 if(any(vapply(.vi_config_components(option$series),function(s) is.list(s)&&identical(s$id,"transitions"),logical(1)))) {
  labels<-c(unlist(option$yAxis$data,use.names=FALSE),unlist(option$xAxis$data,use.names=FALSE))
  longest<-if(length(labels)) max(nchar(as.character(labels))) else 0
  if(is.finite(longest)&&longest>16) {
   if(is.numeric(patch$grid$left)&&length(patch$grid$left)==1L&&patch$grid$left<=95) patch$grid$left<-168
   if(is.list(patch$yAxis)) { patch$yAxis$axisLabel$width<-148; patch$yAxis$axisLabel$overflow<-"break" }
   if(is.list(patch$xAxis)) { patch$xAxis$axisLabel$width<-96; patch$xAxis$axisLabel$overflow<-"break" }
  }
 }
 # Role patches are resolved by the existing configuration owner, without copying
 # supplied series/data into a second native configuration representation.
 series<-list()
 if(design$labels!="auto")series$label<-list(show=design$labels=="all")
 # Replace generated Cartesian fills through the owner's component merge. These
 # are presentation-only patches: data, encode and coordinates are never stored.
 if(inherits(chart,"vi_visualization")&&!is.null(option$series)) {
  ss<-.vi_config_components(option$series);config<-chart$specification$configuration
  colors<-if(length(palette))palette else if(is.character(option$color))option$color else c("#1d4e89","#e07a2f")
  theme_value<-FALSE
  if(identical(chart$specification$type,"line")&&length(ss)==1L&&identical(ss[[1L]]$type,"line")&&is.null(ss[[1L]]$areaStyle)&&is.null(config$palette)&&is.null(chart$specification$design_base_native$visualMap)&&is.null(native$visualMap)&&exists("entry",inherits=FALSE)) {
   y<-ss[[1L]]$encode$y;ramp<-entry$native$visualMap$inRange$color
   values<-if(is.character(y)&&length(y)==1L)chart$prepared$data[[y]] else NULL
   if(is.numeric(values)&&length(ramp)) {
    values<-values[is.finite(values)]
    if(length(values)) {
     chart$specification$theme_value<-list(colors=ramp)
     patch$visualMap<-list(inRange=list(color=ramp))
     theme_value<-TRUE
    }
   }
  }
  patch$series<-lapply(seq_along(ss),function(i){
   item<-ss[[i]];z<-list(type=item$type)
   if(!is.null(item$name))z$name<-item$name
   explicit_color<-config$native_series$itemStyle$color
   if(!is.null(item$name)&&!is.null(config$series[[item$name]]$color))explicit_color<-config$series[[item$name]]$color
   parts<-chart$specification$composition$series
   component<-if(length(parts)>=i)parts[[i]] else NULL
   if(!is.null(component$options$itemStyle$color))explicit_color<-component$options$itemStyle$color
   if(identical(item$type,"line")&&!is.null(config$native_series$lineStyle$color))explicit_color<-config$native_series$lineStyle$color
   if(!is.null(component$options$lineStyle$color))explicit_color<-component$options$lineStyle$color
   on_color<-theme_value
   if(!is.null(option$visualMap))for(m in .vi_config_components(option$visualMap))if(identical(m$id,"vi-color")){
    idx<-unlist(m$seriesIndex);if(is.numeric(idx)&&(i-1L)%in%as.integer(idx))on_color<-TRUE
   }
   if(theme_value&&is.null(explicit_color)){z$itemStyle<-list(color=vi_null());z$lineStyle<-list(color=vi_null())}
   if(item$type%in%c("bar","line","scatter")&&is.null(explicit_color)&&!on_color) {
    col<-colors[[(i-1)%%length(colors)+1]]
    z$itemStyle<-list(color=if(design$fill=="gradient"&&item$type=="bar").vi_bar_gradient(col) else col)
    if(item$type=="line") {
     z$lineStyle<-list(color=col)
     if(!is.null(item$areaStyle)) {
      # A supplied density stays a translucent wash of its line color.
      density<-inherits(chart,"vi_visualization")&&identical(chart$specification$distribution,"density")
      z$areaStyle<-list(color=if(!density&&design$fill=="gradient").vi_area_gradient(col) else col)
     }
    }
   }
   if(identical(item$type,"boxplot")&&is.null(explicit_color)&&!on_color) {
    col<-colors[[(i-1)%%length(colors)+1]]
    z$itemStyle<-list(color=grDevices::adjustcolor(col, alpha.f=0.48), borderColor=col, borderWidth=1.5)
   }
   if(identical(item$type,"candlestick")) {
    marks<-.vi_candle_marks(paper, colors)
    authored<-chart$specification$settings$series_options$itemStyle
    if(!is.list(authored))authored<-list()
    # The resolved native option also contains the preceding theme's paint.
    # Only the retained authored base can veto a refreshed theme palette.
    authored_native<-chart$specification$design_base_native
    native_series<-if(!is.null(authored_native))authored_native$series else if(is.list(config))config$native$series else list()
    if(is.null(native_series))native_series<-list()
    native_one<-if(!is.null(names(native_series)))native_series else if(length(native_series))native_series[[min(i,length(native_series))]] else list()
    native_style<-if(is.list(native_one)&&is.list(native_one$itemStyle))native_one$itemStyle else list()
    if(is.null(z$itemStyle))z$itemStyle<-list()
    for(key in c("color","color0","borderColor","borderColor0","borderWidth")) {
     if(is.null(authored[[key]])&&is.null(native_style[[key]]))z$itemStyle[[key]]<-marks[[key]]
    }
   }
   if(identical(item$type,"custom")&&identical(item$name,"Supplied bin counts")&&is.null(explicit_color)&&!on_color) {
    col<-colors[[(i-1)%%length(colors)+1]]
    z$itemStyle<-list(color=if(identical(design$fill,"gradient")).vi_bar_gradient(col) else col, borderColor=paper, borderWidth=1)
   }
   z$label<-list(color=if(is.null(config$labels$color))fg else config$labels$color,fontFamily=design$font_family,fontSize=if(is.null(config$labels$size))size else config$labels$size)
   if(design$labels!="auto"&&is.null(config$labels$show))z$label$show<-design$labels=="all"
   if(identical(item$type,"heatmap")){
    reading<-item$label$formatter
    if(is.character(reading)&&length(reading)==1L&&
       ((grepl("/*viReading*/",reading,fixed=TRUE)&&grepl('kind="number"',reading,fixed=TRUE))||grepl("/*viHeatCell*/",reading,fixed=TRUE)))
     z$label$formatter<-.vi_heat_cell_formatter()
    # Readings retain contrast across the continuous ramp without altering cells.
    z$label$backgroundColor<-paper
    z$label$padding<-c(1,2)
    z$label$borderRadius<-2
    z$label$textBorderWidth<-0
   }
   if(identical(item$type,"bar")&&!identical(design$labels,"none")){
    z$label$textBorderWidth<-3
    z$label$textBorderColor<-if(dark)"#0f172a" else "#ffffff"
    z$labelLayout<-.vi_label_layout()
   }
   if(identical(item$type,"bar")&&design$style%in%c("scientific","minimal"))z$itemStyle$borderRadius<-c(0,0,0,0)
   if(identical(item$type,"bar")&&identical(design$style,"presentation")&&is.null(item$barMaxWidth))z$barMaxWidth<-72
   if(identical(item$type,"line")&&identical(design$style,"scientific")) {
    explicit_symbol<-!is.null(config$native_series$symbol)||(!is.null(component)&&!is.null(component$options$symbol))
    explicit_show<-!is.null(config$native_series$showSymbol)||(!is.null(component)&&!is.null(component$options$showSymbol))
    explicit_width<-!is.null(config$native_series$lineStyle$width)||(!is.null(component)&&!is.null(component$options$lineStyle$width))
    if(!explicit_symbol)z$symbol<-"emptyCircle"
    if(!explicit_show)z$showSymbol<-isTRUE(item$showSymbol)
    if(!explicit_width){if(is.null(z$lineStyle))z$lineStyle<-list();z$lineStyle$width<-2.25}
   }
   if(identical(item$type,"scatter")&&identical(design$style,"minimal")) {
    explicit_size<-!is.null(config$native_series$symbolSize)||(!is.null(component)&&!is.null(component$options$symbolSize))
    if(!explicit_size)z$symbolSize<-6
   }
   if(identical(item$type,"scatter")) {
    explicit_border<-!is.null(config$native_series$itemStyle$borderColor)||(!is.null(component)&&!is.null(component$options$itemStyle$borderColor))
    if(!explicit_border&&is.character(paper)&&length(paper)==1L&&!is.na(paper)&&nzchar(paper)){
     if(is.null(z$itemStyle))z$itemStyle<-list()
     z$itemStyle$borderColor<-paper
    }
   }
   if(identical(item$type,"heatmap")) {
    if(design$style%in%c("scientific","minimal")) {
     font<-design$font_family
     if(is.null(font)&&identical(design$style,"scientific"))font<-"Georgia, serif"
     if(!is.null(font))z$label$fontFamily<-font
    }
    if(identical(design$style,"presentation"))z$label$fontSize<-max(if(is.numeric(z$label$fontSize))z$label$fontSize else size,14)
   }
   if(item$type%in%c("graph","tree","sankey")) {
    current<-if(is.numeric(z$label$fontSize))z$label$fontSize else size
    z$label$fontSize<-max(11,current-1)
   }
   if(identical(item$type,"funnel")&&is.null(item$itemStyle$borderColor)&&is.character(paper)&&length(paper)==1L&&!is.na(paper)&&nzchar(paper)) {
    if(is.null(z$itemStyle))z$itemStyle<-list()
    z$itemStyle$borderColor<-paper
    if(is.null(item$itemStyle$borderWidth))z$itemStyle$borderWidth<-2
   }
   if(item$type%in%c("treemap","sunburst")) {
    previous_fg<-if(is.character(option$textStyle$color)&&length(option$textStyle$color)==1L) option$textStyle$color else NULL
    previous_paper<-if(is.character(option$backgroundColor)&&length(option$backgroundColor)==1L) option$backgroundColor else NULL
    hierarchy_ink<-if(identical(item$type,"treemap")) list(color=fg,textBorderColor=paper,textBorderWidth=3) else list(color=fg,backgroundColor=paper,padding=list(2,3),borderRadius=3,textBorderWidth=0)
    z$label<-.vi_object_merge(if(is.null(z$label))list() else z$label,hierarchy_ink)
    # Dense hierarchies step the leaf type down to 10 or 11. Keep that step.
    if(is.null(config$labels$size)&&is.numeric(item$label$fontSize)&&length(item$label$fontSize)==1L&&item$label$fontSize%in%c(10,11))
      z$label$fontSize<-item$label$fontSize
    if(is.null(item$levels)||.vi_hierarchy_generated_levels(item$levels)) {
     cols<-if(is.character(colors)) unname(colors) else unname(unlist(colors,use.names=FALSE))
     roots<-if(is.list(item$data)) length(item$data) else 1L
     z$levels<-if(identical(item$type,"treemap")) .vi_treemap_levels(cols, paper) else .vi_sunburst_levels(cols, paper, .vi_hierarchy_min_angle(item$data), roots)
    }
    if(is.null(item$itemStyle$borderColor)||identical(item$itemStyle$borderColor, previous_paper))
      z$itemStyle$borderColor<-paper
    border_now<-item$emphasis$itemStyle$borderColor
    if(is.null(border_now)||identical(border_now, previous_fg))
      z$emphasis$itemStyle<-list(borderColor=fg, borderWidth=if(is.null(item$emphasis$itemStyle$borderWidth)) 1.5 else item$emphasis$itemStyle$borderWidth)
    if(identical(item$type,"treemap")) {
     crumb<-item$breadcrumb$itemStyle$textStyle$color
     if(is.null(crumb)||identical(crumb, previous_fg))
       z$breadcrumb<-list(itemStyle=list(textStyle=list(color=fg), borderWidth=0))
     upper_now<-item$upperLabel$color
     if(is.null(upper_now)||identical(upper_now, previous_fg))
       z$upperLabel<-list(color=fg,textBorderColor=paper,textBorderWidth=3)
    }
   }
   if(identical(item$type,"gauge")&&length(colors)) {
    col<-colors[[1L]]
    track<-col
    if(is.character(paper)&&length(paper)==1L&&grepl("^#[0-9A-Fa-f]{6}$",paper)&&is.character(col)&&length(col)==1L&&grepl("^#[0-9A-Fa-f]{6}$",col)) {
     rgb<-as.numeric((grDevices::col2rgb(paper)*.78+grDevices::col2rgb(col)*.22)/255)
     track<-grDevices::rgb(rgb[1L],rgb[2L],rgb[3L])
    }
    if(is.null(item$progress$itemStyle$color))z$progress<-list(itemStyle=list(color=col))
    if(is.null(item$pointer$itemStyle$color))z$pointer<-list(itemStyle=list(color=fg))
    if(is.null(item$anchor$itemStyle$color))z$anchor<-list(itemStyle=list(color=paper,borderColor=col,borderWidth=2))
    if(is.null(item$axisLine$lineStyle$color))z$axisLine<-list(lineStyle=list(color=list(list(1,track))))
    if(is.null(item$detail$color))z$detail<-list(color=fg)
    if(is.null(item$title$color))z$title<-list(color=fg)
    if(is.null(item$axisLabel$color))z$axisLabel<-list(color=fg)
   }
   z
  })
  if(any(vapply(ss, function(s) identical(s$type, "candlestick"), logical(1)))) {
   if(!identical(patch$toolbox$show, FALSE) && is.null(patch$toolbox$feature$restore))
    patch$toolbox$feature$restore <- list(title = "Reset view")
   # End-positioned numeric names consume header and outer-bound space twice
   # in native Candles. Keep the default value name beside its axis; authored
   # native axis properties are merged after this generated patch.
   paint_candle_value<-function(a).vi_object_merge(a,
    list(nameLocation="middle",nameGap=44,nameTextStyle=list(align="center",verticalAlign="middle")))
   if(is.list(patch$yAxis))patch$yAxis<-if(is.null(names(patch$yAxis)))lapply(patch$yAxis,paint_candle_value) else paint_candle_value(patch$yAxis)
   # The shared axis patch sets the ordinary x title gap. Rotated candle dates need the
   # category name below those labels, and the grid has to keep that room.
   xa<-.vi_config_components(option$xAxis)
   rot<-if(length(xa)&&is.list(xa[[1L]]$axisLabel))xa[[1L]]$axisLabel$rotate else NULL
   rotated<-is.numeric(rot)&&length(rot)==1L&&is.finite(rot)&&rot!=0
   if(is.list(patch$xAxis)) {
    one<-if(is.null(names(patch$xAxis)))patch$xAxis[[1L]] else patch$xAxis
    if(is.list(one)) {
     one$nameLocation<-"middle"
     one$nameGap<-if(rotated)64 else 36
     if(is.null(names(patch$xAxis)))patch$xAxis[[1L]]<-one else patch$xAxis<-one
    }
    if(is.list(patch$grid)&&!is.null(names(patch$grid))&&is.null(native$grid$bottom)) {
     floor_bottom<-if(rotated)108 else 72
     cur<-patch$grid$bottom
     if(is.null(cur)||(is.numeric(cur)&&length(cur)==1L&&cur<floor_bottom))patch$grid$bottom<-floor_bottom
    }
   }
  }
 }
 # Only the existing default sequential heatmap ramp follows the visual identity.
 # Supplied domains, explicit ramps, and native overrides remain authoritative.
 if(!is.null(option$visualMap)) {
  maps<-.vi_config_components(option$visualMap)
  if(length(maps)) {
   text<-list(color=fg,fontFamily=design$font_family,fontSize=size)
   generated_heatmap<-inherits(chart,"vi_visualization")&&identical(chart$specification$family,"heatmap")&&identical(unname(unlist(chart$specification$settings$colors)),c("#e7eef8","#1d4e89"))
   heat_default<-identical(unname(unlist(option$visualMap$inRange$color)),c("#e7eef8","#1d4e89"))
   heat_ramp<-NULL
   if((generated_heatmap||heat_default)&&length(palette)) {
    heat_paper<-if(!is.null(design$native$backgroundColor))design$native$backgroundColor else if(dark)"#0f172a" else "#ffffff"
    rgb<-as.numeric((grDevices::col2rgb(heat_paper)*.88+grDevices::col2rgb(palette[[1L]])*.12)/255)
    heat_ramp<-c(grDevices::rgb(rgb[1L],rgb[2L],rgb[3L]),palette[[1L]])
   }
   point_ramp<-NULL
   cmap<-Filter(function(m)identical(m$id,"vi-color"),maps)
   if(length(cmap)&&is.null(cmap[[1L]]$inRange$color)&&length(palette)) {
    if(identical(cmap[[1L]]$type,"piecewise")) point_ramp<-as.list(unname(palette))
    else if(is.character(palette[[1L]])&&length(palette[[1L]])==1L&&grepl("^#[0-9A-Fa-f]{6}$",palette[[1L]])&&is.character(paper)&&length(paper)==1L&&grepl("^#[0-9A-Fa-f]{6}$",paper)) {
     rgb<-as.numeric((grDevices::col2rgb(paper)*.82+grDevices::col2rgb(palette[[1L]])*.18)/255)
     point_ramp<-c(grDevices::rgb(rgb[1L],rgb[2L],rgb[3L]),palette[[1L]])
    } else point_ramp<-as.list(unname(palette))
   }
   pieces<-lapply(seq_along(maps),function(i){
    z<-list(textStyle=text);m<-maps[[i]]
    if(!is.null(heat_ramp)&&i==1L)z$inRange<-list(color=heat_ramp)
    if(identical(m$id,"vi-color")&&!is.null(point_ramp))z$inRange<-list(color=point_ramp)
    z
   })
   # A single named scale stays one object. A color scale plus a size scale stays a pair.
   single<-length(maps)==1L&&is.list(option$visualMap)&&!is.null(names(option$visualMap))
   if(is.null(patch$visualMap))patch$visualMap<-if(single)pieces[[1L]] else pieces
  }
 }
 # Generated responsive options already contain resolved axis styles. Carry the
 # same curated appearance into those existing branches without moving axes,
 # replacing observations, or overriding the caller's later native media intent.
 # Candlestick responsive rules are generated before quickstart. Storing
 # them as native media makes the later width queries look authored, and the
 # dense slider stays hidden. Caller native media still merges after this patch.
 candle_media<-any(vapply(.vi_config_components(option$series),function(s)is.list(s)&&identical(s$type,"candlestick"),logical(1)))
 if(length(option$media)&&exists("entry",inherits=FALSE)&&entry$kind=="theme"&&!candle_media) {
  patch$media<-lapply(option$media,function(media) {
   if(length(.vi_config_components(option$yAxis))>1L&&!is.null(media$query$maxWidth)&&media$query$maxWidth<=700) {
    # Keep the legend clear of the title/source caption in independent panels.
    media$option$legend$top<-"auto";media$option$legend$bottom<-56
    if(is.null(media$option$grid$bottom)||is.numeric(media$option$grid$bottom))media$option$grid$bottom<-max(112,if(is.null(media$option$grid$bottom))0 else media$option$grid$bottom)
    own<-chart$specification[["design_base_native"]];if(is.null(own))own<-config$native
    if(is.null(own))own<-list()
    own<-.vi_object_merge(own,native)
    for(key in intersect(c("top","bottom","left","right"),names(own$legend)))media$option$legend[[key]]<-own$legend[[key]]
    if(!is.null(own$grid$bottom))media$option$grid$bottom<-own$grid$bottom
   }
   # Responsive wrapping must use the resolved theme's title metrics. A fixed
   # 18px baseline overlaps editorial titles whose font is 30px or larger.
   if(!is.null(media$option$title$textStyle)) {
    face<-entry$native$title$textStyle;if(is.null(face))face<-list()
    authored<-chart$specification[["design_base_native"]]
    if(is.null(authored))authored<-config$native
    if(is.null(authored))authored<-list()
    authored<-.vi_object_merge(authored,native)
    if(!is.null(authored$title$textStyle))face<-.vi_object_merge(face,authored$title$textStyle)
    if(!is.null(config$font_size))face$fontSize<-config$font_size
    size<-face$fontSize
    if(is.numeric(size)&&length(size)==1L) {
     cap<-if(!is.null(media$query$maxWidth)&&media$query$maxWidth<=420)20 else 24
     if(is.null(authored$title$textStyle$fontSize)&&is.null(config$font_size))size<-min(size,cap)
     media$option$title$textStyle$fontSize<-size
     media$option$title$textStyle$lineHeight<-size*1.2
    }
    if(!is.null(authored$title$textStyle$lineHeight))media$option$title$textStyle$lineHeight<-authored$title$textStyle$lineHeight
   }
   for(key in c("xAxis","yAxis"))if(!is.null(media$option[[key]])&&!is.null(design$native[[key]])) {
    appearance<-design$native[[key]][intersect(c("axisLine","axisTick","splitLine"),names(design$native[[key]]))]
    for(part in c("axisLabel","nameTextStyle")) {
     for(property in c("color","fontFamily"))if(!is.null(design$native[[key]][[part]][[property]]))
      appearance[[part]][[property]]<-design$native[[key]][[part]][[property]]
     if(!is.null(config$foreground))appearance[[part]]$color<-config$foreground
    }
    axes<-media$option[[key]];single<-!is.null(names(axes))
    authored<-chart$specification[["design_base_native"]]
    if(is.null(authored))authored<-config$native
    authored_axes<-.vi_config_components(authored[[key]])
    axes<-.vi_config_components(axes)
    axes<-lapply(seq_along(axes),function(i) {
     effective<-appearance
     if(i<=length(authored_axes))for(part in c("axisLabel","nameTextStyle")) {
      own<-authored_axes[[i]][[part]]
      for(property in intersect(c("color","fontFamily"),names(own)))effective[[part]][property]<-list(own[[property]])
     }
     .vi_object_merge(axes[[i]],effective)
    })
    media$option[[key]]<-if(single)axes[[1L]] else axes
   }
   if(length(media$option$series))for(i in seq_along(media$option$series)) {
    part<-media$option$series[[i]];roots<-.vi_config_components(option$series)
    if(i<=length(roots)&&identical(roots[[i]]$type,"pie")&&identical(part$label$position,"inside")) {
     part$label<-.vi_object_merge(part$label,list(color=entry$native$backgroundColor,fontSize=14,fontWeight="600"))
     own<-chart$specification$design_base_native$series
     if(is.null(own))own<-config$native$series
     own<-.vi_config_components(own)
     if(i<=length(own))part$label<-.vi_object_merge(part$label,own[[i]]$label)
     media$option$series[[i]]<-part
    }
   }
   media
  })
 }
 # Existing explicit root intent wins semantic defaults; final native wins both.
 if(exists("entry",inherits=FALSE)&&entry$kind=="theme") {
  theme_paint<-.vi_theme_component_paint(option,entry$native,config,chart$specification$composition$series)
  patch<-.vi_presentation_merge(patch,theme_paint)
 }
 prior<-if(inherits(chart,"vi_visualization")) {
  saved<-chart$specification[["design_base_native"]]
  if(is.null(saved))chart$specification$configuration$native else saved
 } else if(!is.null(chart$presentation_native))chart$presentation_native else if(!is.null(chart$scene$native))chart$scene$native else list()
 # Curated Cartesian appearance must not invent axes for network/flow/radial charts.
 theme_native<-design$native
 # A quiet theme must clear the preceding theme's generated axis glow.
 if(exists("entry",inherits=FALSE)&&entry$kind=="theme")for(key in intersect(c("xAxis","yAxis"),names(option)))for(part in c("axisLabel","nameTextStyle")) {
  reset<-list(textShadowBlur=0,textShadowOffsetX=0,textShadowOffsetY=0)
  paint<-theme_native[[key]][[part]]
  theme_native[[key]][[part]]<-.vi_object_merge(reset,if(is.null(paint))list() else paint)
 }
 # Named caller typography/canvas choices survive theme refresh and reopen.
 # Compile only presentation tokens; preserve the final native escape hatch.
 if(is.list(config)) {
  authored_tokens<-.vi_theme_tokens(list(background=config$background,foreground=config$foreground,font_size=config$font_size),strict_colors=FALSE)
  authored_tokens<-authored_tokens[intersect(names(authored_tokens),c("backgroundColor","textStyle","title","legend","tooltip","xAxis","yAxis","toolbox"))]
  theme_native<-.vi_object_merge(theme_native,authored_tokens)
 }
 for(key in c("xAxis","yAxis"))if(is.null(option[[key]]))theme_native[[key]]<-NULL
 if(exists("entry",inherits=FALSE)&&entry$kind=="theme")theme_native<-.vi_theme_axis_options(option,theme_native)
 explicit<-.vi_object_merge(.vi_object_merge(theme_native,if(is.null(prior))list() else prior),native)
 # A generated point stroke matches the previous paper. Theme edits retint that
 # stroke. An explicit border that differs from the paper stays put.
 if(is.character(paper)&&length(paper)==1L&&!is.na(paper)&&nzchar(paper)) {
  previous<-if(is.character(option$backgroundColor)&&length(option$backgroundColor)==1L) option$backgroundColor else NULL
  retint_stroke<-function(series_native) {
   if(!is.list(series_native)||!length(series_native))return(series_native)
   single<-!is.null(names(series_native))
   parts<-.vi_config_components(series_native)
   types<-.vi_config_components(option$series)
   for(i in seq_along(parts)) {
    if(i>length(types)||!identical(types[[i]]$type,"scatter")||!is.list(parts[[i]]))next
    current<-parts[[i]]$itemStyle$borderColor
    if(is.null(current)||identical(current,previous)) {
     if(is.null(parts[[i]]$itemStyle))parts[[i]]$itemStyle<-list()
     parts[[i]]$itemStyle$borderColor<-paper
    }
   }
   if(single&&length(parts)==1L)parts[[1L]] else parts
  }
  if(!is.null(explicit$series))explicit$series<-retint_stroke(explicit$series)
  if(inherits(chart,"vi_visualization")&&is.list(chart$specification$configuration$native$series))
   chart$specification$configuration$native$series<-retint_stroke(chart$specification$configuration$native$series)
 }
 if(inherits(chart,"vi_visualization")) {
  controls<-chart$specification$controls
  if(is.null(controls))controls<-vi_controls()
  controls$theme<-if(dark)"vi-dark" else "vi"
  if(exists("entry",inherits=FALSE)&&entry$kind=="theme") {
   theme_options<-.vi_theme_axis_options(option,.vi_design_theme_options(entry$native))
   for(key in c("xAxis","yAxis"))if(is.null(option[[key]]))theme_options[[key]]<-NULL
   patch<-.vi_object_merge(theme_options,patch)
   controls$theme<-paste0(entry$name,"@",entry$version)
   controls$register_theme<-list(name=controls$theme,theme=entry$native)
  }
  chart$specification$controls<-controls
  # Install the authored base before validation. The hold flag keeps customize
  # from merging that base a second time. The resolved option then matches the
  # chart design_apply returns, instead of an intermediate spec.
  chart$specification$design_base_native<-.vi_object_merge(if(is.null(prior))list() else prior,native)
  # Customize only needs the current series count to pad a positional patch.
  # In this synchronous theme edit, controls, geometry and stroke paint cannot
  # add a series to an ordinary single Cartesian line, scatter or bar.
  simple <- identical(chart$specification$kind,"cartesian") &&
    length(option$series)==1L && is.list(option$series[[1L]]) &&
    length(option$series[[1L]]$type)==1L && option$series[[1L]]$type %in% c("line","scatter","bar")
  attr(chart,"vi_design_single_series") <- isTRUE(simple)
  attr(chart,"vi_design_hold")<-TRUE
  chart<-vi_customize(chart,theme=vi_config_theme(series=series),native=.vi_presentation_merge(patch,explicit))
  attr(chart,"vi_design_hold")<-NULL
  attr(chart,"vi_design_single_series")<-NULL
  # Keep the small authored design recipe; changing supplied groups/categories
  # must recompute display patches, never reuse old series names or axis data.
  chart$specification$design_recipe<-list(design=reference,registry=registry)
 } else {
  patch<-.vi_object_merge(patch,.vi_design_native_patch(option,design,palette,fg,size,explicit,chart$display$height))
  chart$controls$theme<-if(dark)"vi-dark" else "vi"
  if(exists("entry",inherits=FALSE)&&entry$kind=="theme") {
   theme_options<-.vi_theme_axis_options(option,.vi_design_theme_options(entry$native))
   for(key in c("xAxis","yAxis"))if(is.null(option[[key]]))theme_options[[key]]<-NULL
   explicit<-.vi_object_merge(theme_options,explicit)
   chart$controls$theme<-paste0(entry$name,"@",entry$version)
   chart$controls$register_theme<-list(name=chart$controls$theme,theme=entry$native)
  }
  chart$option<-.vi_native_resolve(option,user=patch)
  if(length(explicit))chart$option<-.vi_native_resolve(chart$option,user=explicit)
  # Authored map labels keep show/color. Theme paper still backs the label so
  # emphasis text stays readable, matching the Python theme painter.
  if(length(chart$option$series)) {
   parts<-.vi_config_components(chart$option$series)
   single<-is.list(chart$option$series)&&!is.null(names(chart$option$series))
   paper<-chart$option$backgroundColor
   if(is.character(paper)&&length(paper)==1L&&!is.na(paper)&&nzchar(paper)) {
    changed<-FALSE
    for(i in seq_along(parts)) if(is.list(parts[[i]])&&identical(parts[[i]]$type,"map")&&is.list(parts[[i]]$label)&&is.null(parts[[i]]$label$backgroundColor)) {
     parts[[i]]$label$backgroundColor<-paper
     if(is.null(parts[[i]]$label$padding))parts[[i]]$label$padding<-list(2L,4L)
     if(is.null(parts[[i]]$label$borderRadius))parts[[i]]$label$borderRadius<-3L
     changed<-TRUE
    }
    if(changed)chart$option$series<-if(isTRUE(single))parts[[1L]] else parts
   }
  }
  chart$option<-.vi_lift_dark_text(chart$option, native=explicit)
  chart$option<-.vi_geometry_guides(chart$option, prior, native)
  chart$option<-.vi_forest_title_media(chart$option,.vi_object_merge(if(is.null(prior))list() else prior,native))
  chart$option<-.vi_parallel_media_overrides(chart$option,.vi_object_merge(if(is.null(prior))list() else prior,native))
  if(!is.null(chart$option$grid3D)) chart$option<-.vi_spatial_reading(chart$option, design, explicit)
  if((!is.null(chart$option$grid3D)||!is.null(chart$option$calendar))&&exists("entry",inherits=FALSE)&&entry$kind=="theme") {
   paint<-.vi_theme_component_paint(chart$option,entry$native,config)
   chart$option<-.vi_native_resolve(chart$option,user=paint)
   chart$option<-.vi_native_resolve(chart$option,user=.vi_object_merge(if(is.null(prior))list() else prior,native))
   authored_calendar<-.vi_object_merge(if(is.null(prior))list() else prior,native)$calendar
   chart$option<-.pe_release_calendar_fill(chart$option, authored_calendar)
  }
  if(!is.null(chart$scene))chart$scene$design<-design
  if(is.list(chart$option))chart$option<-.pe_anchor_line_labels(chart$option, if(is.list(native)) native else list())
 }
 chart
}

# Refresh data-dependent presentation at existing source/composition boundaries.
.vi_design_refresh <- function(chart) {
 if(!inherits(chart,"vi_visualization"))return(chart)
 recipe<-chart$specification[["design_recipe"]];if(is.null(recipe))return(chart)
 controls<-chart$specification$controls
 chart$specification$configuration$native<-chart$specification[["design_base_native"]]
 chart$specification$design_base_native<-NULL;chart$specification$design_recipe<-NULL
 chart<-vi_design_apply(chart,recipe$design,recipe$registry)
 chart$specification$controls<-controls
 chart
}

# Derivation is explicit and immutable; changing one setting retains the rest.
vi_design_modify <- function(design,...,registry=NULL) {
 if(is.character(design))design<-do.call(vi_design,vi_design_inspect(registry,design)$settings)
 patch<-list(...);.vi_hl_named(patch,"design changes")
 for(n in names(patch))design[n]<-list(patch[[n]])
 do.call(vi_design,design)
}
vi_design_update <- function(registry,name,settings=list(),native=list(),version=NULL) {
 entry<-vi_design_inspect(registry,name)
 .vi_hl_named(settings,"settings");.vi_hl_named(native,"native")
 vi_design_register(registry,name,.vi_object_merge(entry$settings,settings),
   .vi_object_merge(entry$native,native),entry$kind,if(is.null(version))entry$version else version,replace=TRUE)
}
vi_design_combine <- function(registry,names) {
 if(!is.character(names)||!length(names)||anyNA(names))stop("Supply design names in precedence order",call.=FALSE)
 settings<-native<-list()
 for(name in names){entry<-vi_design_inspect(registry,name);settings<-.vi_object_merge(settings,entry$settings);native<-.vi_object_merge(native,entry$native)}
 settings$native<-.vi_object_merge(native,if(is.null(settings$native))list() else settings$native)
 do.call(vi_design,settings)
}

# Built-in values use the existing portable design contract and native theme registration.
vi_designs <- local({
  path <- NULL
  previous <- NULL
  registry <- NULL
  function() {
    if (is.null(path)) path <<- system.file("designs", "curated.json", package="PlotEngine", mustWork=TRUE)
    # Every parent in one synchronous publication uses the same installed
    # registry. A new publication still reads the file to pick up replacements.
    scope <- .vi_cfg_env$publication_cache
    if (!is.null(scope) && !is.null(scope$curated_designs)) return(scope$curated_designs)
    content <- readLines(path, warn=FALSE, encoding="UTF-8")
    if (!identical(content, previous)) {
      registry <<- if (identical(content, .pe_curated_content)) .pe_curated_registry else vi_design_import(text=paste(content, collapse="\n"))
      previous <<- content
    }
    if (!is.null(scope)) scope$curated_designs <- registry
    registry
  }
})
# Theme family definitions register with ECharts; they are not root option keys.
.vi_design_theme_options <- function(native) {
 native[setdiff(names(native),c("categoryAxis","valueAxis","timeAxis","logAxis","line","bar","scatter","pie","candlestick","graph","map","gauge","boxplot","radar","funnel","sankey","treemap","sunburst","heatmap","parallel","tree","themeName","dataZoom","visualMap"))]
}


# Reusable public theme values retain the existing portable design contract.
.vi_theme_value <- function(name,extends=NULL,colors=NULL,font_family=NULL,font_size=NULL,settings=list(),native=list()) {
 if(inherits(name,"vi_theme_ref")) {
  if(!is.null(extends)||!is.null(colors)||!is.null(font_family)||!is.null(font_size)||length(settings)||length(native))stop("VI_THEME: supply the parent once",call.=FALSE)
  return(name)
 }
 .vi_hl_text(name,"theme",FALSE)
 if(grepl("\\.json$",name,ignore.case=TRUE)) {
  if(!is.null(extends)||!is.null(colors)||!is.null(font_family)||!is.null(font_size)||length(settings)||length(native))stop("VI_THEME: reopen a file, then derive a named theme",call.=FALSE)
  registry<-vi_design_import(path=name)
  if(length(registry$entries)!=1L)stop("VI_THEME: reusable theme JSON requires exactly one entry",call.=FALSE)
  return(structure(list(name=names(registry$entries)[[1L]],registry=registry),class="vi_theme_ref"))
 }
 registry<-if(inherits(extends,"vi_theme_ref"))extends$registry else vi_designs()
 parent<-if(inherits(extends,"vi_theme_ref"))extends$name else extends
 settings<-.vi_object_merge(settings,Filter(Negate(is.null),list(colors=colors,font_family=font_family,font_size=font_size)))
 if(is.null(parent)&&!length(settings)&&!length(native))vi_design_inspect(registry,name) else {
  if(is.null(parent))parent<-if(name%in%names(registry$entries))name else "studio"
  if(length(native)) {
   inherited<-vi_design_inspect(registry,parent)$settings$native
   settings$native<-.vi_object_merge(if(is.null(inherited))list() else inherited,native[intersect(names(native),c("backgroundColor","textStyle","title","legend","tooltip","xAxis","yAxis","toolbox"))])
  }
  registry<-vi_design_register(registry,name,extends=parent,settings=settings,native=native,replace=name%in%names(registry$entries))
 }
 structure(list(name=name,registry=registry),class="vi_theme_ref")
}
.vi_public_theme <- function(value,design=NULL,registry=NULL) {
 if(is.character(value)&&length(value)==1L&&value%in%c("report","midnight","paper","presentation"))return(list(theme=value,design=design,registry=registry))
 if((!is.character(value)&&!inherits(value,"vi_theme_ref"))||is.null(value))return(list(theme=value,design=design,registry=registry))
 if(!is.null(design))stop("VI_THEME: supply theme or design, not both",call.=FALSE)
 ref<-if(inherits(value,"vi_theme_ref"))value else if(is.character(value)&&!is.null(registry)&&value%in%names(registry$entries))structure(list(name=value,registry=registry),class="vi_theme_ref") else .vi_theme_value(value)
 list(theme="report",design=ref$name,registry=ref$registry)
}
.vi_mapping_aliases <- function(dt,XVar,YVar,data,x,y) {
 if((!is.null(dt)&&!is.null(data))||(!is.null(XVar)&&!is.null(x))||(!is.null(YVar)&&!is.null(y)))stop("VI_ARGUMENT: supply each data/x/y role once",call.=FALSE)
 out<-list(dt=if(is.null(data))dt else data,XVar=if(is.null(x))XVar else x,YVar=if(is.null(y))YVar else y)
 if(any(vapply(out,is.null,logical(1))))stop("VI_MAPPING: supply data, x and y",call.=FALSE)
 out
}

print.vi_theme_ref <- function(x,...) {
 entry<-vi_design_inspect(x$registry,x$name)
 cat("VI theme:",x$name,"\n")
 print(entry[c("settings","native")])
 invisible(x)
}
