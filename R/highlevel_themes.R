# Codex-owned high-level presentation. Native renderer and theme registration stay Grok-owned.
.vi_object_merge <- function(base, patch) {
  .vi_hl_named(base,"base options"); .vi_hl_named(patch,"option patch")
  for(n in names(patch)) {
    b <- base[[n]]; p <- patch[[n]]
    objects <- function(z)is.list(z)&&!is.data.frame(z)&&length(z)>0L&&!is.null(names(z))&&all(nzchar(names(z)))
    base[[n]] <- if(objects(b)&&objects(p)) .vi_object_merge(b,p) else p
  }
  base
}
.vi_style_fields <- function(x, allowed, field) {
  .vi_hl_named(x,field)
  bad <- setdiff(names(x),allowed)
  if(length(bad)) .vi_chart_stop("PRESENTATION_FIELD",field,paste("not a presentation field:",paste(bad,collapse=", ")))
  x
}
.vi_theme_check <- function(x) {
  if(!inherits(x,"vi_theme_spec")||!is.list(x$options)||!is.list(x$axis)||!is.list(x$series)) .vi_chart_stop("INVALID_THEME","theme","use vi_theme()")
  .vi_style_fields(x$options,c("color","backgroundColor","textStyle","title","legend","tooltip","animation","aria"),"theme$options")
  .vi_style_fields(x$options$title,c("textStyle","subtextStyle","left","top","itemGap","padding"),"theme$options$title")
  .vi_style_fields(x$axis,c("axisLine","axisTick","axisLabel","splitLine","splitArea","nameTextStyle","nameGap","nameLocation"),"theme$axis")
  .vi_style_fields(x$series,c("label","lineStyle","itemStyle","emphasis","blur","select","areaStyle"),"theme$series")
  if(!is.character(x$options$color)||!length(x$options$color)||anyNA(x$options$color)||any(!nzchar(x$options$color))) .vi_chart_stop("INVALID_PALETTE","theme","supply finite explicit colors")
  for(v in c(x$options$backgroundColor,x$options$textStyle$color,x$options$textStyle$fontFamily)) .vi_hl_text(v,"theme value",FALSE)
  size <- x$options$textStyle$fontSize
  if(!is.numeric(size)||length(size)!=1L||!is.finite(size)||size<8||size>72) .vi_chart_stop("FONT_SIZE","theme","font size must be between8and72")
  invisible(x)
}
#' Reusable presentation presets and chart styling
#'
#' Themes change presentation only. Native positional arrays are replaced, never
#' recursively merged. No theme implies qualified contrast or accessibility.
#' @param preset report,midnight,paper or presentation.
#' @param palette Explicit unnamed color vector; NULL uses the preset palette.
#' @param font_family,font_size Optional typography overrides.
#' @param background,foreground Optional explicit color strings.
#' @param grid Show native axis grid lines.
#' @param axis,legend,tooltip,label,text,title Named native presentation fields.
#' @return vi_theme() returns a reusable vi_theme_spec; vi_style() returns a
#' retained visualization, revalidated before each inspection/draw.
#' @export
vi_theme <- function(preset=c("report","midnight","paper","presentation"),palette=NULL,
                     font_family=NULL,font_size=NULL,background=NULL,foreground=NULL,
                     grid=TRUE,axis=list(),legend=list(),tooltip=list(),label=list(),
                     text=list(),title=list()) .vi_chart_try({
  preset <- match.arg(preset)
  if(!is.logical(grid)||length(grid)!=1L||is.na(grid)) .vi_chart_stop("INVALID_GRID","grid","use TRUE or FALSE")
  dark <- preset=="midnight"; paper <- preset=="paper"
  bg <- if(dark)"#111827" else if(paper)"#fffdf8" else "#ffffff"
  fg <- if(dark)"#e5e7eb" else "#18263b"
  muted <- if(dark)"#aab7ca" else "#50627a"; rule <- if(dark)"#344156" else "#dbe3ed"
  if(is.null(palette))palette <- if(dark)c("#67b7ff","#fbbf24","#5eead4","#fb7185","#c4b5fd","#a3e635") else c("#1763b1","#d87913","#09846f","#b33d53","#7654a7","#337f91")
  .vi_hl_array_boundary(palette,"palette")
  for(n in c("font_family","background","foreground")) .vi_hl_text(get(n),n)
  if(!is.null(background))bg <- background
  if(!is.null(foreground))fg <- foreground
  size <- if(is.null(font_size))if(preset=="presentation")16 else 12 else font_size
  .vi_style_fields(text,c("color","fontFamily","fontSize","fontStyle","fontWeight","lineHeight"),"text")
  .vi_style_fields(title,c("textStyle","subtextStyle","left","top","itemGap","padding"),"title")
  .vi_style_fields(label,c("show","position","color","fontSize","fontFamily","fontWeight","formatter","overflow","width"),"label")
  ax <- list(axisLine=list(lineStyle=list(color=muted)),axisTick=list(lineStyle=list(color=muted)),axisLabel=list(color=fg,fontSize=size),
    nameTextStyle=list(color=muted,fontSize=size),splitLine=list(show=grid,lineStyle=list(color=rule)),nameLocation="middle",nameGap=42)
  out <- structure(list(preset=preset,options=list(backgroundColor=bg,color=unname(palette),
    textStyle=.vi_object_merge(list(color=fg,fontFamily=if(is.null(font_family))if(paper)"Georgia,serif" else "system-ui,sans-serif" else font_family,fontSize=size),text),
    title=.vi_object_merge(list(left="center",top=12,itemGap=8,textStyle=list(color=fg,fontSize=size+5,fontWeight="bold"),subtextStyle=list(color=muted,fontSize=max(10,size-1))),title),
    legend=.vi_object_merge(list(textStyle=list(color=fg,fontSize=size)),legend),
    tooltip=.vi_object_merge(list(backgroundColor=bg,borderColor=rule,textStyle=list(color=fg,fontSize=size)),tooltip)),
    axis=.vi_object_merge(ax,axis),series=list(label=.vi_object_merge(list(color=fg,fontSize=size),label))),class=c("vi_theme_spec","list"))
  .vi_theme_check(out);out
})
#' @rdname vi_theme
#' @param chart A retained vi_visualization, including composition/family charts.
#'   vi_style() replaces the presentation profile. For incremental changes on
#'   configured charts, use vi_configure(chart, theme=...) instead.
#' @param theme A vi_theme_spec.
#' @param series Shared native series presentation fields; never data/encode/type.
#' @param options Native root presentation options, such as grid or dataZoom.
#' @export
vi_style <- function(chart,theme=vi_theme(),series=list(),options=list()) .vi_chart_try({
  if(!inherits(chart,"vi_visualization")) .vi_chart_stop("INVALID_CHART","chart","requires a retained visualization")
  .vi_theme_check(theme)
  .vi_style_fields(series,c("label","lineStyle","itemStyle","emphasis","blur","select","areaStyle"),"series")
  .vi_style_fields(options,c("backgroundColor","color","textStyle","animation","animationDuration","animationEasing","grid","legend","tooltip","toolbox","dataZoom","aria"),"options")
  if(!is.null(chart$specification$configuration)) {
    current<-chart$specification$configuration
    return(vi_configure(chart,config=vi_config(title=current$title,theme=theme,
      zoom=current$zoom,native_series=series,native=options)))
  }
  out <- chart;out$prepared <- .vi_chart_snapshot(chart$prepared)
  out$specification$presentation <- list(theme=theme,series=series,options=options)
  vi_plot_option(out);out
})
.vi_present_option <- function(option,s,d=NULL) {
  option <- .vi_notes_option(option,s,d)
  p <- s$presentation;if(is.null(p))return(option)
  .vi_theme_check(p$theme)
  .vi_style_fields(p$series,c("label","lineStyle","itemStyle","emphasis","blur","select","areaStyle"),"presentation$series")
  .vi_style_fields(p$options,c("backgroundColor","color","textStyle","animation","animationDuration","animationEasing","grid","legend","tooltip","toolbox","dataZoom","aria"),"presentation$options")
  # Data,axis domains,series identities and mandatory source/currentness are not theme fields.
  for(n in names(p$theme$options))option[[n]] <- if(is.list(option[[n]])&&is.list(p$theme$options[[n]])) .vi_object_merge(option[[n]],p$theme$options[[n]]) else p$theme$options[[n]]
  for(n in c("xAxis","yAxis"))if(!is.null(option[[n]]))option[[n]] <- lapply(option[[n]],function(a).vi_object_merge(a,p$theme$axis))
  option$series <- lapply(option$series,function(a) {
    # A supplied single root otherwise inherits one color through every partition.
    # Native level colors distinguish branches; explicit user levels still win.
    if(identical(a$type,"treemap")&&is.null(a$levels)) {
      palette<-if(is.null(p$options$color))p$theme$options$color else p$options$color
      a$levels<-list(list(itemStyle=list(borderWidth=0,gapWidth=3)),list(itemStyle=list(borderWidth=3,gapWidth=3,borderColor=p$theme$options$backgroundColor)),list(color=palette,itemStyle=list(borderWidth=3,gapWidth=3,borderColor=p$theme$options$backgroundColor)),list(colorSaturation=vi_array(c(.35,.65)),itemStyle=list(borderWidth=1,gapWidth=1,borderColor=p$theme$options$backgroundColor)))
    }
    a<-.vi_object_merge(.vi_object_merge(a,p$theme$series),p$series)
    if(a$type%in%c("treemap","sunburst")) {
      a$label<-.vi_object_merge(list(textBorderColor=p$theme$options$backgroundColor,textBorderWidth=3),a$label)
    }
    if(identical(a$type,"gauge")) {
      for(n in c("title","detail"))a[[n]]<-.vi_object_merge(list(color=p$theme$options$textStyle$color),if(is.null(a[[n]]))list() else a[[n]])
      a$axisLabel<-.vi_object_merge(p$theme$axis$axisLabel,if(is.null(a$axisLabel))list() else a$axisLabel)
      for(n in c("axisTick","splitLine"))a[[n]]<-.vi_object_merge(list(lineStyle=list(color=p$theme$axis$axisLine$lineStyle$color)),if(is.null(a[[n]]))list() else a[[n]])
    }
    a
  })
  .vi_object_merge(option,p$options)
}
.vi_chart_initial_theme <- function(chart,theme) {
  if(!is.null(theme)){.vi_theme_check(theme);chart$specification$presentation<-list(theme=theme,series=list(),options=list())}
  vi_chart(vi_plot_option(chart),chart$specification$controls)
  chart
}
