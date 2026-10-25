# Typed, length-prefixed identity encoding. No scientific validation/estimation.
.vi_entity_keys <- function(data,keys,kind) {
  if(!nrow(data))return(character())
  .vi_columns(data,keys)
  if(!length(keys))stop("VI_SELECTION: at least one identity column is required",call.=FALSE)
  if(!nrow(data))return(character())
  fields<-lapply(keys,function(k) {
    v<-data[[k]];type<-paste(typeof(v),paste(class(v),collapse="/"),sep=":")
    value<-if(is.factor(v))as.character(v) else if(is.numeric(v)||inherits(v,c("Date","POSIXct")))sprintf("%a",ifelse(as.numeric(v)==0,0,as.numeric(v))) else as.character(v)
    value<-ifelse(is.na(v),"M",paste0("V",enc2utf8(value)))
    paste0(nchar(type,type="bytes"),":",type,nchar(value,type="bytes"),":",value)
  })
  paste0(kind,":",do.call(paste0,fields))
}

#' Link ordinary charts by supplied entity columns
#' @param chart A retained ordinary Cartesian chart or process scene.
#' @param keys Identity column names in the supplied primary table.
#' @param kind node or relationship, matching process-scene entity roles.
#' @param mode multiple, single or none.
#' @return Retained chart with identity-based selection. No browser update occurs yet.
#' @export
vi_selection <- function(chart,keys=NULL,kind=c("node","relationship"),mode=c("multiple","single","none")) {
  kind<-match.arg(kind);mode<-match.arg(mode)
  if(inherits(chart,"vi_process_scene")) {
    for(i in seq_along(chart$option$series))if(!is.null(chart$option$series[[i]]$selectedMode))chart$option$series[[i]]$selectedMode<-if(mode=="none")FALSE else mode
    chart$scene$selection<-mode;return(chart)
  }
  if(!inherits(chart,"vi_visualization")||!is.null(chart$specification$group))stop("VI_SELECTION: use an ungrouped retained Cartesian chart or process scene",call.=FALSE)
  .vi_columns(chart$prepared$data,keys)
  if(!length(keys))stop("VI_SELECTION: supply identity columns",call.=FALSE)
  chart$specification$selection<-list(keys=keys,kind=kind,mode=mode);chart
}

.vi_selection_option <- function(option,chart) {
  s<-chart$specification$selection
  if(is.null(s))return(option)
  keys<-.vi_entity_keys(chart$prepared$data,s$keys,s$kind)
  if(anyDuplicated(keys))stop("VI_SELECTION: keys must uniquely identify supplied rows",call.=FALSE)
  if(!is.null(option$dataset)||any(vapply(option$series,function(s)!is.null(s$data)||is.null(s$encode),logical(1))))stop("VI_SELECTION: identity mapping requires direct primary-table Cartesian series",call.=FALSE)
  column<-".vi_selection_key"
  while(column%in%names(chart$prepared$data))column<-paste0(column,"_")
  for(i in seq_along(option$series)) {
    option$series[[i]]$viKeyDimension<-column
    option$series[[i]]$selectedMode<-if(s$mode=="none")FALSE else s$mode
  }
  attr(option,"vi_selection_keys")<-list(column=column,keys=keys)
  option
}

#' Select supplied entities through the public live bridge
#' @param proxy A retained scene or identity-enabled ordinary chart proxy.
#' @param entities Supplied key values, or a data frame for composite keys. Empty with replace=TRUE clears selection.
#' @param kind node, relationship or group.
#' @param selected Select or unselect matching entities.
#' @param replace Clear prior explicit selections before applying these entities.
#' @return Proxy invisibly. vi_state reports actual active and latent identities.
#' @export
vi_select <- function(proxy,entities=character(),kind=c("node","relationship","group"),selected=TRUE,replace=FALSE) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy);kind<-match.arg(kind);.vi_parameter_flag(selected,"selected");.vi_parameter_flag(replace,"replace")
  if(!length(entities))return(.vi_send(proxy,"selection",keys=list(),selected=selected,replace=replace))
  c<-proxy$chart
  if(inherits(c,"vi_process_scene")) {
    if(kind=="group") {d<-c$metadata$process$groups;keys<-c$metadata$process$group_id$column} else {d<-c$metadata$identities[[if(kind=="node")"nodes" else "links"]];keys<-names(d)}
  } else if(inherits(c,"vi_visualization")&&!is.null(c$specification$selection)) {d<-c$prepared$data;keys<-c$specification$selection$keys} else stop("VI_SELECT: requires supplied scene identities or vi_selection",call.=FALSE)
  if(is.null(d)||!length(keys))stop("VI_SELECT: requested identities are unavailable",call.=FALSE)
  if(!is.data.frame(entities)) {
    if(length(keys)!=1L)stop("VI_SELECT: composite keys require a data frame",call.=FALSE)
    entities<-stats::setNames(data.frame(entities),keys)
  }
  wanted<-.vi_entity_keys(entities,keys,kind);available<-.vi_entity_keys(d,keys,kind)
  if(any(!wanted%in%available))stop("VI_SELECT: unknown supplied entity key or key type",call.=FALSE)
  .vi_send(proxy,"selection",keys=as.list(wanted),selected=selected,replace=replace)
}

.vi_selection_dataset <- function(option,selection) {
  if(is.null(selection))return(option)
  ds<-option$dataset;column<-selection$column;keys<-selection$keys
  ds$dimensions<-c(ds$dimensions,list(column))
  if(length(ds$source)&&is.null(names(ds$source))) {
    ds$source<-lapply(seq_along(ds$source),function(i){row<-ds$source[[i]];row[[column]]<-keys[i];row})
  } else ds$source[[column]]<-as.list(keys)
  option$dataset<-ds
  for(i in seq_along(option$series))option$series[[i]]$encode$itemName<-column
  option
}
