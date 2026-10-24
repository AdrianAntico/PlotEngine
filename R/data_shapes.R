.vi_shape_metadata <- function(metadata,field,value) {
  if(!is.list(metadata)||is.data.frame(metadata)) .vi_data_stop("INVALID_METADATA","metadata","requires a named list")
  if(!is.null(metadata[[field]])&&!identical(metadata[[field]],value)) .vi_data_stop("SHAPE_MISMATCH",paste0("metadata$",field),"existing owner metadata cannot be overwritten")
  metadata[[field]] <- value;metadata
}
.vi_shape_numeric <- function(d,columns,nonnegative=FALSE) {
  .vi_columns(d,columns)
  for(n in columns)if(!.vi_plain_numeric(d[[n]])||any(!is.finite(d[[n]]))||(nonnegative&&any(d[[n]]<0))) .vi_data_stop("SHAPE_VALUE",n,"requires finite numeric values in the declared domain")
}
.vi_distribution_check <- function(d,kind) {
  if(!.vi_scalar_text(kind)||!kind%in%c("histogram","density","qq","box","correlation","violin")) .vi_data_stop("INVALID_SHAPE","kind","unknown supplied-result shape")
  if(kind=="histogram") {
    .vi_shape_numeric(d,c("lower","upper","count"));.vi_columns(d,"closure")
    if(any(d$lower>=d$upper)||any(d$count<0)||!is.character(d$closure)||anyNA(d$closure)||any(!d$closure%in%c("[]","[)","(]","()"))) .vi_data_stop("INVALID_BINS","data","invalid supplied histogram bounds/counts/closures")
  }
  if(kind%in%c("density","violin")){.vi_shape_numeric(d,c("x","y"));if(any(d$y<0)) .vi_data_stop("SHAPE_VALUE","y","density coordinates cannot be negative")}
  if(kind=="qq"){.vi_shape_numeric(d,c("position","theoretical","observed"));if(any(d$position<0|d$position>1)) .vi_data_stop("SHAPE_VALUE","position","positions must lie in [0,1]")}
  if(kind=="box") {
    cols <- c("lower_whisker","q1","median","q3","upper_whisker");.vi_shape_numeric(d,cols)
    for(i in 1:4)if(any(d[[cols[i]]]>d[[cols[i+1L]]])) .vi_data_stop("INVALID_BOX","data","supplied summary must be ordered")
  }
  if(kind=="correlation") {
    .vi_columns(d,c("row","column","value"));.vi_shape_numeric(d,"value")
    if(!is.character(d$row)||!is.character(d$column)||anyNA(d$row)||anyNA(d$column)||any(!nzchar(d$row))||any(!nzchar(d$column))||anyDuplicated(d[,c("row","column"),with=FALSE])||!setequal(d$row,d$column)||nrow(d)!=length(unique(d$row))^2||any(abs(d$value)>1)) .vi_data_stop("INVALID_MATRIX","data","requires unique complete square variable identities and correlations in [-1,1]")
  }
  invisible(d)
}
vi_prepare_distribution <- function(data,kind,metadata=list(),tables=NULL) {
  d <- .vi_raw_read(data);.vi_distribution_check(d,kind)
  if(!is.list(metadata)||is.data.frame(metadata)) .vi_data_stop("INVALID_METADATA","metadata","requires a list")
  if(!is.null(metadata$shape)&&!identical(metadata$shape,kind)) .vi_data_stop("SHAPE_MISMATCH","metadata$shape","supplied meaning differs")
  metadata$shape <- kind;vi_prepare_data(d,metadata,tables)
}
.vi_node_ids <- function(nodes) {
  .vi_columns(nodes,"id")
  if(!is.character(nodes$id)||anyNA(nodes$id)||any(!nzchar(nodes$id))||anyDuplicated(nodes$id)) .vi_data_stop("INVALID_NODE_ID","id","requires unique nonmissing character identifiers")
}
vi_prepare_network <- function(nodes,links,metadata=list()) {
  n <- .vi_raw_read(nodes);l <- .vi_raw_read(links);.vi_node_ids(n);.vi_columns(l,c("source","target"))
  for(col in c("source","target"))if(!is.character(l[[col]])||anyNA(l[[col]])||any(!l[[col]]%in%n$id)) .vi_data_stop("DANGLING_ID",col,"link endpoint is not a node id")
  metadata <- .vi_shape_metadata(metadata,"shape","network");vi_prepare_data(n,metadata,list(links=l))
}
.vi_hierarchy_cycles <- function(ids,parents) {
  # Match parent identities once, then visit each node at most twice. State 1
  # belongs to the current path; completed paths are marked 2 before continuing.
  parent <- match(parents,ids);state <- integer(length(ids));path <- integer(length(ids))
  for(start in seq_along(ids)) {
    if(state[start]!=0L)next
    at <- start;size <- 0L
    while(!is.na(at)&&state[at]==0L) {
      state[at] <- 1L;size <- size+1L;path[size] <- at;at <- parent[at]
    }
    if(!is.na(at)&&state[at]==1L) .vi_data_stop("CYCLE","parent","hierarchy contains a cycle")
    state[path[seq_len(size)]] <- 2L
  }
  invisible(NULL)
}
vi_prepare_hierarchy <- function(nodes,roots,additive,metadata=list()) {
  d <- .vi_raw_read(nodes);.vi_node_ids(d);.vi_columns(d,c("parent","value"));.vi_shape_numeric(d,"value")
  if(!is.character(d$parent)||any(!is.na(d$parent)&!d$parent%in%d$id)) .vi_data_stop("DANGLING_ID","parent","unknown parent id")
  .vi_hierarchy_cycles(d$id,d$parent)
  if(!is.character(roots)||anyNA(roots)||anyDuplicated(roots)||!setequal(roots,d$id[is.na(d$parent)])) .vi_data_stop("INVALID_ROOTS","roots","explicit roots must equal parentless nodes")
  if(!is.logical(additive)||length(additive)!=1L||is.na(additive)) .vi_data_stop("INVALID_ADDITIVITY","additive","declare additive TRUE or FALSE")
  metadata <- .vi_shape_metadata(metadata,"shape","hierarchy");metadata <- .vi_shape_metadata(metadata,"hierarchy",list(roots=roots,additive=additive,parent_values="supplied",sibling_order="input"))
  vi_prepare_data(d,metadata)
}
vi_prepare_pareto <- function(data,score,top_n,denominator,metadata=list()) {
  d <- .vi_raw_read(data);.vi_columns(d,score)
  if(length(score)!=1L) .vi_data_stop("ROLE_TYPE","score","select one score column")
  .vi_shape_numeric(d,score)
  if(!identical(denominator,"absolute")) .vi_data_stop("INVALID_DENOMINATOR","denominator","explicit absolute-contribution denominator required")
  if(!.vi_plain_numeric(top_n)||length(top_n)!=1L||!is.finite(top_n)||top_n<1||top_n!=floor(top_n)) .vi_data_stop("INVALID_TOP_N","top_n","requires a positive integer")
  if(any(c("share","cumulative")%in%names(d))) .vi_data_stop("NAME_COLLISION","data","share/cumulative already exist")
  denom <- sum(abs(d[[score]]));if(!is.finite(denom)||denom<=0) .vi_data_stop("INVALID_DENOMINATOR","score","full absolute mass must be finite and positive")
  order_index <- order(-abs(d[[score]]),method="radix");shares <- abs(d[[score]][order_index])/denom
  take <- seq_len(min(nrow(d),top_n));omitted <- sum(shares[-take]);source_rows <- nrow(d)
  # Only retained rows need materialized columns; calculate on the same full
  # sorted score vector so denominator, cumulative order and omitted mass agree.
  d <- d[order_index[take]]
  data.table::set(d,j="share",value=shares[take]);data.table::set(d,j="cumulative",value=cumsum(shares)[take])
  metadata <- .vi_shape_metadata(metadata,"shape","pareto")
  metadata <- .vi_shape_metadata(metadata,"pareto",list(score=vi_ref(score),denominator=denom,method="absolute",before_top_n=TRUE,omitted_share=omitted,source_rows=source_rows));vi_prepare_data(d,metadata)
}

