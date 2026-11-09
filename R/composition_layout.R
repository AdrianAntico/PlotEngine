# Placement metadata belongs to the existing vi_board, not the renderer.
.vi_layout_error <- function(text) stop("VI_LAYOUT: ",text,call.=FALSE)
.vi_layout_diagram <- function(rows,ids) {
 if(!is.character(rows)||!length(rows)||anyNA(rows)) .vi_layout_error("layout requires row strings")
 cells<-strsplit(trimws(rows),"\\s+");n<-length(cells[[1L]])
 if(!n||length(cells)>100||n>100||any(lengths(cells)!=n)) .vi_layout_error("layout rows must have equal width")
 values<-unlist(cells,use.names=FALSE)
 if(any(!values%in%c(ids,"."))) .vi_layout_error("unknown panel name")
 positions<-lapply(ids,function(id){
  at<-which(base::matrix(values,nrow=length(cells),byrow=TRUE)==id,arr.ind=TRUE)
  if(!nrow(at)) .vi_layout_error("each panel must occur in every layout")
  a<-min(at[,1]);b<-max(at[,1]);c<-min(at[,2]);d<-max(at[,2])
  if(nrow(at)!=(b-a+1)*(d-c+1)) .vi_layout_error("each panel must occupy a rectangle")
  c(row=a,col=c,rowspan=b-a+1,colspan=d-c+1)
 });names(positions)<-ids;list(positions=positions,columns=n)
}
.vi_layout_options <- function(n,ids=NULL,layout=NULL,widths=NULL,breakpoints=list(),gap=18,min_column=280,row_height=220,aspects=list()) {
 if(inherits(breakpoints,c("pe_components_params","pe_display_breakpoint_params")))breakpoints<-.pe_layout_collection_value(breakpoints,"breakpoints")
 if(inherits(aspects,c("pe_components_params","pe_display_aspect_params")))aspects<-.pe_layout_collection_value(aspects,"aspects")
 if(is.null(ids))ids<-paste0("view_",seq_len(n))
 if(!is.character(ids)||length(ids)!=n||anyNA(ids)||anyDuplicated(ids)||any(!grepl("^[A-Za-z][A-Za-z0-9_-]*$",ids))) .vi_layout_error("unique letter-led panel ids required")
 for(v in list(gap,min_column,row_height))if(!is.numeric(v)||length(v)!=1||!is.finite(v)||v<0||v>2000) .vi_layout_error("finite pixel sizing required")
 if(min_column<100||row_height<100) .vi_layout_error("min_column/row_height must be at least100")
 cols<-if(!is.null(layout)).vi_layout_diagram(layout,ids)$columns else NULL
 if(!is.null(widths)&&(is.null(cols)||!is.numeric(widths)||length(widths)!=cols||any(!is.finite(widths))||any(widths<=0))) .vi_layout_error("positive widths must match diagram columns")
 if(!is.list(breakpoints)||is.data.frame(breakpoints)) .vi_layout_error("breakpoints requires named complete diagrams")
 if(length(breakpoints)){
  keys<-names(breakpoints)
  if(is.null(keys)||anyDuplicated(keys)||any(!grepl("^[0-9]+$",keys))||any(as.numeric(keys)<240|as.numeric(keys)>10000)) .vi_layout_error("integer breakpoint widths required")
  lapply(breakpoints,.vi_layout_diagram,ids=ids)
 }
 if(!is.list(aspects)||is.data.frame(aspects)||(length(aspects)&&(is.null(names(aspects))||any(!names(aspects)%in%ids)||anyDuplicated(names(aspects))||any(!vapply(aspects,function(v)is.numeric(v)&&length(v)==1&&is.finite(v)&&v>0,logical(1)))))) .vi_layout_error("aspects maps panel ids to positive width/height ratios")
 list(aspects=aspects,ids=unname(ids),layout=layout,widths=widths,breakpoints=breakpoints,gap=gap,min_column=min_column,row_height=row_height)
}
.vi_layout_height <- function(chart,fallback=400) {
 if(inherits(chart,c("vi_board","vi_tabs","vi_sections")))return(320)
 h<-chart$display$height
 if(is.numeric(h)&&length(h)==1&&is.finite(h))return(max(100,h))
 fallback
}
.vi_layout_rules <- function(selector,container,opt,columns,heights) {
 rules<-function(rows=NULL,widths=NULL,phone=FALSE){
  pos<-list()
  if(!is.null(rows)){d<-.vi_layout_diagram(rows,opt$ids);pos<-d$positions;tracks<-if(!is.null(widths))paste0(widths,"fr",collapse=" ") else paste0("repeat(",d$columns,",minmax(0,1fr))")}
  else tracks<-if(!is.null(columns))paste0("repeat(",columns,",minmax(0,1fr))") else paste0("repeat(auto-fit,minmax(min(100%,",opt$min_column,"px),1fr))")
  if(phone){tracks<-"minmax(0,1fr)";pos<-list()}
  out<-paste0(selector,"{grid-template-columns:",tracks,";gap:",opt$gap,"px;grid-auto-rows:minmax(",if(length(pos))opt$row_height else 0,"px,auto)}")
  for(i in seq_along(opt$ids)){
   p<-pos[[opt$ids[i]]]
   column<-if(is.null(p))"auto" else paste0(p[["col"]]," / span ",p[["colspan"]])
   row<-if(is.null(p))"auto" else paste0(p[["row"]]," / span ",p[["rowspan"]])
   h<-if(is.null(p))heights[i] else max(heights[i],opt$row_height*p[["rowspan"]]+opt$gap*(p[["rowspan"]]-1))
   out<-paste0(out,selector,'>[data-vi-panel="',opt$ids[i],'"]{grid-column:',column,";grid-row:",row,";min-height:",h,"px}")
  };out
 }
 css<-rules(opt$layout,opt$widths)
 if(length(opt$breakpoints))for(k in names(opt$breakpoints)[order(as.numeric(names(opt$breakpoints)),decreasing=TRUE)])css<-paste0(css,"@container ",container," (max-width:",k,"px){",rules(opt$breakpoints[[k]]),"}")
 paste0(css,"@container ",container," (max-width:560px){",rules(phone=TRUE),"}")
}
.vi_layout_board_html <- function(x) {
 key<-if(is.null(x$layout_id)).vi_composition_id("vi-layout-") else x$layout_id;container<-gsub("-","",key);opt<-x$layout_options
 heights<-vapply(x$panels,function(p){h<-suppressWarnings(as.numeric(sub("px$","",p$height)));if(!is.finite(h))400 else h},1)
 css<-paste0(".vi-layout-frame{container-type:inline-size;width:100%;padding:12px;background:var(--vi-canvas,#f5f7fb);box-sizing:border-box;border-radius:16px;}",
 ".vi-layout-grid{display:grid;align-items:stretch;min-width:0;}",
 ".vi-layout-cell.vi-partition{display:flex;flex-direction:column;}.vi-partition-header{flex:0 0 auto;margin:0;padding:12px 16px;border-bottom:1px solid var(--vi-border,#e5edf5);background:var(--vi-soft,#f3f6fa);color:var(--vi-ink,#18263b);font-family:var(--vi-font,system-ui,sans-serif);font-size:14px;font-weight:650;line-height:1.45;white-space:pre-wrap;overflow-wrap:anywhere;min-width:0;}.vi-partition-body{flex:1 1 auto;min-width:0;}",
 ".vi-layout-cell{position:relative;min-width:0;min-height:0;overflow:hidden;border:1px solid var(--vi-border,#e5edf5);border-radius:14px;background:var(--vi-surface,#fff);}",
 ".vi-layout-viewport{position:relative;width:100%;min-width:0;}.vi-layout-viewport>.html-widget{position:absolute!important;inset:0;width:100%!important;height:100%!important;}",
 ".vi-layout-cell>.html-widget{position:absolute!important;inset:0;width:100%!important;height:100%!important;}",
 ".vi-layout-cell:has(>.vi-frame-controls),.vi-layout-viewport:has(>.vi-frame-controls){display:flex;flex-direction:column;min-height:0;}",
 ".vi-layout-cell:has(>.vi-frame-controls)>.vi-frame-controls,.vi-layout-viewport:has(>.vi-frame-controls)>.vi-frame-controls{position:relative;z-index:2;flex:0 0 auto;}",
 ".vi-layout-cell:has(>.vi-frame-controls)>.html-widget,.vi-layout-viewport:has(>.vi-frame-controls)>.html-widget{position:relative!important;inset:auto!important;flex:1 1 auto;min-height:0;width:100%!important;height:auto!important;}",
 .vi_layout_rules(paste0("#",key),container,opt,x$columns,heights))
 cells<-lapply(seq_along(x$panels),function(i){p<-x$panels[[i]]
  attrs<-list(class="vi-layout-cell");attrs[["data-vi-panel"]]<-opt$ids[i];attrs[["aria-label"]]<-opt$ids[i]
  body<-p$widget;ratio<-opt$aspects[[opt$ids[i]]]
  if(!is.null(ratio)){
   if(inherits(body,c("vi_board","vi_tabs","vi_sections"))) .vi_layout_error("apply aspect to a leaf chart")
   body<-htmltools::tags$div(class="vi-layout-viewport",style=paste0("aspect-ratio:",ratio,";"),body)
  }
  if(!is.null(x$partition_labels)) {
   heading<-paste0(key,"-",opt$ids[i],"-group")
   attrs$class<-paste(attrs$class,"vi-partition");attrs[["aria-label"]]<-NULL;attrs[["aria-labelledby"]]<-heading
   attrs$style<-.vi_composition_style(list(p$widget))
   body<-htmltools::tagList(htmltools::tags$h3(class="vi-partition-header",id=heading,dir="auto",x$partition_labels[[i]]),
    htmltools::tags$div(class="vi-layout-viewport vi-partition-body",style=paste0("min-height:",if(is.null(ratio))heights[i] else 0,"px;"),body))
  }
  do.call(htmltools::tags$section,c(attrs,list(body)))
 })
 widgets<-lapply(x$panels,function(p)p$widget)
 dependency<-htmltools::htmlDependency("vi-layout","1.0.0",src=c(file=system.file("htmlwidgets/lib/vi-live",package="PlotEngine")),script="vi-layout.js")
 htmltools::browsable(htmltools::attachDependencies(htmltools::tagList(htmltools::tags$style(htmltools::HTML(css)),
  htmltools::tags$div(class="vi-layout-frame",style=paste0("container-name:",container,";",.vi_composition_style(widgets)),
  htmltools::tags$div(id=key,class="vi-layout-grid",cells))),dependency))
}
#' Edit one retained layout child
#' @param display Existing Display/vi_board.
#' @param view Stable panel id, one-based index or list path.
#' @param ... Existing vi_customize settings.
.vi_layout_edit_view <- function(display,view,...,frames=NULL,.transform=NULL) {
 if(!inherits(display,"vi_board")) .vi_layout_error("select a retained board")
 if(is.numeric(view)&&!is.list(view)) {
  count<-0L;found<-NULL
  walk<-function(node,path=list()){
   if(inherits(node,"vi_board"))for(i in seq_along(node$panels))walk(if(is.null(node$panels[[i]]$chart))node$panels[[i]]$widget else node$panels[[i]]$chart,c(path,list(i)))
   else if(inherits(node,"vi_tabs"))for(i in seq_along(node$widgets))walk(node$widgets[[i]],c(path,list(i)))
   else if(inherits(node,"vi_sections"))for(i in seq_along(node$boards))walk(node$boards[[i]],c(path,list(i)))
   else {count<<-count+1L;if(count==view)found<<-path}
  }
  if(length(view)!=1||!is.finite(view)||view<1||view!=floor(view)) .vi_layout_error("invalid leaf index")
  walk(display)
  if(is.null(found)) .vi_layout_error("unknown leaf index")
  view<-found
 }
 path<-if(is.list(view))view else as.list(view)
 if(!length(path)) .vi_layout_error("empty view path")
 ids<-if(is.null(display$layout_options))paste0("view_",seq_along(display$panels)) else display$layout_options$ids
 at<-if(is.character(path[[1L]]))match(path[[1L]],ids) else path[[1L]]
 if(is.character(path[[1L]])&&(length(at)!=1L||is.na(at))) {
  labels<-display$partition_labels
  hits<-if(is.character(labels))which(labels==path[[1L]]) else integer()
  if(length(hits)==1L)at<-hits
  else if(is.null(display$layout_options)) {
   titles<-vapply(display$panels,function(p){text<-p$widget$x$option$title$text;if(is.character(text)&&length(text)==1L&&!is.na(text))text else ""},"")
   hits<-which(titles==path[[1L]])
   if(length(hits)==1L)at<-hits
  }
 }
 if(!is.numeric(at)||length(at)!=1||is.na(at)||at!=floor(at)||at<1||at>length(ids)) .vi_layout_error("unknown panel id/index")
 p<-display$panels[[at]]
 if(is.null(p$chart))p$chart<-p$widget
 if(length(path)>1)p$chart<-vi_edit_view(p$chart,path[-1],...,frames=frames,.transform=.transform)
 else {
  if(!is.null(frames))p$chart<-vi_evolution(p$chart,frames)
  p$chart<-if(is.null(.transform))vi_customize(p$chart,...) else .transform(p$chart)
 }
 prior<-p$widget$elementId
 p$widget<-if(inherits(p$chart,c("vi_board","vi_tabs","vi_sections")))p$chart else .vi_board_link_widget(.vi_board_materialize(p$chart),display$link,display$link_mode)
 if(!is.null(prior)&&inherits(p$widget,"htmlwidget"))p$widget$elementId<-prior
 display$panels[[at]]<-p;display
}
#' Inspect retained composition layout metadata
#' @param display Existing Display/vi_board.
vi_layout_inspect <- function(display,session=NULL) {
 if(!inherits(display,"vi_board")) .vi_layout_error("requires an existing board")
 if(!is.null(session))return(session$input[[paste0(display$layout_id,"_layout")]])
 list(binding="retained; not live browser state",columns=display$columns,layout=display$layout_options,
 panels=lapply(seq_along(display$panels),function(i)list(id=if(is.null(display$layout_options))paste0("view_",i) else display$layout_options$ids[i],height=display$panels[[i]]$height)))
}

