# Direct presentation adapter over Dots' supplied frames and Grok's renderer.
# No graph estimation, layout, analytical checks, or retained full-frame history.

#' Render supplied process frames without rebuilding their topology
#'
#' Geometry may be supplied or placed by the owned display renderer. Identities, endpoints, scenario and
#' process annotations come directly from the supplied structure. Nested group
#' boxes enclose descendant geometry; visual placement belongs to the owned renderer.
#' @param data A vi_relationship_frames, selected vi_relationship_frame, or
#'   vi_supplied_frames containing supplied nodes.
#' @param index One-based frame selection (for frame containers).
#' @param x,y Optional position columns; NULL uses x/y columns when present or owned layered placement.
#' @param layout NULL for automatic supplied/layered selection, or supplied/layered.
#' @param route straight or orthogonal connectors.
#' @param arrow Draw target arrowheads.
#' @param selection Multiple, single or disabled identity selection.
#' @param edge_label Optional link label column; defaults to the process relationship_type ref.
#' @param label Optional node label column; defaults to the process node_label ref.
#' @param width,height Optional node size columns in supplied coordinate units.
#' @param title Optional title.
#' @param node_fill,edge_color,label_color,background Common scene colors.
#' @param x_range,y_range Optional fixed display ranges, useful across frames.
#' @param transition Enable supplied-identity transitions.
#' @param annotations Optional supplied scene annotations, as in vi_scene().
#' @param native Native ECharts options, resolved by the existing configuration resolver.
#' @param controls Optional vi_controls(), including callbacks. Scene painters are retained.
#' @return A vi_chart accepted by vi_render(), vi_tabs(), vi_sections() and
#'   vi_proxy(). Only the selected frame and a small presentation recipe are retained.
#' @export
#' @param node_width,node_height Optional display size defaults; supplied size columns take precedence.
vi_process_scene <- function(data,index=1L,x=NULL,y=NULL,label=NULL,width=NULL,height=NULL,
 title=NULL,node_fill=NULL,edge_color=NULL,label_color=NULL,background=NULL,
 x_range=NULL,y_range=NULL,transition=TRUE,annotations=NULL,native=list(),controls=NULL,
 layout=NULL,route="orthogonal",arrow=TRUE,edge_label=NULL,selection=c("multiple","single","none"),node_width=NULL,node_height=NULL) {
  selection<-match.arg(selection)
  args<-as.list(environment());args$data<-NULL;args$index<-NULL
  args$native_data_override<-any(c("series","dataset")%in%names(native))
  .vi_process_scene_build(data,index,args)
}

