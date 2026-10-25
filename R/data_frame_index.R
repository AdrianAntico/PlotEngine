# Resolve supplied state identity using only the compact frame registry.
vi_frame_index <- function(x,frame_key) {
  if(inherits(x,"vi_relationship_frames"))x <- x$nodes
  if(!inherits(x,"vi_supplied_frames")||!identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_FRAMES","x","requires supplied frames or relationship frames")
  columns <- c(x$scenario,x$frame)
  .vi_table_check(frame_key);.vi_columns(frame_key,columns)
  query <- if(data.table::is.data.table(frame_key))frame_key[,columns,with=FALSE] else
    data.table::as.data.table(frame_key[columns])
  for(k in columns) if(!identical(typeof(query[[k]]),typeof(x$frame_keys[[k]]))||
                       !identical(class(query[[k]]),class(x$frame_keys[[k]])))
    .vi_data_stop("FRAME_KEY_TYPE",k,"query and supplied frame keys must have matching storage and classes")
  index <- x$frame_keys[query,on=columns,which=TRUE]
  if(anyNA(index))
    .vi_data_stop("UNKNOWN_FRAME_KEY","frame_key","every queried tuple must identify a supplied frame")
  as.integer(index)
}
