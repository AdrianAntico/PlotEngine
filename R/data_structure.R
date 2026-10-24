# Lightweight ordinary-chart seam. Analytical validity is an upstream concern.
vi_validate_data_structure <- function(x) {
  if(!is.list(x)||!inherits(x,"vi_prepared_data")||!identical(x$schema_version,"0.1.0"))
    .vi_data_stop("INVALID_ENVELOPE","data","requires vi_prepared_data 0.1.0")
  ts <- x$tables
  if(!is.null(ts)&&(!is.list(ts)||is.data.frame(ts)||is.null(names(ts))||
    anyNA(names(ts))||any(!nzchar(names(ts)))||anyDuplicated(names(ts))||"data"%in%names(ts)))
    .vi_data_stop("INVALID_TABLES","tables","requires uniquely named secondary tables")
  all_tables <- c(list(data=x$data),ts)
  for(n in names(all_tables)) {
    d <- all_tables[[n]];.vi_table_check(d,n)
    if(!data.table::is.data.table(d)) .vi_data_stop("INVALID_SCHEMA",n,"prepared tables must be data.table")
    for(column in names(d)) {
      v <- d[[column]]
      if(inherits(v,"integer64")) .vi_data_stop("UNSAFE_INTEGER64",column,"use an explicit lossless transport representation")
      allowed <- is.null(attr(v,"class"))||identical(class(v),"factor")||
        identical(class(v),c("ordered","factor"))||identical(class(v),"Date")||
        identical(class(v),c("IDate","Date"))||identical(class(v),c("POSIXct","POSIXt"))
      if(!allowed||!is.null(dim(v))||!typeof(v)%in%c("integer","double","character","logical"))
        .vi_data_stop("UNSUPPORTED_TYPE",column,"unsupported tabular transport storage")
    }
  }
  m <- x$metadata
  if(!is.list(m)||is.data.frame(m)||(length(m)&&(is.null(names(m))||anyNA(names(m))||any(!nzchar(names(m)))||anyDuplicated(names(m)))))
    .vi_data_stop("INVALID_METADATA","metadata","requires a uniquely named list")
  if(!is.null(m$roles)) {
    if(!is.list(m$roles)||is.null(names(m$roles))||anyNA(names(m$roles))||any(!nzchar(names(m$roles)))||anyDuplicated(names(m$roles)))
      .vi_data_stop("INVALID_ROLES","roles","requires named reference roles")
    for(n in names(m$roles)) {
      refs <- m$roles[[n]]
      if(is.list(refs)&&all(c("table","column")%in%names(refs)))refs <- list(refs)
      if(!is.list(refs)||!length(refs)) .vi_data_stop("INVALID_REFERENCE",n,"requires column references")
      for(r in refs).vi_ref_check(r,all_tables,n)
    }
  }
  if(!is.null(m$units)) {
    if(!is.list(m$units)||is.data.frame(m$units)) .vi_data_stop("INVALID_UNITS","units","requires reference records")
    for(u in m$units) {
      if(!is.list(u)||!.vi_scalar_text(u$unit)) .vi_data_stop("INVALID_UNITS","units","requires a unit label")
      .vi_ref_check(u$ref,all_tables,"units")
    }
  }
  if(!is.null(m$uncertainty)) {
    if(!is.list(m$uncertainty)||is.data.frame(m$uncertainty))
      .vi_data_stop("INVALID_UNCERTAINTY","uncertainty","requires reference records")
    ids <- character()
    for(u in m$uncertainty) {
      if(!is.list(u)||!.vi_scalar_text(u$id)||u$id%in%ids)
        .vi_data_stop("INVALID_INTERVAL_ID","uncertainty","requires unique mapping identifiers")
      ids <- c(ids,u$id)
      for(n in c("target","lower","upper")) .vi_ref_check(u[[n]],all_tables,paste0(u$id,"$",n))
    }
  }
  # Deliberately no shape walk, value scan, ordering, level, estimand, unit
  # agreement, interval containment, or nonfinite scan. Wire checks are separate.
  invisible(x)
}

vi_data_snapshot <- function(data,metadata=list(),tables=NULL) {
  if(inherits(data,"vi_prepared_data")) {
    if(length(metadata)||!is.null(tables))
      .vi_data_stop("METADATA_REPLACEMENT","metadata/tables","prepared snapshots retain their existing metadata and tables")
    vi_validate_data_structure(data)
    return(data.table::copy(data))
  }
  .vi_table_check(data)
  if(!is.null(tables)&&(!is.list(tables)||is.data.frame(tables)))
    .vi_data_stop("INVALID_TABLES","tables","requires named tables")
  out <- structure(list(schema_version="0.1.0",data=.vi_owned_table(data),
    metadata=data.table::copy(metadata),tables=if(is.null(tables))NULL else
      lapply(tables,function(t){.vi_table_check(t);.vi_owned_table(t)})),class=c("vi_prepared_data","list"))
  vi_validate_data_structure(out);out
}
