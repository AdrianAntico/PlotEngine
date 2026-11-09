# One public composition call over existing semantic frames and renderer board.
#' Construct a living supplied scientific world
#' @param data Prepared supplied state table; no estimation or aggregation.
#' @param ... Retained chart templates using that table.
#' @param time,keys,scenario Supplied coordinate, persistent identities and branches.
#' @param columns Display column count.
#' @param interval,loop,autoplay,show_controls,index,frame_order Existing player settings.
#' @param playback_group,selection_group Optional explicit coordination names.
#' @param linked_selection Link persistent supplied identities across views.
#' @param height Panel height in pixels.
#' @param metadata Supplied scientific provenance/meaning, passed unchanged to frames.
#' @param caption Optional visible scope text in existing chart subtitles; explicit native options win.
#' @param guide Supplied presentation-column mappings passed to vi_evolution; no calculations.
#' @return Existing vi_board of ordinary editable supplied-frame players.
vi_world <- function(data,...,time,keys,scenario=NULL,columns=2L,interval=1000,
 loop=FALSE,autoplay=FALSE,show_controls=TRUE,index=1L,frame_order="time",
 playback_group=NULL,selection_group=NULL,linked_selection=TRUE,height=640,metadata=list(),caption=NULL,guide=NULL) {
 views<-list(...)
 if(!length(views)||any(!vapply(views,inherits,logical(1),"vi_visualization")))
  stop("VI_WORLD: supply retained charts from exported constructors. World does not accept a process scene or a native option as a view.",call.=FALSE)
 .vi_parameter_flag(linked_selection,"linked_selection")
 .vi_parameter_text(caption,"caption")
 .vi_parameter_number(columns,"columns",1,integer=TRUE)
 .vi_parameter_number(height,"height",1)
 .vi_parameter_text(playback_group,"playback_group");.vi_parameter_text(selection_group,"selection_group")
 frames<-vi_prepare_frames(data,frame=time,keys=keys,scenario=if(is.null(scenario))character() else scenario,metadata=metadata)
 group<-if(is.null(playback_group))basename(tempfile("vi-world-")) else playback_group
 selected<-if(is.null(selection_group))group else selection_group
 players<-lapply(views,function(view) {
  if(!is.null(caption)&&is.null(view$specification$configuration$native$title$subtext)&&is.null(view$specification$options$title$subtext)) {
   # Preserve the ordinary retained source/currentness/qualification caption.
   context<-vi_plot_option(view)$title$subtext
   text<-paste(c(caption,context),collapse="\n")
   view<-vi_customize(view,native=.vi_object_merge(list(title=list(subtext=text),grid=list(top=100)),view$specification$options))
  }
  if(linked_selection)view<-vi_selection(view,keys=keys,scope="entity")
  player<-vi_evolution(view,frames,index=index,interval=interval,loop=loop,autoplay=autoplay,
    show_controls=show_controls,playback_group=group,frame_order=frame_order,height=height,guide=guide)
  player$sizingPolicy$defaultHeight<-height
  player
 })
 vi_board(lapply(players,function(p)vi_panel(p,height=paste0(height,"px"))),columns=columns,
   link=if(linked_selection)selected else NULL,link_mode="selection")
}

#' Edit one leaf view in an existing display
#' @param display Existing board, tabs, sections or chart layout.
#' @param view One-based leaf index, or an explicit list path of one-based child indices or unique immediate view titles.
#' @param ... Named vi_customize settings for the target view only.
#' @param frames Optional replacement supplied states for the target player.
#' @return The same existing display class with only the targeted member edited.
vi_edit_view <- function(display,view,...,frames=NULL,.transform=NULL) {
 if(inherits(display,"vi_board"))
  return(.vi_layout_edit_view(display,view,...,frames=frames,.transform=.transform))
 if(!inherits(display,c("vi_board","vi_tabs","vi_sections","vi_chart_layout")))
  stop("VI_VIEW: use an existing display",call.=FALSE)
 settings<-list(...)
 apply_target<-function(node) {
  if(!is.null(frames))node<-vi_evolution(node,frames)
  if(!is.null(.transform))node<-.transform(node) else if(length(settings))node<-do.call(vi_customize,c(list(chart=node),settings))
  node
 }
 if(is.list(view)&&!is.data.frame(view)) {
  if(!length(view))stop("VI_VIEW_PATH: supply a nonempty path",call.=FALSE)
  label<-function(w) {
   text<-if(inherits(w,"vi_visualization"))vi_plot_option(w)$title$text else w$x$option$title$text
   if(is.character(text)&&length(text)==1L&&!is.na(text))text else ""
  }
  follow<-function(node,path) {
   if(inherits(node,"vi_tabs")){kids<-node$widgets;titles<-node$titles;kind<-"tabs"}
   else if(inherits(node,"vi_sections")){kids<-node$boards;titles<-node$titles;kind<-"sections"}
   else if(inherits(node,"vi_board")){kids<-lapply(node$panels,function(p)if(is.null(p$chart))p$widget else p$chart);titles<-vapply(kids,label,"");kind<-"board"}
   else if(inherits(node,"vi_chart_layout")){kids<-node$plots;titles<-vapply(kids,label,"");kind<-"layout"}
   else stop("VI_VIEW_PATH: path continues beyond a chart",call.=FALSE)
   key<-path[[1L]]
   if(is.character(key)&&length(key)==1L&&!is.na(key)&&nzchar(key)) {
    at<-which(titles==key);if(length(at)!=1L)stop("VI_VIEW_PATH: title must name one immediate view",call.=FALSE)
   } else {
    .vi_parameter_number(key,"view path index",1,integer=TRUE)
    if(length(key)!=1L||key>length(kids))stop("VI_VIEW_PATH: index exceeds this display",call.=FALSE)
    at<-as.integer(key)
   }
   child<-if(length(path)>1L)follow(kids[[at]],path[-1L]) else apply_target(kids[[at]])
   if(kind=="tabs")node$widgets[[at]]<-child else if(kind=="sections")node$boards[[at]]<-child else if(kind=="board")return(.vi_layout_edit_view(node,list(at),.transform=function(old)child)) else node$plots[[at]]<-child
   node
  }
  return(follow(display,view))
 }
 .vi_parameter_number(view,"view",1,integer=TRUE);count<-0L;found<-FALSE
 visit<-function(node) {
  if(inherits(node,"vi_tabs")){node$widgets<-lapply(node$widgets,visit);return(node)}
  if(inherits(node,"vi_board")) {
   for(i in seq_along(node$panels)) {
    child<-if(is.null(node$panels[[i]]$chart))node$panels[[i]]$widget else node$panels[[i]]$chart
    edited<-visit(child)
    if(!identical(child,edited))node<-.vi_layout_edit_view(node,list(i),.transform=function(old)edited)
   }
   return(node)
  }
  if(inherits(node,"vi_sections")){node$boards<-lapply(node$boards,visit);return(node)}
  if(inherits(node,"vi_chart_layout")){node$plots<-lapply(node$plots,visit);return(node)}
  count<<-count+1L
  if(count!=view)return(node)
  found<<-TRUE
  apply_target(node)
 }
 result<-visit(display)
 if(!found)stop("VI_VIEW: view exceeds the existing display leaf count",call.=FALSE)
 result
}
