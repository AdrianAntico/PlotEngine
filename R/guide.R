# Presentation roles use only the first supplied observation of each state.
.vi_guide_option <- function(option,data,guide) {
 if(is.null(guide))return(option)
 if(!is.list(guide)||is.null(names(guide))||!length(guide)||anyDuplicated(names(guide))||any(!names(guide)%in%c("heading","text","xlim","ylim","point")))
  stop("VI_GUIDE: heading/text/xlim/ylim/point column mappings required",call.=FALSE)
 for(role in names(guide)) {
  names<-guide[[role]];count<-if(role=="point")3L else if(role%in%c("xlim","ylim"))2L else 1L
  if(!is.character(names)||length(names)!=count||anyNA(names)||any(!nzchar(names))||any(!names%in%colnames(data)))
   stop("VI_GUIDE: text roles name one existing column; limits two; point [x,y,text]",call.=FALSE)
 }
 if(!nrow(data))return(option)
 cue<-character()
 for(role in c(intersect(c("xlim","ylim"),names(guide)),setdiff(names(guide),c("xlim","ylim")))) {
  cols<-guide[[role]]
  if(role%in%c("heading","text")) {
   value<-data[[cols]][1L]
   if(is.na(value))next
   if(!is.character(value))stop("VI_GUIDE: heading/text values require text or missing",call.=FALSE)
   if(nzchar(value))cue[role]<-value
  } else if(role=="point") {
   raw<-lapply(cols,function(n)data[[n]][1L])
   if(all(vapply(raw,function(z)length(z)==1L&&is.na(z),logical(1))))next
   if(any(!vapply(raw[1:2],function(z)is.numeric(z)&&is.null(attr(z,"class"))&&length(z)==1L&&!is.na(z)&&is.finite(z),logical(1)))||!is.character(raw[[3]])||is.na(raw[[3]]))
    stop("VI_GUIDE: point requires finite numeric x/y and literal text, or all missing",call.=FALSE)
   for(axis in c("xAxis","yAxis")) {
    a<-option[[axis]];if(!is.null(names(a)))a<-list(a)
    if(length(a)!=1L||is.null(a[[1]])||(!is.null(a[[1]]$type)&&a[[1]]$type!="value"))stop("VI_GUIDE: point requires one numeric Cartesian x/y axis",call.=FALSE)
   }
   if(!length(option$series))stop("VI_GUIDE: point requires an existing drawing series",call.=FALSE)
   fraction<-function(axis,value) {
    a<-option[[axis]];if(is.null(names(a)))a<-a[[1L]];lo<-a$min;hi<-a$max
    if(is.numeric(lo)&&length(lo)==1L&&is.finite(lo)&&is.numeric(hi)&&length(hi)==1L&&is.finite(hi)&&hi>lo)(value-lo)/(hi-lo) else .5
   }
   fx<-fraction("xAxis",raw[[1L]]);fy<-fraction("yAxis",raw[[2L]])
   placement<-if(fx<.25)"right" else if(fx>.75)"left" else if(fy>.75)"bottom" else "top"
   # Resolve from the existing chart appearance; native point styles win below.
   ink<-option$tooltip$textStyle$color
   if(is.null(ink))ink<-option$textStyle$color
   if(is.null(ink))ink<-"#172b4d"
   paper<-option$tooltip$backgroundColor
   if(is.null(paper))paper<-option$backgroundColor
   if(is.null(paper))paper<-"rgba(255,255,255,0.96)"
   accent<-option$tooltip$borderColor
   if(is.null(accent))accent<-"#d97706"
   point<-list(name=raw[[3]],coord=vi_array(raw[1:2]),symbol="circle",symbolSize=9,
    itemStyle=list(color=accent),label=list(show=TRUE,formatter="{b}",position=placement,distance=10,
    color=ink,backgroundColor=paper,borderColor=accent,borderWidth=1,
    borderRadius=6,padding=vi_array(c(6,9)),fontSize=12,lineHeight=18,width=200,overflow="break"))
   if(!is.null(option$textStyle$fontFamily))point$label$fontFamily<-option$textStyle$fontFamily
   marks<-option$series[[1]]$markPoint
   if(!is.null(marks$symbolSize))point$symbolSize<-marks$symbolSize
   if(!is.null(marks$symbol))point$symbol<-marks$symbol
   if(!is.null(marks$label))point$label<-.vi_object_merge(point$label,marks$label)
   point$label$formatter<-"{b}"
   if(!is.null(marks$itemStyle))point$itemStyle<-.vi_object_merge(point$itemStyle,marks$itemStyle)
   option$series[[1]]$markPoint$data<-c(marks$data,list(point))
  } else {
   raw<-lapply(cols,function(n)data[[n]][1L])
   if(any(!vapply(raw,is.numeric,logical(1))))stop("VI_GUIDE: viewport values must be numeric",call.=FALSE)
   values<-unlist(raw,use.names=FALSE)
   if(all(is.na(values)))next
   if(anyNA(values)||any(!is.finite(values))||values[1]>=values[2])stop("VI_GUIDE: supplied viewport limits must be finite and increasing",call.=FALSE)
   axis<-paste0(substr(role,1,1),"Axis");axes<-option[[axis]];single<-!is.null(names(axes));if(single)axes<-list(axes)
   if(is.null(axes)||length(axes)!=1L)stop("VI_GUIDE: choose one existing Cartesian axis for supplied viewport",call.=FALSE)
   axes[[1]]$min<-values[1];axes[[1]]$max<-values[2];axes[[1]]$axisLabel$showMinLabel<-FALSE;axes[[1]]$axisLabel$showMaxLabel<-FALSE;option[[axis]]<-if(single)axes[[1L]] else axes
  }
 }
 if(length(cue)) {
  text<-unname(cue[intersect(c("heading","text"),names(cue))]);context<-option$title$subtext
  option$title$subtext<-paste(c(text,context),collapse="\n")
  # Existing renderer fits an unmeasured caption; explicit native widths win.
  option$title$subtextStyle$lineHeight<-19;option$title$subtextStyle$fontSize<-12;option$title$subtextStyle$overflow<-"break";option$title$subtextStyle$align<-"left"
  option$title$left<-20;option$title$right<-20
  option$media<-c(option$media,list(list(query=list(maxWidth=440),option=list(grid=list(top=205)))))
  option$grid$top<-max(125,if(is.numeric(option$grid$top))option$grid$top else 0)
 }
 # Modify native presentation only; the existing compiler owns data and callbacks.
 option
}
