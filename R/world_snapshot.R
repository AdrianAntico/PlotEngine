# Capture uses only the existing acknowledged proxy, player wire and editable object.
.vi_capture_bound_widget <- function(spec,chart,frames,prior=NULL) {
 at<-spec$index;payload<-spec$frames[[at]]$widget
 controls<-payload$controls;if(is.null(controls))controls<-spec$controls
 widget<-vi_render(vi_chart(payload$option,controls=.vi_controls_from_widget(controls)))
 if(inherits(prior,"plotengine"))for(n in c("width","height","sizingPolicy"))widget[n]<-prior[n]
 widget<-vi_live(widget,spec$frames[[at]]$metadata)
 wire<-.vi_live_wire(list(contract="plotengine.update",version="1.0.0",op="frames",spec=spec))
 widget<-htmlwidgets::onRender(widget,"function(el,x,data){PlotEngine.registerFrames(el,data.wire,x);}",data=list(wire=wire))
 attr(widget$jsHooks$render[[length(widget$jsHooks$render)]],"vi_uniform_shape")<-all(vapply(spec$frames,function(m)identical(.vi_style_shape(m$widget$option),.vi_style_shape(payload$option)),logical(1)))
 settings<-spec[c("index","labels","interval","loop","autoplay","show_controls")];settings$playback_group<-spec$group;settings$guide<-spec$guide
 attr(widget,"vi_evolution_recipe")<-.vi_evolution_recipe(.vi_frame_chart(chart,frames,at),chart,frames,settings)
 attr(widget,"vi_message_callbacks")<-.vi_message_callbacks(payload)
 widget
}
.vi_snapshot_selection_hook <- "function(el,x,data){PlotEngine.select(el,data.keys,{replace:true});}"
.vi_snapshot_proxy <- function(proxy) {
 .vi_proxy_check(proxy);ack<-vi_state(proxy);if(is.null(ack))ack<-proxy$ack
 p<-ack$playback;widget<-proxy$frame_widget
 if(is.null(widget)&&!is.null(proxy$chart)&&is.null(proxy$frame_source)&&is.null(proxy$frame_collection)&&is.null(p)) {
  # Ordinary charts reuse the same acknowledged recipe and selection hook.
  # This captures no native camera, zoom, unretained edit, or atomic browser state.
  if(is.null(proxy$retained_capture_sequence)||!identical(proxy$retained_capture_sequence,proxy$sequence))
    stop("VI_SNAPSHOT_RECIPE: use the acknowledged public Live/Update recipe; unretained native changes require a fresh binding or explicit replacement",call.=FALSE)
  if(!identical(ack$status,"applied")||!identical(ack$stage,"render_finished")||isTRUE(ack$recovery_required)||!is.null(ack$error)||
     proxy$sequence>proxy$ack_sequence||is.null(proxy$applied_chart)||!identical(ack$metadata_status,"current")||!is.null(proxy$frame_pending_sequence)||!is.null(proxy$frame_style_pending_sequence)||identical(ack$visual_state$phase,"interpolating"))
    stop("VI_SNAPSHOT_UNSETTLED: await genuine paint and all pending acknowledgements",call.=FALSE)
  selected<-ack$selection$keys
  if(is.null(ack$selection)||!is.null(ack$selection_error)||!(is.character(selected)||is.list(selected))||
     any(!vapply(as.list(selected),function(k)is.character(k)&&length(k)==1L&&!is.na(k),logical(1))))
    stop("VI_SNAPSHOT_SELECTION: acknowledged identity roots unavailable",call.=FALSE)
  widget<-vi_render(proxy$chart)
  if(length(.vi_evolution_hook(widget)))stop("VI_SNAPSHOT_RECIPE: bind the supplied frame collection before capture",call.=FALSE)
  widget<-htmlwidgets::onRender(widget,.vi_snapshot_selection_hook,data=list(keys=as.list(unique(unlist(selected,use.names=FALSE)))))
  attr(widget,"vi_capture_state")<-list(chart_id=ack$chart_id,revision=ack$revision,selection=selected,
    scope="Last acknowledged ordinary native paint and retained recipe; not atomic browser/camera/zoom/native-edit capture")
  return(widget)
 }
 if(is.null(widget))stop("VI_SNAPSHOT_RECIPE: Snapshot requires a World player or a Live handle with bound supplied frames. Native changes require a fresh binding.",call.=FALSE)
 if(!identical(ack$status,"applied")||!identical(ack$stage,"render_finished")||isTRUE(ack$recovery_required)||!is.null(ack$error)||
    !identical(p$playing,FALSE)||!isTRUE(p$in_sync)||!is.null(p$error)||proxy$sequence>proxy$ack_sequence||
    !is.null(proxy$frame_pending_sequence)||!is.null(proxy$frame_style_pending_sequence)||identical(ack$visual_state$phase,"interpolating"))
   stop("VI_SNAPSHOT_UNSETTLED: pause and await genuine paint and all pending acknowledgements",call.=FALSE)
 hook<-.vi_evolution_hook(widget)
 if(length(hook)!=1L)stop("VI_SNAPSHOT_RECIPE: exactly one retained player required",call.=FALSE)
 spec<-.vi_wire_read(widget$jsHooks$render[[hook]]$data$wire)$spec;at<-match(p$key,unlist(spec$keys,use.names=FALSE))
 if(!is.character(p$id)||length(p$id)!=1L||!identical(p$id,spec$id)||!is.character(p$key)||length(p$key)!=1L||is.na(at)||
    !is.numeric(p$index)||length(p$index)!=1L||p$index!=at)
   stop("VI_SNAPSHOT_CONTEXT: acknowledged supplied collection/key/index differs from the retained player",call.=FALSE)
 selected<-ack$selection$keys
 if(is.null(ack$selection)||!is.null(ack$selection_error)||!(is.character(selected)||is.list(selected))||
    any(!vapply(as.list(selected),function(k)is.character(k)&&length(k)==1L&&!is.na(k),logical(1))))
   stop("VI_SNAPSHOT_SELECTION: acknowledged identity roots unavailable",call.=FALSE)
 widget<-vi_evolution(widget,index=as.integer(at),interval=p$interval,loop=p$loop,autoplay=FALSE)
 widget$jsHooks$render<-Filter(function(h)!identical(h$code,.vi_snapshot_selection_hook),widget$jsHooks$render)
 widget<-htmlwidgets::onRender(widget,.vi_snapshot_selection_hook,data=list(keys=as.list(unique(unlist(selected,use.names=FALSE)))))
 attr(widget,"vi_capture_state")<-list(chart_id=ack$chart_id,revision=ack$revision,key=p$key,selection=selected,
   scope="Last acknowledged paused native paint; not an atomic browser capture, no camera/zoom/native edit capture")
 widget
}
#' Capture an acknowledged live scientific player for editing and restoration
#'
#' Captures the latest observed paused native paint, supplied position, cadence,
#' and selected scientific identity roots. Does not block the R session or claim
#' atomic browser state. Pause and observe vi_state(); use vi_readback() when a
#' fresh observation is required. Full native camera, zoom and unretained edits
#' are not captured. Existing scientific tables and archives remain authoritative.
#' @param x A vi_proxy initialized from a retained player, or a list of such proxies.
#' @param columns Column count for a captured multi-view board.
#' @param linked_selection Add a shared selection link, reusing an existing group. FALSE preserves existing independent links without adding one.
#' @return An ordinary editable player or vi_board; save with vi_save().
vi_snapshot <- function(x,columns=2L,linked_selection=TRUE) {
 if(inherits(x,"vi_proxy"))return(.vi_snapshot_proxy(x))
 if(!is.list(x)||!length(x)||any(!vapply(x,inherits,logical(1),"vi_proxy")))
   stop("VI_SNAPSHOT: supply a live proxy or nonempty list of proxies",call.=FALSE)
 .vi_parameter_number(columns,"columns",1,integer=TRUE);.vi_parameter_flag(linked_selection,"linked_selection")
 widgets<-lapply(x,.vi_snapshot_proxy)
 groups<-vapply(widgets,function(w){h<-.vi_evolution_hook(w);s<-.vi_wire_read(w$jsHooks$render[[h]]$data$wire)$spec;if(is.null(s$group))"" else s$group},"")
 for(g in unique(groups[nzchar(groups)])) {
  keys<-lapply(widgets[groups==g],function(w)attr(w,"vi_capture_state")$key)
  if(length(unique(unlist(keys,use.names=FALSE)))!=1L)stop("VI_SNAPSHOT_LINKED: linked views have different acknowledged supplied positions",call.=FALSE)
 }
 if(linked_selection) {
  roots<-lapply(widgets,function(w)sort(unique(unlist(attr(w,"vi_capture_state")$selection,use.names=FALSE))))
  if(any(!vapply(roots,function(keys)identical(keys,roots[[1L]]),logical(1))))
    stop("VI_SNAPSHOT_LINKED_SELECTION: linked views have different acknowledged selected roots; align them or preserve independent views with linked_selection=FALSE",call.=FALSE)
 }
 existing<-unique(unlist(lapply(widgets,function(w)w$x$controls$group),use.names=FALSE))
 existing<-existing[nzchar(existing)]
 if(linked_selection&&length(existing)>1L)stop("VI_SNAPSHOT_LINKS: captured views have different existing selection groups; preserve them with linked_selection=FALSE",call.=FALSE)
 link<-if(!linked_selection)NULL else if(length(existing))existing[[1L]] else basename(tempfile("vi-captured-"))
 panel_height<-function(w) {
  if(is.numeric(w$height)&&length(w$height)==1L&&is.finite(w$height)&&w$height>0)return(paste0(w$height,"px"))
  if(is.character(w$height)&&length(w$height)==1L&&grepl("^[0-9]+(\\.[0-9]+)?(px|rem|em)$",w$height))return(w$height)
  h<-w$sizingPolicy$defaultHeight
  if(is.numeric(h)&&length(h)==1L&&is.finite(h)&&h>0)paste0(h,"px") else "600px"
 }
 vi_board(lapply(widgets,function(w)vi_panel(w,height=panel_height(w))),columns=columns,
   link=link,link_mode="selection")
}
