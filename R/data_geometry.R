# Dots-owned representation preparation. Statistical validity belongs upstream.
vi_prepare_box_geometry <- function(data, keys, lower="lower_whisker", q1="q1",
                                    median="median", q3="q3", upper="upper_whisker",
                                    outliers=NULL, outlier_keys=keys,
                                    outlier_value="value", metadata=list()) {
  .vi_table_check(data);.vi_columns(data,keys)
  columns <- list(lower=lower,q1=q1,median=median,q3=q3,upper=upper)
  for(n in columns)if(!.vi_scalar_text(n))
    .vi_data_stop("INVALID_COLUMNS","summary","each geometry coordinate needs one column name")
  # Reusing a supplied column for two coordinates is allowed. No value is inferred.
  for(n in unique(unlist(columns,use.names=FALSE))) {
    .vi_columns(data,n)
    if(!.vi_plain_numeric(data[[n]]))
      .vi_data_stop("GEOMETRY_TYPE",n,"box coordinates require plain numeric storage")
  }
  if(!is.list(metadata)||is.data.frame(metadata)||(length(metadata)&&
     (is.null(names(metadata))||anyNA(names(metadata))||any(!nzchar(names(metadata)))||anyDuplicated(names(metadata)))))
    .vi_data_stop("INVALID_METADATA","metadata","requires a uniquely named list")
  if(!is.null(metadata$geometry))
    .vi_data_stop("NAME_COLLISION","metadata$geometry","existing geometry metadata cannot be overwritten")
  key_check <- function(d,cols) {
    for(n in cols)if(is.list(d[[n]])||!is.null(dim(d[[n]]))||
      !typeof(d[[n]])%in%c("integer","double","character","logical"))
      .vi_data_stop("KEY_TYPE",n,"box identities require atomic join keys")
  }
  key_check(data,keys)
  d <- .vi_owned_table(data)
  if(anyDuplicated(d,by=keys))
    .vi_data_stop("DUPLICATE_BOX_KEY","keys","each tuple must identify exactly one supplied box")
  tables <- NULL;points <- NULL
  if(!is.null(outliers)) {
    .vi_table_check(outliers);.vi_columns(outliers,outlier_keys)
    if(length(outlier_keys)!=length(keys))
      .vi_data_stop("KEY_MAPPING","outlier_keys","supply one corresponding outlier key per box key")
    if(!.vi_scalar_text(outlier_value))
      .vi_data_stop("INVALID_COLUMNS","outlier_value","select one supplied outlier value column")
    .vi_columns(outliers,outlier_value);key_check(outliers,outlier_keys)
    if(!.vi_plain_numeric(outliers[[outlier_value]]))
      .vi_data_stop("GEOMETRY_TYPE",outlier_value,"outlier coordinates require plain numeric storage")
    o <- .vi_owned_table(outliers)
    # Match typed tuples, not pasted labels. which=TRUE returns one box row per
    # supplied point, preserving point order and repeated points without sorting.
    index <- tryCatch(d[o,on=stats::setNames(outlier_keys,keys),which=TRUE],
      error=function(e).vi_data_stop("KEY_TYPE","outlier_keys",conditionMessage(e)))
    if(anyNA(index))
      .vi_data_stop("UNMATCHED_OUTLIER_KEY","outlier_keys","every supplied point must identify a supplied box")
    tables <- list(outliers=o)
    points <- list(keys=lapply(outlier_keys,vi_ref,table="outliers"),
      value=vi_ref(outlier_value,"outliers"),category_index=as.integer(index-1L))
  }
  m <- data.table::copy(metadata)
  m$geometry <- list(type="boxplot",keys=lapply(keys,vi_ref),
    summary=lapply(columns,vi_ref),outliers=points,category_order="input")
  # Already-owned tables enter the existing envelope directly. Do not invoke
  # scientific admission or repeat full-data scans on trusted supplied results.
  structure(list(schema_version="0.1.0",data=d,metadata=m,tables=tables),
    class=c("vi_prepared_data","list"))
}
