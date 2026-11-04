# Public role convenience delegates one ownership snapshot to the semantic owner.
.vi_evolution_frames <- function(frames,time=NULL,keys=NULL,scenario=NULL,frame_registry=NULL,metadata=list(),provided=character()) {
 roles<-intersect(provided,c("time","keys","scenario","frame_registry","metadata"))
 if(is.data.frame(frames)) {
  if(is.null(time)||is.null(keys))stop("VI_EVOLUTION: raw tables require time and keys column names",call.=FALSE)
  return(vi_prepare_frames(frames,frame=time,keys=keys,scenario=if(is.null(scenario))character() else scenario,frame_registry=frame_registry,metadata=metadata))
 }
 if(length(roles))stop("VI_EVOLUTION: supply frame roles only with a raw table, not an existing frame container",call.=FALSE)
 frames
}
# Public evolution uses existing supplied frames, chart options and live messages.
.vi_frame_source <- function(frames) {
 if(inherits(frames,"vi_relationship_frames"))return(frames$nodes)
 if(inherits(frames,"vi_supplied_frames"))return(frames)
 stop("VI_EVOLUTION: use supplied frames or relationship/process frames",call.=FALSE)
}
.vi_frame_keys <- function(frames){f<-.vi_frame_source(frames);.vi_entity_keys(f$frame_keys,c(f$scenario,f$frame),"frame")}
.vi_frame_navigation <- function(frames,navigation="auto",frame_order="time") {
 navigation<-match.arg(navigation,c("auto","frames"));frame_order<-match.arg(frame_order,c("time","supplied"))
 if(identical(navigation,"frames"))return(NULL)
 f<-.vi_frame_source(frames);k<-f$frame_keys;t<-k[[f$frame]]
 scenario_keys<-if(length(f$scenario)).vi_entity_keys(k,f$scenario,"scenario") else rep("all",nrow(k))
 unique_keys<-unique(scenario_keys)
 scenario_labels<-if(length(f$scenario))vapply(match(unique_keys,scenario_keys),function(i)paste(vapply(f$scenario,function(n)paste0(n,"=",as.character(k[[n]][i])),""),collapse=", "),"") else "All supplied states"
 # Sort only the small key registry, never observations or scientific values.
 positions<-lapply(unique_keys,function(key){i<-which(scenario_keys==key);if(identical(frame_order,"time"))i<-i[order(t[i],na.last=TRUE)];as.list(as.integer(i))})
 list(scenario_keys=as.list(scenario_keys),scenarios=as.list(unique_keys),scenario_labels=as.list(scenario_labels),positions=positions,
      time_name=f$frame,time_labels=as.list(as.character(t)),time_keys=as.list(.vi_entity_keys(k,f$frame,"time")),
      scenario_names=as.list(f$scenario),order=frame_order)
}
.vi_frame_chart <- function(chart,frames,index) {
 if(is.function(chart)){
  frame<-if(inherits(frames,"vi_relationship_frames"))vi_relationship_frame(frames,index) else vi_frame_data(frames,index)
  out<-chart(frame)
  if(!inherits(out,c("vi_visualization","vi_chart")))stop("VI_EVOLUTION: a frame builder must return a retained or native VI chart",call.=FALSE)
  return(out)
 }
 if(inherits(chart,"vi_process_scene")){out<-.vi_process_scene_build(frames,index,chart$scene);out$controls$on<-chart$controls$on;return(out)}
 if(!inherits(chart,"vi_visualization"))stop("VI_EVOLUTION: supply a retained chart or process scene",call.=FALSE)
 out<-chart;out$prepared<-vi_frame_data(frames,index)
 .vi_design_refresh(out)
}
.vi_proxy_frame_chart <- function(proxy,frames,index) {
 template<-if(is.function(proxy$frame_template))proxy$frame_template else proxy$chart
 out<-.vi_frame_chart(template,frames,index)
 if(inherits(out,"vi_chart")&&inherits(proxy$chart,"vi_chart"))out$controls$on<-proxy$chart$controls$on
 if(inherits(out,"vi_visualization")&&inherits(proxy$chart,"vi_visualization")){
  ct<-vi_as_controls(out$specification$controls);ct$on<-vi_as_controls(proxy$chart$specification$controls)$on;out$specification$controls<-ct
 }
 out
}
.vi_frame_proxy_sync <- function(proxy) {
 if(!isTRUE(proxy$frame_dirty)||is.null(proxy$frame_source))return(invisible(proxy))
 # Templates are registration snapshots; function recipes receive only the
 # actual acknowledged supplied frame. No browser success is inferred here.
 template<-proxy$chart
 out<-.vi_frame_chart(proxy$frame_template,proxy$frame_source,proxy$frame_position)
 if(inherits(out,"vi_chart")&&inherits(template,"vi_chart"))out$controls$on<-template$controls$on
 if(inherits(out,"vi_visualization")&&inherits(template,"vi_visualization")){
  if(!is.function(proxy$frame_template))out$specification$controls<-template$specification$controls else {
   ct<-vi_as_controls(out$specification$controls);ct$on<-vi_as_controls(template$specification$controls)$on;out$specification$controls<-ct
  }
 }
 proxy$chart<-out;proxy$applied_chart<-out;proxy$frame_dirty<-FALSE;invisible(proxy)
}
.vi_frame_binding <- function(proxy) {
 keys<-c("frame_source","frame_template","frame_keys","frame_collection","frame_settings","frame_binding_sequence","frame_uniform_shape","frame_widget")
 stats::setNames(lapply(keys,function(k)proxy[[k]]),keys)
}
.vi_frame_binding_set <- function(proxy,binding) {
 for(k in c("frame_source","frame_template","frame_keys","frame_collection","frame_settings","frame_binding_sequence","frame_uniform_shape","frame_widget"))proxy[[k]]<-binding[[k]]
 proxy$frame_position<-NULL;proxy$frame_dirty<-FALSE
 invisible(proxy)
}
.vi_playback_receipt <- function(proxy,ack) {
 p<-ack$playback
 if(!is.null(proxy$frame_style_pending_sequence)&&identical(ack$request$token,proxy$token)&&identical(as.integer(ack$request$sequence),proxy$frame_style_pending_sequence)) {
  if(identical(ack$status,"refused")){proxy$frame_template<-proxy$frame_style_prior_template;proxy$frame_widget<-proxy$frame_style_prior_widget}
  if(identical(ack$status,"failed")){proxy$frame_template<-NULL;proxy$frame_widget<-NULL;proxy$frame_uniform_shape<-FALSE}
  if(ack$status%in%c("applied","refused","failed")){proxy$frame_style_pending_sequence<-NULL;proxy$frame_style_prior_template<-NULL;proxy$frame_style_prior_widget<-NULL}
 }
 if(!is.null(proxy$frame_pending_sequence)){
  if(identical(ack$status,"applied")&&!is.null(p$id)&&identical(p$id,proxy$frame_collection)){
   proxy$frame_applied_binding<-.vi_frame_binding(proxy);proxy$frame_pending_sequence<-NULL
  } else if(identical(ack$request$token,proxy$token)&&identical(as.integer(ack$request$sequence),proxy$frame_pending_sequence)&&ack$status%in%c("refused","failed")){
   .vi_frame_binding_set(proxy,if(identical(ack$status,"refused")&&identical(p$id,proxy$frame_applied_binding$frame_collection))proxy$frame_applied_binding else NULL)
   proxy$frame_pending_sequence<-NULL
  }
 }
 if(is.null(proxy$frame_source)||is.null(p)||is.null(p$id)||is.null(p$key))return(invisible(NULL))
 if(!is.character(p$key)||length(p$key)!=1L||is.na(p$key)||!is.character(p$id)||length(p$id)!=1L||is.na(p$id))stop("VI_NAV_STATE: one supplied collection/key required",call.=FALSE)
 at<-match(p$key,proxy$frame_keys)
 if(is.na(at))return(invisible(NULL))
 if(is.null(proxy$frame_collection))proxy$frame_collection<-p$id
 if(!identical(proxy$frame_collection,p$id))return(invisible(NULL))
 if(!identical(proxy$frame_position,at)){proxy$frame_position<-at;proxy$frame_dirty<-TRUE}
 invisible(NULL)
}
# Reuse presentation only within one ordinary supplied-frame collection.
.vi_evolution_reusable <- function(chart,frames) {
 if(!inherits(chart,"vi_visualization")||!inherits(frames,"vi_supplied_frames"))return(FALSE)
 s<-chart$specification
 sizes<-lengths(.vi_frame_source(frames)$rows)
 if(any(s$type=="line")&&length(unique(sizes>240L))>1L)return(FALSE)
 types<-c(s$type,vapply(s$composition$series,function(x)if(is.character(x$type)&&length(x$type)==1L)x$type else "",""))
 if(any(types=="bar")&&is.null(s$configuration$labels$show)&&length(unique(sizes>24L))>1L)return(FALSE)
 # Width queries depend on per-state source length even within the old density
 # buckets. Reuse only when automatic navigation has the same input shape.
 native<-s[["design_base_native"]];if(is.null(native))native<-s$configuration$native
 if(any(types%in%c("line","bar"))&&is.null(s$configuration$zoom)&&is.null(native$media)&&is.null(native$dataZoom)&&length(unique(sizes))>1L)return(FALSE)
 if(identical(attr(frames,"vi_emphasize"),"change"))return(FALSE)
 if(!identical(s$kind,"cartesian")||!is.null(s$group)||!is.null(s$diagnostic)||!is.null(s$distribution)||!is.null(s$required_shape))return(FALSE)
 if(length(s$composition$intervals)||any(vapply(s$composition[setdiff(names(s$composition),c("series","intervals"))],length,integer(1))>0L))return(FALSE)
 if(!is.null(s$aesthetics$color_by)||!is.null(s$aesthetics$size_by))return(FALSE)
 TRUE
}
.vi_evolution_spec <- function(chart,frames,index,labels,interval,loop,autoplay,show_controls,playback_group,transport,initial_widget=NULL,initial_option=NULL,reuse=TRUE,navigation="auto",frame_order="time",initial_chart=NULL) {
 f<-.vi_frame_source(frames);count<-nrow(f$frame_keys)
 if(!count)stop("VI_EVOLUTION: at least one supplied registered frame is required",call.=FALSE)
 .vi_parameter_number(index,"index",1,count,integer=TRUE);.vi_parameter_number(interval,"interval",16)
 for(n in c("loop","autoplay","show_controls")) .vi_parameter_flag(get(n),n)
 .vi_parameter_text(playback_group,"playback_group")
 if(is.null(labels))labels<-vapply(seq_len(count),function(i)paste(vapply(names(f$frame_keys),function(k)paste0(k,"=",as.character(f$frame_keys[[k]][i])),""),collapse=", "),"")
 if(!is.character(labels)||length(labels)!=count||anyNA(labels))stop("VI_EVOLUTION: one readable label per supplied frame required",call.=FALSE)
 cached<-if(reuse&&.vi_evolution_reusable(chart,frames)){
  o<-if(is.null(initial_option)||!is.null(attr(frames,"vi_guide")))vi_plot_option(.vi_frame_chart(chart,frames,index)) else initial_option
  series<-.vi_config_components(o$series)
  if(is.null(o$dataset)&&all(vapply(series,function(s)is.null(s$data)&&!is.null(s$encode),logical(1))))o else NULL
 } else NULL
 changes<-attr(frames,"vi_change")
 messages<-lapply(seq_len(count),function(i){
  c<-if(i==index&&!is.null(initial_chart))initial_chart else .vi_frame_chart(chart,frames,i)
  if(!is.null(changes)) c<-.vi_attach_change(c,changes[[i]])
  m<-.vi_chart_message(c,FALSE,TRUE,transport,widget=if(i==index)initial_widget else NULL,option=cached)
  if(!is.null(attr(frames,"vi_guide"))&&!(i==index&&!is.null(initial_widget)))m$widget$option<-.vi_guide_option(m$widget$option,c$prepared$data,attr(frames,"vi_guide"))
  if(!is.null(changes)&&!is.null(m$widget$option)) m$widget$option<-.vi_option_add_series(m$widget$option,.vi_change_series(c,changes[[i]],m$widget$option))
  m
 })
 common<-messages[[1]]$widget$controls
 if(all(vapply(messages,function(m)identical(m$widget$controls,common),logical(1))))for(i in seq_along(messages))messages[[i]]$widget$controls<-NULL else common<-NULL
 if(!is.null(initial_widget))messages[[index]]$widget<-NULL
 spec<-list(id=basename(tempfile("vi-frames-")),keys=as.list(.vi_frame_keys(frames)),labels=as.list(labels),frames=messages,controls=common,index=as.integer(index),interval=interval,loop=loop,autoplay=autoplay,show_controls=show_controls,group=playback_group,compilation=if(is.null(cached))"per-frame" else "shared-presentation",navigation=.vi_frame_navigation(frames,navigation,frame_order),guide=attr(frames,"vi_guide"))
 holdings<-attr(frames,"vi_holdings")
 if(!is.null(holdings)) spec$holdings<-as.list(holdings)
 spec
}
#' Navigate and play supplied analytical states through the common chart lifecycle
#' @param chart An existing player/display for editing, or a retained chart/process scene, or a deterministic function receiving one existing supplied frame and returning a normal retained/native VI chart. Scientific states are supplied.
#' @param frames NULL for timing-only edits, replacement supplied states for saved players, or existing supplied frames or relationship/process frames, or a raw supplied table with named time/keys roles.
#' @param index One-based initial supplied frame position.
#' @param labels Optional readable labels, one per registered frame.
#' @param interval Playback interval in milliseconds, at least16.
#' @param loop Whether playback wraps at the last frame.
#' @param autoplay Start automatically; FALSE respects motion preferences by default.
#' @param show_controls Show keyboard-operable frame/play controls.
#' @param playback_group Optional shared playback group; frames align by typed keys, not positions.
#' @param transport auto, columns or rows.
#' @param width,height,elementId Standard widget placement settings.
#' @param navigation auto separates supplied scenarios and time; frames retains flat navigation.
#' @param frame_order time orders supplied keys within a scenario; supplied keeps registry order.
#' @param time,keys,scenario For raw tables, supplied time, identity and optional scenario column names, passed to vi_prepare_frames.
#' @param frame_registry Optional explicit supplied registry for a raw table, including empty states.
#' @param metadata Optional supplied raw-table metadata. Omit role arguments for existing frame containers.
#' @param guide Optional presentation roles: heading/text name columns; xlim/ylim name two columns. First supplied observation per state supplies the cue; no mathematical results calculated.
#' @param holding Optional column of one supplied dwell, in milliseconds, identical on every row of a state. It is not derived from timestamps.
#' @param emphasize none, or change. Change draws a display ring where a supplied entity differs from the previous state in the same scenario.
#' @return A normal VI htmlwidget, standalone, Shiny and composition compatible.
# Replacing a retained player's frames without index preserves its existing typed
# frame key; an absent key requires explicit caller selection. Declared empty
# registry states remain supplied states, not estimated observations.
vi_evolution <- function(chart,frames=NULL,index=1L,labels=NULL,interval=1000,loop=FALSE,autoplay=FALSE,show_controls=TRUE,playback_group=NULL,transport="auto",width=NULL,height=NULL,elementId=NULL,navigation="auto",frame_order="time",time=NULL,keys=NULL,scenario=NULL,frame_registry=NULL,metadata=list(),guide=NULL,holding=NULL,emphasize=c("none","change")) {
 provided<-names(match.call())
 if(inherits(chart,c("plotengine","vi_board","vi_tabs","vi_sections","vi_chart_layout")))
  return(.vi_evolution_edit(chart,frames,provided,mget(names(formals(vi_evolution)),envir=environment(),inherits=FALSE)))
 frames<-.vi_evolution_frames(frames,time,keys,scenario,frame_registry,metadata,provided)
 attr(frames,"vi_guide")<-guide
 emphasize<-match.arg(emphasize)
 if(!is.null(guide)&&!inherits(chart,"vi_visualization"))stop("VI_GUIDE: use a retained mapped chart for supplied presentation roles",call.=FALSE)
 attr(frames,"vi_holdings")<-.vi_frame_holdings(frames,holding)
 if(identical(emphasize,"change")) {
  changes<-.vi_frame_changes(frames,holding)
  if(is.null(changes)) stop("VI_EMPHASIS: change emphasis needs supplied frames with entity keys",call.=FALSE)
  attr(frames,"vi_change")<-changes
  attr(frames,"vi_emphasize")<-"change"
 }
 first<-.vi_frame_chart(chart,frames,index)
 if(!is.null(attr(frames,"vi_change"))) first<-.vi_attach_change(first,attr(frames,"vi_change")[[index]])
 option<-if(inherits(first,"vi_visualization"))vi_plot_option(first) else NULL
 if(!is.null(guide))option<-.vi_guide_option(option,first$prepared$data,guide)
 widget<-if(is.null(option))vi_widget(first,width=width,height=height,transport=transport,elementId=elementId) else .vi_widget_option(first,option,width,height,transport,elementId)
 if(is.numeric(height)&&length(height)==1L&&is.finite(height)&&height>0)widget$sizingPolicy$defaultHeight<-height
 spec<-.vi_evolution_spec(chart,frames,index,labels,interval,loop,autoplay,show_controls,playback_group,transport,initial_widget=widget,initial_option=option,navigation=navigation,frame_order=frame_order,initial_chart=first)
 if(!is.null(attr(frames,"vi_change"))) widget$x$option<-.vi_option_add_series(widget$x$option,.vi_change_series(first,attr(frames,"vi_change")[[index]],widget$x$option))
 wire<-.vi_live_wire(list(contract="plotengine.update",version="1.0.0",op="frames",spec=spec))
 widget<-htmlwidgets::onRender(widget,"function(el,x,data){PlotEngine.registerFrames(el,data.wire,x);}",data=list(wire=wire))
 attr(widget$jsHooks$render[[length(widget$jsHooks$render)]],"vi_uniform_shape")<-all(vapply(spec$frames,function(m)is.null(m$widget)||identical(.vi_style_shape(m$widget$option),.vi_style_shape(widget$x$option)),logical(1)))
 attr(widget$jsHooks$render[[length(widget$jsHooks$render)]],"vi_frame_presentation")<-lapply(spec$frames,function(m)attr(m$widget,"vi_presentation_native"))
 settings<-mget(c("index","labels","interval","loop","autoplay","show_controls","playback_group","transport","width","height","elementId","navigation","frame_order","guide","holding","emphasize"),envir=environment(),inherits=FALSE)
 attr(widget,"vi_evolution_recipe")<-.vi_evolution_recipe(first,chart,frames,settings)
 # Reuse the sparse admitted inventory, not trust inferred from widget text.
 attr(widget,"vi_message_callbacks")<-.vi_message_callbacks(.vi_message_widget(widget,first))
 widget
}
#' Bind supplied frame navigation to an already rendered Shiny chart
#' @param proxy A vi_proxy; optional frames in vi_proxy links standalone player readback.
#' @param frames,chart,index,labels,interval,loop,autoplay,show_controls,playback_group,transport,navigation,frame_order,time,keys,scenario,frame_registry,metadata Same as vi_evolution.
#' @details The default index=1 starts at the first supplied state. Set index=NULL
#' to preserve the last acknowledged paused, genuinely painted typed state in a
#' replacement registry. Await all pending sends; an absent state refuses before
#' admission. This uses observed readback, not an atomic browser capture.
#' @return Proxy invisibly; vi_state reports actual browser application and playback state.
vi_bind_frames <- function(proxy,frames,chart=NULL,index=1L,labels=NULL,interval=1000,loop=FALSE,autoplay=FALSE,show_controls=TRUE,playback_group=NULL,transport="auto",navigation="auto",frame_order="time",time=NULL,keys=NULL,scenario=NULL,frame_registry=NULL,metadata=list(),guide=NULL,holding=NULL,emphasize=c("none","change")) {
 frames<-.vi_evolution_frames(frames,time,keys,scenario,frame_registry,metadata,names(match.call()))
 attr(frames,"vi_guide")<-guide
 emphasize<-match.arg(emphasize)
 attr(frames,"vi_holdings")<-.vi_frame_holdings(frames,holding)
 if(identical(emphasize,"change")) {
  changes<-.vi_frame_changes(frames,holding)
  if(is.null(changes)) stop("VI_EMPHASIS: change emphasis needs supplied frames with entity keys",call.=FALSE)
  attr(frames,"vi_change")<-changes
  attr(frames,"vi_emphasize")<-"change"
 }
 .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy);if(is.null(chart))chart<-if(is.function(proxy$frame_template))proxy$frame_template else proxy$chart
 if(!is.null(guide)&&!inherits(chart,"vi_visualization"))stop("VI_GUIDE: use a retained mapped chart for supplied presentation roles",call.=FALSE)
 if(is.null(index)) {
  # Explicit opt-in: last observed paused paint, not an atomic browser capture.
  at<-.vi_navigation_sequence(proxy)$position
  ack<-vi_state(proxy);if(is.null(ack))ack<-proxy$ack
  if(!identical(ack$stage,"render_finished")||!is.null(proxy$frame_style_pending_sequence))
   stop("VI_UPDATE_POSITION: await genuine paused paint and pending presentation acknowledgements",call.=FALSE)
  index<-match(proxy$frame_keys[[at]],.vi_frame_keys(frames))
  if(is.na(index))stop("VI_UPDATE_POSITION: acknowledged typed supplied state is absent; supply index explicitly",call.=FALSE)
 }
 if(is.null(playback_group))playback_group<-proxy$frame_settings$playback_group
 spec<-.vi_evolution_spec(chart,frames,index,labels,interval,loop,autoplay,show_controls,playback_group,transport,navigation=navigation,frame_order=frame_order)
 if(is.null(proxy$frame_pending_sequence))proxy$frame_applied_binding<-.vi_frame_binding(proxy)
 .vi_send(proxy,"frames",spec=spec)
 proxy$frame_settings<-mget(c("labels","interval","loop","autoplay","show_controls","playback_group","transport","navigation","frame_order","guide","holding","emphasize"),envir=environment(),inherits=FALSE)
 proxy$frame_widget<-.vi_capture_bound_widget(spec,chart,frames,proxy$frame_widget)
 proxy$frame_source<-frames;proxy$frame_template<-chart;proxy$frame_keys<-.vi_frame_keys(frames);proxy$frame_collection<-spec$id;proxy$frame_position<-NULL;proxy$frame_dirty<-FALSE
 proxy$frame_uniform_shape<-all(vapply(spec$frames,function(m)identical(.vi_style_shape(m$widget$option),.vi_style_shape(spec$frames[[1]]$widget$option)),logical(1)))
 proxy$frame_style_pending_sequence<-NULL;proxy$frame_style_prior_template<-NULL;proxy$frame_style_prior_widget<-NULL
 proxy$frame_binding_sequence<-proxy$sequence
 proxy$frame_pending_sequence<-proxy$sequence;invisible(proxy)
}
#' Seek an existing supplied frame in a Shiny evolution widget
#' @param proxy A bound vi_proxy.
#' @param index One-based supplied frame position.
#' @param frame_key Optional exact supplied key table, using vi_frame_index; choose index or key.
#' @param time One exact supplied time value, retaining its R storage/class.
#' @param scenario One value for a single scenario role, or a named list of supplied scenario values. Omitted roles use the acknowledged current browser frame.
#' @return Proxy invisibly; no intermediate analytical state is estimated.
vi_seek <- function(proxy,index=NULL,frame_key=NULL,time=NULL,scenario=NULL) {
 .vi_proxy_check(proxy)
 if(!is.null(time)||!is.null(scenario)){
  if(!is.null(index)||!is.null(frame_key)||is.null(proxy$frame_source))stop("VI_SEEK: named time/scenario requires bound frames, without index/frame_key",call.=FALSE)
  f<-.vi_frame_source(proxy$frame_source);values<-list()
  if(!is.null(time))values[[f$frame]]<-time
  if(!is.null(scenario)){
   if(!length(f$scenario))stop("VI_SEEK: this collection has no scenario role",call.=FALSE)
   if(!is.list(scenario)&&length(f$scenario)==1L)scenario<-stats::setNames(list(scenario),f$scenario)
   if(!is.list(scenario)||is.null(names(scenario))||anyDuplicated(names(scenario))||any(!names(scenario)%in%f$scenario))stop("VI_SEEK: scenario must name supplied scenario columns (or one value for one role)",call.=FALSE)
   values<-c(values,scenario)
  }
  if(any(vapply(values,length,integer(1))!=1L))stop("VI_SEEK: one supplied value per time/scenario role required",call.=FALSE)
  columns<-c(f$scenario,f$frame)
  if(!all(columns%in%names(values))&&is.null(proxy$frame_position))stop("VI_SEEK: await current browser frame receipt or supply every time/scenario role",call.=FALSE)
  frame_key<-as.data.frame(f$frame_keys[if(is.null(proxy$frame_position))1L else proxy$frame_position])
  for(n in names(values))frame_key[[n]]<-values[[n]]
 }
 if(!is.null(frame_key)){if(!is.null(index)||is.null(proxy$frame_source))stop("VI_SEEK: choose one index or a key with bound frames",call.=FALSE);index<-vi_frame_index(proxy$frame_source,frame_key)}
 .vi_parameter_number(index,"index",1,integer=TRUE)
 if(is.null(index))stop("VI_SEEK: supply one index or exact supplied time/scenario key",call.=FALSE)
 .vi_send(proxy,"playback",command="seek",index=as.integer(index))
}
#' Start playback of supplied frames in Shiny
#' @param proxy A bound vi_proxy.
#' @param interval Optional new interval in milliseconds, at least16.
#' @param loop Optional wrap setting; NULL keeps the registered setting.
#' @return Proxy invisibly; playback advances supplied states only.
vi_play <- function(proxy,interval=NULL,loop=NULL){.vi_parameter_number(interval,"interval",16);.vi_parameter_flag(loop,"loop",TRUE);.vi_send(proxy,"playback",command="play",interval=interval,loop=loop)}
#' Pause supplied frame playback in Shiny
#' @param proxy A bound vi_proxy.
#' @return Proxy invisibly; current supplied frame stays visible.
vi_pause <- function(proxy).vi_send(proxy,"playback",command="pause")

