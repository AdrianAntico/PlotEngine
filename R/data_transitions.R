# Compact correspondence of supplied states, never an estimated transition.
.vi_transition_rows <- function(x,from,to) {
  a <- x$entity_index[from]; b <- x$entity_index[to]
  ids <- c(a,b[!b %in% a])
  data.table::data.table(entity_index=ids,
    from_row=as.integer(from[match(ids,a)]),
    to_row=as.integer(to[match(ids,b)]))
}
.vi_transition_index <- function(x,index) {
  if(!is.numeric(index)||length(index)!=1L||is.na(index)||!is.finite(index)||
     index!=floor(index)||index<1||index>length(x$rows))
    .vi_data_stop("INVALID_FRAME_INDEX","index","requires a one-based frame position")
  as.integer(index)
}
vi_frame_transition <- function(x,from,to) {
  if(!inherits(x,"vi_supplied_frames")||!identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_FRAMES","x","requires vi_supplied_frames 0.1.0")
  from <- .vi_transition_index(x,from);to <- .vi_transition_index(x,to)
  list(from=from,to=to,from_key=data.table::copy(x$frame_keys[from]),
    to_key=data.table::copy(x$frame_keys[to]),
    entities=.vi_transition_rows(x,x$rows[[from]],x$rows[[to]]),
    state_kind=x$state_kind,order="source_then_arrivals")
}
vi_relationship_transition <- function(x,from,to) {
  if(!inherits(x,"vi_relationship_frames")||!identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_RELATIONSHIP_FRAMES","x","requires vi_relationship_frames 0.1.0")
  n <- vi_frame_transition(x$nodes,from,to)
  membership <- x$process$node_group_index
  if(!is.null(membership)) for(side in c("from","to"))
    data.table::set(n$entities,j=paste0(side,"_group_index"),
      value=membership[n$entities[[paste0(side,"_row")]]])
  rows <- function(i) {j <- x$link_frame[i];if(is.na(j))integer() else x$links$rows[[j]]}
  e <- .vi_transition_rows(x$links,rows(n$from),rows(n$to))
  # Endpoints use the node identity space, not frame-local drawing positions.
  for(side in c("from","to")) {
    r <- e[[paste0(side,"_row")]]
    data.table::set(e,j=paste0(side,"_source_entity_index"),
      value=x$nodes$entity_index[x$source_rows[r]])
    data.table::set(e,j=paste0(side,"_target_entity_index"),
      value=x$nodes$entity_index[x$target_rows[r]])
  }
  list(nodes=n,relationships=e,relationship_state_kind=x$links$state_kind)
}
