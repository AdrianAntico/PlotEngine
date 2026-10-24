# Annotations on supplied relationship frames, not a second graph representation.
vi_process_structure <- function(x,node_type=NULL,node_label=NULL,relationship_type=NULL,
                                 group=NULL,groups=NULL,group_id="id",parent="parent",metadata=list()) {
  if(!inherits(x,"vi_relationship_frames")||!identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_RELATIONSHIP_FRAMES","x","requires supplied relationship frames")
  if(!is.null(x$process)) .vi_data_stop("METADATA_COLLISION","process","process annotations already exist")
  if(!is.list(metadata)||is.data.frame(metadata)||
     (length(metadata)&&(is.null(names(metadata))||anyNA(names(metadata))||any(!nzchar(names(metadata)))||anyDuplicated(names(metadata)))))
    .vi_data_stop("INVALID_METADATA","metadata","requires a uniquely named metadata list")
  nd <- x$nodes$prepared$data;ld <- x$links$prepared$data
  ref <- function(d,column,table) {
    if(is.null(column))return(NULL)
    .vi_columns(d,column)
    if(length(column)!=1L) .vi_data_stop("PROCESS_MAPPING",table,"choose one semantic column")
    vi_ref(column,table)
  }
  p <- list(node_type=ref(nd,node_type,"nodes"),node_label=ref(nd,node_label,"nodes"),
    relationship_type=ref(ld,relationship_type,"links"),membership=ref(nd,group,"nodes"),
    metadata=metadata)
  if(is.null(groups)) {
    if(!is.null(group)) .vi_data_stop("MISSING_GROUPS","groups","membership requires a group registry")
  } else {
    gd <- vi_data_snapshot(groups)$data
    p$group_id <- ref(gd,group_id,"groups")
    if(is.null(p$group_id)) .vi_data_stop("PROCESS_MAPPING","group_id","choose a group identity column")
    ids <- gd[[group_id]]
    if(anyNA(ids)||anyDuplicated(ids)) .vi_data_stop("GROUP_IDENTITY","group_id","group identities must be unique and nonmissing")
    p$parent <- ref(gd,parent,"groups")
    if(is.null(parent))pi <- rep(NA_integer_,nrow(gd)) else {
      v <- gd[[parent]]
      if(!identical(typeof(v),typeof(ids))||!identical(class(v),class(ids)))
        .vi_data_stop("GROUP_KEY_TYPE","parent","parent and group identities must have matching storage/classes")
      pi <- match(v,ids)
      if(any(!is.na(v)&is.na(pi))) .vi_data_stop("UNKNOWN_GROUP_PARENT","parent","parent identity not in group registry")
      .vi_hierarchy_cycles(ids,v)
    }
    membership <- rep(NA_integer_,nrow(nd))
    if(!is.null(group)) {
      v <- nd[[group]]
      if(!identical(typeof(v),typeof(ids))||!identical(class(v),class(ids)))
        .vi_data_stop("GROUP_KEY_TYPE","group","membership and group identities must have matching storage/classes")
      membership <- match(v,ids)
      if(any(!is.na(v)&is.na(membership))) .vi_data_stop("UNKNOWN_GROUP","group","membership identity not in group registry")
    }
    p$groups <- gd;p$parent_index <- as.integer(pi-1L)
    p$node_group_index <- as.integer(membership-1L)
  }
  # Snapshot the graph once. The new group table is already owned.
  out <- data.table::copy(x);p$metadata <- data.table::copy(metadata)
  out$process <- p;out
}

.vi_process_frame <- function(x,rows) {
  p <- x$process;membership <- p$node_group_index
  p$node_group_index <- NULL
  p <- data.table::copy(p)
  if(!is.null(membership))p$node_group_index <- membership[rows]
  p
}