# Presentation edits reuse the supplied collection and its exact key navigation.
.vi_proxy_restyle <- function(proxy,values=list(),design=NULL,registry=NULL,native=list(),transform_override=NULL,host_size=NULL) {
 .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy)
 transform<-function(x) {
  before<-if(inherits(x,"vi_visualization"))x$specification$controls else x$controls
  if(!is.null(design)) {
   x<-vi_design_apply(x,design,registry,native=native)
   controls<-if(inherits(x,"vi_visualization"))x$specification$controls else x$controls
   # Semantic presentation cannot change the existing engine initialization.
   controls$theme<-before$theme;controls$register_theme<-before$register_theme
   if(inherits(x,"vi_visualization"))x$specification$controls<-controls else {x$controls<-controls;if(!is.null(x$scene))x$scene$initialization_controls<-controls}
  }
  if(length(values))x<-do.call(vi_customize,c(list(chart=x),values))
  x
 }
 if(!is.null(transform_override)) {
  if(!is.function(transform_override))stop('Presentation transform must be a function',call.=FALSE)
  transform<-transform_override
 }
 if(is.null(proxy$frame_source)&&!is.null(proxy$frame_widget)) {
  # The existing player wire is the sole collection authority. A materialized
  # player does not need a second copy of every supplied frame in the proxy.
  if(!isTRUE(proxy$frame_uniform_shape)||is.null(proxy$frame_collection)||!is.null(proxy$frame_pending_sequence)||!is.null(proxy$frame_style_pending_sequence))
   stop("UPDATE_FRAME_CONTEXT: await the existing uniform supplied collection",call.=FALSE)
  prior_widget<-proxy$frame_widget
  next_widget<-.vi_widget_transform(prior_widget,transform)
  ops<-.vi_style_delta(prior_widget$x$option,next_widget$x$option)
  if(is.null(ops)||!identical(prior_widget$x$controls,next_widget$x$controls))
   stop("UPDATE_FRAME_STRUCTURE: rebind an explicitly supplied collection for structural changes",call.=FALSE)
  next_chart<-transform(proxy$chart)
  prior_template<-proxy$frame_template
  proxy$chart<-next_chart
  .vi_send(proxy,"frame_style",ops=ops,collection=proxy$frame_collection,size=host_size)
  proxy$frame_widget<-next_widget;proxy$frame_style_prior_widget<-prior_widget;proxy$frame_style_prior_template<-prior_template;proxy$frame_style_pending_sequence<-proxy$sequence
  return(invisible(proxy))
 }
 if(is.null(proxy$frame_source))return(vi_update(proxy,chart=transform(proxy$chart)))
 if(!is.null(transform_override)&&is.function(proxy$frame_template)) {
  template<-local({builder<-proxy$frame_template;apply<-transform_override;function(frame)apply(builder(frame))})
 } else if(!is.null(transform_override)) template<-transform_override(proxy$frame_template) else {
 template<-proxy$frame_template
 if(!is.function(template))template<-transform(template) else {
  # Flatten repeated edits into one bounded recipe; no chain of old closures.
  base<-attr(template,"vi_style_base");prior<-attr(template,"vi_style_args")
  if(is.null(base)){base<-template;prior<-list(values=list(),design=NULL,registry=NULL,native=list())}
  for(n in names(values))prior$values[n]<-list(values[[n]])
  if(!is.null(design)){prior$design<-design;prior$registry<-registry;prior$native<-native}
  template<-local({builder<-base;args<-prior
   function(frame){
    x<-builder(frame);before<-if(inherits(x,"vi_visualization"))x$specification$controls else x$controls
    if(!is.null(args$design)) {
     x<-vi_design_apply(x,args$design,args$registry,native=args$native)
     controls<-if(inherits(x,"vi_visualization"))x$specification$controls else x$controls
     controls$theme<-before$theme;controls$register_theme<-before$register_theme
     if(inherits(x,"vi_visualization"))x$specification$controls<-controls else {x$controls<-controls;if(!is.null(x$scene))x$scene$initialization_controls<-controls}
    }
    if(length(args$values))x<-do.call(vi_customize,c(list(chart=x),args$values))
    x
   }
  })
  attr(template,"vi_style_base")<-base;attr(template,"vi_style_args")<-prior
 }
 }
 if(any(c("on_click","on_hover")%in%names(values))) {
  sample<-.vi_frame_chart(template,proxy$frame_source,if(is.null(proxy$frame_position))1L else proxy$frame_position)
  controls<-if(inherits(sample,"vi_visualization"))sample$specification$controls else sample$controls
  vi_events(proxy,on=controls$on)
 }
 # Presentation-only edits send no supplied observations or frame registry.
 if(isTRUE(proxy$frame_uniform_shape)&&!is.null(proxy$frame_collection)&&is.null(proxy$frame_pending_sequence)&&is.null(proxy$frame_style_pending_sequence)&&!any(c("on_click","on_hover")%in%names(values))) {
  old<-.vi_chart_message(proxy$chart,FALSE,TRUE,"auto")$widget
  next_chart<-transform(proxy$chart);new<-.vi_chart_message(next_chart,FALSE,TRUE,"auto")$widget
  ops<-.vi_style_delta(old$option,new$option)
  if(!is.null(ops)&&identical(old$controls,new$controls)) {
   prior_template<-proxy$frame_template;prior_widget<-proxy$frame_widget
   next_widget<-if(is.null(prior_widget))NULL else .vi_widget_transform(prior_widget,transform)
   proxy$chart<-next_chart;proxy$frame_template<-template
   .vi_send(proxy,"frame_style",ops=ops,collection=proxy$frame_collection,size=host_size)
   proxy$frame_widget<-next_widget;proxy$frame_style_prior_widget<-prior_widget;proxy$frame_style_prior_template<-prior_template;proxy$frame_style_pending_sequence<-proxy$sequence;return(invisible(proxy))
  }
 }
 settings<-proxy$frame_settings
 if(is.null(settings))settings<-list()
 p<-proxy$ack$playback
 if(!is.null(p)){settings$autoplay<-isTRUE(p$playing);if(!is.null(p$interval))settings$interval<-p$interval;if(!is.null(p$loop))settings$loop<-p$loop}
 do.call(vi_bind_frames,c(list(proxy=proxy,frames=proxy$frame_source,chart=template,index=if(is.null(proxy$frame_position))1L else proxy$frame_position),settings))
}

