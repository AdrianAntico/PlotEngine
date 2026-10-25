# Presentation resolution does not re-admit authored geometry or extension types.
# Already-owned matrix payloads and types absent from the 2D schema are opaque.
# The engine/registered extension still owns support; this confers no qualification.
.vi_native_resolve <- function(option,user=list(),theme=NULL) {
 base<-option;saved<-list();series<-.vi_config_components(base$series)
 patches<-.vi_config_components(user$series);known<-vi_config_schema()$series_types
 for(i in seq_along(series)) {
  source<-series[[i]];opaque<-is.character(source$type)&&!source$type%in%known
  matrix<-!is.null(dim(source$data))
  if(opaque||matrix) {
   saved[[as.character(i)]]<-list(data=if(matrix)source$data else NULL,matrix=matrix,type=source$type,id=source$id,opaque=opaque)
   if(matrix)series[[i]]$data<-NULL
   if(opaque) {
    series[[i]]$type<-NULL
    if(length(patches)>=i&&identical(patches[[i]]$type,source$type)){
     patches[[i]]$type<-NULL
     if(!length(patches[[i]]))patches[[i]]<-stats::setNames(list(),character())
    }
   }
  }
 }
 if(length(saved))base$series<-series
 if(length(patches))user$series<-patches
 result<-vi_resolve_config(defaults=base,user=user,theme=theme,allow_unknown=TRUE)$option
 for(n in names(saved)) {
  i<-as.integer(n);source<-saved[[n]]
  if(length(result$series)<i||!identical(result$series[[i]]$id,source$id))next
  if(source$opaque&&is.null(result$series[[i]]$type))result$series[[i]]$type<-source$type
  explicit<-length(patches)>=i&&"data"%in%names(patches[[i]])
  if(source$matrix&&!explicit&&identical(result$series[[i]]$type,source$type))result$series[[i]]$data<-source$data
 }
 result
}
