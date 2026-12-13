.vi_native_series_align <- function(series,patch) {
 patches<-.vi_config_components(patch)
 if(!length(series)||!length(patches)||inherits(patch,'vi_replace'))return(patches)
 identified<-vapply(patches,function(part)is.list(part)&&(!is.null(part$id)||!is.null(part$name)),logical(1))
 if(!any(identified))return(patches)
 # Stateless native component matching, never an observation/position registry.
 aligned<-rep(list(list()),max(length(series),length(patches)));occupied<-integer()
 for(i in seq_along(patches)) {
  part<-patches[[i]];if(is.list(part)&&!length(part))next
  key<-if(is.list(part)&&!is.null(part$id))'id' else if(is.list(part)&&!is.null(part$name))'name' else NULL
  hits<-if(is.null(key))integer() else which(vapply(series,function(x)identical(x[[key]],part[[key]]),logical(1)))
  if(length(hits)>1L)stop('Ambiguous native series identity',call.=FALSE)
  at<-if(length(hits))hits[[1L]] else i
  if(at%in%occupied)stop('Duplicate native series identity assignment',call.=FALSE)
  occupied<-c(occupied,at);aligned[at]<-list(part)
 }
 aligned
}

# Presentation resolution does not re-admit authored geometry or extension types.
# Already-owned matrix payloads and types absent from the 2D schema are opaque.
# The engine/registered extension still owns support; this confers no qualification.
.vi_native_resolve <- function(option,user=list(),theme=NULL) {
 base<-option
 # Reuse the owner's axis/grid component merge for sparse GL presentation.
 # The 2D schema remains unchanged; authored GL geometry stays opaque below.
 for(key in intersect(c("xAxis3D","yAxis3D","zAxis3D","grid3D"),intersect(names(base),names(user)))) {
  if(is.null(user[[key]])||inherits(user[[key]],c("vi_null","vi_clear","vi_replace")))next
  alias<-if(key=="grid3D")"grid" else "xAxis"
  resolved<-.vi_basis_resolve(defaults=stats::setNames(list(base[[key]]),alias),user=stats::setNames(list(user[[key]]),alias),allow_unknown=TRUE,validate=FALSE,option_only=TRUE)$option[[alias]]
  base[key]<-list(resolved);user[[key]]<-NULL
 }
 # A visualMap patch can contain seriesIndex. Never partially match it as series.
 saved<-list();series<-.vi_config_components(base[["series"]])
 known<-names(.vi_cfg_header()$series_types)
 patches<-.vi_native_series_align(series,user[["series"]])

 for(i in seq_along(series)) {
  source<-series[[i]];opaque<-is.character(source$type)&&!source$type%in%known
  matrix<-!is.null(dim(source$data))
  if(opaque||matrix) {
   saved[[as.character(i)]]<-list(data=if(matrix)source$data else NULL,matrix=matrix,type=source$type,id=source$id,opaque=opaque,restore_type=!(length(patches)>=i&&!is.null(patches[[i]]$type)&&!identical(patches[[i]]$type,source$type)))
   if(matrix)series[[i]]$data<-NULL
   if(opaque) {
    series[[i]]$type<-NULL
    if(!length(series[[i]]))series[[i]]<-list(type="custom")
    if(length(patches)>=i&&identical(patches[[i]]$type,source$type)){
     patches[[i]]$type<-NULL
     if(!length(patches[[i]]))patches[[i]]<-list(type="custom")
    }
   }
  }
 }
 patch_types<-list()
 for(i in seq_along(patches))if(is.character(patches[[i]]$type)&&!patches[[i]]$type%in%known) {
  patch_types[[as.character(i)]]<-patches[[i]]$type
  patches[[i]]$type<-"custom"
 }
 if(length(saved))base$series<-series
 if(length(patches))user$series<-patches
 result<-.vi_basis_resolve(defaults=base,user=user,theme=theme,allow_unknown=TRUE,validate=FALSE,option_only=TRUE)$option
 for(n in names(saved)) {
  i<-as.integer(n);source<-saved[[n]]
  if(length(result$series)<i||!identical(result$series[[i]]$id,source$id))next
  if(source$opaque&&source$restore_type&&(is.null(result$series[[i]]$type)||identical(result$series[[i]]$type,"custom")))result$series[[i]]$type<-source$type
  explicit<-length(patches)>=i&&"data"%in%names(patches[[i]])
  if(source$matrix&&!explicit&&identical(result$series[[i]]$type,source$type))result$series[[i]]$data<-source$data
 }
 for(n in names(patch_types)) {
  i<-as.integer(n)
  if(length(result$series)>=i&&identical(result$series[[i]]$type,"custom"))result$series[[i]]$type<-patch_types[[n]]
 }
 result
}

.vi_presentation_merge <- function(base,patch) {
 if(!length(base))return(patch)
 if(!length(patch))return(base)
 .vi_native_resolve(base,user=patch)
}
