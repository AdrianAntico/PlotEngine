# Dots-owned data admission. No rendering or scientific estimation.
.vi_data_stop <- function(code, field, reason) {
  stop(structure(list(message=paste0(field, ": ", reason),call=NULL,code=code,field=field,reason=reason),class=c("vi_data_error","error","condition")))
}
.vi_scalar_text <- function(x) is.character(x) && length(x)==1L && !is.na(x) && nzchar(x)
.vi_plain_numeric <- function(x) (is.double(x)||is.integer(x)) && is.null(attr(x,"class")) && is.null(dim(x))
.vi_table_check <- function(x,field="data") {
  if(!is.data.frame(x) || ncol(x)<1L || anyNA(names(x)) || any(!nzchar(names(x))) || anyDuplicated(names(x))) .vi_data_stop("INVALID_SCHEMA",field,"requires a table with unique nonempty column names")
  invisible(x)
}
.vi_raw_read <- function(x) {
  if(inherits(x,"vi_prepared_data")) .vi_data_stop("ANALYTICAL_TRANSFORM","data","transform raw inputs explicitly; do not strip or aggregate scientific metadata")
  .vi_table_check(x)
  if(data.table::is.data.table(x)) x else data.table::as.data.table(x)
}
# A data.frame conversion already creates an owned table. Existing data.tables
# need one deep copy before reference mutation or admission into an envelope.
.vi_owned_table <- function(x) {
  if(data.table::is.data.table(x)) data.table::copy(x) else data.table::as.data.table(x)
}
.vi_raw_copy <- function(x) {
  if(inherits(x,"vi_prepared_data")) .vi_data_stop("ANALYTICAL_TRANSFORM","data","transform raw inputs explicitly; do not strip or aggregate scientific metadata")
  .vi_table_check(x);.vi_owned_table(x)
}
.vi_columns <- function(x,cols,field="columns",empty=FALSE) {
  if(!is.character(cols)||anyNA(cols)||any(!nzchar(cols))||anyDuplicated(cols)||(!empty&&!length(cols))) .vi_data_stop("INVALID_COLUMNS",field,"requires distinct column names")
  if(any(!cols %in% names(x))) .vi_data_stop("MISSING_COLUMN",field,paste(setdiff(cols,names(x)),collapse=", "))
  invisible(cols)
}
vi_ref <- function(column,table="data") {
  if(!.vi_scalar_text(column)||!.vi_scalar_text(table)) .vi_data_stop("INVALID_REFERENCE","ref","requires scalar table and column names")
  list(table=table,column=column)
}
.vi_ref_check <- function(ref,tables,field) {
  if(!is.list(ref)||!identical(sort(names(ref)),c("column","table"))||!.vi_scalar_text(ref$table)||!.vi_scalar_text(ref$column)) .vi_data_stop("INVALID_REFERENCE",field,"use a table-qualified vi_ref")
  if(!ref$table %in% names(tables)) .vi_data_stop("MISSING_TABLE",field,ref$table)
  .vi_columns(tables[[ref$table]],ref$column,field)
  invisible(ref)
}
.vi_same_ref <- function(a,b) identical(a$table,b$table)&&identical(a$column,b$column)
vi_prepare_data <- function(data,metadata=list(),tables=NULL) {
  .vi_table_check(data)
  out <- structure(list(schema_version="0.1.0",data=.vi_owned_table(data),metadata=data.table::copy(metadata),tables=if(is.null(tables))NULL else lapply(tables,function(t){.vi_table_check(t);.vi_owned_table(t)})),class=c("vi_prepared_data","list"))
  vi_validate_data(out);out
}
vi_validate_data <- function(x) {
  if(!is.list(x)||!inherits(x,"vi_prepared_data")||!identical(x$schema_version,"0.1.0")) .vi_data_stop("INVALID_ENVELOPE","data","requires vi_prepared_data 0.1.0")
  .vi_table_check(x$data)
  if(!data.table::is.data.table(x$data)) .vi_data_stop("INVALID_SCHEMA","data","prepared data must remain a data.table")
  ts <- x$tables
  if(!is.null(ts) && (!is.list(ts)||is.data.frame(ts)||is.null(names(ts))||anyNA(names(ts))||any(!nzchar(names(ts)))||anyDuplicated(names(ts))||"data" %in% names(ts))) .vi_data_stop("INVALID_TABLES","tables","requires unique named secondary tables; data is reserved")
  all_tables <- c(list(data=x$data),ts)
  for(n in names(all_tables)){.vi_table_check(all_tables[[n]],n);if(!data.table::is.data.table(all_tables[[n]])) .vi_data_stop("INVALID_SCHEMA",n,"prepared tables must remain data.table")}
  m <- x$metadata
  if(!is.list(m)||is.data.frame(m)|| (length(m) && (is.null(names(m))||anyNA(names(m))||any(!nzchar(names(m)))||anyDuplicated(names(m))))) .vi_data_stop("INVALID_METADATA","metadata","requires a uniquely named list")
  if(!is.null(m$roles)) {
    if(!is.list(m$roles)||is.null(names(m$roles))||anyNA(names(m$roles))||any(!nzchar(names(m$roles)))||anyDuplicated(names(m$roles))) .vi_data_stop("INVALID_ROLES","roles","requires named roles")
    for(n in names(m$roles)) {
      refs <- m$roles[[n]];if(is.list(refs)&&all(c("table","column") %in% names(refs)))refs <- list(refs)
      if(!is.list(refs)||!length(refs)) .vi_data_stop("INVALID_REFERENCE",n,"role must contain references")
      for(r in refs).vi_ref_check(r,all_tables,paste0("roles$",n))
    }
  }
  units <- m$units
  if(!is.null(units)) {
    if(!is.list(units)||is.data.frame(units)) .vi_data_stop("INVALID_UNITS","units","requires unit records")
    seen <- list()
    for(u in units) {
      if(!is.list(u)||!.vi_scalar_text(u$unit)) .vi_data_stop("INVALID_UNITS","units","unit must be a nonempty string; omit unknown units")
      .vi_ref_check(u$ref,all_tables,"units")
      if(any(vapply(seen,function(r).vi_same_ref(r,u$ref),logical(1)))) .vi_data_stop("DUPLICATE_UNIT","units","duplicate column unit")
      seen[[length(seen)+1L]] <- u$ref
    }
  }
  uncertainty <- m$uncertainty
  if(!is.null(uncertainty)) {
    if(!is.list(uncertainty)||is.data.frame(uncertainty)) .vi_data_stop("INVALID_UNCERTAINTY","uncertainty","requires interval records")
    ids <- character()
    for(u in uncertainty) {
      if(!is.list(u)||!.vi_scalar_text(u$id)||u$id %in% ids) .vi_data_stop("INVALID_INTERVAL_ID","uncertainty","requires unique interval ids")
      ids <- c(ids,u$id)
      for(n in c("target","lower","upper")) .vi_ref_check(u[[n]],all_tables,paste0(u$id,"$",n))
      refs <- u[c("target","lower","upper")]
      if(length(unique(vapply(refs,`[[`,character(1),"table")))!=1L) .vi_data_stop("INTERVAL_TABLE",u$id,"interval columns must share a table")
      cols <- lapply(refs,function(r)all_tables[[r$table]][[r$column]])
      if(!all(vapply(cols,.vi_plain_numeric,logical(1)))) .vi_data_stop("ROLE_TYPE",u$id,"interval columns must be plain numeric")
      if(any(vapply(cols,function(v)any(is.nan(v)|is.infinite(v)),logical(1)))) .vi_data_stop("NONFINITE_VALUE",u$id,"interval columns contain NaN or infinity")
      if(any(cols$lower>cols$upper,na.rm=TRUE)) .vi_data_stop("INVALID_INTERVAL",u$id,"lower exceeds upper")
      if(!.vi_scalar_text(u$kind)||!u$kind %in% c("confidence","prediction","credible","owner_supplied")) .vi_data_stop("INVALID_INTERVAL_KIND",u$id,"declare interval meaning")
      if(!is.null(u$level)&&(!.vi_plain_numeric(u$level)||length(u$level)!=1L||!is.finite(u$level)||u$level<=0||u$level>=1)) .vi_data_stop("INVALID_LEVEL",u$id,"level must be a finite scalar strictly between zero and one")
      if(!is.null(u$estimand)&&!is.null(u$uncertainty_target)&&!identical(u$estimand,u$uncertainty_target)) .vi_data_stop("UNCERTAINTY_TARGET",u$id,"uncertainty targets another estimand; keep it detached")
      if(!is.null(u$source_ref)&&is.list(m$source)&&!is.null(m$source$id)&&!identical(u$source_ref,m$source$id)) .vi_data_stop("SOURCE_MISMATCH",u$id,"interval source differs from declared result source")
      unit_values <- lapply(refs,function(r){hits <- Filter(function(v).vi_same_ref(v$ref,r),units);if(length(hits))hits[[1]]$unit else NULL})
      known <- !vapply(unit_values,is.null,logical(1))
      if(any(known)&&(!all(known)||length(unique(unlist(unit_values)))!=1L)) .vi_data_stop("UNIT_MISMATCH",u$id,"target and both endpoints require matching declared units")
    }
  }
  .vi_shape_revalidate(x)
  invisible(x)
}
vi_data_payload <- function(x,id=NULL,table="data",na=c("gap","reject")) {
  vi_validate_data(x);na <- match.arg(na)
  if(!is.null(x$metadata$refusal)) .vi_data_stop("UPSTREAM_REFUSAL","metadata$refusal","upstream refusal is preserved")
  ts <- c(list(data=x$data),x$tables)
  if(!.vi_scalar_text(table)||!table %in% names(ts)) .vi_data_stop("MISSING_TABLE","table","unknown table")
  d <- ts[[table]]
  for(n in names(d)) {
    v <- d[[n]]
    if(inherits(v,"integer64")) .vi_data_stop("UNSAFE_INTEGER64",n,"renderer does not guarantee exact int64; supply an explicit lossless owner representation")
    supported_class <- is.null(attr(v,"class")) || identical(class(v),"factor") || identical(class(v),c("ordered","factor")) || identical(class(v),"Date") || identical(class(v),c("IDate","Date")) || identical(class(v),c("POSIXct","POSIXt"))
    if(!supported_class||is.list(v)||!is.null(dim(v))||!(.vi_plain_numeric(v)||is.character(v)||is.logical(v)||is.factor(v)||inherits(v,"Date")||inherits(v,"POSIXct"))) .vi_data_stop("UNSUPPORTED_TYPE",n,"unsupported renderer column type")
    if((is.numeric(v)||inherits(v,"POSIXct"))&&any(is.nan(v)|is.infinite(v))) .vi_data_stop("NONFINITE_VALUE",n,"NaN and infinity cannot silently become gaps")
    if(na=="reject"&&anyNA(v)) .vi_data_stop("MISSING_VALUE",n,"missing values refused by explicit policy")
  }
  vi_payload(data.table::copy(d),id=id,roles=data.table::copy(x$metadata))
}