# Revalidation is essential because a returned data.table is mutable.
.vi_shape_revalidate <- function(x) {
  shape <- x$metadata$shape;d <- x$data
  if(is.null(shape))return(invisible(x))
  if(!.vi_scalar_text(shape)) .vi_data_stop("INVALID_SHAPE","metadata$shape","requires one shape identity")
  if(shape%in%c("histogram","density","qq","box","correlation","violin")) .vi_distribution_check(d,shape)
  else if(shape=="network") {
    .vi_node_ids(d);l <- x$tables$links
    if(is.null(l)) .vi_data_stop("MISSING_TABLE","links","network links table missing")
    .vi_columns(l,c("source","target"))
    for(n in c("source","target"))if(!is.character(l[[n]])||anyNA(l[[n]])||any(!l[[n]]%in%d$id)) .vi_data_stop("DANGLING_ID",n,"link endpoint is not a node id")
  } else if(shape=="hierarchy") {
    .vi_node_ids(d);.vi_columns(d,c("parent","value"));.vi_shape_numeric(d,"value")
    if(!is.character(d$parent)||any(!is.na(d$parent)&!d$parent%in%d$id)) .vi_data_stop("DANGLING_ID","parent","unknown parent")
    .vi_hierarchy_cycles(d$id,d$parent)
    h <- x$metadata$hierarchy
    if(!is.list(h)||!is.character(h$roots)||anyNA(h$roots)||anyDuplicated(h$roots)||!setequal(h$roots,d$id[is.na(d$parent)])) .vi_data_stop("INVALID_ROOTS","roots","root metadata does not match nodes")
    if(!is.logical(h$additive)||length(h$additive)!=1L||is.na(h$additive)||!identical(h$parent_values,"supplied")) .vi_data_stop("INVALID_ADDITIVITY","hierarchy","explicit supplied parent-value semantics required")
  } else if(shape=="pareto") {
    p <- x$metadata$pareto
    bad <- function() .vi_data_stop("INVALID_PARETO","metadata$pareto","derived shares, order, and full-denominator metadata must remain consistent")
    if(!is.list(p)||!identical(p$method,"absolute")||!identical(p$before_top_n,TRUE))bad()
    .vi_ref_check(p$score,list(data=d),"pareto$score")
    for(n in c("denominator","omitted_share","source_rows"))if(!.vi_plain_numeric(p[[n]])||length(p[[n]])!=1L||!is.finite(p[[n]]))bad()
    if(p$denominator<=0||p$omitted_share<0||p$omitted_share>1||p$source_rows<nrow(d)||p$source_rows!=floor(p$source_rows)||!nrow(d))bad()
    .vi_shape_numeric(d,c(p$score$column,"share","cumulative"))
    values <- abs(d[[p$score$column]]); shares <- values/p$denominator
    if(any(diff(values)>0)||!identical(d$share,shares)||!identical(d$cumulative,cumsum(shares))||abs(sum(shares)+p$omitted_share-1)>64*.Machine$double.eps|| (p$source_rows==nrow(d)&&p$omitted_share!=0))bad()
  } else .vi_data_stop("INVALID_SHAPE","metadata$shape","unknown shape")
  invisible(x)
}
