# Dots-owned additive visualization data preparation; no inferential estimators.
.vi_helper_finish <- function(x, data, operation) {
  if (!inherits(x, "vi_prepared_data")) return(data)
  x$data <- data
  x$metadata$transformations <- c(x$metadata$transformations, list(operation))
  vi_validate_data(x)
  x
}
.vi_helper_new_names <- function(data, names) {
  if (!is.character(names) || !length(names) || anyNA(names) ||
      any(!nzchar(names)) || anyDuplicated(names) || any(names %in% names(data)))
    .vi_data_stop("NAME_COLLISION", "output", "requires distinct new column names")
}
vi_column_info <- function(data) {
  if (inherits(data, "vi_prepared_data")) { vi_validate_data(data); data <- data$data }
  .vi_table_check(data)
  data.table::rbindlist(lapply(names(data), function(n) {
    v <- data[[n]]
    data.table::data.table(column=n, storage=typeof(v), classes=list(class(v)),
      n=length(v), n_missing=sum(is.na(v)),
      n_nan=if (is.numeric(v)||inherits(v,"Date")||inherits(v,"POSIXct")||inherits(v,"difftime")) sum(is.nan(v)) else 0L,
      n_infinite=if (is.numeric(v)||inherits(v,"Date")||inherits(v,"POSIXct")||inherits(v,"difftime")) sum(is.infinite(v)) else 0L,
      ordered=is.ordered(v), levels=list(if (is.factor(v)) base::levels(v) else character()))
  }))
}
vi_order_categories <- function(x, column, levels=NULL, unknown="reject") {
  y <- .vi_transform_target(x); d <- if (inherits(y,"vi_prepared_data")) y$data else y
  .vi_columns(d,column)
  if (length(column)!=1L || !(is.character(d[[column]]) || is.factor(d[[column]])))
    .vi_data_stop("ROLE_TYPE", "column", "requires one character or factor column")
  if (!.vi_scalar_text(unknown) || !unknown %in% c("reject","append"))
    .vi_data_stop("INVALID_POLICY", "unknown", "choose reject or append")
  v <- as.character(d[[column]])
  if (is.null(levels)) levels <- unique(v[!is.na(v)])
  if (!is.character(levels) || anyNA(levels) || anyDuplicated(levels))
    .vi_data_stop("INVALID_LEVELS", "levels", "requires distinct nonmissing labels")
  extra <- setdiff(unique(v[!is.na(v)]),levels)
  if (length(extra) && unknown=="reject") .vi_data_stop("UNKNOWN_CATEGORY",column,"observed labels absent from declared levels")
  if (unknown=="append") levels <- c(levels,extra)
  data.table::set(d,j=column,value=factor(v,levels=levels,ordered=TRUE))
  .vi_helper_finish(y,d,list(operation="category_order",column=column,levels=levels,unknown=unknown))
}
vi_missing_indicators <- function(x, columns, suffix="_missing") {
  y <- .vi_transform_target(x); d <- if (inherits(y,"vi_prepared_data")) y$data else y
  .vi_columns(d,columns)
  if (!.vi_scalar_text(suffix)) .vi_data_stop("INVALID_NAME", "suffix", "requires nonempty suffix")
  out <- paste0(columns,suffix); .vi_helper_new_names(d,out)
  for (i in seq_along(columns)) {
    v <- d[[columns[i]]]
    supported <- is.null(attr(v,"class")) || identical(class(v),"factor") || identical(class(v),c("ordered","factor")) || identical(class(v),"Date") || identical(class(v),c("IDate","Date")) || identical(class(v),c("POSIXct","POSIXt"))
    if (!supported || is.list(v) || !is.null(dim(v)) || inherits(v,"integer64") || is.complex(v) || is.raw(v))
      .vi_data_stop("UNSUPPORTED_TYPE",columns[i],"requires supported atomic values")
    if ((is.numeric(v)||inherits(v,"Date")||inherits(v,"POSIXct")) && any(is.nan(v)|is.infinite(v)))
      .vi_data_stop("NONFINITE_VALUE",columns[i],"NaN/Inf must not be labeled ordinary missingness")
    data.table::set(d,j=out[i],value=is.na(v))
  }
  .vi_helper_finish(y,d,list(operation="missing_indicators",columns=columns,outputs=out,meaning="TRUE denotes NA; no imputation"))
}
vi_calendar_groups <- function(x, column, unit, name, tz=NULL, week_start=1L) {
  y <- .vi_transform_target(x); d <- if (inherits(y,"vi_prepared_data")) y$data else y
  .vi_columns(d,column); .vi_helper_new_names(d,name)
  if (length(column)!=1L || length(name)!=1L) .vi_data_stop("INVALID_COLUMNS","calendar","requires one source and one new output")
  if (!.vi_scalar_text(unit) || !unit %in% c("day","week","month","quarter","year"))
    .vi_data_stop("INVALID_UNIT","unit","choose day, week, month, quarter or year")
  if (!.vi_plain_numeric(week_start) || length(week_start)!=1L || is.na(week_start) || !week_start %in% 1:7)
    .vi_data_stop("INVALID_WEEK_START","week_start","ISO weekday 1..7 required")
  v <- d[[column]]
  if (inherits(v,"POSIXct")) {
    if (!.vi_scalar_text(tz) || !tz %in% c("UTC",OlsonNames()))
      .vi_data_stop("INVALID_TIMEZONE","tz","timestamp calendar grouping requires an explicit Olson timezone")
    if (any(is.nan(v)|is.infinite(v))) .vi_data_stop("NONFINITE_VALUE",column,"nonfinite instants refused")
    day <- as.Date(format(v,format="%Y-%m-%d",tz=tz))
  } else if (inherits(v,"Date")) {
    if (!is.null(tz)) .vi_data_stop("TIMEZONE_ON_DATE","tz","calendar dates have no timestamp timezone")
    if (any(is.nan(v)|is.infinite(v)) || any(as.numeric(v)!=floor(as.numeric(v)),na.rm=TRUE))
      .vi_data_stop("INVALID_DATE",column,"requires finite whole calendar days or NA")
    day <- as.Date(v)
  } else .vi_data_stop("ROLE_TYPE",column,"requires Date or POSIXct; no implicit coercion")
  bucket <- switch(unit, day=day,
    week=day-((as.integer(day)+3L-(as.integer(week_start)-1L)) %% 7L),
    month=as.Date(format(day,"%Y-%m-01")),
    quarter={ text <- sprintf("%s-%02d-01",format(day,"%Y"),((as.integer(format(day,"%m"))-1L)%/%3L)*3L+1L); text[is.na(day)] <- NA_character_; as.Date(text) },
    year=as.Date(format(day,"%Y-01-01")))
  if (any(is.na(bucket) & !is.na(v))) .vi_data_stop("UNREPRESENTABLE_TIME",column,"calendar conversion lost a nonmissing value")
  data.table::set(d,j=name,value=bucket)
  .vi_helper_finish(y,d,list(operation="calendar_group",column=column,output=name,unit=unit,tz=tz,week_start=week_start,meaning="calendar labels only; no duration or exposure"))
}
vi_group_statistics <- function(data, by, statistics, missing, units=NULL, source=NULL) {
  d <- .vi_raw_copy(data); .vi_columns(d,by,empty=TRUE)
  if (!is.list(statistics) || !length(statistics) || is.null(names(statistics)))
    .vi_data_stop("INVALID_STATISTICS","statistics","requires named output specifications")
  output <- names(statistics)
  if (anyNA(output)||any(!nzchar(output))||anyDuplicated(output)||any(output %in% by))
    .vi_data_stop("NAME_COLLISION","statistics","outputs must be unique and distinct from groups")
  if (!.vi_scalar_text(missing)||!missing %in% c("reject","omit","propagate"))
    .vi_data_stop("INVALID_MISSING_POLICY","missing","choose reject, omit or propagate")
  methods <- c("sum","mean","min","max","n_observed","n_missing")
  for (s in statistics) {
    if (!is.list(s)||!identical(sort(names(s)),c("column","method"))||!.vi_scalar_text(s$column)||!.vi_scalar_text(s$method)||!s$method %in% methods)
      .vi_data_stop("INVALID_STATISTICS","statistics","each specification needs column and supported descriptive method")
    .vi_columns(d,s$column)
    if (s$column %in% by || !.vi_plain_numeric(d[[s$column]])) .vi_data_stop("ROLE_TYPE",s$column,"requires a plain numeric measure distinct from groups")
    v <- d[[s$column]]
    if (any(is.nan(v)|is.infinite(v))) .vi_data_stop("NONFINITE_VALUE",s$column,"NaN and infinity refused")
    if (missing=="reject" && anyNA(v)) .vi_data_stop("MISSING_VALUE",s$column,"explicit reject policy")
  }
  columns <- unique(vapply(statistics,`[[`,character(1),"column"))
  if (!is.null(units) && (!is.character(units)||is.null(names(units))||anyNA(units)||any(!nzchar(units))||anyDuplicated(names(units))||!all(columns %in% names(units))))
    .vi_data_stop("INVALID_UNITS","units","provide named units for every measure")
  calc <- function(v,method) {
    if (method=="n_observed") return(as.double(sum(!is.na(v))))
    if (method=="n_missing") return(as.double(sum(is.na(v))))
    if (missing=="propagate"&&anyNA(v)) return(NA_real_)
    v <- v[!is.na(v)]
    if (!length(v)) return(NA_real_)
    value <- switch(method,sum=sum(as.double(v)),mean=mean(as.double(v)),min=min(v),max=max(v))
    if (!is.finite(value)) .vi_data_stop("NONFINITE_RESULT",method,"result is outside finite binary64")
    as.double(value)
  }
  if (nrow(d)) {
    summarize <- function(z) { a <- lapply(statistics,function(s)calc(z[[s$column]],s$method));names(a)<-output;a }
    ans <- d[,summarize(.SD),by=by,.SDcols=columns]
  } else {
    ans <- d[,by,with=FALSE]
    for (n in output) data.table::set(ans,j=n,value=numeric())
  }
  out_units <- lapply(seq_along(statistics),function(i) {
    s<-statistics[[i]]; u<-if(s$method %in% c("n_observed","n_missing")) "count" else if(!is.null(units)) unname(units[s$column]) else NULL
    if(is.null(u))NULL else list(ref=vi_ref(output[i]),unit=u)
  })
  vi_prepare_data(ans,list(source=source,units=Filter(Negate(is.null),out_units),
    transformations=list(list(operation="group_statistics",groups=by,statistics=statistics,missing=missing)),
    limitations="Unweighted descriptive summaries only; no inferential uncertainty; all-missing numerical summaries are NA; no correctly rounded cancellation guarantee."))
}
vi_prepare_series <- function(data, id, measure, names_to="series", values_to="value", units=NULL, metadata=list()) {
  if (inherits(data,"vi_prepared_data")) .vi_data_stop("ANALYTICAL_TRANSFORM","data","reshape raw values with explicit output metadata; never strip an analytical envelope")
  long <- vi_pivot_longer(data,id,measure,names_to,values_to,units)
  if (anyDuplicated(long[,c(id,names_to),with=FALSE])) .vi_data_stop("DUPLICATE_SERIES_KEY","id","each id/series key must be unique; no hidden aggregation")
  if (!is.list(metadata)||is.data.frame(metadata)) .vi_data_stop("INVALID_METADATA","metadata","requires output-schema metadata list")
  if (!is.null(units)) {
    value_unit <- unname(units[measure[1L]])
    found <- Filter(function(u)is.list(u)&&.vi_same_ref(u$ref,vi_ref(values_to)),metadata$units)
    if (length(found)&&any(vapply(found,function(u)!identical(u$unit,value_unit),logical(1)))) .vi_data_stop("UNIT_MISMATCH","metadata","value unit conflicts with source measure units")
    if (!length(found)) metadata$units <- c(metadata$units,list(list(ref=vi_ref(values_to),unit=value_unit)))
  }
  if (!is.null(metadata$roles) && !is.list(metadata$roles)) .vi_data_stop("INVALID_ROLES","metadata$roles","requires named role references")
  if (!is.null(metadata$roles$group) && !identical(metadata$roles$group,vi_ref(names_to))) .vi_data_stop("GROUP_MISMATCH","metadata$roles$group","long series must retain its explicit series grouping")
  metadata$roles$group <- vi_ref(names_to)
  metadata$transformations <- c(metadata$transformations,list(list(operation="series_long",id=id,measure=measure,names_to=names_to,values_to=values_to,missing="preserved")))
  vi_prepare_data(long,metadata)
}
