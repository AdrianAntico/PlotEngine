# Direct presentation adapter over Dots' supplied frames and Grok's renderer.
# No graph estimation, layout, analytical checks, or retained full-frame history.

#' Render supplied process frames without rebuilding their topology
#'
#' Geometry is supplied by the consumer. Identities, endpoints, scenario and
#' process annotations come directly from the supplied structure. Nested group
#' boxes enclose supplied descendant geometry; no graph layout is calculated.
#' @param data A vi_relationship_frames, selected vi_relationship_frame, or
#'   vi_supplied_frames containing positioned nodes.
#' @param index One-based frame selection (for frame containers).
#' @param x,y Supplied node position column names.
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
vi_process_scene <- function(data,index=1L,x="x",y="y",label=NULL,width=NULL,height=NULL,
 title=NULL,node_fill=NULL,edge_color=NULL,label_color=NULL,background=NULL,
 x_range=NULL,y_range=NULL,transition=TRUE,annotations=NULL,native=list(),controls=NULL) {
  args<-as.list(environment());args$data<-NULL;args$index<-NULL
  .vi_process_scene_build(data,index,args)
}

.vi_process_scene_build <- function(data,index,args) {
  selected_owned<-inherits(data,c("vi_relationship_frames","vi_supplied_frames"))
  if(inherits(data,"vi_relationship_frames"))data<-vi_relationship_frame(data,index)
  if(inherits(data,"vi_supplied_frames"))data<-vi_frame_data(data,index)
  if(inherits(data,"vi_relationship_frame")) {
    n<-data$nodes;links<-data$links;p<-data$process;mapping<-data$mapping
  } else if(inherits(data,"vi_prepared_data")&&!is.null(data$metadata$frame$entity_index)) {
    n<-data;links<-NULL;p<-NULL;mapping<-NULL
  } else stop("VI_PROCESS_SCENE: supply relationship frames, a selected relationship frame, or supplied node frames",call.=FALSE)
  column<-function(name,optional=FALSE) {
    if(is.null(name)&&optional)return(NULL)
    if(!is.character(name)||length(name)!=1L||is.na(name)||!name%in%names(n$data))
      stop("VI_PROCESS_SCENE: mapped node column is missing",call.=FALSE)
    n$data[[name]]
  }
  if(!nrow(n$data))stop("VI_PROCESS_SCENE: nodes must contain at least one node",call.=FALSE)
  ids<-paste0("node:",n$metadata$frame$entity_index)
  label<-args$label
  if(is.null(label)&&!is.null(p$node_label))label<-p$node_label$column
  if(is.null(label)&&length(n$metadata$frame$keys)==1L)label<-n$metadata$frame$keys[[1L]]$column
  nodes<-data.frame(id=ids,x=column(args$x),y=column(args$y),stringsAsFactors=FALSE)
  for(field in c("label","width","height")) {
    value<-column(if(field=="label")label else args[[field]],TRUE)
    if(!is.null(value))nodes[[field]]<-value
  }
  edges<-NULL
  if(!is.null(links))edges<-data.frame(id=if(length(mapping$relationship_entity_index))paste0("relationship:",mapping$relationship_entity_index) else character(),
    source=ids[mapping$source_index+1L],target=ids[mapping$target_index+1L],stringsAsFactors=FALSE)
  groups<-NULL
  if(!is.null(p$groups)) {
    membership<-p$node_group_index;parents<-p$parent_index
    nodes$group<-ifelse(is.na(membership),NA_character_,paste0("group:",membership))
    # Grok's optional record fields use absence rather than NA. Node records
    # below omit ungrouped membership. Empty registry groups stay in metadata.
    count<-nrow(p$groups);bounds<-matrix(NA_real_,nrow=count,ncol=4L)
    combine<-function(a,b)if(anyNA(a))b else c(min(a[1],b[1]),max(a[2],b[2]),min(a[3],b[3]),max(a[4],b[4]))
    # One pass over supplied membership, then leaf-to-root box propagation.
    # Inactive registries do not scan the node table once per group.
    members<-split(which(!is.na(membership)),membership[!is.na(membership)])
    for(key in names(members)) {
      idx<-members[[key]]
      w<-if(is.null(nodes$width))16 else nodes$width[idx]
      h<-if(is.null(nodes$height))10 else nodes$height[idx]
      bounds[as.integer(key)+1L,]<-c(min(nodes$x[idx]-w/2),max(nodes$x[idx]+w/2),
        min(nodes$y[idx]-h/2),max(nodes$y[idx]+h/2))
    }
    children<-tabulate(parents+1L,nbins=count)
    leaves<-which(children==0L);queue<-integer(count);tail<-length(leaves);queue[seq_along(leaves)]<-leaves;cursor<-1L
    while(cursor<=tail) {
      g<-queue[cursor];cursor<-cursor+1L
      if(!anyNA(bounds[g,]))bounds[g,]<-bounds[g,]+c(-4,4,-4,4)
      parent<-parents[g]
      if(!is.na(parent)) {
        parent<-parent+1L
        if(!anyNA(bounds[g,]))bounds[parent,]<-combine(bounds[parent,],bounds[g,])
        children[parent]<-children[parent]-1L
        if(children[parent]==0L){tail<-tail+1L;queue[tail]<-parent}
      }
    }
    rows<-list()
    for(g in which(!is.na(bounds[,1]))) {
      box<-bounds[g,]
      name<-if("label"%in%names(p$groups))as.character(p$groups$label[g]) else as.character(p$groups[[p$group_id$column]][g])
      rows[[length(rows)+1L]]<-list(id=paste0("group:",g-1L),label=name,
        x=(box[1]+box[2])/2,y=(box[3]+box[4])/2,width=box[2]-box[1],height=box[4]-box[3])
    }
    groups<-rows
    nodes<-lapply(seq_len(nrow(nodes)),function(i){r<-as.list(nodes[i,,drop=FALSE]);if(is.na(r$group))r$group<-NULL;r})
  }
  style<-args[c("node_fill","edge_color","label_color","background")]
  style<-Filter(Negate(is.null),style);if(!length(style))style<-NULL
  chart<-vi_scene(nodes,edges,groups,args$annotations,args$x_range,args$y_range,
    style,args$title,args$transition)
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
  if(any(c("series","dataset")%in%names(args$native)))chart$metadata<-NULL
  chart$scene<-args
  class(chart)<-c("vi_process_scene",class(chart));chart
}

.vi_native_customize <- function(chart,values,provided) {
  supported<-c("title","background","foreground","font_size","palette","x_label","y_label",
    "x_rotate","x_min","x_max","y_min","y_max","tooltip_formatter","native")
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