# Resolve only the small existing supplied registry; no observation scans.
.vi_navigation_sequence <- function(proxy) {
 .vi_proxy_check(proxy)
 ack<-vi_state(proxy);if(is.null(ack))ack<-proxy$ack
 p<-ack$playback
 if(is.null(proxy$frame_source)||is.null(p)||!identical(ack$status,"applied")||!identical(p$playing,FALSE)||!isTRUE(p$in_sync)||!is.null(p$error)||!is.null(ack$error)||isTRUE(ack$recovery_required)||proxy$sequence>proxy$ack_sequence||!is.null(proxy$frame_pending_sequence))
  stop("VI_NAV_STATE: await a paused, in-sync supplied-frame acknowledgement before navigation",call.=FALSE)
 if(!is.character(p$key)||length(p$key)!=1L||is.na(p$key)||!is.character(p$id)||length(p$id)!=1L||is.na(p$id))stop("VI_NAV_STATE: one supplied collection/key required",call.=FALSE)
 at<-match(p$key,proxy$frame_keys)
 if(is.na(at)||!identical(p$id,proxy$frame_collection))stop("VI_NAV_STATE: unknown supplied collection/key",call.=FALSE)
 order<-proxy$frame_settings$frame_order;if(is.null(order))order<-"time"
 nav<-.vi_frame_navigation(proxy$frame_source,frame_order=order)
 group<-match(nav$scenario_keys[[at]],nav$scenarios)
 list(position=at,positions=unlist(nav$positions[[group]],use.names=FALSE))
}
#' Step through supplied frames in the current scenario
#' @param proxy A vi_proxy with a paused browser acknowledgement.
#' @param delta Nonzero integer number of supplied states. No wrapping or interpolation.
#' @return Proxy invisibly; observe vi_state for actual application. Pause and await its acknowledgement first when playing.
vi_step <- function(proxy,delta=1L) {
 .vi_parameter_number(delta,"delta",integer=TRUE)
 if(is.null(delta)||delta==0)stop("VI_STEP: nonzero integer delta required",call.=FALSE)
 current<-.vi_navigation_sequence(proxy);at<-match(current$position,current$positions)+delta
 if(at<1L||at>length(current$positions))stop("VI_STEP_BOUNDARY: no supplied frame in that direction; current frame preserved",call.=FALSE)
 vi_seek(proxy,index=current$positions[[at]])
}
#' Rewind to the first supplied frame in the current scenario
#' @param proxy A vi_proxy with a paused browser acknowledgement.
#' @return Proxy invisibly; no renderer reinitialization. Observe vi_state for actual application.
vi_rewind <- function(proxy) {
 current<-.vi_navigation_sequence(proxy)
 vi_seek(proxy,index=current$positions[[1L]])
}
