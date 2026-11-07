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
 else if(rows<=240L) list(width=1, opacity=0.22)
 else if(rows<=1000L) list(width=0.9, opacity=0.12)
 else list(width=0.8, opacity=0.06)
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
  nameTextStyle=list(color=fg, fontWeight="600", textShadowBlur=0, textShadowOffsetX=0, textShadowOffsetY=0, fontSize=name_size, width=name_width, overflow=if(longest>12L) "break" else "none"),
  axisLine=list(show=TRUE, lineStyle=list(color=quiet, width=1.25)),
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
 top <- 144
 if(grouped) top <- top+28
 if(longest>16L) top <- top+22
 side <- if(longest>22L) 168 else if(longest>16L) 132 else if(longest>12L) 104 else NULL
 list(
  parallel=list(left=if(!is.null(side)) side else if(n>=8L) 44 else 68, right=if(!is.null(side)) side else if(n>=8L) 24 else 72, top=top, bottom=46),
  legend=if(grouped) list(show=TRUE, type="scroll", top=112) else list(show=FALSE),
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
 if(length(axes)>=5L)return(.vi_parallel_dense_media(axes,grouped,title))
 labels <- .vi_parallel_names(axes)
 longest <- if(length(labels)) max(nchar(labels)) else 0L
 long_names <- longest>14L
 title_n <- if(is.character(title)&&length(title)==1L&&!is.na(title)) nchar(title) else 0L
 title_extra <- if(title_n>=28L) 22L else 0L
 fit <- if(long_names) .vi_parallel_narrow_names(labels, length(axes)) else NULL
 side <- if(long_names) fit$side else 32L
 list(list(query=list(maxWidth=420), option=list(
  title=list(textStyle=list(width=300, overflow="break"), subtextStyle=list(width=300, overflow="break")),
  legend=list(show=isTRUE(grouped), type="scroll", top=112L+title_extra),
  parallel=list(
   left=side,
   right=if(long_names) side else 72L,
   top=(if(isTRUE(grouped)) 184L else 136L)+title_extra,
   bottom=if(long_names) max(44L, 12L+fit$lines*14L) else 40L
  ),
  parallelAxis=lapply(seq_along(axes), function(i) {
   axis <- list(
    nameLocation=if(long_names) "start" else "end",
    nameRotate=0,
    nameGap=if(long_names) 6 else 8,
    nameTextStyle=list(fontSize=11, align="center", width=72, overflow="truncate", lineHeight=14),
    axisLabel=list(fontSize=11, hideOverlap=TRUE, margin=6)
   )
   if(long_names) axis$name <- fit$wrapped[[i]]
   axis
  })
 )))
}
.vi_parallel_dense_media <- function(axes,grouped,title=NULL) {
 labels<-.vi_parallel_names(axes);n<-length(labels)
 make<-function(viewport,query) {
  if(viewport<=420L&&n>=8L)return(list(query=query,option=list(
   title=list(textStyle=list(width=viewport-64,overflow="break"),subtextStyle=list(width=min(viewport-64,256),overflow="break")),
   legend=list(show=isTRUE(grouped),type="scroll",top=112L,left=24,right=24),
   parallel=list(layout="vertical",left=154,right=28,top=190,bottom=38),
   parallelAxis=lapply(labels,function(label)list(
    name=.vi_parallel_wrap_name(label,17L),nameLocation="start",nameRotate=0,nameGap=28,
    nameTextStyle=list(width=114,overflow="break",align="right",fontSize=11,lineHeight=13,textShadowBlur=0,textShadowOffsetX=0,textShadowOffsetY=0),
    axisLabel=list(fontSize=9,margin=4,hideOverlap=TRUE,formatter=.vi_js("function(v,i){if(typeof v!=='number')return v;if(i%2)return '';var a=Math.abs(v);return a!==0&&(a>=10000||a<.01)?v.toExponential(1).replace('e+','e'):String(Number(v.toPrecision(3)));}"))
   )))))
  side<-42L;slot<-max(20,floor((viewport-2*side)/(n-1)-8));chars<-max(3L,floor(slot/6.5))
  wrap<-function(label) {
   words<-strsplit(label," ",fixed=TRUE)[[1]]
   words<-unlist(lapply(words,function(word)substring(word,seq(1,max(1,nchar(word)),by=chars),seq(1,max(1,nchar(word)),by=chars)+chars-1L)))
   .vi_parallel_wrap_name(paste(words,collapse=" "),chars)
  }
  wrapped<-vapply(labels,wrap,"")
  lines<-max(1,lengths(strsplit(wrapped,"\n",fixed=TRUE)))
  room<-min(100L,lines*14L+12L)
  header<-if(isTRUE(grouped))152L else 114L
  if(is.character(title)&&length(title)==1L&&nchar(title)>=28L)header<-header+24L
  list(query=query,option=list(
   title=list(textStyle=list(width=viewport-64,overflow="break"),subtextStyle=list(width=viewport-64,overflow="break")),
   legend=list(show=isTRUE(grouped),type="scroll",top=112L,left=24,right=24),
   parallel=list(layout="horizontal",left=side,right=side,top=header+room,bottom=room+18L),
   parallelAxis=lapply(seq_along(axes),function(i)list(
    name=wrapped[[i]],nameLocation=if(i%%2L)"end" else "start",nameGap=14,nameRotate=0,
    nameTextStyle=list(fontSize=11,fontWeight="600",align=if(i==1L)"left" else if(i==n)"right" else "center",width=slot,overflow="break",lineHeight=14),
    axisLabel=list(fontSize=10,margin=5,hideOverlap=TRUE,formatter=.vi_js("function(v,i){if(typeof v!=='number')return v;if(i%2)return '';var a=Math.abs(v);return a!==0&&(a>=10000||a<.01)?v.toExponential(1).replace('e+','e'):String(Number(v.toPrecision(3)));}"))
   ))))
 }
 out<-list(make(390,list(maxWidth=420)),make(768,list(minWidth=421,maxWidth=800)))
 if(n>=8L) {
  longest<-max(nchar(labels));side<-if(longest>22)168 else if(longest>16)132 else if(longest>12)104 else 44
  out[[3]]<-list(query=list(minWidth=801),option=list(
   parallel=list(layout="horizontal",left=side,right=side,top=144+if(isTRUE(grouped))28 else 0,bottom=46),
   parallelAxis=lapply(labels,function(label)list(name=.vi_parallel_wrap_name(label,12L),nameLocation="end",nameRotate=0,nameGap=16,
    nameTextStyle=list(width=72,align="center",overflow="break",lineHeight=14,fontSize=11),
    axisLabel=list(fontSize=11,margin=10,formatter=.vi_js("function(v){return v;}"))))))
 }
 out
}
.vi_parallel_sync_narrow_names <- function(chart) {
 media <- chart$option$media
 if(!is.list(media)||!length(media)||!identical(media[[1L]]$query$maxWidth, 420)) return(chart)
 axes <- .vi_config_components(chart$option$parallelAxis)
 if(!length(axes)) return(chart)
 if(length(axes)>=5L) {
  fresh<-.vi_parallel_dense_media(axes,length(chart$option$series)>1L,chart$option$title$text)
  for(j in seq_len(min(length(fresh),length(media)))) {
   for(i in seq_along(axes))media[[j]]$option$parallelAxis[[i]]$name<-fresh[[j]]$option$parallelAxis[[i]]$name
  }
  chart$option$media<-media;return(chart)
 }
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
.vi_parallel_media_overrides <- function(option,native) {
 if(is.null(option$parallel)||is.null(option$media)||!is.null(native$media))return(option)
 for(j in seq_along(option$media))if(!is.null(option$media[[j]]$option$parallel)&&!is.null(native[["parallel"]]))
  option$media[[j]]$option$parallel<-.vi_object_merge(option$media[[j]]$option$parallel,native[["parallel"]])
 if(is.null(native$parallelAxis))return(option)
 keys<-c('name','nameLocation','nameRotate','nameGap','nameTextStyle','axisLabel','axisLine','axisTick','areaSelectStyle')
 own<-lapply(.vi_config_components(native$parallelAxis),function(a)a[intersect(names(a),keys)])
 for(j in seq_along(option$media))if(!is.null(option$media[[j]]$option$parallelAxis))
  option$media[[j]]$option<-.vi_native_resolve(option$media[[j]]$option,user=list(parallelAxis=own))
 option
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
.vi_hex_is <- function(color, target) is.character(color)&&length(color)==1L&&!is.na(color)&&tolower(color)==tolower(target)
.vi_same_number <- function(x, target) is.numeric(x)&&length(x)==1L&&!is.na(x)&&isTRUE(all.equal(as.numeric(x), target, tolerance=1e-8))
.vi_geometry_hold <- function(id) is.character(id)&&length(id)==1L&&!is.na(id)&&id%in%c("ternary-boundary","ternary-grid","ternary-corners","supplied-vectors","supplied-effect-intervals","supplied-effect-estimates","supplied-compositions")
# Display weight only. Endpoint coordinates stay on the series.
.vi_vector_ink <- function(n) {
 if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n<=12) list(symbol=22, width=3.2, opacity=0.96)
 else if(n<=40) list(symbol=12, width=1.9, opacity=0.9)
 else if(n<=120) list(symbol=7, width=1.25, opacity=0.72)
 else list(symbol=4.5, width=1, opacity=0.55)
}
.vi_forest_ink <- function(n) {
 if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n<=8) list(symbol=16, width=3.25)
 else if(n<=24) list(symbol=11, width=2.3, opacity=1)
 else if(n<=80) list(symbol=7, width=1.5)
 else list(symbol=5, width=1.1)
}
.vi_ternary_ink <- function(n) {
 if(!is.numeric(n)||length(n)!=1L||!is.finite(n)||n<=12) list(symbol=18, opacity=0.94)
 else if(n<=40) list(symbol=11, opacity=0.86)
 else if(n<=120) list(symbol=7, opacity=0.7)
 else list(symbol=5, opacity=0.48)
}
.vi_geometry_tick <- function() .vi_js("function(v){if(v===null||v===undefined||!isFinite(v))return '';if(Object.is(v,-0))return '-0';if(v===0)return '0';var digits=Math.abs(v)>=1000||Math.abs(v)<0.01?4:6;var text=Number(v.toPrecision(digits));return Object.is(text,-0)?'-0':String(text);}")
.vi_geometry_stage <- function(width, height, top, accent, dark, left="center") {
 list(list(type="rect", left=left, top=top, z=-1, silent=TRUE, viGeometryPlate=TRUE,
  shape=list(width=width, height=height, r=18),
  style=list(fill=.vi_wash(accent, if(isTRUE(dark)) 0.16 else 0.05), stroke=.vi_wash(accent, if(isTRUE(dark)) 0.38 else 0.18), lineWidth=1.25)))
}
.vi_plain_number <- function(value) {
 if(!is.numeric(value)||length(value)!=1L||!is.finite(value)) return("")
 if(value==0&&is.infinite(1/value)&&1/value<0) return("-0")
 if(value==0) return("0")
 format(signif(value, 4), trim=TRUE, scientific=FALSE, drop0trailing=TRUE)
}
.vi_palette_ink <- function(colors, index) {
 if(!length(colors)) return("#2458A6")
 colors[[((index-1L)%%length(colors))+1L]]
}
.vi_series_authored_color <- function(explicit, index) {
 parts<-.vi_config_components(explicit$series)
 if(index>length(parts)||!is.list(parts[[index]])) return(NULL)
 part<-parts[[index]]
 line<-part$lineStyle$color; item<-part$itemStyle$color
 if(is.character(line)&&length(line)==1L&&!is.na(line)&&nzchar(line)) return(line)
 if(is.character(item)&&length(item)==1L&&!is.na(item)&&nzchar(item)) return(item)
 NULL
}
# A later theme apply no longer sees the constructor hex. The flag marks ink we painted.
.vi_data_identity <- function(data) {
 if(!is.list(data)||is.matrix(data)) return(FALSE)
 any(vapply(data, function(item) is.list(item)&&isTRUE(item$viIdentityInk), logical(1)))
}
.vi_generated_plate <- function(graphic) {
 if(is.null(graphic)) return(TRUE)
 parts<-if(is.list(graphic$elements))graphic$elements else .vi_config_components(graphic)
 length(parts)>0L && all(vapply(parts, function(g) is.list(g)&&isTRUE(g$viGeometryPlate), logical(1)))
}
.vi_media_width <- function(media, width) {
 if(!is.list(media)) return(FALSE)
 any(vapply(.vi_config_components(media), function(m) is.list(m)&&is.list(m$query)&&identical(m$query$maxWidth, width), logical(1)))
}
.vi_stage_side <- function(height, base) {
 if(!is.numeric(height)||length(height)!=1L||!is.finite(height)||height<=560) return(base)
 as.numeric(min(640, max(base, height-100)))
}
.vi_bound_text <- function(value) {
 if(length(value)!=1L||is.null(value)||(is.numeric(value)&&is.na(value))) return("missing")
 .vi_plain_number(value)
}
.vi_inspector_card <- function(title, headers, rows, inks, fg, quiet, accent, dark, note=NULL, left=NULL, right=NULL, top=92, compact=FALSE) {
 n<-length(rows)
 if(!n) return(NULL)
 # Numeric observations need body-text contrast, not accent-muted guide ink.
 quiet<-.vi_wash(fg,0.82)
 name_long<-any(vapply(rows, function(r) is.character(r[[1L]])&&nchar(r[[1L]])>16L, logical(1)))
 row_h<-if(isTRUE(compact))20L else if(name_long) 42L else 28L
 xs<-if(isTRUE(compact))c(34L,120L,190L,260L)[seq_along(headers)] else c(34L, 168L, 252L, 336L, 420L)[seq_along(headers)]
 width<-if(isTRUE(compact))330L else xs[[length(xs)]]+if(name_long) 28L else 56L
 head_y<-if(isTRUE(compact))32L else 44L
 body<-head_y+if(isTRUE(compact))20L else 24L
 note_h<-if(is.character(note)&&length(note)==1L&&!is.na(note)&&nzchar(note)) 28L else 0L
 height<-body+n*row_h+if(isTRUE(compact))12L else 16L+note_h
 fill<-if(isTRUE(dark)) .vi_wash("#f8fafc", 0.06) else .vi_wash(accent, 0.045)
 stroke<-if(isTRUE(dark)) .vi_wash("#f8fafc", 0.18) else .vi_wash(accent, 0.24)
 children<-list(
  list(type="rect", silent=TRUE, z=1, shape=list(x=0, y=0, width=width, height=height, r=16), style=list(fill=fill, stroke=stroke, lineWidth=1.25)),
  list(type="text", silent=TRUE, z=3, left=16, top=14, style=list(text=title, fill=fg, fontSize=14, fontWeight="700"))
 )
 for(j in seq_along(headers)) children[[length(children)+1L]]<-list(type="text", silent=TRUE, z=3, left=xs[[j]], top=head_y, style=list(text=headers[[j]], fill=quiet, fontSize=11, fontWeight="700"))
 for(i in seq_along(rows)) {
  y<-body+(i-1L)*row_h
  ink<-if(!is.null(inks)&&length(inks)>=i) inks[[i]] else accent
  children[[length(children)+1L]]<-list(type="circle", silent=TRUE, z=3, left=12, top=y, shape=list(cx=5, cy=8, r=4.5), style=list(fill=ink))
  for(j in seq_along(rows[[i]])) {
   style<-list(text=rows[[i]][[j]], fill=fg, fontSize=if(isTRUE(compact))12 else 13, fontWeight=if(j==1L) "650" else "560")
   if(j==1L&&name_long) { style$width<-if(isTRUE(compact))80 else 120; style$overflow<-if(isTRUE(compact))"truncate" else "break" }
   children[[length(children)+1L]]<-list(type="text", silent=TRUE, z=3, left=xs[[j]], top=y, style=style)
  }
 }
 if(note_h) children[[length(children)+1L]]<-list(type="text", silent=TRUE, z=3, left=16, top=height-note_h-8, style=list(text=note, fill=quiet, fontSize=12, width=width-32, overflow="break"))
 group<-list(type="group", top=top, silent=TRUE, z=2, viGeometryPlate=TRUE, children=children)
 if(!is.null(right)) group$right<-right else group$left<-if(is.null(left)) 640 else left
 group
}
.vi_vector_plate <- function(series, colors, fg, quiet, accent, dark, left=NULL, right=NULL) {
 rows<-vector("list", length(series$data)); inks<-character(length(series$data))
 for(i in seq_along(series$data)) {
  item<-series$data[[i]]; a<-item$coords[[1]]; b<-item$coords[[2]]
  name<-if(is.character(item$name)&&length(item$name)==1L&&!is.na(item$name)&&nzchar(item$name)) item$name else "vector"
  rows[[i]]<-c(name, .vi_plain_number(a[[1]]), .vi_plain_number(a[[2]]), .vi_plain_number(b[[1]]), .vi_plain_number(b[[2]]))
  inks[[i]]<-.vi_palette_ink(colors, i)
 }
 .vi_inspector_card("Supplied endpoints", c("id","x0","y0","x1","y1"), rows, inks, fg, quiet, accent, dark, left=left, right=right, top=96)
}
.vi_forest_plate <- function(series, colors, fg, quiet, accent, dark, compact=FALSE) {
 rows<-vector("list", length(series$data)); inks<-character(length(series$data))
 for(i in seq_along(series$data)) {
  item<-series$data[[i]]
  name<-if(is.character(item$name)&&length(item$name)==1L&&!is.na(item$name)&&nzchar(item$name)) item$name else "row"
  rows[[i]]<-c(name, .vi_bound_text(item$viEstimate), .vi_bound_text(item$viLower), .vi_bound_text(item$viUpper))
  inks[[i]]<-.vi_palette_ink(colors, i)
 }
 card<-.vi_inspector_card("Supplied rows", c("id","estimate","lower","upper"), rows, inks, fg, quiet, accent, dark, right=20, top=96, compact=compact)
 card$id<-"pe:forest-supplied-rows";card$ignore<-FALSE
 card$left<-if(isTRUE(compact))"center" else "auto"
 card$right<-if(isTRUE(compact))"auto" else 20
 card$top<-if(isTRUE(compact))"auto" else 96
 card$bottom<-if(isTRUE(compact))14 else "auto"
 card
}
.vi_ternary_plate <- function(series, colors, fg, quiet, accent, dark, left) {
 # Without an identity column the constructor keeps a numeric matrix. Row numbers name those supplied points.
 if(is.matrix(series$data)) series$data<-lapply(seq_len(nrow(series$data)), function(i) list(name=as.character(i), value=as.list(series$data[i,])))
 heads<-vapply(series$dimensions, function(d) if(is.list(d)&&is.character(d$displayName)&&length(d$displayName)==1L) d$displayName else "", "")
 heads<-heads[nzchar(heads)]
 if(length(heads)!=3L) heads<-c("a","b","c")
 rows<-vector("list", length(series$data)); inks<-character(length(series$data)); off<-FALSE
 for(i in seq_along(series$data)) {
  item<-series$data[[i]]; v<-item$value
  name<-if(is.character(item$name)&&length(item$name)==1L&&!is.na(item$name)&&nzchar(item$name)) item$name else "point"
  rows[[i]]<-c(name, .vi_plain_number(v[[3]]), .vi_plain_number(v[[4]]), .vi_plain_number(v[[5]]))
  inks[[i]]<-.vi_palette_ink(colors, i)
  parts<-suppressWarnings(as.numeric(c(v[[3]], v[[4]], v[[5]])))
  if(length(parts)==3L&&all(is.finite(parts))&&abs(sum(parts)-1)>1e-6) off<-TRUE
 }
 note<-if(isTRUE(off)) "Shown as supplied. These components do not sum to 1." else NULL
 .vi_inspector_card("Supplied fractions", c("id", heads), rows, inks, fg, quiet, accent, dark, note=note, left=left, top=96)
}
.vi_surface_plate <- function(series, xs, ys, fg, quiet, accent, dark, left=NULL) {
 rows<-list(); k<-0L
 for(cell in series$data) {
  if(!is.list(cell$value)||length(cell$value)<3L) next
  xi<-cell$value[[1]]+1L; yi<-cell$value[[2]]+1L
  if(!is.numeric(xi)||!is.numeric(yi)||xi<1||yi<1||xi>length(xs)||yi>length(ys)) next
  k<-k+1L
  rows[[k]]<-c(as.character(xs[[xi]]), as.character(ys[[yi]]), .vi_bound_text(cell$value[[3]]))
 }
 .vi_inspector_card("Supplied cells", c("x","y","value"), rows, NULL, fg, quiet, accent, dark, left=left, right=if(is.null(left)) 24 else NULL, top=72)
}
.vi_reference_text <- function(value) {
 if(!is.numeric(value)||length(value)!=1L||!is.finite(value)) return(NULL)
 if(value==0&&is.infinite(1/value)&&1/value<0) return("-0")
 if(value==0) return("0")
 format(value, trim=TRUE, scientific=FALSE)
}
.vi_surface_ramp <- function(color, paper) {
 if(!.vi_hex(color)) return(c("#f1f5f9","#2563eb","#172554"))
 base <- if(.vi_hex(paper)) paper else "#ffffff"
 grDevices::colorRampPalette(c(base, color))(6)[2:6]
}
.vi_hex_mix <- function(a, b, t) {
 if(!.vi_hex(a)||!.vi_hex(b)||!is.finite(t)) return(if(.vi_hex(a)) a else "#64748b")
 t <- max(0, min(1, t))
 ra <- grDevices::col2rgb(a); rb <- grDevices::col2rgb(b)
 m <- (ra * (1 - t) + rb * t) / 255
 grDevices::rgb(m[1L], m[2L], m[3L])
}
# A scale that crosses zero gets a neutral stop on zero. Min and max stay the
# supplied domain. Ink stays the low-contrast pair. One-sided data stays sequential.
.vi_spatial_value_ramp <- function(visual, colors, paper) {
 accent <- if(length(colors)&&.vi_hex(colors[[1L]])) colors[[1L]] else "#2458A6"
 second <- if(length(colors)>=2L&&.vi_hex(colors[[2L]])) colors[[2L]] else accent
 sequential <- .vi_surface_ramp(accent, paper)
 node <- visual
 if(is.list(node)&&is.null(names(node))&&length(node)) node <- node[[1L]]
 if(!is.list(node)) return(sequential)
 vmin <- suppressWarnings(as.numeric(node$min)[1L])
 vmax <- suppressWarnings(as.numeric(node$max)[1L])
 if(!is.finite(vmin)||!is.finite(vmax)||!(vmin < 0 && vmax > 0)) return(sequential)
 neutral <- "#e7e1d6"
 low <- second
 high <- accent
 key <- tolower(if(is.character(paper)&&length(paper)==1L&&!is.na(paper)) paper else "")
 if(identical(key, "#ffffff")) {
  low <- .vi_hex_mix(paper, second, 0.92)
  high <- .vi_hex_mix(paper, accent, 1)
  neutral <- "#fbfbfb"
 }
 n <- 11L
 f <- (0 - vmin) / (vmax - vmin)
 vapply(seq_len(n), function(i) {
  t <- (i - 1L) / (n - 1L)
  if(t <= f) .vi_hex_mix(low, neutral, if(f <= 0) 1 else t / f) else .vi_hex_mix(neutral, high, if(f >= 1) 1 else (t - f) / (1 - f))
 }, character(1))
}
.vi_axis_object <- function(axis) if(is.null(axis)||!is.null(names(axis))) axis else axis[[1L]]
.vi_limit_matches <- function(axis, lower, upper) {
 axis <- .vi_axis_object(axis)
 .vi_same_number(axis$min, lower) && .vi_same_number(axis$max, upper)
}
# Equal display span. This pads the shorter axis; it does not rescale vectors.
.vi_equal_domain <- function(xmin, xmax, ymin, ymax) {
 xspan <- xmax-xmin; yspan <- ymax-ymin
 span <- max(xspan, yspan)
 if(!is.finite(span)||span<=0) span <- 1
 half <- span*1.08/2
 xmid <- (xmin+xmax)/2; ymid <- (ymin+ymax)/2
 list(xmin=xmid-half, xmax=xmid+half, ymin=ymid-half, ymax=ymid+half)
}
.vi_vector_bounds <- function(series) {
 n <- length(series$data)
 if(!n) return(NULL)
 xs <- numeric(n*2L); ys <- numeric(n*2L); k <- 0L
 for(item in series$data) {
  coords <- item$coords
  if(!is.list(coords)) next
  for(pt in coords) {
   x <- if(is.list(pt)||is.numeric(pt)) pt[[1L]] else NULL
   y <- if(is.list(pt)||is.numeric(pt)) pt[[2L]] else NULL
   if(is.numeric(x)&&length(x)==1L&&is.finite(x)&&is.numeric(y)&&length(y)==1L&&is.finite(y)) {
    k <- k+1L; xs[[k]] <- x; ys[[k]] <- y
   }
  }
 }
 if(!k) return(NULL)
 list(xmin=min(xs[seq_len(k)]), xmax=max(xs[seq_len(k)]), ymin=min(ys[seq_len(k)]), ymax=max(ys[seq_len(k)]))
}
# Theme light stays near white so it models the surface without repainting the
# data ramp. Fill stays high enough that a dark crease is not read as data.
# Ink stays flatter on purpose. Angles are the theme's depth cue.
.vi_spatial_light <- function(paper, dark) {
  key <- tolower(if(is.character(paper)&&length(paper)==1L&&!is.na(paper)) paper else "")
  if(identical(key, "#f5f8fc")) return(list(main="#f7fbff", ambient="#d5e2f2", main_i=1.02, amb_i=0.66, alpha=34, beta=46))
  if(identical(key, "#fcf8f0")) return(list(main="#fff4e4", ambient="#eadcc8", main_i=1.08, amb_i=0.56, alpha=30, beta=52))
  if(identical(key, "#ffffff")) return(list(main="#f4f4f4", ambient="#ececec", main_i=0.72, amb_i=0.82, alpha=52, beta=18))
  if(identical(key, "#101a2e")) return(list(main="#eef3ff", ambient="#31445f", main_i=1.36, amb_i=0.46, alpha=48, beta=26))
  if(identical(key, "#08242c")) return(list(main="#f3fffb", ambient="#1a4450", main_i=1.32, amb_i=0.44, alpha=42, beta=34))
  if(identical(key, "#251e1a")) return(list(main="#fff1e2", ambient="#4d3b30", main_i=1.34, amb_i=0.44, alpha=32, beta=50))
  if(isTRUE(dark)) return(list(main="#f8fafc", ambient="#8ea4bd", main_i=1.2, amb_i=0.58, alpha=46, beta=30))
  list(main="#fffdf8", ambient="#f3ece2", main_i=1.08, amb_i=0.5, alpha=36, beta=42)
}
.vi_spatial_roughness <- function(paper) {
  key <- tolower(if(is.character(paper)&&length(paper)==1L&&!is.na(paper)) paper else "")
  if(identical(key, "#ffffff")) return(0.86)
  if(identical(key, "#f5f8fc")) return(0.58)
  if(identical(key, "#fcf8f0")) return(0.52)
  if(identical(key, "#101a2e")) return(0.32)
  if(identical(key, "#08242c")) return(0.36)
  if(identical(key, "#251e1a")) return(0.4)
  0.42
}
.vi_spatial_reading <- function(option, design, explicit=NULL) {
  # Theme text is 13. A 3D reading needs a larger face. An explicit axis size wins.
  theme_face <- is.null(design$font_size)||(is.numeric(design$font_size)&&length(design$font_size)==1L&&design$font_size==13)
  if(!theme_face) return(option)
  held <- function(key) {
    node <- if(is.list(explicit)) explicit[[key]] else NULL
    if(is.list(node)&&is.null(names(node))&&length(node)) node <- node[[1L]]
    is.list(node)&&is.list(node$axisLabel)&&!is.null(node$axisLabel$fontSize)
  }
  face <- if(is.list(explicit)) explicit$textStyle$fontSize else NULL
  if(is.list(option$textStyle)&&(is.null(face)||(is.numeric(face)&&length(face)==1L&&face==13))) option$textStyle$fontSize <- 16
  for(key in c("xAxis3D","yAxis3D","zAxis3D")) {
    source <- option[[key]]
    if(!is.list(source)||!length(source)) next
    axes <- .vi_config_components(source)
    own <- .vi_config_components(if(is.list(explicit)) explicit[[key]] else NULL)
    for(i in seq_along(axes)) {
      authored <- if(i<=length(own)) own[[i]] else list()
      # Paint the actual component, never the array containing it. Resolve
      # authored typography last, independently for every supplied axis.
      paint <- list(axisLabel=list(fontSize=16,margin=12,fontWeight="600"),
                    nameTextStyle=list(fontSize=18,fontWeight="650"))
      for(part in c("axisLabel","nameTextStyle")) {
        base <- axes[[i]][[part]]
        axes[[i]][[part]] <- .vi_object_merge(if(is.null(base))list() else base,paint[[part]])
        if(!is.null(authored[[part]])) axes[[i]][[part]] <- .vi_object_merge(axes[[i]][[part]],authored[[part]])
      }
    }
    option[[key]] <- if(is.null(names(source))) axes else axes[[1L]]
  }
  if(is.list(option$grid3D$axisLabel)&&!isTRUE(held("grid3D"))) option$grid3D$axisLabel$fontSize <- 16
  vm <- option$visualMap
  if(is.list(vm)) {
    one <- if(is.null(names(vm))) vm else list(vm)
    one <- lapply(one, function(v) {
      if(!is.list(v)) return(v)
      if(is.null(v$textStyle)) v$textStyle <- list()
      if(is.null(v$textStyle$fontSize)) v$textStyle$fontSize <- 15
      if(is.null(v$textStyle$fontWeight)) v$textStyle$fontWeight <- "650"
      v
    })
    option$visualMap <- if(is.null(names(vm))) one else one[[1L]]
  }
  option
}
.vi_design_native_patch <- function(option,design,palette,fg,size,explicit=NULL,height=NULL) {
 out<-list();dark<-design$mode=="dark"
 colors<-if(length(palette))palette else if(is.character(option$color))option$color else c("#2563eb","#e07a2f")
 paper<-if(is.character(design$native$backgroundColor)&&length(design$native$backgroundColor)==1L&&nzchar(design$native$backgroundColor)) design$native$backgroundColor else if(isTRUE(dark)) "#0f172a" else "#ffffff"
 ss<-.vi_config_components(option$series)
 if(length(palette)&&!is.null(option$visualMap)) {
  ramp<-colors
  if(any(vapply(ss,function(s) is.list(s)&&identical(s$id,"transitions"), logical(1)))) ramp<-.vi_transition_ramp(colors[[1]], paper)
  else if(is.null(option$grid3D)&&any(vapply(ss,function(s) is.list(s)&&identical(s$id,"supplied-surface"), logical(1)))) ramp<-.vi_surface_ramp(colors[[1]], paper)
  maps<-.vi_config_components(option$visualMap)
  explicit_maps<-if(is.list(explicit)&&is.list(explicit$visualMap)) .vi_config_components(explicit$visualMap) else list()
  out$visualMap<-lapply(seq_along(maps),function(i){
   v<-maps[[i]]
   held<-i<=length(explicit_maps)&&is.list(explicit_maps[[i]])&&is.list(explicit_maps[[i]]$inRange)&&!is.null(explicit_maps[[i]]$inRange$color)
   if(!isTRUE(held)) v$inRange$color<-if(!is.null(option$grid3D)) .vi_spatial_value_ramp(v, colors, paper) else ramp
   v$textStyle$color<-fg
   v
  })
 }
 vector_n<-0L;forest_n<-0L;ternary_n<-0L;forest_labels<-character();vector_series<-NULL
 for(s in ss) {
  if(!is.list(s)) next
  if(identical(s$id,"supplied-vectors")) { vector_n<-length(s$data); vector_series<-s }
  if(identical(s$id,"supplied-effect-estimates")) {
   forest_n<-length(s$data)
   forest_labels<-vapply(s$data,function(item) if(is.character(item$name)&&length(item$name)==1L&&!is.na(item$name)) item$name else "", "")
  }
  if(identical(s$id,"supplied-compositions")) ternary_n<-if(is.matrix(s$data)) nrow(s$data) else length(s$data)
 }
 accent<-if(length(colors)) colors[[1L]] else "#2458A6"
 geo_quiet<-.vi_transition_muted(accent, paper)
 vector_ink<-.vi_vector_ink(vector_n);forest_ink<-.vi_forest_ink(forest_n);ternary_ink<-.vi_ternary_ink(ternary_n)
 out$series<-lapply(seq_along(ss),function(i){
  s<-ss[[i]];pseries<-list(type=s$type);col<-colors[[(i-1L)%%length(colors)+1L]]
  if(identical(s$type,"radar"))pseries<-.vi_object_merge(pseries,list(lineStyle=list(width=2.25),itemStyle=list(borderColor=paper,borderWidth=1),emphasis=list(lineStyle=list(width=3.5))))
  if(identical(s$type,"tree")) {
   label<-list(color=fg,fontSize=size,position="top",distance=7,backgroundColor=paper,padding=list(2,4),borderRadius=3)
   leaf<-label
   if(!identical(s$layout,"radial")&&(is.null(s$orient)||s$orient%in%c("LR","RL"))) {
    # Keep complete labels inside their horizontal tier without moving nodes.
    label$width<-84;label$overflow<-"break";label$lineHeight<-max(16,size*1.25)
    label$align<-"center"
    leaf<-label
   }
   pseries<-.vi_object_merge(pseries,list(symbolSize=9,label=label,leaves=list(label=leaf),lineStyle=list(color=.vi_wash(fg,.5),width=1.5),itemStyle=list(color=col,borderColor=paper,borderWidth=1.5)))
  }
  if(identical(s$type,"bar3D"))pseries<-.vi_object_merge(pseries,list(barSize=8,itemStyle=list(color=col,opacity=1),emphasis=list(itemStyle=list(color=colors[[min(2,length(colors))]]))))
  if(design$labels!="auto")pseries$label<-list(show=design$labels=="all",color=fg,fontSize=size)
  if(identical(s$type,"heatmap"))pseries$label<-.vi_object_merge(if(is.null(pseries$label))list() else pseries$label,list(color=vi_null(),textBorderWidth=0))
  if(identical(s$type,"heatmap")&&is.character(s$label$formatter)&&length(s$label$formatter)==1L&&
     ((grepl("/*viReading*/",s$label$formatter,fixed=TRUE)&&grepl('kind="number"',s$label$formatter,fixed=TRUE))||grepl("/*viHeatCell*/",s$label$formatter,fixed=TRUE))) {
   pseries$label$formatter<-.vi_heat_cell_formatter()
  }
  if(identical(s$type,"bar")&&!identical(design$labels,"none"))pseries$labelLayout<-.vi_label_layout()
  if(identical(s$type,"graph"))pseries$labelLayout<-list(hideOverlap=TRUE)
  if(identical(s$type,"boxplot")) {
   pseries$itemStyle<-list(color=grDevices::adjustcolor(col, alpha.f=0.48), borderColor=col, borderWidth=1.5)
  } else if(identical(s$type,"custom")&&identical(s$name,"Supplied bin counts")) {
   pseries$itemStyle<-list(color=if(identical(design$fill,"gradient")).vi_bar_gradient(col) else col, borderColor=paper, borderWidth=1)
  } else if(length(palette)&&is.null(option$visualMap)&&!.vi_geometry_hold(s$id)&&s$type%in%c("bar","line","scatter","lines","scatter3D","line3D")) {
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
    p$labelOutside<-fg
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
  # Scientific geometry ink. Coordinates, endpoints, and cell values stay on the series.
  if(identical(s$id,"supplied-vectors")) {
   own<-.vi_series_authored_color(explicit, i)
   pseries$lineStyle$color<-if(!is.null(own)) own else accent
   pseries$lineStyle$cap<-"round"
   if(identical(s$symbol, list("none","arrow"))) pseries$symbol<-list("circle","arrow")
   if(.vi_same_number(s$symbolSize, 8)&&.vi_same_number(s$lineStyle$width, 1.5)) {
    pseries$symbolSize<-vector_ink$symbol
    pseries$lineStyle$width<-vector_ink$width
    if(vector_n<=12&&isTRUE(dark)) { pseries$lineStyle$shadowBlur<-8; pseries$lineStyle$shadowColor<-.vi_wash(accent, 0.28) }
   }
   if(.vi_same_number(s$lineStyle$opacity, 0.9)) pseries$lineStyle$opacity<-vector_ink$opacity
   shaft<-if(is.null(pseries$lineStyle$width)) s$lineStyle$width else pseries$lineStyle$width
   if(is.null(own)&&vector_n<=12&&is.list(s$data)&&(.vi_hex_is(s$lineStyle$color, "#1d4e89")||.vi_data_identity(s$data))) {
    pseries$data<-lapply(seq_along(s$data), function(k) {
     item<-s$data[[k]]
     item$lineStyle<-.vi_object_merge(if(is.list(item$lineStyle)) item$lineStyle else list(), list(color=.vi_palette_ink(colors, k)))
     item$viIdentityInk<-TRUE
     item
    })
   }
   if(is.null(s$emphasis)) pseries$emphasis<-list(focus="none", lineStyle=list(width=shaft+2.4, opacity=1))
   if(is.null(s$selectedMode)) {
    pseries$selectedMode<-"single"
    pseries$select<-list(lineStyle=list(width=shaft+6, opacity=1, color=if(length(colors)>1L) colors[[2L]] else accent, shadowBlur=0))
   }
  }
  if(identical(s$id,"supplied-effect-intervals")) {
   own<-.vi_series_authored_color(explicit, i)
   pseries$lineStyle$color<-if(!is.null(own)) own else accent
   pseries$lineStyle$cap<-"round"
   if(.vi_same_number(s$lineStyle$width, 2)) pseries$lineStyle$width<-forest_ink$width
   if(is.null(own)&&forest_n<=8L&&is.list(s$data)&&(.vi_hex_is(s$lineStyle$color, "#2563eb")||.vi_data_identity(s$data))) {
    pseries$data<-lapply(seq_along(s$data), function(k) {
     item<-s$data[[k]]
     y<-item$coords[[1]][[2]]
     row<-if(is.numeric(y)&&length(y)==1L&&is.finite(y)) as.integer(round(y))+1L else k
     item$lineStyle<-.vi_object_merge(if(is.list(item$lineStyle)) item$lineStyle else list(), list(color=.vi_palette_ink(colors, row)))
     item$viIdentityInk<-TRUE
     item
    })
   }
   if(is.null(s$emphasis)) pseries$emphasis<-list(focus="none", lineStyle=list(width=(if(is.null(pseries$lineStyle$width)) s$lineStyle$width else pseries$lineStyle$width)+1.4, opacity=1))
  }
  if(identical(s$id,"supplied-effect-estimates")) {
   own<-.vi_series_authored_color(explicit, i)
   pseries$itemStyle$color<-if(!is.null(own)) own else accent
   pseries$itemStyle$borderColor<-paper
   pseries$itemStyle$borderWidth<-if(.vi_same_number(s$symbolSize, 9)) 2.5 else 1.5
   pseries$itemStyle$shadowBlur<-if(.vi_same_number(s$symbolSize, 9)&&isTRUE(dark)) 8 else 0
   pseries$itemStyle$shadowColor<-.vi_wash(accent, 0.28)
   if(.vi_same_number(s$symbolSize, 9)) pseries$symbolSize<-forest_ink$symbol
   if(is.null(own)&&forest_n<=8L&&is.list(s$data)&&(.vi_hex_is(s$itemStyle$color, "#2563eb")||.vi_data_identity(s$data))) {
    pseries$data<-lapply(seq_along(s$data), function(k) {
     item<-s$data[[k]]
     item$itemStyle<-.vi_object_merge(if(is.list(item$itemStyle)) item$itemStyle else list(), list(color=.vi_palette_ink(colors, k), borderColor=paper, borderWidth=2.5))
     item$viIdentityInk<-TRUE
     item
    })
   }
   if(is.null(s$emphasis)) pseries$emphasis<-list(focus="none", scale=TRUE)
   if(is.null(s$selectedMode)) pseries$selectedMode<-"single"
   if(is.null(s$select)) pseries$select<-list(itemStyle=list(borderWidth=4, borderColor=if(length(colors)>1L) colors[[2L]] else accent))
   if(is.list(s$markLine)&&.vi_hex_is(s$markLine$lineStyle$color, "#64748b")) {
    pseries$markLine<-list(lineStyle=list(color=geo_quiet, width=1.35, type="dashed"), label=list(show=FALSE))
   }
  }
  if(identical(s$id,"ternary-boundary")) pseries$lineStyle<-list(color=fg, width=3, opacity=1, shadowBlur=8, shadowColor=.vi_wash(accent, 0.22))
  if(identical(s$id,"ternary-grid")&&is.list(s$data)) {
   pseries$lineStyle<-list(color=geo_quiet, width=1, opacity=1, type="dashed")
   if(length(s$data)==9L) {
    ticks<-c("0.25","0.50","0.75")
    pseries$data<-lapply(seq_along(s$data), function(k) {
     item<-s$data[[k]]
     if(k%%3L!=0L) return(item)
     item$label<-list(show=TRUE, formatter=ticks[[as.integer(k/3L)]], position="start", color=geo_quiet, fontSize=13, fontWeight="600", distance=14)
     item
    })
   }
  }
  if(identical(s$id,"ternary-corners")&&is.list(s$data)) {
   pseries$clip<-FALSE
   pseries$data<-lapply(s$data, function(item) {
    # Generated corner labels follow the active theme, including after a
    # different theme has already painted them. Authored native data resolves last.
    if(is.list(item$label)) {
     item$label$color<-fg
     item$label$fontSize<-16
     item$label$fontWeight<-"700"
     item$label$distance<-12
    }
    item
   })
  }
  if(identical(s$id,"supplied-compositions")) {
   own<-.vi_series_authored_color(explicit, i)
   pseries$itemStyle$color<-if(!is.null(own)) own else accent
   if(.vi_same_number(s$itemStyle$opacity, 0.9)) pseries$itemStyle$opacity<-ternary_ink$opacity
   if(.vi_same_number(s$symbolSize, 11)) pseries$symbolSize<-ternary_ink$symbol
   pseries$itemStyle$borderColor<-paper
   pseries$itemStyle$borderWidth<-2.5
   pseries$itemStyle$shadowBlur<-if(ternary_n<=12&&isTRUE(dark)) 10 else 0
   pseries$itemStyle$shadowColor<-.vi_wash(accent, 0.3)
   if(is.null(own)&&ternary_n<=12&&is.matrix(s$data)&&.vi_hex_is(s$itemStyle$color, "#2563eb")) {
    pseries$data<-lapply(seq_len(nrow(s$data)), function(k) list(name=as.character(k), value=as.list(s$data[k,]), itemStyle=list(color=.vi_palette_ink(colors, k), borderColor=paper, borderWidth=2.5), viIdentityInk=TRUE))
   }
   if(is.null(own)&&ternary_n<=12&&is.list(s$data)&&!is.matrix(s$data)&&(.vi_hex_is(s$itemStyle$color, "#2563eb")||.vi_data_identity(s$data))) {
    pseries$data<-lapply(seq_along(s$data), function(k) {
     item<-s$data[[k]]
     if(!is.list(item)) return(item)
     item$itemStyle<-.vi_object_merge(if(is.list(item$itemStyle)) item$itemStyle else list(), list(color=.vi_palette_ink(colors, k), borderColor=paper, borderWidth=2.5))
     item$viIdentityInk<-TRUE
     item
    })
   }
   if(is.null(s$emphasis$scale)) pseries$emphasis<-list(focus=if(is.null(s$emphasis$focus)) "none" else s$emphasis$focus, scale=TRUE)
   if(is.null(s$selectedMode)) pseries$selectedMode<-"single"
   if(is.null(s$select)) pseries$select<-list(itemStyle=list(borderWidth=4, borderColor=if(length(colors)>1L) colors[[2L]] else fg))
  }
  if(identical(s$id,"supplied-surface")&&is.list(s$data)) {
   pseries$data<-lapply(s$data, function(cell) {
    width<-if(is.list(cell$itemStyle)) cell$itemStyle$borderWidth else NULL
    border<-if(is.list(cell$itemStyle)) cell$itemStyle$borderColor else NULL
    if(!(.vi_hex_is(border, "#334155")||(is.numeric(width)&&length(width)==1L&&width==2))) return(cell)
    cell$itemStyle<-.vi_object_merge(if(is.list(cell$itemStyle)) cell$itemStyle else list(), list(borderColor=fg))
    cell
   })
  }
  if(identical(s$id,"supplied-section")) {
   n<-length(s$data)
   width<-if(!is.numeric(n)||n<=12) 2.75 else if(n<=40) 2 else 1.35
   point<-if(!is.numeric(n)||n<=12) 14 else if(n<=40) 8 else 5
   if(is.null(s$lineStyle$color)) pseries$lineStyle$color<-accent
   if(is.null(s$lineStyle$width)) pseries$lineStyle$width<-width
   pseries$lineStyle$cap<-"round"
   if(is.null(s$symbolSize)||.vi_same_number(s$symbolSize, 7)) pseries$symbolSize<-point
   pseries$itemStyle$color<-accent
   pseries$itemStyle$borderColor<-paper
   pseries$itemStyle$borderWidth<-2.5
   if(is.null(s$emphasis)) pseries$emphasis<-list(focus="none", scale=TRUE, lineStyle=list(width=width+0.8))
  }
  # Cartesian 3D ink. Coordinates, path order, and vector magnitudes stay on the series.
  if(!is.null(option$grid3D)&&is.list(s)) {
   accent<-if(length(colors)) colors[[1L]] else "#2458A6"
   if(identical(s$type,"surface")&&is.matrix(s$data)) {
    wire<-if(is.list(s$wireframe)&&is.list(s$wireframe$lineStyle)) s$wireframe$lineStyle$color else NULL
    if(is.null(wire)||(is.character(wire)&&length(wire)==1L&&grepl("71,85,105", wire, fixed=TRUE))) {
     pseries$wireframe<-list(show=is.null(s$wireframe$show)||isTRUE(s$wireframe$show), lineStyle=list(width=.9, color=if(isTRUE(dark)) "rgba(226,232,240,0.28)" else "rgba(23,45,74,0.22)"))
    }
    # The generated surface is realistic. An explicit lambert or color stays.
    if(isTRUE(s$viDefaultMaterial)||is.null(s$shading)) {
     pseries$shading<-"realistic"
     pseries$realisticMaterial<-list(roughness=.vi_spatial_roughness(paper), metalness=0)
    }
   }
   if(identical(s$id,"supplied-points")&&is.null(option$visualMap)&&!isTRUE(s$viAuthoredInk)) {
    if(is.null(pseries$itemStyle)) pseries$itemStyle<-list()
    pseries$itemStyle$color<-accent
    pseries$itemStyle$borderColor<-paper
    pseries$itemStyle$borderWidth<-.8
    if(is.numeric(s$itemStyle$opacity)&&length(s$itemStyle$opacity)==1L) pseries$itemStyle$opacity<-s$itemStyle$opacity
   }
   if(identical(s$id,"supplied-path-starts")) {
    pseries$itemStyle<-list(color=accent, borderColor=paper, borderWidth=1.4, opacity=1)
    pseries$symbol<-"circle"
   }
   if(identical(s$id,"supplied-path-ends")) {
    pseries$itemStyle<-list(color=if(length(colors)>1L) colors[[2L]] else accent, opacity=1)
    pseries$symbol<-"diamond"
   }
   vector_line<-is.character(s$id)&&length(s$id)==1L&&(startsWith(s$id,"vector-")||startsWith(s$id,"vector:"))
   if(isTRUE(vector_line)&&!isTRUE(s$viAuthoredInk)) {
    if(is.null(pseries$lineStyle)) pseries$lineStyle<-list()
    pseries$lineStyle$color<-accent
   }
   if(identical(s$id,"supplied-vector-ends")&&!isTRUE(s$viAuthoredInk)) {
    pseries$itemStyle<-list(color=if(length(colors)>1L) colors[[2L]] else accent, opacity=1)
    pseries$symbol<-"diamond"
   }
   if(identical(s$id,"supplied-vector-origins")) {
    pseries$itemStyle<-list(color=accent, opacity=.72)
    pseries$symbol<-"circle"
   }
   if(isTRUE(s$viAuthoredInk)) {
    pseries$viAuthoredInk<-TRUE
    if(is.character(s$lineStyle$color)&&length(s$lineStyle$color)==1L) {
     if(is.null(pseries$lineStyle)) pseries$lineStyle<-list()
     pseries$lineStyle$color<-s$lineStyle$color
    }
    if(is.character(s$itemStyle$color)&&length(s$itemStyle$color)==1L) {
     if(is.null(pseries$itemStyle)) pseries$itemStyle<-list()
     pseries$itemStyle$color<-s$itemStyle$color
    }
   }
  }
  pseries
 })
 for(s in ss) {
  if(!is.list(s)||!identical(s$id,"supplied-effect-estimates")||!is.list(s$markLine)) next
  if(!.vi_hex_is(s$markLine$lineStyle$color, "#64748b")) next
  ref_text<-.vi_reference_text(s$markLine$data[[1]]$xAxis)
  sub<-if(is.list(option$title)) option$title$subtext else NULL
  if(!is.null(ref_text)&&is.character(sub)&&length(sub)==1L&&!is.na(sub)&&!grepl("Reference", sub, fixed=TRUE)) {
   out$title$subtext<-paste0(sub, " \u00b7 Reference ", ref_text)
   out$title$subtextStyle<-list(fontSize=13, fontWeight="500", color=geo_quiet, width=560, overflow="break")
  }
 }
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
 boxes<-Filter(function(s) is.list(s)&&identical(s$type,"boxplot"), ss)
 if(length(boxes)) {
  out$grid<-.vi_object_merge(if(is.list(out$grid))out$grid else list(),list(top=126,bottom=64,containLabel=TRUE))
  axis<-.vi_axis_object(option$xAxis)
  if(length(axis$data)<=8L) out$xAxis$axisLabel$interval<-0L
  if(length(boxes)==1L)out$legend$show<-FALSE
 }
 parallel_series<-Filter(function(s) is.list(s)&&identical(s$type,"parallel"), ss)
 if(length(parallel_series)) {
  axes<-.vi_config_components(option$parallelAxis)
  quiet<-if(isTRUE(dark)) "#d6dee8" else "#5c6b80"
  accent<-.vi_wash(if(length(colors)) colors[[1]] else "#2563eb", if(isTRUE(dark)) 0.34 else 0.2)
  frame<-.vi_parallel_frame(option, axes)
  if(is.null(option$title$text)||!nzchar(option$title$text)) out$title<-.vi_object_merge(if(is.null(out$title)) list() else out$title, list(text="Parallel coordinates"))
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
 geometry<-any(vapply(ss,function(s) is.list(s)&&.vi_geometry_hold(s$id)||(is.list(s)&&identical(s$id,"supplied-surface"))||(is.list(s)&&identical(s$id,"supplied-section")), logical(1)))
 if(isTRUE(geometry)) out$animation<-FALSE
 if(!is.null(option$grid3D)) {
  out$animation<-FALSE
  light<-.vi_spatial_light(paper, dark)
  out$grid3D<-list(
   environment=paper,
   axisPointer=list(show=TRUE, lineStyle=list(color=if(length(colors)) colors[[1L]] else "#2458A6", width=1.25)),
   light=list(
    main=list(intensity=light$main_i, shadow=isTRUE(option$grid3D$light$main$shadow), shadowQuality="medium", alpha=light$alpha, beta=light$beta, color=light$main),
    ambient=list(intensity=light$amb_i, color=light$ambient)
   )
  )
  if(any(vapply(ss,function(s)identical(s$type,"bar3D"),logical(1)))) {
   # Reuse the existing spatial presentation frame; supplied positions and
   # signed heights remain in the owner's series and axes without modification.
   out$grid3D<-.vi_object_merge(list(top=48,bottom=40,left=88,right=56,
    viewControl=list(alpha=24,beta=40,distance=260,center=list(0,-16,0))),out$grid3D)
   if(is.null(option$media)&&is.null(explicit$media))out$media<-.vi_spatial_media(option$xAxis3D$name,option$yAxis3D$name,ink=fg)
   if(!any(c("left","width","height")%in%names(explicit$grid3D)))out$viSpatialPlate<-TRUE
  }
  frame_ink <- if(is.character(fg)&&length(fg)==1L&&nzchar(fg)) fg else if(isTRUE(dark)) "#e8eef6" else "#14253d"
  split_ink <- if(isTRUE(dark)) "rgba(213,222,234,0.24)" else "rgba(36,48,68,0.18)"
  line_ink <- if(isTRUE(dark)) "rgba(213,222,234,0.78)" else "#5c6b80"
  for(key in c("xAxis3D","yAxis3D","zAxis3D")) {
   out[[key]] <- list(
    axisLabel=list(color=frame_ink),
    nameTextStyle=list(color=frame_ink),
    axisLine=list(lineStyle=list(color=line_ink, width=1.45)),
    splitLine=list(lineStyle=list(color=split_ink))
   )
  }
 }
 if(!is.null(vector_series)) {
  equal_aspect<-!identical(option$viEqualUnit,FALSE)
  bounds<-.vi_vector_bounds(vector_series)
  ax<-.vi_axis_object(option$xAxis); ay<-.vi_axis_object(option$yAxis)
  held_x<-.vi_axis_object(explicit$xAxis); held_y<-.vi_axis_object(explicit$yAxis)
  caller_x<-is.list(held_x)&&(!is.null(held_x$min)||!is.null(held_x$max))
  caller_y<-is.list(held_y)&&(!is.null(held_y$min)||!is.null(held_y$max))
  if(equal_aspect&&!is.null(bounds)&&!caller_x&&!caller_y&&.vi_limit_matches(option$xAxis, bounds$xmin, bounds$xmax)&&.vi_limit_matches(option$yAxis, bounds$ymin, bounds$ymax)) {
   domain<-.vi_equal_domain(bounds$xmin, bounds$xmax, bounds$ymin, bounds$ymax)
   out$xAxis$min<-domain$xmin; out$xAxis$max<-domain$xmax
   out$yAxis$min<-domain$ymin; out$yAxis$max<-domain$ymax
   span_x<-domain$xmax-domain$xmin; span_y<-domain$ymax-domain$ymin
  } else {
   span_x<-if(caller_x&&!is.null(held_x$max)&&!is.null(held_x$min)) held_x$max-held_x$min else ax$max-ax$min
   span_y<-if(caller_y&&!is.null(held_y$max)&&!is.null(held_y$min)) held_y$max-held_y$min else ay$max-ay$min
  }
  # Equal data spans stay square on the page. Unequal caller limits stay rectangular.
  room<-.vi_generated_plate(option$graphic)
  if(equal_aspect&&.vi_same_number(span_x, span_y)&&is.numeric(span_x)&&length(span_x)==1L&&is.finite(span_x)&&span_x>0) {
   box<-function(width, top) list(left="center", right="auto", top=top, bottom=52, width=width, height=width, containLabel=FALSE, outerBoundsMode="none")
   plate<-vector_n<=12 && room
   side<-.vi_stage_side(height, 460)
   stage_left<-if(side<=460) 140 else 72
   plate_left<-if(side<=460) 640 else stage_left+side+32L
   if(isTRUE(plate)) {
    out$grid<-list(left=stage_left, right="auto", top=68, bottom=36, width=side, height=side, containLabel=FALSE, outerBoundsMode="none")
    out$graphic<-c(.vi_geometry_stage(side, side, 68, accent, dark, left=stage_left), list(.vi_vector_plate(vector_series, colors, fg, geo_quiet, accent, dark, left=plate_left)))
   } else {
    out$grid<-box(side, 78)
    if(room) out$graphic<-.vi_geometry_stage(side, side, 78, accent, dark)
   }
   if(is.null(option$media)&&is.null(out$media)) out$media<-list(
    list(query=list(maxWidth=980), option=list(grid=box(420, 64), graphic=.vi_geometry_stage(420, 420, 64, accent, dark))),
    list(query=list(maxWidth=700), option=list(grid=box(360, 124), graphic=.vi_geometry_stage(360, 360, 124, accent, dark))),
    list(query=list(maxWidth=420), option=list(grid=box(280, 124), graphic=.vi_geometry_stage(280, 280, 124, accent, dark), series=list(list(symbolSize=14, lineStyle=list(width=2.2)))))
   )
  } else {
   out$grid$containLabel<-TRUE
   out$grid$outerBoundsMode<-"none"
   out$grid$left<-48
   out$grid$right<-if(vector_n<=12 && room) 430 else 36
   out$grid$top<-78
   out$grid$bottom<-58
   if(vector_n<=12 && room) {
    out$graphic<-list(.vi_vector_plate(vector_series, colors, fg, geo_quiet, accent, dark, right=20))
    if(is.null(option$media)&&is.null(out$media)) out$media<-list(list(query=list(maxWidth=980), option=list(grid=list(left=48, right=36, top=78, bottom=58, containLabel=TRUE), graphic=list())))
   }
  }
  tick<-.vi_geometry_tick()
  if(is.null(.vi_axis_object(option$xAxis)$axisLabel$formatter)) out$xAxis$axisLabel$formatter<-tick
  if(is.null(.vi_axis_object(option$yAxis)$axisLabel$formatter)) out$yAxis$axisLabel$formatter<-tick
  out$xAxis$axisLabel$fontSize<-13
  out$yAxis$axisLabel$fontSize<-13
  out$xAxis$nameTextStyle<-list(color=fg, fontSize=13, fontWeight="600")
  out$yAxis$nameTextStyle<-list(color=fg, fontSize=13, fontWeight="600")
  out$legend$show<-FALSE
  out$tooltip$confine<-TRUE
 }
 if(forest_n>0L) {
  longest<-if(length(forest_labels)) max(nchar(forest_labels)) else 0L
  out$grid$containLabel<-TRUE
  out$grid$outerBoundsMode<-"same"
  out$grid$outerBoundsContain<-"all"
  forest_series<-NULL
  for(s in ss) if(is.list(s)&&identical(s$id,"supplied-effect-estimates")) forest_series<-s
  plate<-forest_n<=8L && .vi_generated_plate(option$graphic) && is.list(forest_series$data)
  out$grid$top<-108
  out$grid$left<-16
  out$grid$right<-if(isTRUE(plate)) 430 else 36
  out$grid$bottom<-56
  if(isTRUE(plate)) out$graphic<-list(.vi_forest_plate(forest_series, colors, fg, geo_quiet, accent, dark))
  out$yAxis$axisLabel$fontSize<-if(longest>16) 12 else 14
  out$yAxis$axisLabel$fontWeight<-"560"
  out$yAxis$axisLabel$margin<-12
  if(longest>16) { out$yAxis$axisLabel$overflow<-"break"; out$yAxis$axisLabel$width<-if(longest>28) 132 else 108; out$yAxis$axisLabel$lineHeight<-16 }
  out$xAxis$nameGap<-32
  out$xAxis$nameTextStyle<-list(color=fg, fontSize=13, fontWeight="600")
  out$xAxis$axisLabel$fontSize<-12
  out$legend$show<-FALSE
  out$tooltip$confine<-TRUE
  if(is.list(option$media)) out$media<-lapply(option$media, function(media) {
   if(!is.list(media$option)) media$option<-list()
   media$option$legend<-.vi_object_merge(if(is.list(media$option$legend)) media$option$legend else list(), list(show=FALSE))
   if(identical(media$query$maxWidth, 420)) {
    media$option$grid<-.vi_object_merge(if(is.list(media$option$grid)) media$option$grid else list(), list(top=132, bottom=52, left=14, right=18, containLabel=TRUE, outerBoundsMode="same", outerBoundsContain="all"))
    media$option$graphic<-list()
    if(longest>16) media$option$yAxis$axisLabel<-.vi_object_merge(if(is.list(media$option$yAxis$axisLabel)) media$option$yAxis$axisLabel else list(), list(width=if(longest>28) 108 else 96, overflow="break", fontSize=12, lineHeight=15, fontWeight="560"))
    media$option$title<-.vi_object_merge(if(is.list(media$option$title)) media$option$title else list(), list(subtextStyle=list(width=250, overflow="break", fontSize=12)))
   }
   media
  })
  if(isTRUE(plate)&&!.vi_media_width(out$media, 980)) out$media<-c(list(list(query=list(maxWidth=980), option=list(grid=list(right=28, containLabel=TRUE, outerBoundsMode="same", outerBoundsContain="all"), graphic=list()))), if(is.list(out$media)) out$media else list())
  if(isTRUE(plate)) {
   compact<-.vi_forest_plate(forest_series, colors, fg, geo_quiet, accent, dark, compact=TRUE)
   compact_height<-compact$children[[1L]]$shape$height
   out$media<-lapply(out$media,function(m) {
    if(is.list(m$option)&&is.list(m$option$graphic)&&(!length(m$option$graphic)||.vi_generated_plate(m$option$graphic))) {
     m$option$graphic<-list(elements=list(data.table::copy(compact)))
     m$option$grid$bottom<-compact_height+40
    }
    m
   })
   defaults<-which(vapply(out$media,function(m)is.null(m$query)||!length(m$query),logical(1)))
   # Queryless native media defaults need the canonical graphic component.
   # Element shorthand is not expanded on this native default-media path.
   fallback<-list(option=list(grid=data.table::copy(out$grid),graphic=list(elements=data.table::copy(out$graphic))))
   if(!length(defaults))out$media<-c(out$media,list(fallback)) else for(i in defaults)
    if(setequal(names(out$media[[i]]$option),c('grid','graphic'))||setequal(names(out$media[[i]]$option),c('grid','graphic','title')))out$media[[i]]<-fallback
  }
 }
 if(ternary_n>0L || any(vapply(ss,function(s) is.list(s)&&identical(s$id,"ternary-boundary"), logical(1)))) {
  ratio<-1.24/(sqrt(3)/2+0.18)
  box<-function(width, top) list(left="center", right="auto", top=top, bottom="auto", width=width, height=as.integer(round(width/ratio)), containLabel=FALSE, outerBoundsMode="none")
  comp<-NULL
  for(s in ss) if(is.list(s)&&identical(s$id,"supplied-compositions")) comp<-s
  plate<-ternary_n>0L && ternary_n<=12 && .vi_generated_plate(option$graphic) && (is.matrix(comp$data)||(is.list(comp$data)&&!is.matrix(comp$data)))
  side<-.vi_stage_side(height, 520)
  stage_h<-as.integer(round(side/ratio))
  if(isTRUE(plate)) {
   out$grid<-list(left=48, right="auto", top=64, bottom="auto", width=side, height=stage_h, containLabel=FALSE, outerBoundsMode="none")
   out$graphic<-c(.vi_geometry_stage(side, stage_h, 64, accent, dark, left=48), list(.vi_ternary_plate(comp, colors, fg, geo_quiet, accent, dark, left=48+side+32)))
  } else {
   out$grid<-box(side, 72)
   if(.vi_generated_plate(option$graphic)) out$graphic<-.vi_geometry_stage(side, stage_h, 72, accent, dark)
  }
  out$xAxis<-list(show=FALSE, axisLine=list(show=FALSE), axisTick=list(show=FALSE), axisLabel=list(show=FALSE), splitLine=list(show=FALSE))
  out$yAxis<-list(show=FALSE, axisLine=list(show=FALSE), axisTick=list(show=FALSE), axisLabel=list(show=FALSE), splitLine=list(show=FALSE))
  out$legend$show<-FALSE
  out$tooltip$confine<-TRUE
  if(is.null(option$media)&&is.null(out$media)) out$media<-list(
   list(query=list(maxWidth=1100), option=list(grid=box(480, 64), graphic=.vi_geometry_stage(480, as.integer(round(480/ratio)), 64, accent, dark), title=.vi_title_wrap(420, 18))),
   list(query=list(maxWidth=700), option=list(grid=box(420, 124), graphic=.vi_geometry_stage(420, as.integer(round(420/ratio)), 124, accent, dark), title=.vi_title_wrap(360, 18))),
   list(query=list(maxWidth=420), option=list(grid=box(300, 124), graphic=.vi_geometry_stage(300, as.integer(round(300/ratio)), 124, accent, dark), title=.vi_title_wrap(250, 16)))
  )
 }
 if(is.null(option$grid3D)&&any(vapply(ss,function(s) is.list(s)&&identical(s$id,"supplied-surface"), logical(1)))) {
  surface_series<-NULL
  for(s in ss) if(is.list(s)&&identical(s$id,"supplied-surface")) surface_series<-s
  xs<-.vi_axis_object(option$xAxis)$data
  ys<-.vi_axis_object(option$yAxis)$data
  nx<-length(xs); ny<-length(ys)
  small<-nx>0L && ny>0L && max(nx, ny)<=6L && nx*ny<=36L && .vi_generated_plate(option$graphic) && is.list(surface_series$data)
  grown<-FALSE
  out$tooltip$confine<-TRUE
  out$title$textStyle<-list(fontSize=20, fontWeight="700")
  out$title$subtextStyle<-list(fontSize=12, width=420, overflow="break")
  if(isTRUE(small)) {
   side<-as.integer(min(420L, max(240L, 88L*max(nx, ny))))
   # Height 560 and below keep the cell-count square. A taller chart grows it inside the hero,
   # above the caption lift and the color bar.
   grown<-FALSE
   if(is.numeric(height)&&length(height)==1L&&is.finite(height)&&height>560) {
    hero<-max(360L, as.integer(round(height*0.78)))
    room<-hero-112L-78L
    side<-as.integer(min(420L, max(240L, room)))
    grown<-TRUE
   }
   out$grid<-list(left=72, right="auto", top=if(grown) 112L else 68, bottom="auto", width=side, height=side, containLabel=FALSE, outerBoundsMode="none")
   out$graphic<-list(.vi_surface_plate(surface_series, xs, ys, fg, geo_quiet, accent, dark, left=72+side+28))
  } else {
   out$grid$containLabel<-TRUE
   out$grid$top<-78
   out$grid$bottom<-96
   out$grid$left<-64
   out$grid$right<-28
  }
  if(is.list(out$visualMap)) out$visualMap<-lapply(.vi_config_components(out$visualMap), function(v){
   v$bottom<-if(isTRUE(grown)) 8 else 16
   v$left<-if(isTRUE(small)) 72 else "center"
   if(isTRUE(grown)) v$padding<-2
   if(is.null(v$orient)) v$orient<-"horizontal"
   if(is.null(v$itemWidth)) { v$itemWidth<-12; v$itemHeight<-if(isTRUE(small)) max(140L, side-48L) else 200L }
   v$textStyle<-.vi_object_merge(if(is.list(v$textStyle)) v$textStyle else list(), list(fontSize=12, fontWeight="600"))
   v
  })
  if(isTRUE(small)&&is.list(option$media)) out$media<-lapply(option$media, function(media) {
   if(!is.list(media$option)) media$option<-list()
   if(identical(media$query$maxWidth, 700)||identical(media$query$maxWidth, 420)) {
    narrow_side<-if(identical(media$query$maxWidth, 420)) 210L else 250L
    media$option$grid<-list(left="center", right="auto", top=64, bottom="auto", width=narrow_side, height=narrow_side, containLabel=FALSE, outerBoundsMode="none")
    media$option$graphic<-list()
    media$option$visualMap<-list(left="center", bottom=12, orient="horizontal")
   }
   media
  })
 }
 if(any(vapply(ss,function(s) is.list(s)&&identical(s$id,"supplied-section"), logical(1)))) {
  out$grid$containLabel<-TRUE
  out$grid$top<-64
  out$grid$bottom<-46
  out$grid$left<-56
  out$grid$right<-22
  out$tooltip$confine<-TRUE
  out$title$textStyle<-list(fontSize=16, fontWeight="700")
  out$title$subtextStyle<-list(fontSize=12, width=280, overflow="break")
  out$yAxis$nameGap<-40
  if(is.null(.vi_axis_object(option$yAxis)$axisLabel$formatter)) out$yAxis$axisLabel$formatter<-.vi_geometry_tick()
  out$xAxis$axisLabel$fontSize<-12
  out$yAxis$axisLabel$fontSize<-12
  if(is.null(option$media)&&is.null(out$media)) out$media<-.vi_responsive_media(contain_labels=TRUE)
 }
 if(length(palette)&&any(vapply(ss,function(s) identical(s$type,"pie"),logical(1)))) out$color<-as.list(unname(colors))
 out
}
.vi_axis_field_set <- function(source, axis, field) {
 if(!is.list(source)||is.null(source[[axis]])||!is.list(source[[axis]])) return(FALSE)
 ax<-source[[axis]]
 if(!is.null(names(ax))) return(!is.null(ax[[field]]))
 any(vapply(ax, function(a) is.list(a)&&!is.null(a[[field]]), logical(1)))
}
# Theme axis chrome hides the coordinate grid. Geometry restores a quiet grid
# unless the caller already set that axis field.
.vi_geometry_guides <- function(option, prior, native) {
 if(!is.list(option)||!is.list(option$series)) return(option)
 ids<-vapply(.vi_config_components(option$series), function(s) if(is.list(s)&&is.character(s$id)&&length(s$id)==1L) s$id else "", "")
 guide<-list(show=TRUE, lineStyle=list(color="rgba(100,116,139,0.28)", type="dashed", width=1))
 tick<-list(show=TRUE, length=5, lineStyle=list(color="rgba(100,116,139,0.55)", width=1))
 line<-list(show=TRUE, lineStyle=list(color="rgba(100,116,139,0.45)", width=1))
 apply_axis<-function(option, axis_name, fields) {
  ax<-.vi_axis_object(option[[axis_name]])
  if(!is.list(ax)||isFALSE(ax$show)) return(option)
  if("split" %in% fields && !.vi_axis_field_set(prior, axis_name, "splitLine") && !.vi_axis_field_set(native, axis_name, "splitLine")) option[[axis_name]]$splitLine<-guide
  if("tick" %in% fields && !.vi_axis_field_set(prior, axis_name, "axisTick") && !.vi_axis_field_set(native, axis_name, "axisTick")) option[[axis_name]]$axisTick<-tick
  if("line" %in% fields && !.vi_axis_field_set(prior, axis_name, "axisLine") && !.vi_axis_field_set(native, axis_name, "axisLine")) option[[axis_name]]$axisLine<-line
  option
 }
 if("supplied-vectors" %in% ids) { option<-apply_axis(option, "xAxis", c("split","tick","line")); option<-apply_axis(option, "yAxis", c("split","tick","line")) }
 if("supplied-effect-estimates" %in% ids) option<-apply_axis(option, "yAxis", "split")
 if("supplied-surface" %in% ids) { option<-apply_axis(option, "xAxis", c("split","tick")); option<-apply_axis(option, "yAxis", c("split","tick")) }
 option
}
.vi_native_has_series_color <- function(native) {
 if(!is.list(native)) return(FALSE)
 any(vapply(.vi_config_components(native$series), function(part) {
  is.list(part) && ((is.character(part$lineStyle$color)&&length(part$lineStyle$color)==1L&&nzchar(part$lineStyle$color)) || (is.character(part$itemStyle$color)&&length(part$itemStyle$color)==1L&&nzchar(part$itemStyle$color)))
 }, logical(1)))
}
.vi_clear_identity_ink <- function(option, drop_color=FALSE) {
 if(!isTRUE(drop_color)||!is.list(option$series)) return(option)
 single<-!is.null(names(option$series))
 parts<-lapply(.vi_config_components(option$series), function(s) {
  if(!is.list(s$data)) return(s)
  s$data<-lapply(s$data, function(item) {
   if(!is.list(item)||!isTRUE(item$viIdentityInk)) return(item)
   item$viIdentityInk<-NULL
   if(isTRUE(drop_color)) {
    if(is.list(item$lineStyle)) item$lineStyle$color<-NULL
    if(is.list(item$itemStyle)) item$itemStyle$color<-NULL
   }
   item
  })
  s
 })
 option$series<-if(isTRUE(single)&&length(parts)==1L) parts[[1L]] else parts
 option
}

# Forest's generated native media must restore the whole title, not just its
# plot/inspector geometry. Queryless defaults are the existing ECharts authority.
.vi_forest_title_media <- function(option,authored=list()) {
 ss<-.vi_config_components(option$series)
 if(!any(vapply(ss,function(s)identical(s$id,"supplied-effect-estimates"),logical(1)))||
    !is.list(option$title)||is.null(names(option$title))||!is.null(authored$media))return(option)
 root<-option$title
 face<-root$textStyle;if(!is.list(face))face<-list()
 if(is.null(face$width))face["width"]<-list(NULL)
 root$textStyle<-face
 defaults<-which(vapply(option$media,function(m)is.null(m$query)||!length(m$query),logical(1)))
 for(i in seq_along(option$media)) {
  m<-option$media[[i]]
  if(i%in%defaults) {
   m$option$title<-root
   if(is.null(authored$graphic)&&.vi_generated_plate(option$graphic))m$option$graphic<-list(elements=data.table::copy(.vi_config_components(option$graphic)))
   option$media[[i]]<-m;next
  }
  width<-m$query$maxWidth
  if(!is.numeric(width)||length(width)!=1L||width>980)next
  narrow<-width<=420;style<-face
  font<-if(is.numeric(face$fontSize))face$fontSize else 20
  if(is.null(authored$title$textStyle$fontSize))font<-min(font,if(narrow)20 else 24)
  style$fontSize<-font
  style$lineHeight<-if(!is.null(authored$title$textStyle$lineHeight))authored$title$textStyle$lineHeight else font*1.2
  measure<-if(narrow)268 else min(width-80,620)
  requested_width<-if(!is.null(authored$title$textStyle$width))authored$title$textStyle$width else authored$title$width
  style$width<-if(!is.null(requested_width))requested_width else measure
  style$overflow<-if(!is.null(authored$title$textStyle$overflow))authored$title$textStyle$overflow else "break"
  caption<-root$subtextStyle;if(!is.list(caption))caption<-list()
  caption$fontSize<-if(!is.null(authored$title$subtextStyle$fontSize))authored$title$subtextStyle$fontSize else if(narrow)12 else 14
  caption$lineHeight<-if(!is.null(authored$title$subtextStyle$lineHeight))authored$title$subtextStyle$lineHeight else caption$fontSize*1.3
  caption$width<-if(!is.null(authored$title$subtextStyle$width))authored$title$subtextStyle$width else measure
  m$option$title<-.vi_object_merge(m$option$title,list(textStyle=style,subtextStyle=caption))
  # Reserve generated header space; explicit native grid constraints still win.
  if(is.null(authored$grid$top)&&is.numeric(style$width)&&is.character(root$text)&&length(root$text)==1L) {
   title_lines<-sum(pmax(1,ceiling(nchar(strsplit(root$text,"\n",fixed=TRUE)[[1L]])*font*.58/style$width)))
   caption_lines<-if(is.character(root$subtext)&&length(root$subtext)==1L)sum(pmax(1,ceiling(nchar(strsplit(root$subtext,"\n",fixed=TRUE)[[1L]])*caption$fontSize*.55/measure))) else 0
   reserve<-22+title_lines*style$lineHeight+8+caption_lines*caption$lineHeight+24
   m$option$grid$top<-max(if(is.numeric(m$option$grid$top))m$option$grid$top else 108,reserve)
  }
  option$media[[i]]<-m
 }
 option
}
