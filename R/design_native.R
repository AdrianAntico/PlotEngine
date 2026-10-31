# Presentation payloads only. No scientific coordinates, identities or values change.
.vi_hex <- function(color) is.character(color)&&length(color)==1L&&!is.na(color)&&grepl("^#[0-9A-Fa-f]{6}$", color)
.vi_wash <- function(color, alpha) {
 if(!.vi_hex(color)) return(sprintf("rgba(37,99,235,%.2f)", alpha))
 rgb <- grDevices::col2rgb(color)[,1]
 sprintf("rgba(%d,%d,%d,%.2f)", rgb[[1]], rgb[[2]], rgb[[3]], alpha)
}
.vi_node_rim <- function(color, dark) {
 if(!.vi_hex(color)) return(if(isTRUE(dark)) "#e2e8f0" else "#1e293b")
 grDevices::colorRampPalette(c(color, if(isTRUE(dark)) "#f8fafc" else "#0f172a"))(6)[[2]]
}
.vi_transition_muted <- function(color, paper) {
 if(!.vi_hex(color)) return("#94a3b8")
 base <- if(.vi_hex(paper)) paper else "#ffffff"
 grDevices::colorRampPalette(c(base, color))(5)[[3]]
}
.vi_transition_ramp <- function(color, paper) {
 if(!.vi_hex(color)) return(c("#e7eef8","#1d4e89"))
 base <- if(.vi_hex(paper)) paper else "#ffffff"
 grDevices::colorRampPalette(c(base, color))(6)[c(2,6)]
}
.vi_js_array <- function(values) {
 parts <- vapply(as.character(values), function(x) {
  x <- gsub("\\", "\\\\", x, fixed=TRUE)
  x <- gsub("'", "\\'", x, fixed=TRUE)
  x <- gsub("\r", "", x, fixed=TRUE)
  x <- gsub("\n", "\\n", x, fixed=TRUE)
  x <- gsub("&", "\\u0026", x, fixed=TRUE)
  x <- gsub("<", "\\u003c", x, fixed=TRUE)
  paste0("'", x, "'")
 }, "")
 paste0("[", paste(parts, collapse=","), "]")
}
.vi_parallel_default_line <- function(style) {
 is.list(style) && is.numeric(style$width) && length(style$width)==1L && identical(style$width, 1.5) &&
  is.numeric(style$opacity) && length(style$opacity)==1L && identical(style$opacity, 0.45)
}
# Display weight only. The dataset coordinates stay on their own axes.
.vi_parallel_ink <- function(rows) {
 if(!is.numeric(rows)||length(rows)!=1L||!is.finite(rows)||rows<=0) return(NULL)
 rows <- as.integer(rows)
 if(rows<=8L) list(width=2.25, opacity=0.9)
 else if(rows<=24L) list(width=1.7, opacity=0.62)
 else if(rows<=80L) list(width=1.2, opacity=0.4)
 else list(width=1, opacity=0.22)
}
.vi_parallel_rows <- function(option, series) {
 datasets <- .vi_config_components(option$dataset)
 if(!length(datasets)) return(0L)
 src <- datasets[[1L]]$source
 if(!is.list(src)||!length(src)) return(0L)
 total <- length(src[[1L]])
 index <- series$datasetIndex
 if(is.null(index)||!is.numeric(index)||length(index)!=1L||!is.finite(index)||index<=0) return(as.integer(total))
 slot <- as.integer(index)+1L
 if(slot<1L||slot>length(datasets)) return(as.integer(total))
 config <- datasets[[slot]]$transform$config
 column <- src[[config$dimension]]
 val <- config[["="]]
 if(is.null(column)||is.null(val)) return(as.integer(total))
 as.integer(sum(column==val, na.rm=TRUE))
}
.vi_parallel_names <- function(axes) {
 vapply(axes, function(a) if(is.character(a$name)&&length(a$name)==1L&&!is.na(a$name)) a$name else "", "")
}
.vi_parallel_axes <- function(option, fg, quiet, accent, size) {
 axes <- .vi_config_components(option$parallelAxis)
 if(!length(axes)) return(list())
 labels <- .vi_parallel_names(axes)
 longest <- if(length(labels)) max(nchar(labels)) else 0L
 n <- length(axes)
 name_size <- if(n>=10L) 11 else if(n>=6L) 12 else max(12, size)
 name_width <- if(n>=8L) 72 else if(longest>18L) 108 else if(longest>12L) 96 else 140
 gap <- if(longest>16L) 16 else 12
 lapply(axes, function(a) list(
  scale=TRUE,
  nameGap=gap,
  nameTextStyle=list(color=fg, fontWeight="600", fontSize=name_size, width=name_width, overflow=if(longest>12L) "break" else "none"),
  axisLine=list(lineStyle=list(color=quiet, width=1.25)),
  axisTick=list(show=TRUE, lineStyle=list(color=quiet)),
  axisLabel=list(color=fg, fontSize=11, hideOverlap=TRUE, margin=10),
  splitLine=list(show=FALSE),
  areaSelectStyle=list(width=14, borderWidth=0, color=accent, opacity=1)
 ))
}
.vi_parallel_frame <- function(option, axes) {
 labels <- .vi_parallel_names(axes)
 longest <- if(length(labels)) max(nchar(labels)) else 0L
 n <- length(axes)
 text <- option$title$text
 titled <- is.character(text)&&length(text)==1L&&!is.na(text)&&nzchar(text)
 grouped <- length(.vi_config_components(option$series))>1L
 top <- if(titled) 104 else 72
 if(grouped) top <- top+28
 if(longest>16L) top <- top+22
 side <- if(longest>22L) 168 else if(longest>16L) 132 else if(longest>12L) 104 else NULL
 list(
  parallel=list(left=if(!is.null(side)) side else if(n>=8L) 44 else 68, right=if(!is.null(side)) side else if(n>=8L) 24 else 48, top=top, bottom=46),
  legend=if(grouped) list(show=TRUE, type="scroll", top=if(titled) 58 else 28) else list(show=FALSE),
  subtext=is.null(option$title$subtext)||identical(option$title$subtext, "Each axis keeps its supplied range")
 )
}
.vi_parallel_wrap_name <- function(label, width) {
 label <- if(is.character(label)&&length(label)==1L&&!is.na(label)) label else ""
 if(!nzchar(label)||nchar(label)<=width) return(label)
 words <- strsplit(label, " ", fixed=TRUE)[[1L]]
 if(length(words)<=1L) return(label)
 lines <- character()
 current <- words[[1L]]
 for(word in words[-1L]) {
  candidate <- paste(current, word)
  if(nchar(candidate)<=width) current <- candidate else {
   lines <- c(lines, current)
   current <- word
  }
 }
 paste(c(lines, current), collapse="\n")
}
# Narrow axis titles. The base name stays the supplied label; only the media string breaks.
.vi_parallel_narrow_names <- function(labels, axes_n, viewport=360) {
 best <- NULL
 for(width in c(18L, 16L, 14L, 12L, 10L, 8L)) {
  wrapped <- vapply(labels, .vi_parallel_wrap_name, "", width=width)
  pieces <- unlist(strsplit(wrapped, "\n", fixed=TRUE))
  longest <- max(c(nchar(pieces), 1L))
  line_px <- longest*7.2
  side <- max(44L, as.integer(ceiling(line_px/2)+8))
  gap <- if(axes_n<=1L) Inf else ((viewport-2*side)/max(axes_n-1L, 1L))-line_px
  best <- list(wrapped=wrapped, side=side, lines=max(lengths(strsplit(wrapped, "\n", fixed=TRUE))))
  if(side*2<viewport-48&&gap>=12) break
 }
 best
}
.vi_parallel_media <- function(axes, grouped, title=NULL) {
 labels <- .vi_parallel_names(axes)
 longest <- if(length(labels)) max(nchar(labels)) else 0L
 long_names <- longest>14L
 title_n <- if(is.character(title)&&length(title)==1L&&!is.na(title)) nchar(title) else 0L
 title_extra <- if(title_n>=28L) 22L else 0L
 fit <- if(long_names) .vi_parallel_narrow_names(labels, length(axes)) else NULL
 side <- if(long_names) fit$side else 32L
 list(list(query=list(maxWidth=420), option=list(
  title=list(textStyle=list(width=300, overflow="break"), subtextStyle=list(width=300, overflow="break")),
  legend=list(show=isTRUE(grouped), type="scroll", top=58L+title_extra),
  parallel=list(
   left=side,
   right=if(long_names) side else 46L,
   top=(if(isTRUE(grouped)) 112L else 96L)+title_extra,
   bottom=if(long_names) max(44L, 12L+fit$lines*14L) else 40L
  ),
  parallelAxis=lapply(seq_along(axes), function(i) {
   axis <- list(
    nameLocation=if(long_names) "start" else "end",
    nameRotate=0,
    nameGap=if(long_names) 6 else 8,
    nameTextStyle=list(fontSize=10, align="center", lineHeight=14),
    axisLabel=list(fontSize=9, hideOverlap=TRUE, margin=6)
   )
   if(long_names) axis$name <- fit$wrapped[[i]]
   axis
  })
 )))
}
.vi_parallel_sync_narrow_names <- function(chart) {
 media <- chart$option$media
 if(!is.list(media)||!length(media)||!identical(media[[1L]]$query$maxWidth, 420)) return(chart)
 axes <- .vi_config_components(chart$option$parallelAxis)
 if(!length(axes)) return(chart)
 labels <- .vi_parallel_names(axes)
 if(!length(labels)||max(nchar(labels))<=14L) return(chart)
 fit <- .vi_parallel_narrow_names(labels, length(axes))
 slots <- media[[1L]]$option$parallelAxis
 if(!is.list(slots)||length(slots)<length(labels)) return(chart)
 for(i in seq_along(labels)) slots[[i]]$name <- fit$wrapped[[i]]
 media[[1L]]$option$parallelAxis <- slots
 media[[1L]]$option$parallel$left <- fit$side
 media[[1L]]$option$parallel$right <- fit$side
 media[[1L]]$option$parallel$bottom <- max(44L, 12L+fit$lines*14L)
 chart$option$media <- media
 chart
}
.vi_parallel_columns <- function(series, axes) {
 enc <- series$encode
 n <- length(axes)
 cols <- character(n)
 labels <- character(n)
 for(i in seq_len(n)) {
  value <- enc[[paste0("dim", i-1L)]]
  cols[[i]] <- if(is.character(value)&&length(value)==1L&&!is.na(value)) value else paste0("dim", i-1L)
  name <- axes[[i]]$name
  labels[[i]] <- if(is.character(name)&&length(name)==1L&&!is.na(name)&&nzchar(name)) name else cols[[i]]
 }
 list(columns=cols, labels=labels)
}
.vi_parallel_tooltip <- function(columns, labels) {
 .vi_js(sprintf("function(p){var columns=%s;var labels=%s;var row=p.data;var lines=[];var head='';if(p.seriesName)head=String(p.seriesName);if(p.name)head=head?(head+' \\u00b7 '+p.name):String(p.name);if(head)lines.push(head);for(var i=0;i<columns.length;i++){var value;if(row&&Object.prototype.toString.call(row)==='[object Object]')value=row[columns[i]];else if(Object.prototype.toString.call(row)==='[object Array]'){var enc=p.encode||{};var idx=enc['dim'+i];if(Object.prototype.toString.call(idx)==='[object Array]')idx=idx[0];if(typeof idx!=='number')idx=i;value=row[idx];}if(value===undefined||value===null)continue;lines.push(labels[i]+': '+value);}return lines.join('<br/>');}", .vi_js_array(columns), .vi_js_array(labels)))
}
.vi_scene_default_edge <- function(color) is.character(color)&&length(color)==1L&&!is.na(color)&&tolower(color)%in%c("#5b6d82","#cbd5e1","#52657a")
.vi_scene_default_group <- function(color) is.character(color)&&length(color)==1L&&!is.na(color)&&color%in%c("rgba(29,78,137,0.07)","rgba(56,189,248,0.10)","rgba(37,99,235,0.06)")
.vi_design_native_patch <- function(option,design,palette,fg,size) {
 out<-list();dark<-design$mode=="dark"
 colors<-if(length(palette))palette else if(is.character(option$color))option$color else c("#2563eb","#e07a2f")
 paper<-if(is.character(design$native$backgroundColor)&&length(design$native$backgroundColor)==1L&&nzchar(design$native$backgroundColor)) design$native$backgroundColor else if(isTRUE(dark)) "#0f172a" else "#ffffff"
 ss<-.vi_config_components(option$series)
 if(length(palette)&&!is.null(option$visualMap)) {
  ramp<-colors
  if(any(vapply(ss,function(s) is.list(s)&&identical(s$id,"transitions"), logical(1)))) ramp<-.vi_transition_ramp(colors[[1]], paper)
  out$visualMap<-lapply(.vi_config_components(option$visualMap),function(v){v$inRange$color<-ramp;v$textStyle$color<-fg;v})
 }
 out$series<-lapply(seq_along(ss),function(i){
  s<-ss[[i]];pseries<-list(type=s$type);col<-colors[[(i-1L)%%length(colors)+1L]]
  if(design$labels!="auto")pseries$label<-list(show=design$labels=="all",color=fg,fontSize=size)
  if(identical(s$type,"heatmap"))pseries$label<-.vi_object_merge(if(is.null(pseries$label))list() else pseries$label,list(color=vi_null(),textBorderWidth=0))
  if(identical(s$type,"bar")&&!identical(design$labels,"none"))pseries$labelLayout<-.vi_label_layout()
  if(identical(s$type,"graph"))pseries$labelLayout<-list(hideOverlap=TRUE)
  if(identical(s$type,"boxplot")) {
   pseries$itemStyle<-list(color=grDevices::adjustcolor(col, alpha.f=0.48), borderColor=col, borderWidth=1.5)
  } else if(identical(s$type,"custom")&&identical(s$name,"Supplied bin counts")) {
   pseries$itemStyle<-list(color=if(identical(design$fill,"gradient")).vi_bar_gradient(col) else col, borderColor=paper, borderWidth=1)
  } else if(length(palette)&&is.null(option$visualMap)&&s$type%in%c("bar","line","scatter","lines","scatter3D","line3D")) {
   pseries$itemStyle$color<-if(design$fill=="gradient"&&s$type=="bar").vi_bar_gradient(col) else col
   if(s$type%in%c("line","lines","line3D"))pseries$lineStyle$color<-col
  }
  if(identical(s$type,"pie")) {
   if(is.null(pseries$itemStyle))pseries$itemStyle<-list()
   pseries$itemStyle$borderColor<-paper
   if(is.null(pseries$label))pseries$label<-list()
   pseries$label$color<-fg
  }
  if(identical(s$type,"scatter")&&identical(s$name,"Supplied outliers")) {
   if(is.null(pseries$itemStyle)) pseries$itemStyle<-list()
   pseries$itemStyle$borderColor<-paper
   if(is.null(pseries$itemStyle$borderWidth)) pseries$itemStyle$borderWidth<-1
  }
  if(identical(s$type,"bar")&&design$style%in%c("scientific","minimal")){
   if(is.null(pseries$itemStyle))pseries$itemStyle<-list()
   pseries$itemStyle$borderRadius<-c(0,0,0,0)
  }
  if(!is.null(s$itemPayload)&&startsWith(s$id,"vi-scene-")) {
   font<-paste0("600 ",size,"px ",if(is.null(design$font_family))"system-ui, sans-serif" else design$font_family)
   p<-s$itemPayload;p$font<-font;p$labelShow<-design$labels!="none"
   if(s$id=="vi-scene-nodes") {
    fills<-vapply(s$data,function(r){col<-r$itemStyle$color;if(is.character(col)&&length(col)==1L&&!is.na(col))col else ""}, "")
    distinct<-length(unique(fills[nzchar(fills)]))>1L
    if(!distinct) {
     painted<-if(length(palette))colors[[1L]] else if(dark)"#38bdf8" else if(length(fills)&&nzchar(fills[[1L]]))fills[[1L]] else p$fill
     if(is.list(painted)&&!is.null(painted$colorStops))painted<-utils::tail(painted$colorStops,1L)[[1L]]$color
     p$label<-if(is.character(painted)).vi_ink_on(painted) else if(dark)"#0f172a" else "#ffffff"
     p$fill<-painted
     if(design$fill=="gradient"&&is.character(p$fill))p$fill<-.vi_bar_gradient(p$fill)
     rim<-.vi_node_rim(if(is.character(painted)) painted else colors[[1]], dark)
     pseries$data<-lapply(s$data,function(r){r$itemStyle$color<-if(is.list(p$fill))painted else p$fill;r$itemStyle$fill<-r$itemStyle$color;r$itemStyle$stroke<-rim;r$itemStyle$borderColor<-rim;r$viLabelInk<-p$label;r})
    } else {
     pseries$data<-lapply(s$data,function(r){r$viLabelInk<-.vi_ink_on(r$itemStyle$color);r})
    }
   }
   if(s$id=="vi-scene-edges"){
    ink<-.vi_transition_muted(if(length(colors)) colors[[1]] else if(dark) "#cbd5e1" else "#52657a", paper)
    p$color<-ink;p$label<-fg;p$background<-paper
    pseries$data<-lapply(s$data,function(r){
     col<-if(is.list(r$itemStyle)) r$itemStyle$color else NULL
     if(!(isTRUE(r$viPaint)||.vi_scene_default_edge(col))) return(r)
     if(is.null(r$itemStyle)) r$itemStyle<-list()
     r$itemStyle$color<-ink;r$itemStyle$stroke<-ink;r$viPaint<-TRUE;r
    })
   }
   if(s$id=="vi-scene-groups"){
    p$fill<-.vi_wash(if(length(colors)) colors[[1]] else "#2563eb", if(dark) 0.14 else 0.08)
    p$stroke<-.vi_transition_muted(if(length(colors)) colors[[1]] else "#64748b", paper)
    p$label<-fg
    pseries$data<-lapply(s$data,function(r){
     col<-if(is.list(r$itemStyle)) r$itemStyle$color else NULL
     if(!(isTRUE(r$viPaint)||.vi_scene_default_group(col))) return(r)
     if(is.null(r$itemStyle)) r$itemStyle<-list()
     r$itemStyle$fill<-p$fill;r$itemStyle$color<-p$fill;r$itemStyle$stroke<-p$stroke;r$itemStyle$borderColor<-p$stroke;r$viPaint<-TRUE;r
    })
   }
   if(s$id=="vi-scene-notes")p$color<-fg
   pseries$itemPayload<-p
  }
  if(identical(s$id,"transitions")&&is.list(s$data)) {
   pseries$data<-lapply(s$data,function(cell){
    border<-if(is.list(cell$itemStyle)) cell$itemStyle$borderColor else NULL
    focused<-isTRUE(cell$viPaint)||(is.list(cell$itemStyle)&&identical(cell$itemStyle$borderWidth,2)&&is.character(border)&&length(border)==1L&&tolower(border)%in%c("#172554"))
    if(!focused) return(cell)
    if(is.null(cell$itemStyle)) cell$itemStyle<-list()
    cell$itemStyle$borderColor<-fg;cell$viPaint<-TRUE;cell
   })
  }
  # Theme paint for the state graph. Supplied weights, curveness, and focus size stay.
  if(identical(s$id,"state-network")) {
   quiet<-colors[[1]];focus_color<-if(length(colors)>1L) colors[[2]] else colors[[1]]
   if(is.null(s$selectedMode)) pseries$selectedMode<-"single"
   node_name<-stats::setNames(vapply(s$data,function(node){
    if(is.character(node$name)&&length(node$name)==1L&&!is.na(node$name)) node$name else if(is.character(node$id)&&length(node$id)==1L) node$id else ""
   },""),vapply(s$data,function(node) if(is.character(node$id)&&length(node$id)==1L) node$id else "",""))
   pseries$data<-lapply(s$data,function(node){
    col<-if(is.list(node$itemStyle)) node$itemStyle$color else NULL
    generated<-isTRUE(node$viPaint)||(is.character(col)&&length(col)==1L&&tolower(col)%in%c("#64748b","#1d4e89"))
    if(!generated) return(node)
    focused<-isTRUE(node$viActive)||(is.numeric(node$symbolSize)&&length(node$symbolSize)==1L&&node$symbolSize==40)||(is.character(col)&&length(col)==1L&&tolower(col)=="#1d4e89")
    if(is.null(node$itemStyle)) node$itemStyle<-list()
    node$itemStyle$color<-if(focused) focus_color else quiet
    node$itemStyle$borderColor<-paper
    node$itemStyle$borderWidth<-if(focused) 3 else 1.5
    node$viPaint<-TRUE;node$viActive<-focused;node
   })
   if(is.list(s$links)) pseries$links<-lapply(s$links,function(link){
    col<-if(is.list(link$lineStyle)) link$lineStyle$color else NULL
    generated<-isTRUE(link$viPaint)||(is.character(col)&&length(col)==1L&&tolower(col)%in%c("#1d4e89","#cbd5e1"))
    if(!generated) return(link)
    active<-isTRUE(link$viActive)||(is.character(col)&&length(col)==1L&&tolower(col)=="#1d4e89")
    if(is.null(link$lineStyle)) link$lineStyle<-list()
    link$lineStyle$color<-if(active) quiet else .vi_transition_muted(quiet, paper)
    if(is.null(link$name)) {
     from<-node_name[[as.character(link$source)]];to<-node_name[[as.character(link$target)]]
     if(is.character(from)&&length(from)==1L&&nzchar(from)&&is.character(to)&&length(to)==1L&&nzchar(to)) link$name<-paste0(from," -> ",to)
    }
    link$viPaint<-TRUE;link$viActive<-active;link
   })
   pseries$label<-.vi_object_merge(list(color=fg,width=120,overflow="break"), if(is.null(pseries$label)) list() else pseries$label)
   pseries$labelLayout<-list(hideOverlap=FALSE)
   pseries$edgeLabel<-list(show=TRUE,formatter=if(is.null(s$edgeLabel$formatter)) "{c}" else s$edgeLabel$formatter,color=fg,fontWeight="600",fontSize=12,backgroundColor=paper,borderColor=.vi_transition_muted(quiet, paper),borderWidth=1,borderRadius=4,padding=c(2,5))
   if(is.null(s$emphasis$focus)) pseries$emphasis<-list(focus="adjacency",scale=TRUE)
   if(is.null(s$blur)) pseries$blur<-list(itemStyle=list(opacity=0.35),lineStyle=list(opacity=0.12))
   if(is.numeric(s$top)&&length(s$top)==1L&&s$top==78) { pseries$top<-96;pseries$bottom<-56;pseries$left<-36;pseries$right<-36 }
  }
  if(identical(s$type,"parallel")) {
   if(.vi_parallel_default_line(s$lineStyle)) {
    ink<-.vi_parallel_ink(.vi_parallel_rows(option,s))
    if(!is.null(ink)) pseries$lineStyle<-list(width=ink$width, opacity=ink$opacity)
   }
   if(is.null(s$emphasis)) pseries$emphasis<-list(lineStyle=list(width=3.2, opacity=1))
  }
  pseries
 })
 if(any(vapply(ss,function(s) is.list(s)&&identical(s$id,"state-network"), logical(1)))&&is.null(option$media)) {
  out$media<-list(list(query=list(maxWidth=420),option=list(
   title=list(textStyle=list(width=220,overflow="break"),subtextStyle=list(width=220,overflow="break")),
   series=list(list(top=108,bottom=72,left=20,right=20,label=list(fontSize=11,width=84),edgeLabel=list(show=FALSE)))
  )))
 }
 if(is.null(option$tooltip$formatter)) {
  if(any(vapply(ss,function(s) is.list(s)&&identical(s$id,"state-network"),logical(1)))) {
   out$tooltip$formatter<-.vi_js("function(p){var d=p.data||{};var edge=p.dataType==='edge'||(d.source!=null&&d.target!=null&&d.name==null);if(edge){var text=d.name||((d.source||'')+' -> '+(d.target||''));if(d.value!==undefined&&d.value!==null)text=text+': '+d.value;return text;}return d.name||p.name||'';}")
  } else if(any(vapply(ss,function(s) is.list(s)&&identical(s$id,"transitions"),logical(1)))) {
   out$tooltip$formatter<-.vi_js("function(p){var d=p.data||{};var v=d.value;var shown=(v&&v.length>2)?v[2]:null;var name=d.name||p.name||'';if(shown===undefined||shown===null)return name;return name+': '+shown;}")
  }
 }
 parallel_series<-Filter(function(s) is.list(s)&&identical(s$type,"parallel"), ss)
 if(length(parallel_series)) {
  axes<-.vi_config_components(option$parallelAxis)
  quiet<-if(isTRUE(dark)) "#d6dee8" else "#5c6b80"
  accent<-.vi_wash(if(length(colors)) colors[[1]] else "#2563eb", if(isTRUE(dark)) 0.34 else 0.2)
  frame<-.vi_parallel_frame(option, axes)
  out$parallel<-frame$parallel
  out$parallelAxis<-.vi_parallel_axes(option, fg, quiet, accent, size)
  out$legend<-frame$legend
  if(isTRUE(frame$subtext)) out$title<-.vi_object_merge(if(is.null(out$title)) list() else out$title, list(subtext="Each axis keeps its supplied range", subtextStyle=list(color=quiet, fontSize=12, width=560, overflow="break")))
  if(is.null(option$media)&&is.null(out$media)) out$media<-.vi_parallel_media(axes, length(parallel_series)>1L, option$title$text)
  if(is.null(option$tooltip$formatter)&&is.null(out$tooltip$formatter)) {
   spec<-.vi_parallel_columns(parallel_series[[1L]], axes)
   out$tooltip<-list(formatter=.vi_parallel_tooltip(spec$columns, spec$labels), confine=TRUE)
  }
 }
 if(length(palette)&&any(vapply(ss,function(s) identical(s$type,"pie"),logical(1)))) out$color<-as.list(unname(colors))
 out
}
