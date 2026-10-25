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
vi_process_scene <- function(data,index=1L,x=NULL,y=NULL,label=NULL,width=NULL,height=NULL,
 title=NULL,node_fill=NULL,edge_color=NULL,label_color=NULL,background=NULL,
 x_range=NULL,y_range=NULL,transition=TRUE,annotations=NULL,native=list(),controls=NULL,
 layout=NULL,route="orthogonal",arrow=TRUE,edge_label=NULL,selection=c("multiple","single","none")) {
  selection<-match.arg(selection)
  args<-as.list(environment());args$data<-NULL;args$index<-NULL
  .vi_process_scene_build(data,index,args)
}

.vi_process_scene_build <- function(data,index,args) {
  empty_input<-is.data.frame(data)&&!nrow(data)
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
  style<-args[c("node_fill","edge_color","label_color","background","route","arrow")]
  style<-Filter(Negate(is.null),style);if(!length(style))style<-NULL
  chart<-vi_scene(nodes,edges,groups,args$annotations,args$x_range,args$y_range,
    style,args$title,args$transition,layout=args$layout,selection=if(is.null(args$selection))"multiple" else args$selection)
  if(length(args$native))chart$option<-vi_resolve_config(user=args$native,defaults=chart$option,allow_unknown=TRUE)$option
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
  if(empty_input||any(c("series","dataset")%in%names(args$native)))chart$metadata<-NULL
  node_keys<-.vi_entity_keys(n$data,vapply(n$metadata$frame$keys,`[[`,"","column"),"node")
  link_keys<-if(is.null(links)||!nrow(links$data))character() else .vi_entity_keys(links$data,vapply(links$metadata$frame$keys,`[[`,"","column"),"relationship")
  group_keys<-if(is.null(p$groups))character() else .vi_entity_keys(p$groups,p$group_id$column,"group")
  if(!any(c("series","dataset")%in%names(args$native)))for(i in seq_along(chart$option$series)) {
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
  class(chart)<-c("vi_process_scene",class(chart));chart
}

.vi_native_customize <- function(chart,values,provided) {
  supported<-c("title","background","foreground","font_size","palette","x_label","y_label",
    "x_rotate","x_min","x_max","y_min","y_max","tooltip_formatter","native","description")
  if(length(setdiff(provided,supported)))stop("VI_CUSTOMIZE: unsupported native chart shortcut; use native options",call.=FALSE)
  patch<-list()
  for(n in provided) {
    v<-values[[n]]
    if(n=="title")patch$title<-list(text=if(is.null(v))"" else v)
    if(n=="background")patch$backgroundColor<-v
    if(n=="palette")patch$color<-as.list(v)
    if(n=="font_size")patch$textStyle$fontSize<-v
    if(n=="foreground")patch$textStyle$color<-v
    if(n=="x_label")patch$xAxis$name<-v
    if(n=="y_label")patch$yAxis$name<-v
    if(n=="x_rotate")patch$xAxis$axisLabel$rotate<-v
    if(n%in%c("x_min","x_max","y_min","y_max"))patch[[if(substr(n,1,1)=="x")"xAxis" else "yAxis"]][[substring(n,3)]]<-v
    if(n=="description")patch<-.vi_object_merge(patch,.vi_description_option(v))
    if(n=="tooltip_formatter")patch$tooltip<-list(formatter=if(is.null(v))vi_null() else vi_as_handler(v))
  }
  if("native"%in%provided)patch<-.vi_object_merge(patch,values$native)
  chart$option<-vi_resolve_config(user=patch,defaults=chart$option,allow_unknown=TRUE)$option
  # Retain only explicit presentation overrides across a later frame selection.
  if(!is.null(chart$scene))chart$scene$native<-.vi_object_merge(chart$scene$native,patch)
  if(any(c("series","dataset")%in%names(patch)))chart$metadata<-NULL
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
