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
#' @return Existing vi_board of ordinary editable supplied-frame players.
#' @export
vi_world <- function(data,...,time,keys,scenario=NULL,columns=2L,interval=1000,
 loop=FALSE,autoplay=FALSE,show_controls=TRUE,index=1L,frame_order="time",
 playback_group=NULL,selection_group=NULL,linked_selection=TRUE,height=640,metadata=list(),caption=NULL) {
 views<-list(...)
 if(!length(views)||any(!vapply(views,inherits,logical(1),"vi_visualization")))
  stop("VI_WORLD: supply retained mapped chart templates; process/native views use existing vi_evolution",call.=FALSE)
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
    show_controls=show_controls,playback_group=group,frame_order=frame_order,height=height)
  player$sizingPolicy$defaultHeight<-height
  player
 })
 vi_board(lapply(players,function(p)vi_panel(p,height=paste0(height,"px"))),columns=columns,
   link=if(linked_selection)selected else NULL,link_mode="selection")
}

#' Edit one leaf view in an existing display
#' @param display Existing board, tabs, sections or chart layout.
#' @param view One-based leaf index in display order.
#' @param ... Named vi_customize settings for the target view only.
#' @param frames Optional replacement supplied states for the target player.
#' @return The same existing display class with only the targeted member edited.
#' @export
vi_edit_view <- function(display,view,...,frames=NULL) {
 if(!inherits(display,c("vi_board","vi_tabs","vi_sections","vi_chart_layout")))
  stop("VI_VIEW: use an existing display",call.=FALSE)
 .vi_parameter_number(view,"view",1,integer=TRUE);count<-0L;found<-FALSE;settings<-list(...)
 visit<-function(node) {
  if(inherits(node,"vi_tabs")){node$widgets<-lapply(node$widgets,visit);return(node)}
  if(inherits(node,c("vi_board","vi_sections")))return(.vi_display_map(node,visit))
  if(inherits(node,"vi_chart_layout")){node$plots<-lapply(node$plots,visit);return(node)}
  count<<-count+1L
  if(count!=view)return(node)
  found<<-TRUE
  if(!is.null(frames))node<-vi_evolution(node,frames)
  if(length(settings))node<-do.call(vi_customize,c(list(chart=node),settings))
  node
 }
 result<-visit(display)
 if(!found)stop("VI_VIEW: view exceeds the existing display leaf count",call.=FALSE)
 result
}
