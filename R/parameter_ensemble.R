# Supplied multivariate observations on native parallel coordinates. The only
# scaling is the renderer's display mapping; supplied values remain unchanged.
vi_parallel <- function(data,variables,id=NULL,group=NULL,title=NULL,
                                   labels=variables,palette=NULL,line_width=1.5,opacity=.45,
                                   native=list(),controls=NULL,metadata=list()) {
  if(inherits(data,"vi_prepared_data")) {
    vi_validate_data_structure(data)
    if(length(metadata)).vi_data_stop("METADATA_REPLACEMENT","metadata","prepared input retains its metadata")
    metadata <- data$metadata;data <- data$data
  }
  .vi_table_check(data);d <- data
  .vi_columns(d,variables)
  categories<-list()
  for(n in variables) {
    v<-d[[n]]
    if(anyNA(v)) .vi_data_stop("PARALLEL_MISSING",n,"native parallel lines bridge missing axes; select complete coordinates upstream or use another supplied view")
    if(is.factor(v)||is.character(v))categories[[n]]<-if(is.factor(v))base::levels(v) else unique(v)
    else if(!.vi_plain_numeric(v)||any(!is.finite(v))) .vi_data_stop("GEOMETRY_TYPE",n,"requires finite numeric or categorical parameter storage")
  }
  if(length(variables)<2L).vi_data_stop("ENSEMBLE_DIMENSIONS","variables","select at least two supplied variables")
  if(!is.character(labels)||length(labels)!=length(variables)||anyNA(labels))
    .vi_data_stop("ENSEMBLE_LABELS","labels","supply one display label per selected parameter")
  for(n in list(id,group))if(!is.null(n)) {
    .vi_columns(d,n)
    if(length(n)!=1L).vi_data_stop("ENSEMBLE_MAPPING","id/group","select one column per mapping")
    if(is.list(d[[n]])||inherits(d[[n]],"integer64")||!is.null(dim(d[[n]])))
      .vi_data_stop("IDENTITY_TYPE",n,"use atomic identities with explicit lossless encoding for integer64")
  }
  if(!is.null(group)&&anyNA(d[[group]]))
    .vi_data_stop("ENSEMBLE_GROUP","group","supply explicit nonmissing cohort labels for native filtering")
  if(is.null(group)) {rows <- list(seq_len(nrow(d)));groups <- NULL} else {
    dt <- if(data.table::is.data.table(d))d[,group,with=FALSE] else data.table::as.data.table(d[group])
    g <- dt[,list(list(.I)),by=group];rows <- g[[ncol(g)]]
    groups <- data.table::copy(g[,group,with=FALSE])
  }
  columns <- unique(c(variables,id,group))
  source <- lapply(columns,function(n) {
    v <- data.table::copy(d[[n]])
    if(is.factor(v))v <- as.character(v)
    if(length(v)<=1L)vi_array(v) else unname(v)
  });names(source) <- columns
  datasets <- list(list(id="ensemble-source",dimensions=as.list(columns),source=source))
  encode <- stats::setNames(as.list(variables),paste0("dim",seq_along(variables)-1L))
  if(!is.null(id))encode$itemName <- id
  if(!is.null(group))for(i in seq_along(rows)) {
    val <- groups[[group]][i]
    if(is.factor(val))val <- as.character(val)
    datasets[[i+1L]] <- list(id=paste0("ensemble-group-",i),fromDatasetId="ensemble-source",
      transform=list(type="filter",config=list(dimension=group,"="=val)))
  }
  series <- lapply(seq_along(rows),function(i) {
    list(id=paste0("ensemble-",i),name=if(is.null(group))"Supplied ensemble" else as.character(groups[[group]][i]),
      type="parallel",parallelIndex=0L,datasetIndex=if(is.null(group))0L else i,
      encode=encode,smooth=FALSE,lineStyle=list(width=line_width,opacity=opacity),
      inactiveOpacity=.05,activeOpacity=.9)
  })
  option <- list(animation=FALSE,title=list(text=title),legend=list(top=40),tooltip=list(trigger="item"),
    parallel=list(left=80,right=80,top=100,bottom=50),
    parallelAxis=lapply(seq_along(variables),function(i)list(dim=i-1L,name=labels[i],type="value",nameGap=20)),
    dataset=datasets,series=series)
  for(i in seq_along(variables))if(!is.null(categories[[variables[[i]]]])) {
    option$parallelAxis[[i]]$type<-"category"
    option$parallelAxis[[i]]$data<-as.list(categories[[variables[[i]]]])
  }
  if(!is.null(palette))option$color <- as.list(palette)
  m <- metadata;m$ensemble <- list(variables=variables,id=id,group=group,
    identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
    groups=groups,input_rows=rows,scaling="native display axes only; no numerical normalization",
    meaning="supplied observations; no inferred posterior or statistical summaries")
  .vi_scientific_finish(option,native,controls,m)
}