.vi_process_scene_build <- function(data,index,args) {
  empty_input<-is.data.frame(data)&&!nrow(data)
  native_data_override<-if(is.null(args$native_data_override))any(c("series","dataset")%in%names(args$native)) else isTRUE(args$native_data_override)
  selected_owned<-inherits(data,c("vi_relationship_frames","vi_supplied_frames"))
  if(inherits(data,"vi_relationship_frames"))data<-vi_relationship_frame(data,index)
  if(inherits(data,"vi_supplied_frames"))data<-vi_frame_data(data,index)
  if(inherits(data,"vi_relationship_frame")) {
    n<-data$nodes;links<-data$links;p<-data$process;mapping<-data$mapping
  } else if(inherits(data,"vi_prepared_data")&&!is.null(data$metadata$frame$entity_index)) {
    n<-data;links<-NULL;p<-NULL;mapping<-NULL
  } else if(empty_input) {n<-list(data=data.table::as.data.table(data),metadata=list());links<-NULL;p<-NULL;mapping<-NULL
  } else stop("VI_PROCESS_SCENE: supply relationship frames, a selected relationship frame, or supplied node frames",call.=FALSE)
  column<-function(name,optional=FALSE) {
    if(empty_input&&(!length(name)||!name%in%names(n$data)))return(NULL)
    if(is.null(name)&&optional)return(NULL)
    if(!is.character(name)||length(name)!=1L||is.na(name)||!name%in%names(n$data))
      stop("VI_PROCESS_SCENE: mapped node column is missing",call.=FALSE)
    n$data[[name]]
  }
  ids<-if(length(n$metadata$frame$entity_index))paste0("node:",n$metadata$frame$entity_index) else character()
  label<-args$label
  if(is.null(label)&&!is.null(p$node_label))label<-p$node_label$column
  if(is.null(label)&&length(n$metadata$frame$keys)==1L)label<-n$metadata$frame$keys[[1L]]$column
  nodes<-data.frame(id=ids,stringsAsFactors=FALSE)
  cx<-args$x;cy<-args$y
  if(is.null(cx)&&is.null(cy)&&all(c("x","y")%in%names(n$data))){cx<-"x";cy<-"y"}
  if(!is.null(cx))nodes$x<-column(cx)
  if(!is.null(cy))nodes$y<-column(cy)
  for(field in c("label","width","height")) {
    value<-column(if(field=="label")label else args[[field]],TRUE)
    if(!is.null(value))nodes[[field]]<-value
  }
  edges<-NULL
  if(!is.null(links))edges<-data.frame(id=if(length(mapping$relationship_entity_index))paste0("relationship:",mapping$relationship_entity_index) else character(),
    source=ids[mapping$source_index+1L],target=ids[mapping$target_index+1L],stringsAsFactors=FALSE)
  edge_label<-args$edge_label
  if(is.null(edge_label)&&!is.null(p$relationship_type))edge_label<-p$relationship_type$column
  if(!is.null(edge_label)&&!is.null(edges)) {
    if(!is.character(edge_label)||length(edge_label)!=1L||!edge_label%in%names(links$data))
      stop("VI_PROCESS_SCENE: mapped link label column is missing",call.=FALSE)
    edges<-lapply(seq_len(nrow(edges)),function(i){r<-as.list(edges[i,,drop=FALSE]);value<-links$data[[edge_label]][i];if(!is.na(value))r$label<-as.character(value);r})
  }
  groups<-NULL
  if(!is.null(p$groups)) {
    membership<-p$node_group_index;parents<-p$parent_index
    nodes$group<-ifelse(is.na(membership),NA_character_,paste0("group:",membership))
    # Grok's optional record fields use absence rather than NA. Node records
    # below omit ungrouped membership. Empty registry groups stay in metadata.
    # Preserve supplied group identity/parentage, but send only active groups
    # and their ancestors. The owner renderer alone computes display boxes.
    active<-unique(membership[!is.na(membership)])+1L
    frontier<-active
    while(length(frontier)) {
      ancestors<-unique(parents[frontier]);ancestors<-ancestors[!is.na(ancestors)]+1L
      frontier<-setdiff(ancestors,active);active<-c(active,frontier)
    }
    groups<-lapply(sort(active),function(g) {
      name<-if("label"%in%names(p$groups))as.character(p$groups$label[g]) else as.character(p$groups[[p$group_id$column]][g])
      r<-list(id=paste0("group:",g-1L),label=name)
      if(!is.na(parents[g]))r$parent<-paste0("group:",parents[g])
      r
    })
    nodes<-lapply(seq_len(nrow(nodes)),function(i){r<-as.list(nodes[i,,drop=FALSE]);if(is.na(r$group))r$group<-NULL;r})
  }
  style<-args[c("node_fill","edge_color","label_color","background","route","arrow","node_width","node_height")]
  style<-Filter(Negate(is.null),style);if(!length(style))style<-NULL
  chart<-vi_scene(nodes,edges,groups,args$annotations,args$x_range,args$y_range,
    style,args$title,args$transition,layout=args$layout,selection=if(is.null(args$selection))"multiple" else args$selection)
  if(length(args$native))chart$option<-.vi_basis_resolve(user=args$native,defaults=chart$option,allow_unknown=TRUE,validate=TRUE)$option
  if(!is.null(args$controls)) {
    ct<-vi_as_controls(args$controls)
    ct$register_series<-c(chart$controls$register_series,ct$register_series)
    ct$update<-"reset";chart$controls<-ct
  }
  # Full supplied scientific payload is not duplicated in an option dataset.
  # These are the original frame/identity/semantic witnesses, not inferred claims.
  chart$metadata<-list(nodes=n$metadata,links=if(is.null(links))NULL else links$metadata,
    mapping=mapping,process=p)
  semantic<-function(ref,table)if(is.null(ref))NULL else table[[ref$column]]
  chart$metadata$identities<-list(nodes=n$data[,vapply(n$metadata$frame$keys,`[[`,"","column"),with=FALSE],
    links=if(is.null(links)||is.null(links$metadata$frame))NULL else links$data[,vapply(links$metadata$frame$keys,`[[`,"","column"),with=FALSE])
  chart$metadata$supplied<-list(node_type=semantic(p$node_type,n$data),
    relationship_type=if(is.null(links))NULL else semantic(p$relationship_type,links$data),
    state_kind=semantic(n$metadata$frame$state_kind,n$data))
  if(!selected_owned)chart$metadata<-data.table::copy(chart$metadata)
  if(empty_input||native_data_override)chart$metadata<-NULL
  node_keys<-.vi_entity_keys(n$data,vapply(n$metadata$frame$keys,`[[`,"","column"),"node")
  link_keys<-if(is.null(links)||!nrow(links$data))character() else .vi_entity_keys(links$data,vapply(links$metadata$frame$keys,`[[`,"","column"),"relationship")
  group_keys<-if(is.null(p$groups))character() else .vi_entity_keys(p$groups,p$group_id$column,"group")
  if(!native_data_override)for(i in seq_along(chart$option$series)) {
    se<-chart$option$series[[i]]
    for(j in seq_along(se$data)) {
      item<-se$data[[j]]
      if(identical(se$id,"vi-scene-nodes")) {item$viKey<-node_keys[j];if(!is.null(p$node_group_index)&&!is.na(p$node_group_index[j]))item$viGroup<-group_keys[p$node_group_index[j]+1L]}
      if(identical(se$id,"vi-scene-edges"))item$viKey<-link_keys[j]
      if(identical(se$id,"vi-scene-groups")) {g<-as.integer(sub("group:","",item$id,fixed=TRUE))+1L;item$viKey<-group_keys[g];if(!is.na(p$parent_index[g]))item$viGroup<-group_keys[p$parent_index[g]+1L]}
      item$name<-item$viKey
      se$data[[j]]<-item
    }
    chart$option$series[[i]]<-se
  }
  chart$scene<-args
  class(chart)<-c("vi_process_scene",class(chart))
  if(!is.null(args$design))chart<-vi_design_apply(chart,args$design)
  if(!is.null(args$initialization_controls))chart$controls<-args$initialization_controls
  chart
}

