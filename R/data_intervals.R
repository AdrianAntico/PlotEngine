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

vi_partition_series <- function(data, by, retain_groups=FALSE) {
  if(!is.logical(retain_groups)||length(retain_groups)!=1L||is.na(retain_groups))
    .vi_data_stop("PARTITION_GROUPS","retain_groups","requires TRUE or FALSE")
  box <- is.list(data)&&is.list(data$metadata)&&is.list(data$metadata$geometry)&&
    identical(data$metadata$geometry$type,"boxplot")
  if(box||retain_groups)vi_validate_data_structure(data) else vi_validate_data(data)
  .vi_columns(data$data,by)
  if(retain_groups&&!box&&!is.null(data$metadata$geometry))
    .vi_data_stop("PARTITION_GEOMETRY","metadata$geometry","row-indexed geometry requires its owned partition semantics")
  if(length(data$tables)&&!(box&&identical(names(data$tables),"outliers")))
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
  if(!retain_groups)for(r in refs)if(!identical(r$table,"data")||!r$column%in%by)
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
  frame_rows <- retain_groups&&!is.null(data$metadata$frame)&&
    any(c("entity_index","input_rows")%in%names(data$metadata$frame))
  if(frame_rows&&(!all(c("entity_index","input_rows")%in%names(data$metadata$frame))||
     length(data$metadata$frame$entity_index)!=nrow(d)||length(data$metadata$frame$input_rows)!=nrow(d)))
    .vi_data_stop("PARTITION_FRAME","metadata$frame","row-aligned frame identities and source rows must match the supplied table")
  point_rows <- NULL;point_index <- NULL
  template <- data;template["data"] <- list(NULL)
  if(frame_rows) {
    # Do not copy whole-frame identity vectors once per panel before subsetting.
    template$metadata$frame$entity_index <- NULL
    template$metadata$frame$input_rows <- NULL
  }
  if(box&&!is.null(data$tables$outliers)) {
    point_index <- data$metadata$geometry$outliers$category_index
    if(!is.numeric(point_index)||length(point_index)!=nrow(data$tables$outliers)||
       anyNA(point_index)||any(!is.finite(point_index))||
       any(point_index!=floor(point_index)|point_index<0|point_index>=nrow(d)))
      .vi_data_stop("GEOMETRY_INDEX","category_index","requires one valid zero-based primary row per outlier")
    # One membership pass over points; no full point-table scan per partition.
    group_index <- integer(nrow(d))
    for(i in seq_along(rows))group_index[rows[[i]]] <- i
    point_rows <- unname(split(seq_along(point_index),
      factor(group_index[point_index+1L],levels=seq_along(rows))))
    template$tables <- NULL
    template$metadata$geometry$outliers$category_index <- NULL
  }
  out <- lapply(seq_along(rows),function(i) {
    y <- data.table::copy(template)
    y$data <- d[rows[[i]]]
    # Row subsetting owns atomic columns; nested mutable objects require copying.
    for(n in names(y$data))if(is.list(y$data[[n]]))
      data.table::set(y$data,j=n,value=data.table::copy(y$data[[n]]))
    if(frame_rows) {
      y$metadata$frame$entity_index <- data$metadata$frame$entity_index[rows[[i]]]
      y$metadata$frame$input_rows <- data$metadata$frame$input_rows[rows[[i]]]
    }
    if(!retain_groups)y$metadata$roles$group <- lapply(by,vi_ref)
    y$metadata$partition <- list(index=i,by=lapply(by,vi_ref),
      key=data.table::copy(as.list(grouped[i,by,with=FALSE])),input_rows=rows[[i]],
      order="first occurrence; original row order within each series")
    if(!is.null(point_rows)) {
      pr <- point_rows[[i]]
      y$tables <- list(outliers=data$tables$outliers[pr])
      y$metadata$geometry$outliers$category_index <- as.integer(match(point_index[pr]+1L,rows[[i]])-1L)
      y$metadata$partition$outlier_input_rows <- pr
    }
    if(!box&&!retain_groups)vi_validate_data(y)
    y
  })
  names(out) <- if(length(out))paste0("series_",seq_along(out)) else character()
  out
}
