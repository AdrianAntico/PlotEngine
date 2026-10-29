# Retain only an existing first-frame chart and compact semantic facts.
# The preloaded collection remains solely in the existing renderer wire.
.vi_evolution_recipe <- function(first,chart,frames,settings) {
 f<-.vi_frame_source(frames)
 base<-attr(first,"vi_guide_original_options")
 if(!is.null(base)){first$specification$options<-base$options;first$specification$configuration<-base$configuration;attr(first,"vi_guide_original_options")<-NULL}
 supported<-!is.function(chart)&&(inherits(first,"vi_visualization")&&inherits(frames,"vi_supplied_frames")||inherits(first,"vi_process_scene")&&inherits(frames,c("vi_supplied_frames","vi_relationship_frames")))
 list(version=1L,chart=if(supported)first else NULL,
      roles=list(time=f$frame,keys=f$keys,scenario=f$scenario,
                 frame_registry=data.table::copy(f$frame_keys),
                 metadata=data.table::copy(f$prepared$metadata),
                 entities=if(identical(f$entity_index_scope,"registry"))data.table::copy(f$entity_keys) else NULL,
                 state_kind=f$state_kind),settings=settings)
}
.vi_evolution_hook <- function(widget) {
 which(vapply(widget$jsHooks$render,function(h)identical(h$code,"function(el,x,data){VisualizationIntelligence.registerFrames(el,data.wire,x);}"),logical(1)))
}
.vi_evolution_edit <- function(x,frames,provided,values) {
 count<-0L
 visit<-function(node) {
  if(inherits(node,"vi_tabs")){node$widgets<-lapply(node$widgets,visit);return(node)}
  if(inherits(node,c("vi_board","vi_sections")))return(.vi_display_map(node,visit))
  if(inherits(node,"vi_chart_layout")){node$plots<-lapply(node$plots,visit);return(node)}
  if(!inherits(node,"visualizationintelligence"))return(node)
  hook<-.vi_evolution_hook(node)
  if(!length(hook))return(node)
  if(length(hook)!=1L)stop("VI_EVOLUTION_EDIT: ambiguous frame binding",call.=FALSE)
  count<<-count+1L
  recipe<-attr(node,"vi_evolution_recipe")
  changed<-setdiff(provided,c("chart","frames"))
  if(!is.null(frames)) {
   if(is.null(recipe)||!identical(recipe$version,1L)||is.null(recipe$chart))
    stop("VI_EVOLUTION_EDIT: data replacement requires a retained mapped player; legacy/function-built players need the original chart recipe",call.=FALSE)
   roles<-recipe$roles;settings<-recipe$settings
   for(n in intersect(changed,names(settings)))settings[n]<-values[n]
   if(is.data.frame(frames)) {
    if(inherits(recipe$chart,"vi_process_scene"))stop("VI_EVOLUTION_EDIT: scene replacement requires supplied node/relationship frames to preserve topology and semantics",call.=FALSE)
    for(n in intersect(changed,c("time","keys","scenario","frame_registry","metadata")))roles[n]<-values[n]
    if(any(c("time","scenario")%in%changed)&&!"frame_registry"%in%changed)roles$frame_registry<-NULL
    supplied<-vi_prepare_frames(frames,frame=roles$time,keys=roles$keys,scenario=roles$scenario,
       frame_registry=roles$frame_registry,metadata=roles$metadata,entities=roles$entities,state_kind=roles$state_kind)
   } else {
    if(any(c("time","keys","scenario","frame_registry","metadata")%in%changed))
     stop("VI_EVOLUTION_EDIT: role arguments accompany raw tables, not existing frame containers",call.=FALSE)
    supplied<-frames
   }
   if(!"index"%in%changed) {
    # Reuse the existing typed frame identity, not its old registry ordinal.
    # A declared registry may intentionally retain an empty supplied state.
    message<-.vi_wire_read(node$jsHooks$render[[hook]]$data$wire)
    current<-message$spec$keys[[message$spec$index]]
    at<-match(current,.vi_frame_keys(supplied))
    if(length(at)!=1L||is.na(at))
     stop("VI_UPDATE_POSITION: retained typed supplied state is absent; supply index explicitly",call.=FALSE)
    settings$index<-as.integer(at)
   }
   out<-do.call(vi_evolution,c(list(chart=recipe$chart,frames=supplied),settings))
   # Composition ids/groups are consumer placement, not a new scientific recipe.
   out$elementId<-if("elementId"%in%changed)values$elementId else node$elementId
   for(n in c("group","connect"))if(n%in%names(node$x$controls))out$x$controls[n]<-node$x$controls[n]
   return(out)
  }
  if(any(c("time","keys","scenario","frame_registry","metadata","navigation","frame_order","guide")%in%changed))
   stop("VI_EVOLUTION_EDIT: supply replacement frames to change roles, metadata or frame ordering",call.=FALSE)
  message<-.vi_wire_read(node$jsHooks$render[[hook]]$data$wire);spec<-message$spec
  if("interval"%in%changed).vi_parameter_number(values$interval,"interval",16)
  for(n in intersect(changed,c("loop","autoplay","show_controls"))).vi_parameter_flag(values[[n]],n)
  if("playback_group"%in%changed).vi_parameter_text(values$playback_group,"playback_group")
  if("labels"%in%changed&&(!is.character(values$labels)||length(values$labels)!=length(spec$frames)||anyNA(values$labels)))
   stop("VI_EVOLUTION_EDIT: one readable label per supplied frame is required",call.=FALSE)
  if("index"%in%changed) {
   .vi_parameter_number(values$index,"index",1,length(spec$frames),integer=TRUE)
   old<-spec$index;at<-as.integer(values$index)
   if(old!=at) {
    # Restore only byte-identical callbacks from the existing admitted inventory.
    # Published widget data intentionally drops private authorization attributes.
    spec$frames[[old]]$widget<-.vi_message_widget(node,if(is.null(recipe))NULL else recipe$chart)
    node$x<-spec$frames[[at]]$widget
    if(is.null(node$x$controls))node$x$controls<-spec$controls
    spec$frames[[at]]$widget<-NULL
    attr(node,"vi_message_callbacks")<-.vi_message_callbacks(node$x)
    # Revise the existing live attachment in place, before frame registration.
    for(j in seq_along(node$jsHooks$render))if(identical(node$jsHooks$render[[j]]$code,"function(el,x,data){VisualizationIntelligence.attach(el,x.controls,data);}"))
     node$jsHooks$render[[j]]$data<-spec$frames[[at]]$metadata
   }
  }
  for(n in intersect(changed,c("index","interval","loop","autoplay","show_controls","labels","playback_group"))) {
   key<-if(n=="playback_group")"group" else n
   spec[key]<-list(if(n=="labels")as.list(values[[n]]) else values[[n]])
  }
  message$spec<-spec;node$jsHooks$render[[hook]]$data$wire<-.vi_live_wire(message)
  for(n in intersect(changed,c("width","height","elementId")))node[n]<-values[n]
  if(!is.null(recipe)) {
   for(n in intersect(changed,names(recipe$settings)))recipe$settings[n]<-values[n]
   attr(node,"vi_evolution_recipe")<-recipe
  }
  node
 }
 result<-visit(x)
 if(!count)stop("VI_EVOLUTION_EDIT: use an existing supplied-frame player or display containing one",call.=FALSE)
 result
}
