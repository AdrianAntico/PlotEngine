# Codex-owned family specification adapters. Dots owns preparation and semantics.
.vi_family_chart <- function(data,family,mapping,settings,title,theme,options,controls) {
  .vi_hl_named(options,"options");.vi_hl_text(title,"title")
  out <- .vi_extended_chart(data,list(kind="family",family=family,mapping=mapping,settings=settings,title=title,options=options,controls=controls),compile=FALSE)
  .vi_chart_initial_theme(out,theme)
}
.vi_family_numeric <- function(d,columns,nonnegative=FALSE,missing=FALSE) {
  for(n in columns) {
    .vi_one_column(d,n);v<-d$data[[n]]
    if(!is.numeric(v)||!is.null(attr(v,"class"))||!is.null(dim(v))) .vi_chart_stop("FAMILY_VALUE",n,"requires supplied plain numeric storage")
  }
}
.vi_category_levels <- function(v,field) {
  if(!(is.character(v)||is.factor(v))||anyNA(v)||any(!nzchar(as.character(v)))) .vi_chart_stop("CATEGORY_IDENTITY",field,"requires nonmissing character/factor labels; numeric coordinates need an explicit different adapter")
  if(is.factor(v))base::levels(v) else unique(v)
}
# Same labels as format(date, "%Y-%m-%d"), without building a POSIXlt per row.
.vi_candle_dates <- function(x) {
  days <- as.integer(x)
  if (anyNA(days) || any(days < -719162L) || any(days > 2932896L)) return(format(x, "%Y-%m-%d"))
  z <- days + 719468L
  era <- z %/% 146097L
  doe <- z - era * 146097L
  yoe <- (doe - doe %/% 1460L + doe %/% 36524L - doe %/% 146096L) %/% 365L
  y <- yoe + era * 400L
  doy <- doe - (365L * yoe + yoe %/% 4L - yoe %/% 100L)
  mp <- (5L * doy + 2L) %/% 153L
  d <- doy - (153L * mp + 2L) %/% 5L + 1L
  m <- ifelse(mp < 10L, mp + 3L, mp - 9L)
  y <- y + (m <= 2L)
  sprintf("%04d-%02d-%02d", y, m, d)
}
.vi_family_series <- function(type,options,base) {
  .vi_hl_named(options,"series_options")
  forbidden<-c(.vi_structural_series_fields(),"layout","min","max","sort")
  if(length(intersect(names(options),forbidden))) .vi_chart_stop("FAMILY_MAPPING","series_options","use explicit data/domain/layout arguments or native vi_chart()")
  out<-.vi_object_merge(c(list(type=type),base),options)
  if(type%in%c("funnel","treemap","sunburst")&&!any(c("top","bottom","left","right","width","height","center","radius")%in%names(options)))out$viHeaderAuto<-TRUE
  out
}
.vi_family_root <- function(d,s,series,extra=list(),detail=NULL) {
  reserved<-c("series","dataset","xAxis","yAxis","visualMap","title")
  option<-.vi_hl_extend(c(list(series=unname(series),tooltip=list(trigger="item"),legend=list()),extra),s$options,reserved)
  if(identical(s$family,"graph")&&is.null(s$options$tooltip$formatter))option$tooltip$formatter<-.vi_js("function(p){return VIGraphRelations.tooltip(p);}")
  if(!is.null(s$title))option$title<-list(text=s$title)
  .vi_finish_option(option,d,detail)
}
.vi_family_intervals <- function(d,refs) {
  for(u in d$metadata$uncertainty)for(r in refs)if(identical(u$target$table,r$table)&&identical(u$target$column,r$column)) .vi_chart_stop("UNSUPPORTED_UNCERTAINTY","mapping","this family cannot omit mapped supplied intervals; use an explicit qualified interval view")
}
# Layout none stretches the supplied extent to the series box. A long name on
# the right-hand extreme points back into the frame so the letters stay visible.
.vi_graph_inward_labels <- function(nodes, series_options) {
  authored <- is.list(series_options) && is.list(series_options$label) && !is.null(series_options$label$position)
  if (authored || !length(nodes)) return(nodes)
  xs <- vapply(nodes, function(z) if (is.numeric(z$x) && length(z$x) == 1L && is.finite(z$x)) z$x else NA_real_, numeric(1))
  if (anyNA(xs) || diff(range(xs)) <= 0) return(nodes)
  hi <- max(xs)
  span <- hi - min(xs)
  for (i in seq_along(nodes)) {
    if ((hi - xs[[i]]) <= span * 0.08) nodes[[i]]$label <- list(position = "left")
  }
  nodes
}
# Edges that share a target fan apart. A single edge keeps the series curve.
.vi_shared_target_curve <- function(links) {
  if (!length(links)) return(links)
  targets <- vapply(links, function(z) as.character(z$target), "")
  groups <- split(seq_along(targets), targets)
  for (ix in groups) {
    n <- length(ix)
    if (n < 2L) next
    for (k in seq_along(ix)) {
      i <- ix[[k]]
      if (is.null(links[[i]]$lineStyle)) {
        links[[i]]$lineStyle <- list(curveness = round((k - (n + 1) / 2) * 0.18, 2))
      }
    }
  }
  links
}
.vi_sankey_acyclic <- function(ids,links) {
  remaining<-ids
  while(length(remaining)) {
    active<-links$source%in%remaining & links$target%in%remaining
    roots<-setdiff(remaining,links$target[active])
    if(!length(roots)) .vi_chart_stop("SANKEY_CYCLE","links","Sankey requires directed acyclic supplied flows; use vi_network() for cycles")
    remaining<-setdiff(remaining,roots)
  }
  invisible(TRUE)
}
#' High-level structural, financial and categorical chart families
#'
#' These adapters consume prepared envelopes and preserve all original tables and
#' metadata. They map supplied values without aggregation, fitting or invented
#' hierarchy/flow mass. Inspections, redraws and saved exports revalidate.
#' @param data A prepared envelope. Network/hierarchy views require their Dots shapes.
#' @param label Optional supplied label column; NULL uses stable node IDs.
#' @param weight Optional links-table numeric weight column; Sankey requires it.
#' @param layout force,circular or none for a network; placement is display-only.
#' @param x,y Fixed network coordinates for layout none, or categorical chart columns.
#' @param node_size Explicit positive network display size, not a calculated statistic.
#' @param series_options Distinct native family series fields excluding mappings.
#' @param title Optional title.
#' @param theme Reusable vi_theme(); NULL leaves native presentation.
#' @param options Distinct native root fields; mappings/domains/title are reserved.
#' @param controls Owned renderer controls.
#' @return A retained vi_visualization. No scientific authority or full family parity.
vi_network <- function(data,label=NULL,weight=NULL,layout=c("force","circular","none"),x=NULL,y=NULL,node_size=32,
                       title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL,focus=NULL,relationship_id=NULL) .vi_chart_try({
  .vi_family_chart(data,"graph",list(label=label,weight=weight,x=x,y=y,relationship_id=relationship_id),list(layout=match.arg(layout),node_size=node_size,series_options=series_options,focus=focus),title,theme,options,controls)
})
#' @rdname vi_network
vi_sankey <- function(data,weight="value",label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"sankey",list(label=label,weight=weight),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
vi_treemap <- function(data,label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"treemap",list(label=label),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
vi_sunburst <- function(data,label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"sunburst",list(label=label),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param open,close,low,high Supplied OHLC columns, with low<=open/close<=high.
vi_candlestick <- function(data,x,open="open",close="close",low="low",high="high",title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"candlestick",list(x=x,open=open,close=close,low=low,high=high),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param value Supplied numeric value column.
#' @param sort none preserves supplied funnel stage order; or explicit ascending/descending.
vi_funnel <- function(data,label,value,sort=c("none","descending","ascending"),title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"funnel",list(label=label,value=value),list(sort=match.arg(sort),series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param min,max Explicit finite gauge bounds; no default percentage interpretation.
vi_gauge <- function(data,value,min,max,label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"gauge",list(value=value,label=label),list(min=min,max=max,series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param domain Optional finite two-value color domain covering observed values.
#' @param colors Explicit sequential/diverging color vector.
#' @param labels Display supplied cell values.
vi_heatmap <- function(data,x,y,value,domain=NULL,colors=c("#e7eef8","#1d4e89"),labels=TRUE,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"heatmap",list(x=x,y=y,value=value),list(domain=domain,colors=colors,labels=labels,series_options=series_options),title,theme,options,controls)
})
# The shared finish step already installs a caption grid and its title wrap.
# That wrap sizes the heading and leaves the scientific subtitle full width,
# so a narrow frame runs the subtitle into the toolbox. A later query merges
# over it. Outside stage labels stay outside: the slices are pale and the
# theme ink is meant for the paper beside them.
.vi_part_narrow_title <- function() list(textStyle=list(width=240,overflow="break"),subtextStyle=list(width=240,overflow="break"))
.vi_funnel_media <- function() list(list(query=list(maxWidth=420),option=list(title=.vi_part_narrow_title(),legend=list(show=FALSE),series=list(list(top=120)))))
.vi_gauge_media <- function() list(list(query=list(maxWidth=420),option=list(title=.vi_part_narrow_title())))
.vi_part_finish <- function(option, media, authored=FALSE) {
  if(is.null(option$legend$show)) option$legend$show <- FALSE
  if(is.null(option$tooltip$confine)) option$tooltip$confine <- TRUE
  # The native funnel percent is a share of the sum. It is not a supplied value.
  if(is.null(option$tooltip$formatter)) option$tooltip$formatter <- "{b}: {c}"
  if(is.null(option$aria)) option$aria <- list(enabled=TRUE, decal=list(show=FALSE))
  if(!isTRUE(authored)) option$media <- c(option$media, media)
  option
}
# Area is the supplied value. Color distinguishes siblings. Ring radius and
# containment are depth. A zero stays zero area. Deeper sunburst rings keep
# the parent hue. That shift is paint, not a second measurement.
.vi_hierarchy_paper <- function(paper) {
  if(is.character(paper)&&length(paper)==1L&&!is.na(paper)&&nzchar(paper)) paper else "#ffffff"
}
.vi_hierarchy_count <- function(nodes) {
  if(!is.list(nodes)||!length(nodes)) return(0L)
  named<-!is.null(names(nodes))&&any(names(nodes)%in%c("id","name","value","children"))
  if(named) {
    kids<-if(is.list(nodes$children)).vi_hierarchy_count(nodes$children) else 0L
    return(1L+kids)
  }
  total<-0L
  for(node in nodes) total<-total+.vi_hierarchy_count(node)
  total
}
.vi_hierarchy_label_size_n <- function(n) if(n>60L) 10 else if(n>24L) 11 else NULL
.vi_hierarchy_min_angle_n <- function(n) if(n>60L) 14 else if(n>24L) 10 else 6
.vi_hierarchy_label_size <- function(nodes) .vi_hierarchy_label_size_n(.vi_hierarchy_count(nodes))
.vi_hierarchy_min_angle <- function(nodes) .vi_hierarchy_min_angle_n(.vi_hierarchy_count(nodes))
.vi_hierarchy_depth_table <- function(ids, parents) {
  parent<-match(parents, ids); depth<-ifelse(is.na(parent), 1L, NA_integer_); guard<-0L
  while(anyNA(depth)&&guard<=length(ids)) {
    guard<-guard+1L
    for(i in which(is.na(depth))) {
      p<-parent[[i]]
      if(!is.na(p)&&!is.na(depth[[p]])) depth[[i]]<-depth[[p]]+1L
    }
  }
  if(anyNA(depth)) 1L else max(depth)
}
.vi_treemap_levels <- function(colors, paper) {
  paper<-.vi_hierarchy_paper(paper)
  frame<-function(width, gap) list(borderWidth=width, gapWidth=gap, borderColor=paper)
  # The third element keeps the palette vector. Callers read that element.
  root<-list(itemStyle=frame(0, 3))
  branch<-list(itemStyle=frame(2, 2))
  leaf<-list(itemStyle=frame(1, 2))
  if(!is.null(colors)) { root$color<-colors; branch$color<-colors; leaf$color<-colors }
  list(root, branch, leaf, list(colorSaturation=vi_array(c(.35, .65)), itemStyle=frame(1, 1)))
}
.vi_sunburst_levels <- function(colors, paper, min_angle, roots=1L) {
  paper<-.vi_hierarchy_paper(paper)
  ring<-function(width) list(borderWidth=width, borderColor=paper)
  branch<-function(rotate, angle=min_angle) list(rotate=0, align="center", minAngle=angle, overflow="truncate")
  inherit<-function(rotate, sat) list(colorSaturation=vi_array(sat), itemStyle=ring(1), label=branch(rotate))
  if(roots>1L) {
    list(
      list(color=colors, itemStyle=ring(2), label=branch("tangential")),
      inherit("tangential", c(.45, .78)),
      inherit("radial", c(.35, .68)),
      inherit("radial", c(.28, .58)))
  } else {
    list(
      list(itemStyle=ring(2), label=list(rotate=0, minAngle=0, fontWeight="700", overflow="truncate")),
      list(color=colors, itemStyle=ring(2), label=branch("tangential")),
      inherit("radial", c(.4, .72)),
      inherit("radial", c(.3, .58)))
  }
}
# Sunburst does not read a level color array. Treemap does. Node itemStyle is
# the sunburst paint, applied only when the caller did not supply levels or a
# series color. Identities and values stay on the node.
.vi_sunburst_hex <- function(color) {
  if(!is.character(color)||length(color)!=1L||is.na(color)||!nzchar(color)) return(NA_character_)
  rgb<-tryCatch(grDevices::col2rgb(color), error=function(e) NULL)
  if(is.null(rgb)) return(NA_character_)
  grDevices::rgb(rgb[1L], rgb[2L], rgb[3L], maxColorValue=255)
}
.vi_sunburst_palette <- function(color) {
  if(is.character(color)) return(unname(color[!is.na(color)&nzchar(color)]))
  if(!is.list(color)||!length(color)) return(character())
  out<-character()
  for(item in color) if(is.character(item)&&length(item)==1L&&!is.na(item)&&nzchar(item)) out<-c(out, item)
  out
}
.vi_sunburst_mix <- function(paper, accent, t) {
  a<-.vi_sunburst_hex(paper); b<-.vi_sunburst_hex(accent)
  if(is.na(a)||is.na(b)) return(if(!is.na(b)) b else paper)
  v<-(grDevices::col2rgb(a)*(1-t)+grDevices::col2rgb(b)*t)/255
  grDevices::rgb(v[1L], v[2L], v[3L])
}
.vi_sunburst_sibling <- function(parent, index, n) {
  hex<-.vi_sunburst_hex(parent)
  if(is.na(hex)) return(parent)
  hsv<-grDevices::rgb2hsv(grDevices::col2rgb(hex), maxColorValue=255)
  span<-if(n<=1L) 0 else if(n<=4L) 0.045 else if(n<=8L) 0.07 else 0.1
  offset<-if(n<=1L) 0 else (index-(n+1)/2)/(n-1)*span
  s<-max(0.38, hsv[2L]-0.07)
  v<-if(hsv[3L]>=0.8) max(0.46, hsv[3L]-0.12) else min(0.94, hsv[3L]+0.14)
  grDevices::hsv((hsv[1L]+offset)%%1, s, v)
}
.vi_sunburst_paint_level <- function(nodes, palette, paper, mode, parent=NULL) {
  if(!is.list(nodes)||!length(nodes)) return(nodes)
  named<-!is.null(names(nodes))&&any(names(nodes)%in%c("id","name","value","children"))
  if(named) return(.vi_sunburst_paint_level(list(nodes), palette, paper, mode, parent)[[1L]])
  n<-length(nodes)
  out<-vector("list", n)
  for(i in seq_len(n)) {
    node<-nodes[[i]]
    if(!is.list(node)) { out[[i]]<-node; next }
    current<-node$itemStyle[["color"]]
    explicit<-!is.null(current)
    if(explicit) col<-if(is.character(current)&&length(current)==1L) current else palette[[1L]]
    else if(identical(mode,"quiet")) col<-.vi_sunburst_mix(paper, palette[[1L]], 0.22)
    else if(identical(mode,"palette")) col<-palette[[((i-1L)%%length(palette))+1L]]
    else col<-.vi_sunburst_sibling(parent, i, n)
    if(!explicit) {
      if(is.null(node$itemStyle)) node$itemStyle<-list()
      node$itemStyle$color<-col
      if(is.null(node$itemStyle$borderColor)) node$itemStyle$borderColor<-paper
      if(is.null(node$itemStyle$borderWidth)) node$itemStyle$borderWidth<-if(identical(mode,"inherit")) 1 else 2
    }
    if(is.list(node$children)&&length(node$children)) {
      child<-if(identical(mode,"quiet")) "palette" else "inherit"
      node$children<-.vi_sunburst_paint_level(node$children, palette, paper, child, col)
    }
    out[[i]]<-node
  }
  out
}
.vi_sunburst_present <- function(option) {
  if(!is.list(option$series)||!length(option$series)) return(option)
  single<-is.list(option$series)&&!is.null(names(option$series))&&any(names(option$series)%in%c("type","data"))
  parts<-if(single) list(option$series) else option$series
  palette<-.vi_sunburst_palette(option$color)
  paper<-.vi_hierarchy_paper(option$backgroundColor)
  if(!length(palette)) return(option)
  for(i in seq_along(parts)) {
    a<-parts[[i]]
    if(!is.list(a)||!identical(a$type,"sunburst")||!is.null(a$itemStyle[["color"]])) next
    if(!is.null(a$levels)&&!.vi_hierarchy_generated_levels(a$levels)) next
    if(!is.list(a$data)||!length(a$data)) next
    mode<-if(length(a$data)>1L) "palette" else if(is.list(a$data[[1L]]$children)&&length(a$data[[1L]]$children)) "quiet" else "palette"
    a$data<-.vi_sunburst_paint_level(a$data, palette, paper, mode, NULL)
    parts[[i]]<-a
  }
  option$series<-if(single) parts[[1L]] else parts
  option
}
.vi_hierarchy_generated_levels <- function(levels) {
  if(!is.list(levels)||length(levels)!=4L||!is.null(names(levels))) return(FALSE)
  is.list(levels[[4L]])&&!is.null(levels[[4L]]$colorSaturation)
}
.vi_hierarchy_present_series <- function(a, paper, fg, colors, user_size, style_size, preset_size) {
  if(!is.character(a$type)||length(a$type)!=1L||!a$type%in%c("treemap","sunburst")) return(a)
  if(is.null(a$levels)) {
    roots<-if(is.list(a$data)) length(a$data) else 1L
    a$levels<-if(identical(a$type,"treemap")) .vi_treemap_levels(colors, paper) else .vi_sunburst_levels(colors, paper, .vi_hierarchy_min_angle(a$data), roots)
  }
  hierarchy_ink<-if(identical(a$type,"treemap")) list(color=fg,textBorderColor=paper,textBorderWidth=3) else list(color=fg,backgroundColor=paper,padding=list(2,3),borderRadius=3,textBorderWidth=0)
  a$label<-.vi_object_merge(hierarchy_ink, if(is.null(a$label)) list() else a$label)
  stepped<-.vi_hierarchy_label_size(a$data)
  if(!is.null(user_size)) a$label$fontSize<-user_size
  else if(is.null(style_size)&&!is.null(stepped)&&(is.null(a$label$fontSize)||identical(a$label$fontSize, preset_size))) a$label$fontSize<-stepped
  if(is.null(a$itemStyle$borderColor)) {
    if(is.null(a$itemStyle)) a$itemStyle<-list()
    a$itemStyle$borderColor<-paper
    if(is.null(a$itemStyle$borderWidth)) a$itemStyle$borderWidth<-1
  }
  if(is.null(a$emphasis$itemStyle$borderColor)) {
    if(is.null(a$emphasis)) a$emphasis<-list()
    if(is.null(a$emphasis$itemStyle)) a$emphasis$itemStyle<-list()
    a$emphasis$itemStyle$borderColor<-fg
    if(is.null(a$emphasis$itemStyle$borderWidth)) a$emphasis$itemStyle$borderWidth<-1.5
  }
  if(identical(a$type,"treemap")) {
    if(is.null(a$upperLabel$color)) a$upperLabel$color<-fg
    if(is.null(a$upperLabel$textBorderColor)) a$upperLabel$textBorderColor<-paper
    if(is.null(a$upperLabel$textBorderWidth)) a$upperLabel$textBorderWidth<-3
    if(is.null(a$breadcrumb$itemStyle$textStyle$color)) {
      if(is.null(a$breadcrumb$itemStyle)) a$breadcrumb$itemStyle<-list()
      if(is.null(a$breadcrumb$itemStyle$textStyle)) a$breadcrumb$itemStyle$textStyle<-list()
      a$breadcrumb$itemStyle$textStyle$color<-fg
    }
  }
  a
}
.vi_hierarchy_narrow <- function(kind) {
  title<-list(textStyle=list(width=240, overflow="break"), subtextStyle=list(width=240, overflow="break"))
  series<-if(identical(kind,"treemap")) {
    list(list(top=108, bottom=36, label=list(fontSize=11, formatter="{b}", overflow="truncate"), upperLabel=list(fontSize=10), breadcrumb=list(height=18, bottom=2)))
  } else {
    list(list(top=100, radius=vi_array(c("8%","70%")), center=vi_array(c("50%","56%")), label=list(fontSize=10, minAngle=12)))
  }
  list(list(query=list(maxWidth=420), option=list(title=title, series=series)))
}
.vi_relation_narrow <- function(option, kind) {
  if(!is.list(option$media)) return(option)
  hit<-which(vapply(option$media, function(m) is.list(m$query)&&identical(m$query$maxWidth, 420), logical(1)))
  if(length(hit)!=1L) return(option)
  title<-option$media[[hit]]$option$title
  if(is.null(title$subtextStyle$width)) {
    if(is.null(title)) title<-list()
    if(is.null(title$subtextStyle)) title$subtextStyle<-list()
    title$subtextStyle$width<-220
    title$subtextStyle$overflow<-"break"
    option$media[[hit]]$option$title<-title
  }
  if(!is.null(option$media[[hit]]$option$series)) return(option)
  series<-if(identical(kind,"graph")) {
    list(list(left=36, right=36, top=118, bottom=96, label=list(fontSize=11, width=88), edgeLabel=list(show=FALSE), lineStyle=list(width=1.25)))
  } else {
    list(list(left=8, right=78, top=124, nodeGap=8, label=list(fontSize=11, width=72)))
  }
  option$media[[hit]]$option$series<-series
  option
}
# Node color distinguishes supplied identities. It is not a community,
# a centrality, or a flow total. Link values stay the supplied weights.
.vi_relation_present <- function(option) {
  if(!is.list(option$series)||!length(option$series)) return(option)
  single<-is.list(option$series)&&!is.null(names(option$series))&&any(names(option$series)%in%c("type","data"))
  parts<-if(single) list(option$series) else option$series
  palette<-.vi_sunburst_palette(option$color)
  paper<-.vi_hierarchy_paper(option$backgroundColor)
  ink<-if(is.list(option$textStyle)&&is.character(option$textStyle$color)&&length(option$textStyle$color)==1L) option$textStyle$color else "#172033"
  if(!length(palette)) return(option)
  for(i in seq_along(parts)) {
    a<-parts[[i]]
    if(!is.list(a)||!is.character(a$type)||length(a$type)!=1L||!a$type%in%c("graph","sankey")) next
    if(isTRUE(a$edgeLabel$show)&&is.null(a$edgeLabel$color)) {
      a$edgeLabel$color<-ink
      a$edgeLabel$backgroundColor<-paper
      a$edgeLabel$borderRadius<-4
      a$edgeLabel$padding<-vi_array(c(2,5))
    }
    if(!is.null(a$itemStyle[["color"]])||!is.list(a$data)||!length(a$data)) { parts[[i]]<-a; next }
    named<-!is.null(names(a$data))&&any(names(a$data)%in%c("id","name","value"))
    nodes<-if(named) list(a$data) else a$data
    # Supplied order picks the paint. A dense graph stays one color so the picture remains a topology.
    cycle<-identical(a$type,"sankey")||length(nodes)<=24L
    for(k in seq_along(nodes)) {
      node<-nodes[[k]]
      if(!is.list(node)||!is.null(node$itemStyle[["color"]])) next
      col<-if(cycle) palette[[((k-1L)%%length(palette))+1L]] else palette[[1L]]
      if(is.null(node$itemStyle)) node$itemStyle<-list()
      node$itemStyle$color<-col
      if(is.null(node$itemStyle$borderColor)&&is.null(a$itemStyle[["borderColor"]])) node$itemStyle$borderColor<-paper
      if(is.null(node$itemStyle$borderWidth)&&is.null(a$itemStyle[["borderWidth"]])) node$itemStyle$borderWidth<-if(identical(a$type,"graph")) 2 else 1
      nodes[[k]]<-node
    }
    a$data<-if(named) nodes[[1L]] else nodes
    parts[[i]]<-a
  }
  option$series<-if(single) parts[[1L]] else parts
  option
}
.vi_hierarchy_finish <- function(option, media, authored=FALSE) {
  if(is.null(option$tooltip$confine)) option$tooltip$confine <- TRUE
  if(is.null(option$tooltip$formatter)) option$tooltip$formatter <- "{b}: {c}"
  if(is.null(option$aria)) option$aria <- list(enabled=TRUE, decal=list(show=FALSE))
  if(!isTRUE(authored)) option$media <- c(option$media, media)
  option
}
.vi_family_option <- function(d,s) {
  f<-s$family;m<-s$mapping;p<-s$settings
  if(!is.character(f)||length(f)!=1L||!f%in%c("graph","sankey","treemap","sunburst","candlestick","funnel","gauge","heatmap")||!is.list(m)||!is.list(p)) .vi_chart_stop("INVALID_FAMILY","specification","unsupported/mutated family specification")
  if(!nrow(d$data)) .vi_chart_stop("EMPTY_CHART","data","supply at least one admitted row")
  if(f%in%c("graph","sankey")) {
    .vi_known_shape(d,"network");n<-d$data;l<-d$tables$links
    labels<-n$id
    if(!is.null(m$label)){.vi_one_column(d,m$label);.vi_category_levels(n[[m$label]],"label");labels<-as.character(n[[m$label]])}
    .vi_hl_text(m$weight,"weight")
    if(!is.null(m$weight)) {
      v<-l[[m$weight]]
      if(is.null(v)||!is.numeric(v)||!is.null(attr(v,"class"))||any(!is.finite(v))||(any(v<0)&&!(f=="graph"&&isTRUE(p$signed_weights)))) .vi_chart_stop("LINK_WEIGHT","weight","requires a links-table finite nonnegative numeric column")
      .vi_family_intervals(d,list(vi_ref(m$weight,"links")))
    }
    if(f=="sankey") {
      if(is.null(m$weight)||!nrow(l)||!any(l[[m$weight]]>0)) .vi_chart_stop("SANKEY_WEIGHT","weight","requires at least one positive supplied flow")
      .vi_sankey_acyclic(n$id,l)
    } else {
      if(length(p$layout)!=1L||!p$layout%in%c("force","circular","none")) .vi_chart_stop("GRAPH_LAYOUT","layout","use force,circular or none")
      if(!is.numeric(p$node_size)||length(p$node_size)!=1L||!is.finite(p$node_size)||p$node_size<=0) .vi_chart_stop("NODE_SIZE","node_size","requires positive finite display size")
      if(p$layout=="none") {
        .vi_family_numeric(d,c(m$x,m$y));if(is.null(m$x)||is.null(m$y)) .vi_chart_stop("GRAPH_COORDINATE","x/y","layout none needs supplied numeric coordinate columns")
        if(any(!is.finite(n[[m$x]]))||any(!is.finite(n[[m$y]]))).vi_chart_stop("GRAPH_COORDINATE","x/y","supplied graph coordinates must be complete and finite")
        .vi_family_intervals(d,list(vi_ref(m$x),vi_ref(m$y)))
      }
    }
    n_nodes<-nrow(n); n_links<-nrow(l)
    node_size<-p$node_size
    if(f=="graph"&&(identical(node_size,32)||identical(node_size,32L))) node_size<-if(n_nodes>60L) 14 else if(n_nodes>28L) 20 else if(n_nodes>12L) 26 else 34
    nodes<-lapply(seq_len(n_nodes),function(i){z<-list(id=n$id[[i]],name=labels[[i]]);if(f=="graph"){z$symbolSize<-node_size;if(p$layout=="none"){z$x<-n[[m$x]][[i]];z$y<-n[[m$y]][[i]]}};z})
    if(f=="graph"&&!is.null(p$focus)) {
      if(length(p$focus)!=1L||!identical(typeof(p$focus),typeof(n$id))||!p$focus%in%n$id).vi_chart_stop("STATE_FOCUS","focus","requires one supplied state id")
      nodes<-lapply(seq_along(nodes),function(i){nodes[[i]]$selected<-identical(n$id[[i]],p$focus);nodes[[i]]})
    }
    links<-lapply(seq_len(n_links),function(i){z<-list(source=l$source[[i]],target=l$target[[i]]);if(!is.null(m$weight))z$value<-l[[m$weight]][[i]];z})
    if(f=="graph") {
      nk<-.vi_entity_keys(n,"id","node");nodes<-lapply(seq_along(nodes),function(i){nodes[[i]]$viKey<-nk[[i]];nodes[[i]]})
      edge_role<-if(!is.null(m$relationship_id))m$relationship_id else if("id"%in%names(l))"id" else NULL
      if(!is.null(edge_role)) {
       .vi_columns(l,edge_role);ek<-.vi_entity_keys(l,edge_role,"relationship")
       if(anyDuplicated(ek)||anyNA(l[[edge_role]])).vi_chart_stop("RELATIONSHIP_IDENTITY",edge_role,"distinct nonmissing supplied relationship ids required")
       links<-lapply(seq_along(links),function(i){links[[i]]$id<-ek[[i]];links[[i]]$viKey<-ek[[i]];links[[i]]$viLabel<-as.character(l[[edge_role]][[i]]);links[[i]]})
      }
      links <- .vi_shared_target_curve(links)
    }
    base<-list(data=nodes,links=links,label=list(show=TRUE,fontWeight="600",fontSize=12,formatter=.vi_js("function(p) { return p.data.name; }")),top=88,bottom=28)
    if(f=="graph"){
      # Force numbers are display spacing. They are not path length or importance.
      force<-if(n_nodes<=8L) list(repulsion=480,edgeLength=150,gravity=0.06,friction=0.7) else if(n_nodes<=24L) list(repulsion=320,edgeLength=120,gravity=0.1,friction=0.65) else list(repulsion=180,edgeLength=72,gravity=0.18,friction=0.6)
      base$layout<-p$layout; base$viGraphRelations<-TRUE; base$roam<-TRUE; base$draggable<-TRUE; base$selectedMode<-"single"
      base$label$position<-"right"; base$label$distance<-8
      base$edgeSymbol<-vi_array(c("none","arrow")); base$edgeSymbolSize<-12
      base$force<-force
      base$lineStyle<-list(color="source",curveness=.1,width=1.75,opacity=.62)
      base$itemStyle<-list(borderWidth=2)
      base$emphasis<-list(focus="adjacency",scale=TRUE)
      base$blur<-list(itemStyle=list(opacity=.28),lineStyle=list(opacity=.1))
      base$select<-list(itemStyle=list(borderWidth=3))
      base$left<-28; base$right<-136; base$bottom<-36
      if(identical(p$layout,"circular")) {
        # Long names stay horizontal. Rotating them stacks the letters.
        # The ring needs room outside the series box for that rotation.
        if(length(labels)&&max(nchar(labels))<=16L) base$circular<-list(rotateLabel=TRUE)
        base$left<-64; base$right<-64; base$top<-104; base$bottom<-104
      }
      if(identical(p$layout,"none")&&length(labels)&&max(nchar(labels))>16L) {
        nodes<-.vi_graph_inward_labels(nodes, p$series_options)
        base$data<-nodes
        base$label$width<-168
        base$label$overflow<-"break"
        base$top<-128; base$bottom<-72; base$left<-36; base$right<-36
      }
      if(!is.null(m$weight)&&n_links<=12L) base$edgeLabel<-list(show=TRUE,formatter="{c}",fontSize=11,fontWeight="600")
    } else {
      # Left alignment is reading order. It does not sort or balance the flows.
      base$orient<-"horizontal"; base$nodeAlign<-"left"; base$nodeWidth<-18
      base$nodeGap<-if(n_nodes<=6L) 18 else if(n_nodes<=16L) 12 else 8
      base$draggable<-TRUE; base$selectedMode<-"single"
      base$lineStyle<-list(color="source",curveness=.42,opacity=.38)
      base$emphasis<-list(focus="adjacency")
      base$blur<-list(itemStyle=list(opacity=.3),lineStyle=list(opacity=.08))
      base$label$distance<-8
      base$left<-12; base$right<-148
    }
    series<-.vi_family_series(f,p$series_options,base)
    option<-.vi_family_root(d,s,list(series),detail=if(f=="sankey")"Supplied directed flows; no aggregation, balancing or conservation inferred" else "Stable supplied node/edge identities; layout distance is display-only")
    if(is.null(option$tooltip$confine)) option$tooltip$confine<-TRUE
    # Node hover names the supplied identity. Edge hover names the supplied value.
    # A sankey node total is not supplied, so it is not printed.
    if(is.null(option$tooltip$formatter)) option$tooltip$formatter<-.vi_js("function(p){var d=p.data||{};var edge=p.dataType==='edge'||(d.source!=null&&d.target!=null&&d.name==null);if(edge){var text=(d.source||'')+' -> '+(d.target||'');if(d.value!==undefined&&d.value!==null)text=text+': '+d.value;return text;}return d.name||p.name||'';}")
    if(is.null(option$aria)) option$aria<-list(enabled=TRUE,decal=list(show=FALSE))
    return(.vi_relation_narrow(option,f))
  }
  if(f%in%c("treemap","sunburst")) {
    .vi_known_shape(d,"hierarchy");n<-d$data
    if(!isTRUE(d$metadata$hierarchy$additive)||any(n$value<0)) .vi_chart_stop("PARTITION_SEMANTICS","hierarchy","partition area requires declared additive nonnegative supplied values")
    if(!any(n$value[is.na(n$parent)]>0)) .vi_chart_stop("PARTITION_MASS","value","requires positive root mass")
    .vi_family_intervals(d,list(vi_ref("value")))
    labels<-n$id;if(!is.null(m$label)){.vi_one_column(d,m$label);.vi_category_levels(n[[m$label]],"label");labels<-as.character(n[[m$label]])}
    for(id in n$id){children<-n$value[!is.na(n$parent)&n$parent==id];if(length(children)&&sum(children)>n$value[match(id,n$id)]) .vi_chart_stop("PARENT_MASS","value","child sum exceeds supplied parent; refusing native parent expansion, never rebalancing")}
    node<-function(i){z<-list(id=n$id[[i]],name=labels[[i]],value=n$value[[i]]);ix<-which(!is.na(n$parent)&n$parent==n$id[[i]]);if(length(ix)){z$children<-lapply(ix,node);if(f=="treemap")z$label<-list(show=FALSE)};z}
    roots<-match(d$metadata$hierarchy$roots,n$id)
    n_nodes<-nrow(n)
    depth<-.vi_hierarchy_depth_table(n$id, n$parent)
    formatter<-if(f=="sunburst"&&n_nodes>60L) "{b}" else "{b}\n{c}"
    label<-list(show=TRUE, fontWeight="600", formatter=formatter, overflow="truncate")
    stepped<-.vi_hierarchy_label_size_n(n_nodes)
    if(!is.null(stepped)) label$fontSize<-stepped
    if(f=="sunburst") label$minAngle<-.vi_hierarchy_min_angle_n(n_nodes)
    base<-list(data=lapply(roots,node), label=label, labelLayout=list(hideOverlap=TRUE), top=92, bottom=28,
      emphasis=list(focus=if(f=="treemap") "descendant" else "ancestor"),
      blur=list(itemStyle=list(opacity=.4)), selectedMode="single")
    if(f=="treemap") {
      base["sort"]<-list(NULL); base$visibleMin<-0; base$childrenVisibleMin<-0; base$squareRatio<-1.15
      base$roam<-FALSE; base$nodeClick<-"zoomToNode"; base$bottom<-40
      base$breadcrumb<-list(show=TRUE, bottom=6, height=22, emptyItemWidth=8, itemStyle=list(borderWidth=0, textStyle=list(fontWeight="600", fontSize=12)))
      upper<-list(show=TRUE, height=22, fontWeight="600", formatter="{b}", overflow="truncate")
      if(!is.null(stepped)) upper$fontSize<-stepped
      base$upperLabel<-upper
    } else {
      inner<-if(depth>=6L) "4%" else if(depth>=4L) "8%" else "12%"
      outer<-if(depth>=6L) "86%" else if(depth>=4L) "82%" else "78%"
      base$radius<-vi_array(c(inner, outer)); base$center<-vi_array(c("50%","54%"))
      base["sort"]<-list(NULL); base$nodeClick<-"rootToNode"
    }
    option<-.vi_family_root(d,s,list(.vi_family_series(f,p$series_options,base)),detail="Declared additive supplied hierarchy; explicit parent values, roots and sibling order retained; zero values have zero area")
    return(.vi_hierarchy_finish(option, .vi_hierarchy_narrow(f), !is.null(s$options$media)))
  }
  if(f=="candlestick") {
    cols<-unlist(m[c("open","close","low","high")],use.names=FALSE);if(length(cols)!=4L||anyDuplicated(cols)) .vi_chart_stop("OHLC_MAPPING","columns","select four distinct supplied OHLC columns")
    .vi_family_numeric(d,cols);.vi_one_column(d,m$x);.vi_same_units(d,cols)
    xcol<-d$data[[m$x]]
    if(inherits(xcol,"Date")){
      if(anyNA(xcol)||any(!is.finite(as.numeric(xcol)))) .vi_chart_stop("CATEGORY_IDENTITY","x","finite nonmissing calendar dates required")
      cats<-.vi_candle_dates(xcol)
      if(anyDuplicated(cats)) .vi_chart_stop("CATEGORY_IDENTITY","x","one supplied OHLC row per category")
      idx<-seq_along(cats)-1L
    } else {
      cats<-.vi_category_levels(xcol,"x")
      if(anyDuplicated(xcol)) .vi_chart_stop("CATEGORY_IDENTITY","x","one supplied OHLC row per category")
      shown<-if(is.factor(xcol)) as.character(xcol) else as.character(xcol)
      idx<-match(shown,cats)-1L
    }
    a<-d$data[[m$open]];b<-d$data[[m$close]];lo<-d$data[[m$low]];hi<-d$data[[m$high]]
    for(n in cols) if(any(is.nan(d$data[[n]]) | is.infinite(d$data[[n]])))
      .vi_chart_stop("NONFINITE",n,"NaN/Infinity cannot be transported losslessly; supply ordinary NA for an explicit gap")
    finite<-is.finite(a)&is.finite(b)&is.finite(lo)&is.finite(hi)
    if(any(finite&(lo>pmin(a,b)|hi<pmax(a,b)|lo>hi))) .vi_chart_stop("OHLC_ORDER","data","low<=open/close<=high required; no correction or estimation")
    .vi_family_intervals(d,lapply(cols,vi_ref))
    # One C-level pass keeps each supplied number's storage mode. Gap rows
    # replace the whole tuple so a partial OHLC cell is not drawn.
    rows<-.mapply(list,list(idx,a,b,lo,hi),NULL)
    if(any(!finite)) for(i in which(!finite)) rows[[i]]<-list(idx[[i]],NA_real_,NA_real_,NA_real_,NA_real_)
    body<-.vi_candle_body(length(rows))
    # The category name sits under the dates. Rotated labels need a wider gap
    # or the name is drawn through them. The design pass restores that gap.
    xopts<-list(nameLocation="middle",nameGap=if(length(rows)>16L)64 else 28,axisLabel=list(hideOverlap=TRUE,margin=12))
    if(length(rows)>16L)xopts$axisLabel$rotate<-32
    q<-.vi_family_series("candlestick",p$series_options,list(
      name="Supplied OHLC",data=rows,encode=list(x=0L,y=vi_array(1:4)),
      barMaxWidth=body$max,barMinWidth=body$min,selectedMode="single",
      emphasis=list(focus="self",itemStyle=list(borderWidth=2,shadowBlur=10,shadowColor="rgba(20,37,61,0.22)")),
      select=list(itemStyle=list(borderWidth=2)),
      tooltip=list(formatter=.vi_candle_tooltip(m$open,m$close,m$low,m$high,.vi_plot_unit(d,m$close)))))
    extra<-list(aria=list(enabled=TRUE,decal=list(show=FALSE)),xAxis=list(vi_axis_spec("category",m$x,data=unname(cats),options=xopts)),yAxis=list(vi_axis_spec("value",.vi_label_unit(d,m$close),options=list(scale=TRUE))))
    return(.vi_family_root(d,s,list(q),extra))
  }
  .vi_one_column(d,m$value);.vi_family_numeric(d,m$value,nonnegative=f=="funnel",missing=f=="heatmap");.vi_family_intervals(d,list(vi_ref(m$value)))
  v<-d$data[[m$value]]
  if(f=="funnel") {
    .vi_one_column(d,m$label);.vi_category_levels(d$data[[m$label]],"label")
    if(anyDuplicated(d$data[[m$label]])) .vi_chart_stop("STAGE_IDENTITY","label","funnel stages require unique supplied labels")
    if(length(p$sort)!=1L||!p$sort%in%c("none","descending","ascending")) .vi_chart_stop("FUNNEL_ORDER","sort","unknown stage-order policy")
    rows<-lapply(seq_along(v),function(i)list(name=as.character(d$data[[m$label]][i]),value=v[[i]]))
    q<-.vi_family_series("funnel",p$series_options,list(data=rows,sort=p$sort,gap=8,minSize="8%",maxSize="76%",top=76,bottom=24,left="18%",width="64%",
      itemStyle=list(borderWidth=2,borderRadius=6),emphasis=list(focus="self"),
      label=list(show=TRUE,position="right",fontWeight="600",formatter="{b}\n{c}"),labelLayout=list(hideOverlap=TRUE)))
    option<-.vi_family_root(d,s,list(q),detail=paste("Supplied stage values; ordering:",p$sort,"; no conversion rates inferred"))
    return(.vi_part_finish(option,.vi_funnel_media(),!is.null(s$options$media)))
  }
  if(f=="gauge") {
    if(length(v)!=1L) .vi_chart_stop("GAUGE_ROWS","data","one supplied indicator per gauge; compose independent panels for more")
    if(!is.numeric(p$min)||!is.numeric(p$max)||length(p$min)!=1L||length(p$max)!=1L||!is.finite(p$min)||!is.finite(p$max)||p$min>=p$max||v<p$min||v>p$max) .vi_chart_stop("GAUGE_DOMAIN","min/max","explicit increasing bounds must contain supplied value; no clipping")
    label<-.vi_label_unit(d,m$value);if(!is.null(m$label)){.vi_one_column(d,m$label);.vi_category_levels(d$data[[m$label]],"label");label<-as.character(d$data[[m$label]][1])}
    q<-.vi_family_series("gauge",p$series_options,list(min=p$min,max=p$max,data=list(list(name=label,value=v[[1]])),startAngle=210,endAngle=-30,
      center=vi_array(c("50%","58%")),radius="76%",splitNumber=4,
      progress=list(show=TRUE,roundCap=TRUE,width=18),pointer=list(show=TRUE,length="68%",width=5),
      axisLine=list(roundCap=TRUE,lineStyle=list(width=18)),axisTick=list(show=FALSE),splitLine=list(show=FALSE),
      axisLabel=list(distance=16,fontSize=12),anchor=list(show=TRUE,showAbove=TRUE,size=14),
      title=list(fontSize=13,offsetCenter=vi_array(list(0,"78%"))),
      detail=list(formatter="{value}",fontWeight="700",fontSize=32,offsetCenter=vi_array(list(0,"40%")),valueAnimation=FALSE)))
    option<-.vi_family_root(d,s,list(q),detail="Supplied indicator and explicit domain; no percentage or target inferred")
    return(.vi_part_finish(option,.vi_gauge_media(),!is.null(s$options$media)))
  }
  .vi_one_column(d,m$x);.vi_one_column(d,m$y)
  xs<-.vi_category_levels(d$data[[m$x]],"x");ys<-.vi_category_levels(d$data[[m$y]],"y")
  if(anyDuplicated(d$data[,c(m$x,m$y),with=FALSE])) .vi_chart_stop("DUPLICATE_CELL","x/y","one supplied value per categorical cell; prepare aggregation explicitly")
  dom<-p$domain
  if(is.null(dom)){if(all(is.na(v))).vi_chart_stop("COLOR_DOMAIN","value","no observed finite values; supply an explicit color domain");dom<-range(v,na.rm=TRUE)}
  if(!is.numeric(dom)||length(dom)!=2L||any(!is.finite(dom))||dom[1]>dom[2]) .vi_chart_stop("COLOR_DOMAIN","domain","requires explicit finite ordered display bounds")
  .vi_hl_array_boundary(p$colors,"colors");if(!is.character(p$colors)||length(p$colors)<2L||anyNA(p$colors)||any(!nzchar(p$colors))) .vi_chart_stop("HEATMAP_COLORS","colors","two or more explicit colors required")
  if(!is.logical(p$labels)||length(p$labels)!=1L||is.na(p$labels)) .vi_chart_stop("CELL_LABELS","labels","use TRUE or FALSE")
  rows<-lapply(seq_along(v),function(i)list(match(as.character(d$data[[m$x]][i]),xs)-1L,match(as.character(d$data[[m$y]][i]),ys)-1L,v[[i]]))
  heat_policy<-.vi_reading_policy(v,.vi_shared_unit(d,m$value))
  heat_label<-list(show=p$labels)
  if(isTRUE(p$labels)&&is.null(p$series_options$label$formatter))heat_label$formatter<-.vi_reading_formatter(heat_policy)
  heat_layout<-if(isTRUE(p$labels)).vi_label_layout() else list(hideOverlap=TRUE)
  q<-.vi_family_series("heatmap",p$series_options,list(name=m$value,data=rows,label=heat_label,labelLayout=heat_layout))
  ends<-.vi_endpoint_text(dom[1],dom[2])
  axis_wrap<-function(labels) if(!.vi_needs_category_wrap(labels)) list() else list(axisLabel=list(formatter=.vi_category_wrap_formatter(),overflow="break",lineHeight=14))
  extra<-list(aria=list(decal=list(show=FALSE)),xAxis=list(vi_axis_spec("category",m$x,data=unname(xs),options=.vi_object_merge(list(nameLocation="middle",nameGap=34),axis_wrap(xs)))),yAxis=list(vi_axis_spec("category",m$y,data=unname(ys),options=.vi_object_merge(list(nameLocation="middle",nameRotate=90,nameGap=56),axis_wrap(ys)))),visualMap=list(min=dom[1],max=dom[2],dimension=2L,orient="horizontal",left="center",bottom=8,itemWidth=12,itemHeight=180,text=ends,textGap=10,textStyle=list(color="#5c6b80",fontSize=11),inRange=list(color=unname(p$colors))))
  extra$grid<-list(viCategoryAuto=TRUE,top=85,bottom=140,left=70,right=35,containLabel=TRUE)
  extra$dataZoom<-c(.vi_nav_pair("x",id="vi-category-x"),.vi_nav_pair("y",id="vi-category-y"))
  extra$dataZoom<-lapply(extra$dataZoom,function(z) {
   n<-if(!is.null(z$xAxisIndex))length(xs) else length(ys)
   z$start<-NULL;z$end<-NULL;z$startValue<-0L;z$endValue<-max(0L,min(n,20L)-1L)
   z$rangeMode<-list("value","value");z$disabled<-TRUE
   if(identical(z$type,"slider"))z$show<-FALSE
   z
  })
  extra$toolbox<-list(feature=list(dataView=list(show=TRUE,readOnly=TRUE,title="Data",lang=list("Data","Close","Refresh"))))
  option<-.vi_family_root(d,s,list(q),extra,"Supplied categorical cells; absent/missing cells remain gaps; the renderer adds no aggregation, binning or zero fill")
  if(is.null(s$options$tooltip$confine))option$tooltip$confine<-TRUE
  # The color bar is a short strip under the category name. An explicit grid keeps its bottom.
  if(is.null(s$options$grid)&&(is.null(option$grid$bottom)||identical(option$grid$bottom,40))) option$grid$bottom<-140
  option
}