#' Revise placement without recompiling scientific children
#' @param display Existing named Display/board.
#' @param layout,widths,breakpoints,columns Existing placement settings; omission preserves.
vi_relayout <- function(display,layout=NULL,widths=NULL,breakpoints=NULL,columns=NULL,aspects=NULL,session=NULL,view=NULL,gap=NULL,min_column=NULL,row_height=NULL) {
 if(!inherits(display,"vi_board")||is.null(display$layout_options)) .vi_layout_error("requires named Display")
 if(!is.null(view)){
  path<-if(is.list(view))view else as.list(view)
  if(!length(path)) .vi_layout_error("view must select a nested board")
  at<-if(is.character(path[[1]]))match(path[[1]],display$layout_options$ids) else path[[1]]
  if(is.character(path[[1]])&&(length(at)!=1L||is.na(at))) {
   labels<-display$partition_labels
   hits<-if(is.character(labels))which(labels==path[[1]]) else integer()
   if(length(hits)==1L)at<-hits
  }
  if(!is.numeric(at)||length(at)!=1||is.na(at)||at!=floor(at)||at<1||at>length(display$panels)) .vi_layout_error("unknown panel id/index")
  child<-display$panels[[at]]$widget
  if(!inherits(child,"vi_board")) .vi_layout_error("view must select a nested board")
  fields<-setdiff(names(match.call())[-1],c("display","view"))
  args<-mget(fields,envir=environment(),inherits=FALSE)
  child<-do.call(vi_relayout,c(list(display=child,view=if(length(path)>1)path[-1] else NULL),args))
  display$panels[[at]]$chart<-child;display$panels[[at]]$widget<-child
  return(display)
 }
 o<-display$layout_options
 if(!missing(gap))o$gap<-gap
 if(!missing(min_column))o$min_column<-min_column
 if(!missing(row_height))o$row_height<-row_height
 if(!missing(aspects))o$aspects<-aspects
 if(!missing(layout))o$layout<-layout
 if(!missing(widths))o$widths<-widths
 if(!missing(breakpoints))o$breakpoints<-breakpoints
 if(!missing(columns))display$columns<-.vi_board_positive(columns,"columns")
 display$layout_options<-do.call(.vi_layout_options,c(list(n=length(display$panels)),o))
 if(!is.null(session)){
  for(panel in names(display$layout_options$aspects)) {
   at<-match(panel,display$layout_options$ids)
   if(inherits(display$panels[[at]]$widget,c("vi_board","vi_tabs","vi_sections"))) .vi_layout_error("apply aspect to a leaf chart")
  }
  if(is.null(display$layout_id)||!is.function(session$sendCustomMessage)) .vi_layout_error("live relayout requires a current board and Shiny session")
  heights<-vapply(display$panels,function(p){h<-suppressWarnings(as.numeric(sub("px$","",p$height)));if(!is.finite(h))400 else h},1)
  key<-display$layout_id;container<-gsub("-","",key)
  message<-list(id=key,panels=unname(o$ids),
   css=.vi_layout_rules(paste0("#",key),container,display$layout_options,display$columns,heights),
   timeout_ms=10000,request=.vi_composition_id("layout-request-"))
  if(!missing(aspects))message$aspects<-display$layout_options$aspects
  session$sendCustomMessage("vi-layout",message)
 }
 display
}

.vi_layout_widget_height <- function(widget) {
 if(inherits(widget,c("vi_board","vi_tabs","vi_sections")))return(320)
 h<-if(is.numeric(widget$height))widget$height else 400
 o<-widget$x$option
 types<-vapply(o$series,function(s)if(is.null(s$type))"" else s$type,"")
 if(any(grepl("3D$",types)|types=="surface"))h<-max(h,460)
 y<-o$yAxis
 if(is.list(y)&&is.null(names(y))&&length(y))y<-y[[1]]
 if(identical(y$type,"category"))h<-max(h,min(1600,100+length(y$data)*28))
 max(100,h)
}
