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
#' @param chart A retained ordinary/grouped Cartesian chart or process scene.
#' @param keys Identity column names in the supplied primary table.
#' @param kind node or relationship, matching process-scene entity roles.
#' @param mode multiple, single or none.
#' @param scope row requires unique row identities (default); entity allows the same supplied entity on multiple marks. Selection then applies to all its marks.
#' @return Retained chart with identity-based selection. No browser update occurs yet.
vi_selection <- function(chart,keys=NULL,kind=c("node","relationship"),mode=c("multiple","single","none"),scope=c("row","entity")) {
  kind<-match.arg(kind);mode<-match.arg(mode);scope<-match.arg(scope)
  if(inherits(chart,"vi_process_scene")) {
    for(i in seq_along(chart$option$series))if(!is.null(chart$option$series[[i]]$selectedMode))chart$option$series[[i]]$selectedMode<-if(mode=="none")FALSE else mode
    chart$scene$selection<-mode;return(chart)
  }
  if(!inherits(chart,"vi_visualization"))stop("VI_SELECTION: use a retained Cartesian chart or process scene",call.=FALSE)
  .vi_columns(chart$prepared$data,keys)
  if(!length(keys))stop("VI_SELECTION: supply identity columns",call.=FALSE)
  chart$specification$selection<-list(keys=keys,kind=kind,mode=mode,scope=scope);chart
}

.vi_selection_option <- function(option,chart) {
  s<-chart$specification$selection
  if(is.null(s))return(option)
  .vi_parameter_choice(s$mode,c("multiple","single","none"),"selection mode")
  if(!is.null(s$scope)).vi_parameter_choice(s$scope,c("row","entity"),"selection scope")
  keys<-.vi_entity_keys(chart$prepared$data,s$keys,s$kind)
  if(!identical(s$scope,"entity")&&anyDuplicated(keys))stop("VI_SELECTION: keys must uniquely identify supplied rows; use scope='entity' for repeated entities",call.=FALSE)
  if(!is.null(option$dataset))stop("VI_SELECTION: identity mapping requires the supplied primary table",call.=FALSE)
  if(identical(chart$specification$kind,"grouped"))return(.vi_grouped_selection(option,chart,keys))
  targets<-which(vapply(option$series,function(s)is.null(s$data)&&!is.null(s$encode),logical(1)))
  if(!length(targets))stop("VI_SELECTION: identity mapping requires direct primary-table Cartesian series",call.=FALSE)
  column<-".vi_selection_key"
  while(column%in%names(chart$prepared$data))column<-paste0(column,"_")
  for(i in targets) {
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
vi_select <- function(proxy,entities=character(),kind=c("node","relationship","group"),selected=TRUE,replace=FALSE) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy);kind<-match.arg(kind);.vi_parameter_flag(selected,"selected");.vi_parameter_flag(replace,"replace")
  if(!length(entities))return(.vi_send(proxy,"selection",keys=list(),selected=selected,replace=replace))
  c<-proxy$chart
  if(inherits(c,"vi_process_scene")) {
    if(kind=="group") {d<-c$metadata$process$groups;keys<-c$metadata$process$group_id$column} else {d<-c$metadata$identities[[if(kind=="node")"nodes" else "links"]];keys<-names(d)}
  } else if(inherits(c,"vi_visualization")&&!is.null(c$specification$selection)) {d<-c$prepared$data;keys<-c$specification$selection$keys} else stop("VI_SELECT: requires supplied scene identities or vi_selection",call.=FALSE)
  # A bound supplied registry can identify an entity temporarily absent from
  # the current frame. Selecting it records a latent identity, not a new row.
  if(!is.null(proxy$frame_source)&&kind!="group"){
    source<-if(inherits(proxy$frame_source,"vi_relationship_frames")&&kind=="relationship")proxy$frame_source$links else .vi_frame_source(proxy$frame_source)
    if(all(keys%in%names(source$entity_keys)))d<-source$entity_keys
  }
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
  for(i in seq_along(option$series))if(identical(option$series[[i]]$viKeyDimension,column)){
    q<-option$series[[i]]
    # Readable supplied labels stay names. Internal identity is a separate
    # dimension, never a replacement for caller itemName/tooltip intent.
    if(is.null(q$encode$itemName)&&!is.null(q$encode$label))q$encode$itemName<-q$encode$label
    if(is.null(q$encode$tooltip))q$encode$tooltip<-as.list(q$encode$y)
    option$series[[i]]<-q
  }
  option
}


.vi_grouped_selection <- function(option,chart,keys) {
 d<-chart$prepared$data;s<-chart$specification;selection<-s$selection
 if(!nrow(d))return(option)
 base_count<-length(option$series)%/%(1L+length(s$layers))
 if(base_count<1L)stop("VI_SELECTION: grouped base series unavailable",call.=FALSE)
 groups<-vapply(utils::head(option$series,base_count),function(q)q$name,character(1))
 rows<-unname(split(seq_len(nrow(d)),factor(as.character(d[[s$group]]),levels=groups)))
 categories<-if(s$x_type=="category").vi_category_levels(d[[s$x]],"x") else NULL
 for(i in seq_along(option$series)){
  at<-rows[[(i-1L)%%base_count+1L]]
  if(!is.null(categories))at<-at[match(categories,as.character(d[[s$x]][at]))]
  q<-option$series[[i]]
  if(length(at)!=length(q$data))stop("VI_SELECTION: grouped source rows no longer match rendered marks",call.=FALSE)
  q$data<-lapply(seq_along(at),function(j)c(q$data[[j]],list(if(is.na(at[j]))NA_character_ else keys[at[j]])))
  dimensions<-q$dimensions
  if(is.null(dimensions))dimensions<-list("coordinate","value")
  q$viKeyDimension<-length(dimensions)
  q$dimensions<-c(dimensions,list(".vi_selection_key"))
  q$selectedMode<-if(selection$mode=="none")FALSE else selection$mode
  if(is.null(q$encode$tooltip))q$encode$tooltip<-if(is.null(q$encode$y))list(1L) else as.list(unlist(q$encode$y,use.names=FALSE))
  option$series[[i]]<-q
 }
 option
}
