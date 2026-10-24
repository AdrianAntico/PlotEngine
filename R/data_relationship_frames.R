# Supplied topology only. No edge inference, weighting, transition or layout math.
vi_prepare_relationship_frames <- function(nodes,links,source,target) {
  for(x in list(nodes,links)) if(!inherits(x,"vi_supplied_frames")||
    !identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_FRAMES","nodes/links","requires supplied frame containers")
  if(!identical(nodes$frame,links$frame)||!identical(nodes$scenario,links$scenario))
    .vi_data_stop("FRAME_MAPPING","nodes/links","frame and scenario column mappings must agree")
  nd <- nodes$prepared$data;ld <- links$prepared$data
  .vi_columns(ld,source);.vi_columns(ld,target)
  fc <- c(nodes$scenario,nodes$frame)
  if(length(source)!=length(nodes$keys)||length(target)!=length(nodes$keys)||
     length(intersect(c(source,target),fc)))
    .vi_data_stop("ENDPOINT_MAPPING","source/target","endpoint tuples must match node key arity and exclude frame columns")
  compatible <- function(a,b,field) {
    if(!identical(typeof(a),typeof(b))||!identical(class(a),class(b)))
      .vi_data_stop("ENDPOINT_TYPE",field,"mapped identities must have matching storage and classes")
  }
  for(k in fc)compatible(nd[[k]],ld[[k]],k)
  for(i in seq_along(nodes$keys)) {
    compatible(nd[[nodes$keys[i]]],ld[[source[i]]],source[i])
    compatible(nd[[nodes$keys[i]]],ld[[target[i]]],target[i])
  }
  link_frame_node <- nodes$frame_keys[links$frame_keys,on=fc,which=TRUE]
  if(anyNA(link_frame_node))
    .vi_data_stop("UNKNOWN_RELATIONSHIP_FRAME","links","each supplied relationship frame must have supplied nodes")
  endpoint <- function(columns) {
    rows <- nd[ld,on=stats::setNames(c(fc,columns),c(fc,nodes$keys)),which=TRUE]
    if(anyNA(rows)) .vi_data_stop("UNKNOWN_ENDPOINT","links","endpoints must exist among nodes in the same supplied frame")
    rows
  }
  src <- endpoint(source);dst <- endpoint(target)
  structure(list(schema_version="0.1.0",nodes=data.table::copy(nodes),
    links=data.table::copy(links),source=source,target=target,
    link_frame=match(seq_len(nrow(nodes$frame_keys)),link_frame_node),
    source_rows=src,target_rows=dst),class=c("vi_relationship_frames","list"))
}

vi_relationship_frame <- function(x,index) {
  if(!inherits(x,"vi_relationship_frames")||!identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_RELATIONSHIP_FRAMES","x","requires vi_relationship_frames 0.1.0")
  n <- vi_frame_data(x$nodes,index)
  li <- x$link_frame[index]
  if(is.na(li)) {
    l <- structure(list(schema_version="0.1.0",data=x$links$prepared$data[0],
      metadata=data.table::copy(x$links$prepared$metadata),tables=NULL),class=c("vi_prepared_data","list"))
    rows <- integer()
  } else {l <- vi_frame_data(x$links,li);rows <- x$links$rows[[li]]}
  nr <- x$nodes$rows[[index]]
  out <- structure(list(nodes=n,links=l,frame_key=data.table::copy(n$metadata$frame$key),
    mapping=list(source=lapply(x$source,vi_ref),target=lapply(x$target,vi_ref),
      node_keys=lapply(x$nodes$keys,vi_ref),
      source_index=as.integer(match(x$source_rows[rows],nr)-1L),
      target_index=as.integer(match(x$target_rows[rows],nr)-1L),
      source_entity_index=x$nodes$entity_index[x$source_rows[rows]],
      target_entity_index=x$nodes$entity_index[x$target_rows[rows]],
      relationship_entity_index=x$links$entity_index[rows])),
    class=c("vi_relationship_frame","list"))
  if(!is.null(x$process))out$process <- .vi_process_frame(x,nr)
  out
}
