# Dots-owned supplied interval admission and independent-series preparation.
# No estimation, interpolation, chart construction or option generation.
vi_prepare_interval <- function(data, target, lower, upper, kind, level=NULL,
                                id="interval", unit=NULL, source=NULL,
                                by=character()) {
  if(inherits(data,"vi_prepared_data"))
    .vi_data_stop("ANALYTICAL_TRANSFORM","data","use existing uncertainty records; do not replace a prepared analytical envelope")
  .vi_table_check(data);d <- data
  for(n in list(target,lower,upper))
    if(!.vi_scalar_text(n)) .vi_data_stop("INVALID_COLUMNS","interval","select one target and two endpoint columns")
  .vi_columns(d,c(target,lower,upper));.vi_columns(d,by,empty=TRUE)
  if(length(intersect(by,c(target,lower,upper))))
    .vi_data_stop("GROUP_MISMATCH","by","series keys cannot be interval values")
  if(!is.null(unit)&&!.vi_scalar_text(unit))
    .vi_data_stop("INVALID_UNITS","unit","declare one common unit or leave unknown")
  if(!is.null(source)&&(!is.list(source)||is.data.frame(source)))
    .vi_data_stop("INVALID_SOURCE","source","supply owner provenance as a list")
  interval <- list(id=id,target=vi_ref(target),lower=vi_ref(lower),upper=vi_ref(upper),kind=kind)
  if(!is.null(level))interval$level <- level
  metadata <- list(roles=list(y=vi_ref(target)),uncertainty=list(interval),source=source)
  if(length(by))metadata$roles$group <- lapply(by,vi_ref)
  if(!is.null(unit))metadata$units <- lapply(c(target,lower,upper),function(n)list(ref=vi_ref(n),unit=unit))
  # Admission preserves all columns and the supplied endpoint/estimate values.
  # In particular, an interval need not contain or be centred on its target.
  vi_prepare_data(d,metadata)
}

vi_partition_series <- function(data, by) {
  vi_validate_data(data);.vi_columns(data$data,by)
  if(length(data$tables))
    .vi_data_stop("PARTITION_TABLES","tables","secondary-table partitioning needs an explicit relational contract")
  if(!is.null(data$metadata$groups))
    .vi_data_stop("GROUP_MISMATCH","metadata$groups","opaque grouping cannot be silently replaced; use table-qualified group roles")
  if(!is.null(data$metadata$partition))
    .vi_data_stop("PARTITION_METADATA","metadata$partition","existing partition provenance cannot be overwritten")
  shape <- data$metadata$shape
  if(!is.null(shape)&&!shape%in%c("histogram","density","qq","box","correlation","violin"))
    .vi_data_stop("PARTITION_SHAPE","shape","this shape requires its own partition semantics")
  refs <- data$metadata$roles$group
  if(is.list(refs)&&all(c("table","column")%in%names(refs)))refs <- list(refs)
  for(r in refs)if(!identical(r$table,"data")||!r$column%in%by)
    .vi_data_stop("GROUP_MISMATCH","by","include every declared group role in the partition keys")
  d <- data$data
  for(n in by) {
    v <- d[[n]]
    allowed <- is.null(attr(v,"class"))||is.factor(v)||inherits(v,"Date")||inherits(v,"POSIXct")
    if(!allowed||is.list(v)||!is.null(dim(v))||!typeof(v)%in%c("integer","double","character","logical"))
      .vi_data_stop("UNSUPPORTED_TYPE",n,"series keys require supported atomic columns")
    if(anyNA(v)||(is.numeric(v)&&any(!is.finite(v))))
      .vi_data_stop("INVALID_SERIES_KEY",n,"missing/nonfinite series identities need an explicit owner label")
  }
  # data.table groups by typed tuples, in first-occurrence order. Delimiter-based
  # string keys could conflate distinct tuples and are deliberately not used.
  grouped <- d[,list(list(.I)),by=by]
  rows <- grouped[[length(by)+1L]]
  out <- lapply(seq_along(rows),function(i) {
    y <- data;y["data"] <- list(NULL);y <- data.table::copy(y)
    y$data <- d[rows[[i]]]
    # Row subsetting owns atomic columns; nested mutable objects require copying.
    for(n in names(y$data))if(is.list(y$data[[n]]))
      data.table::set(y$data,j=n,value=data.table::copy(y$data[[n]]))
    y$metadata$roles$group <- lapply(by,vi_ref)
    y$metadata$partition <- list(index=i,by=lapply(by,vi_ref),
      key=data.table::copy(as.list(grouped[i,by,with=FALSE])),input_rows=rows[[i]],
      order="first occurrence; original row order within each series")
    vi_validate_data(y);y
  })
  names(out) <- if(length(out))paste0("series_",seq_along(out)) else character()
  out
}