.vi_native_customize <- function(chart,values,provided) {
  supported<-setdiff(names(formals(vi_customize)),c("chart",.vi_aesthetic_names,"on_click","on_hover"))
  if(length(setdiff(provided,supported)))stop("VI_CUSTOMIZE: use native options for this mapping",call.=FALSE)
  if("theme"%in%provided) {
    t<-values$theme;initial_controls<-chart$controls
    if(is.character(t)&&t%in%c("report","midnight","paper","presentation","vi","vi-dark"))chart<-vi_design_apply(chart,vi_design(mode=if(t%in%c("midnight","vi-dark"))"dark" else "light",style=if(t=="presentation")"presentation" else if(t=="paper")"scientific" else "professional"))
    else chart$option<-.vi_native_resolve(chart$option,theme=t)
    chart$controls<-initial_controls
    if(!is.null(chart$scene))chart$scene$initialization_controls<-initial_controls
  }
  patch<-list();option<-chart$option
  if("palette"%in%provided&&!is.null(values$palette)) {
   palette<-values$palette
   if(!is.character(palette)||!length(palette)||anyNA(palette))stop("palette requires display colors",call.=FALSE)
   if(!is.null(option$visualMap))patch$visualMap<-lapply(.vi_config_components(option$visualMap),function(v){v$inRange$color<-palette;v})
   else patch$series<-lapply(seq_along(.vi_config_components(option$series)),function(i){
    s<-.vi_config_components(option$series)[[i]];p<-list(type=s$type);color<-palette[[(i-1L)%%length(palette)+1L]]
    if(s$type%in%c("bar","line","lines","scatter","boxplot","line3D","scatter3D")){p$itemStyle$color<-color;if(s$type%in%c("line","lines","line3D"))p$lineStyle$color<-color}
    if(identical(s$id,"vi-scene-nodes")){
     p$itemPayload<-list(fill=palette[[1L]])
     option$series[[i]]$data<<-lapply(s$data,function(r){r$itemStyle$color<-palette[[1L]];r$itemStyle$fill<-palette[[1L]];r})
    }
    p
   })
   if(!is.null(chart$scene)){chart$scene$node_fill<-palette[[1L]];if(!is.null(chart$scene$design)){chart$scene$design$colors<-palette;chart$scene$design$harmony<-"preferred"}}
  }
  component<-function(key,fn) {
    original<-option[[key]]
    if(is.null(original))return(NULL)
    single<-!is.null(names(original));items<-if(single)list(original) else original
    result<-lapply(seq_along(items),function(i)if(grepl("Axis3D$",key)).vi_object_merge(items[[i]],fn(items[[i]],i)) else fn(items[[i]],i))
    if(single)result[[1]] else result
  }
  if(any(c("font_size","font_family","labels")%in%provided)) {
   ss<-.vi_config_components(option$series)
   if(is.null(patch$series))patch$series<-lapply(ss,function(s)list(type=s$type))
   for(i in seq_along(ss))if(!is.null(ss[[i]]$itemPayload)&&!is.null(ss[[i]]$id)&&startsWith(ss[[i]]$id,"vi-scene-")) {
    p<-if(length(patch$series)>=i)patch$series[[i]] else list()
    if("labels"%in%provided)p$itemPayload$labelShow<-if(inherits(values$labels,"vi_labels"))!identical(values$labels$show,FALSE) else isTRUE(values$labels)
    if(any(c("font_size","font_family")%in%provided)) {
     prior<-ss[[i]]$itemPayload$font
     size<-if("font_size"%in%provided)if(is.null(values$font_size))13 else values$font_size else as.numeric(sub(".*?([0-9]+)px.*","\\1",prior))
     family<-if("font_family"%in%provided)if(is.null(values$font_family))"sans-serif" else values$font_family else sub("^.*?[0-9]+px *","",prior)
     p$itemPayload$font<-paste0("600 ",size,"px ",family)
    }
    if(length(patch$series)<length(ss))length(patch$series)<-length(ss)
    patch$series[[i]]<-p
   }
  }
  for(n in provided) {
    v<-values[[n]]
    if(n=="title")patch$title<-list(text=if(is.null(v)||identical(v,FALSE))"" else v)
    if(n=="background")patch$backgroundColor<-if(is.null(v))vi_null() else v
    if(n=="palette")patch$color<-unname(v)
    if(n=="font_size")patch$textStyle$fontSize<-if(is.null(v))vi_null() else v
    if(n=="font_family"){.vi_hl_text(v,"font_family");patch$textStyle$fontFamily<-if(is.null(v))vi_null() else v}
    if(n=="foreground") {
      paint<-if(is.null(v))vi_null() else v
      patch$textStyle$color<-paint;patch$title$textStyle$color<-paint
      patch$legend$textStyle$color<-paint;patch$tooltip$textStyle$color<-paint
    }
    if(n=="legend") {
      .vi_parameter_choice(v,c("auto","top","bottom","left","right","none"),"legend")
      patch$legend<-.vi_object_merge(if(is.null(patch$legend))list() else patch$legend,list(show=v!="none"))
      if(v%in%c("top","bottom"))patch$legend<-.vi_object_merge(patch$legend,list(left="center",top=if(v=="top")48 else vi_clear(),bottom=if(v=="bottom")12 else vi_clear(),orient="horizontal"))
      if(v%in%c("left","right")){patch$legend$orient<-"vertical";patch$legend$top<-"middle";patch$legend[[v]]<-12}
    }
    if(n=="padding"&&!is.null(v))patch$grid<-.vi_display_grid(v,identical(values$legend,"bottom"))
    if(n=="tooltip_digits"){if(is.null(v))patch$tooltip$valueFormatter<-vi_clear() else {.vi_parameter_number(v,"tooltip_digits",0,20,integer=TRUE);patch$tooltip$valueFormatter<-.vi_js(sprintf("function(v){return typeof v==='number'?v.toLocaleString(undefined,{maximumFractionDigits:%d}):v;}",v))}}
    if(n=="zoom") {
      .vi_parameter_flag(v,"zoom",TRUE)
      if(isTRUE(v)&&is.null(option$xAxis))stop("VI_CUSTOMIZE: zoom needs Cartesian 2D axes",call.=FALSE)
      patch$dataZoom<-if(isTRUE(v))vi_zoom_options()$dataZoom else vi_clear()
    }
    if(n=="labels") {
      label<-if(inherits(v,"vi_labels")) .vi_config_labels(v) else list(show=isTRUE(v))
      patch$series<-lapply(seq_along(.vi_config_components(option$series)),function(i).vi_object_merge(if(length(patch$series)>=i)patch$series[[i]] else list(),list(label=label)))
    }
    if(n=="description")patch<-.vi_object_merge(patch,.vi_description_option(v))
    if(n=="tooltip_formatter")patch$tooltip$formatter<-if(is.null(v))vi_null() else vi_as_handler(v)
  }
  axis_intent<-list()
  for(key in intersect(c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D","parallelAxis"),names(option))) {
    dimension<-substr(key,1,1)
    changes<-list()
    if(paste0(dimension,"_label")%in%provided)changes$name<-values[[paste0(dimension,"_label")]]
    if(dimension=="x"&&"x_rotate"%in%provided)changes$axisLabel$rotate<-values$x_rotate
    for(bound in c("min","max"))if(paste0(dimension,"_",bound)%in%provided)changes[bound]<-list(values[[paste0(dimension,"_",bound)]])
    if("font_size"%in%provided){changes$axisLabel$fontSize<-if(is.null(values$font_size))vi_null() else values$font_size;changes$nameTextStyle$fontSize<-if(is.null(values$font_size))vi_null() else values$font_size}
    if("font_family"%in%provided){changes$axisLabel$fontFamily<-if(is.null(values$font_family))vi_null() else values$font_family;changes$nameTextStyle$fontFamily<-if(is.null(values$font_family))vi_null() else values$font_family}
    if("foreground"%in%provided){changes$axisLabel$color<-if(is.null(values$foreground))vi_null() else values$foreground;changes$nameTextStyle$color<-if(is.null(values$foreground))vi_null() else values$foreground}
    if(length(changes)||(dimension=="y"&&"secondary_label"%in%provided)) {
     if(grepl("Axis3D$",key))axis_intent[[key]]<-lapply(.vi_config_components(option[[key]]),function(a)changes)
     patch[[key]]<-component(key,function(a,i){p<-changes;if(dimension=="y"&&i==2L&&"secondary_label"%in%provided)p$name<-values$secondary_label;p})
    }
  }
  patch<-.vi_presentation_merge(patch,.vi_presentation_patch(option,values,provided))
  if("native"%in%provided)patch<-.vi_presentation_merge(patch,values$native)
  chart$option<-.vi_native_resolve(option,user=patch)
  chart$option<-.vi_parallel_media_overrides(chart$option,.vi_object_merge(chart$presentation_native,if("native"%in%provided)values$native else list()))
  if(!is.null(chart$scene)) {
   if(is.null(chart$scene$native_data_override))chart$scene$native_data_override<-any(c("series","dataset")%in%names(chart$scene$native))
   if("native"%in%provided&&any(c("series","dataset")%in%names(values$native)))chart$scene$native_data_override<-TRUE
   chart$scene$native<-.vi_presentation_merge(chart$scene$native,patch)
  }
  intent<-patch;small<-.vi_presentation_patch(option,values,provided,complete=FALSE)
  for(key in intersect(c("xAxis3D","yAxis3D","zAxis3D"),names(intent))) {
   a<-axis_intent[[key]];b<-small[[key]];count<-max(length(a),length(b))
   intent[[key]]<-if(count)lapply(seq_len(count),function(i).vi_object_merge(if(length(a)>=i)a[[i]] else list(),if(length(b)>=i)b[[i]] else list())) else NULL
  }
  if("native"%in%provided)intent<-.vi_object_merge(intent,values$native)
  chart$presentation_native<-.vi_presentation_merge(if(is.null(chart$presentation_native))list() else chart$presentation_native,intent)
  if("native"%in%provided&&any(c("series","dataset")%in%names(values$native)))chart$metadata<-NULL
  # These patches change presentation only; original scientific witnesses remain.
  chart
}

#' Print a supplied process scene through the common widget lifecycle
#' @param x A vi_process_scene.
#' @param ... Passed to htmlwidgets print.
#' @return x invisibly after printing.
#' @export
print.vi_process_scene <- function(x,...) {
  print(vi_widget(x),...)
  invisible(x)
}
