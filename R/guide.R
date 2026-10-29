# Presentation roles use only the first supplied observation of each state.
.vi_guide_chart <- function(out,data,guide) {
 if(is.null(guide))return(out)
 if(!is.list(guide)||is.null(names(guide))||!length(guide)||anyDuplicated(names(guide))||any(!names(guide)%in%c("heading","text","xlim","ylim")))
  stop("VI_GUIDE: heading/text/xlim/ylim column mappings required",call.=FALSE)
 for(role in names(guide)) {
  names<-guide[[role]];count<-if(role%in%c("xlim","ylim"))2L else 1L
  if(!is.character(names)||length(names)!=count||anyNA(names)||any(!nzchar(names))||any(!names%in%colnames(data)))
   stop("VI_GUIDE: text roles name one existing column; limits name two",call.=FALSE)
 }
 if(!nrow(data))return(out)
 original<-list(options=out$specification$options,configuration=out$specification$configuration)
 option<-vi_plot_option(out);cue<-character();patch<-list()
 for(role in names(guide)) {
  cols<-guide[[role]]
  if(role%in%c("heading","text")) {
   value<-data[[cols]][1L]
   if(is.na(value))next
   if(!is.character(value))stop("VI_GUIDE: heading/text values require text or missing",call.=FALSE)
   if(nzchar(value))cue[role]<-value
  } else {
   raw<-lapply(cols,function(n)data[[n]][1L])
   if(any(!vapply(raw,is.numeric,logical(1))))stop("VI_GUIDE: viewport values must be numeric",call.=FALSE)
   values<-unlist(raw,use.names=FALSE)
   if(all(is.na(values)))next
   if(anyNA(values)||any(!is.finite(values))||values[1]>=values[2])stop("VI_GUIDE: supplied viewport limits must be finite and increasing",call.=FALSE)
   axis<-paste0(substr(role,1,1),"Axis");axes<-option[[axis]]
   if(is.null(axes)||length(axes)!=1L)stop("VI_GUIDE: choose one existing Cartesian axis for supplied viewport",call.=FALSE)
   axes[[1]]$min<-values[1];axes[[1]]$max<-values[2];axes[[1]]$axisLabel$showMinLabel<-FALSE;axes[[1]]$axisLabel$showMaxLabel<-FALSE;option[[axis]]<-axes;patch[[axis]]<-axes
  }
 }
 if(length(cue)) {
  text<-unname(cue[intersect(c("heading","text"),names(cue))]);context<-option$title$subtext
  option$title$subtext<-paste(c(text,context),collapse="\n")
  option$title$subtextStyle$lineHeight<-19;option$title$subtextStyle$fontSize<-12;option$title$subtextStyle$width<-600;option$title$subtextStyle$overflow<-"break";option$title$subtextStyle$align<-"left"
  option$title$left<-20;option$title$right<-20
  patch$media<-c(option$media,list(list(query=list(maxWidth=440),option=list(title=list(subtextStyle=list(width=300)),grid=list(top=205)))))
  patch$title<-option$title;patch$grid<-list(top=max(125,if(is.numeric(option$grid$top))option$grid$top else 0))
 }
 # Reuse existing native presentation precedence and retained compiler.
 out<-vi_customize(out,native=patch)
 attr(out,"vi_guide_original_options")<-original
 out
}
