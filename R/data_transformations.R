.vi_transform_target <- function(x) {
  if(inherits(x,"vi_prepared_data")){vi_validate_data(x);return(data.table::copy(x))}
  .vi_raw_copy(x)
}
vi_select_columns <- function(x,columns) {
  prepared <- inherits(x,"vi_prepared_data")
  if(prepared){vi_validate_data(x);d <- x$data} else {.vi_table_check(x);d <- x}
  .vi_columns(d,columns)
  d <- if(data.table::is.data.table(d))d[,columns,with=FALSE] else data.table::as.data.table(d[columns])
  if(!prepared)return(d)
  # Projection materializes only selected columns. Copy the rest of the envelope
  # separately so mutable secondary tables and metadata remain isolated.
  y <- x;y["data"] <- list(NULL);y <- data.table::copy(y)
  y$data <- d;y$metadata$transformations <- c(y$metadata$transformations,list(list(operation="select",columns=columns)))
  vi_validate_data(y);y
}
vi_order_rows <- function(x,columns,decreasing=FALSE,na.last=TRUE) {
  y <- .vi_transform_target(x);prepared <- inherits(y,"vi_prepared_data");d <- if(prepared)y$data else y;.vi_columns(d,columns)
  if(!is.logical(decreasing)||anyNA(decreasing)||!length(decreasing)||!length(decreasing)%in%c(1L,length(columns))) .vi_data_stop("INVALID_ORDER","decreasing","requires one flag or one per column")
  if(!is.logical(na.last)||length(na.last)!=1L||is.na(na.last)) .vi_data_stop("INVALID_ORDER","na.last","requires TRUE or FALSE")
  data.table::setorderv(d,columns,order=ifelse(rep(decreasing,length.out=length(columns)),-1L,1L),na.last=na.last)
  if(!prepared)return(d)
  y$data <- d;y$metadata$transformations <- c(y$metadata$transformations,list(list(operation="order",columns=columns,decreasing=decreasing,na.last=na.last)))
  vi_validate_data(y);y
}
vi_pivot_longer <- function(data,id,measure,names_to="measure",values_to="value",units=NULL) {
  d <- .vi_raw_read(data);.vi_columns(d,id,empty=TRUE);.vi_columns(d,measure)
  if(length(intersect(id,measure))||!.vi_scalar_text(names_to)||!.vi_scalar_text(values_to)||names_to==values_to||any(c(names_to,values_to)%in%id)) .vi_data_stop("NAME_COLLISION","reshape","id/measure/output names overlap")
  template <- d[[measure[1L]]]
  for(n in measure)if(!identical(typeof(d[[n]]),typeof(template))||!identical(attributes(d[[n]]),attributes(template))) .vi_data_stop("INCOMPATIBLE_TYPE",n,"measure column types and attributes must agree")
  if(is.list(template)||!is.null(dim(template))) .vi_data_stop("INCOMPATIBLE_TYPE","measure","list/matrix measures are unsupported")
  if(!is.null(units)&&(!is.character(units)||is.null(names(units))||anyDuplicated(names(units))||!all(measure%in%names(units))||anyNA(units[measure])||length(unique(units[measure]))!=1L)) .vi_data_stop("UNIT_MISMATCH","units","measure columns need identical declared units")
  parts <- lapply(measure,function(n){z <- if(length(id))d[,id,with=FALSE] else data.table::as.data.table(structure(list(rep(n,nrow(d))),names=names_to))
    if(length(id))data.table::set(z,j=names_to,value=rep(n,nrow(d)));data.table::set(z,j=values_to,value=data.table::copy(d[[n]]));z})
  data.table::rbindlist(parts,use.names=TRUE)
}
vi_pivot_wider <- function(data,id,names_from="measure",values_from="value") {
  d <- .vi_raw_read(data);.vi_columns(d,id);.vi_columns(d,c(names_from,values_from))
  if(length(intersect(id,c(names_from,values_from)))) .vi_data_stop("NAME_COLLISION","id","id overlaps measure/value")
  measures <- d[[names_from]]
  if(!is.character(measures)||anyNA(measures)||any(!nzchar(measures))||any(measures%in%id)) .vi_data_stop("INVALID_MEASURE","names_from","requires nonmissing nonempty character names distinct from ids")
  if(anyDuplicated(d,by=c(id,names_from))) .vi_data_stop("DUPLICATE_CELL","data","wide cells must be unique; no automatic aggregation")
  if(is.list(d[[values_from]])||!is.null(dim(d[[values_from]]))) .vi_data_stop("INCOMPATIBLE_TYPE",values_from,"list/matrix values unsupported")
  id_data <- d[,id,with=FALSE]
  out <- unique(id_data);if(!nrow(d))return(out)
  idx <- out[id_data,on=id,which=TRUE]
  measure_names <- unique(measures)
  # Partition rows once; do not rescan every observation for every measure.
  rows <- split(seq_along(measures),factor(match(measures,measure_names),levels=seq_along(measure_names)))
  for(i in seq_along(measure_names)) {
    v <- d[[values_from]][rep(NA_integer_,nrow(out))];take <- rows[[i]];v[idx[take]] <- d[[values_from]][take];data.table::set(out,j=measure_names[i],value=v)
  }
  out
}
vi_group_summary <- function(data,by,measure=NULL,method,missing) {
  d <- .vi_raw_read(data);.vi_columns(d,by,empty=TRUE)
  if(!.vi_scalar_text(method)||!method%in%c("count","sum","mean")) .vi_data_stop("INVALID_METHOD","method","choose count, sum or mean explicitly")
  if(!.vi_scalar_text(missing)||!missing%in%c("reject","propagate","omit")) .vi_data_stop("INVALID_MISSING_POLICY","missing","choose reject, propagate or omit explicitly")
  if(method=="count") {
    if(!is.null(measure)||"count"%in%by) .vi_data_stop("NAME_COLLISION","count","row counts have no measure and count must not be a group name")
    return(d[,list(count=.N),by=by])
  }
  .vi_columns(d,measure)
  if(length(intersect(by,measure))) .vi_data_stop("NAME_COLLISION","measure","measure overlaps group")
  for(n in measure) {
    v <- d[[n]]
    if(!.vi_plain_numeric(v)) .vi_data_stop("ROLE_TYPE",n,"summary measures must be plain numeric")
    if(any(is.nan(v)|is.infinite(v))) .vi_data_stop("NONFINITE_VALUE",n,"summary input contains NaN/infinity")
    if(missing=="reject"&&anyNA(v)) .vi_data_stop("MISSING_VALUE",n,"missing measure values refused")
  }
  fun <- function(v) {
    if(anyNA(v)&&missing=="propagate")return(NA_real_)
    if(missing=="omit")v <- v[!is.na(v)]
    if(!length(v))return(NA_real_)
    answer <- if(method=="sum")sum(as.double(v)) else mean(as.double(v))
    if(!is.finite(answer)) .vi_data_stop("NONFINITE_RESULT","summary","result is not representable as a finite double")
    answer
  }
  d[,lapply(.SD,fun),by=by,.SDcols=measure]
}
