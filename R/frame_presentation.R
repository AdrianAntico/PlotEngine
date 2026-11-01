# Small presentation overlays. Supplied observations never enter this protocol.
.vi_style_shape <- function(option) {
 ss<-.vi_config_components(option$series)
 list(series=lapply(ss,function(s)s[c("type","id","coordinateSystem")]),
      axes=lapply(option[intersect(names(option),c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D","grid","grid3D"))],function(x)length(.vi_config_components(x))))
}
# Axis stroke dash is presentation. Axis, series, and component type stay structural.
.vi_style_stroke_path <- function(path) {
 if(length(path)&&path[[1]]=="media")return(length(path)>=4L&&grepl("^[0-9]+$",path[[2]])&&path[[3]]=="option"&&.vi_style_stroke_path(path[-seq_len(3L)]))
 if(!length(path)||!path[[1]]%in%c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D"))return(FALSE)
 p<-path[-1L]
 if(length(p)&&grepl("^[0-9]+$",p[[1]]))p<-p[-1L]
 length(p)==3L&&p[[1]]%in%c("axisLine","splitLine","minorSplitLine","axisTick","minorTick")&&p[[2]]=="lineStyle"&&p[[3]]=="type"
}
.vi_style_safe_path <- function(path) {
 if(length(path)&&path[[1]]=="media")return(length(path)>=4L&&grepl("^[0-9]+$",path[[2]])&&path[[3]]=="option"&&.vi_style_safe_path(path[-seq_len(3L)]))
 roots<-c("title","legend","tooltip","grid","grid3D","xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D","color","backgroundColor","textStyle","aria","animation","animationDuration","animationEasing","visualMap","dataZoom","toolbox","series")
 if(!length(path)||!path[[1]]%in%roots)return(FALSE)
 if(path[[1]]=="series")return(length(path)>=3L&&path[[3]]%in%c("itemStyle","lineStyle","areaStyle","label","labelLayout","emphasis","blur","select","symbolSize","symbol","showSymbol","smooth","barWidth","barMaxWidth","barMinWidth","opacity"))
 if(.vi_style_stroke_path(path))return(TRUE)
 # Data and component identities remain owned by the supplied chart.
 !any(path%in%c("data","source","dimensions","encode","id","type","coordinateSystem","seriesIndex","dimension","gridIndex","gridId","xAxisIndex","xAxisId","yAxisIndex","yAxisId","polarIndex","polarId"))
}
.vi_style_delta <- function(before,after) {
 ops<-list();safe<-TRUE
 # ECharts accepts one axis or grid as either an object or a one-element array.
 # Compare those forms as the same component so a formatter edit stays a style op.
 components<-c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D","grid","grid3D","visualMap","dataZoom","angleAxis","radiusAxis","singleAxis","parallelAxis","radar")
 walk<-function(a,b,path=character(),a_present=TRUE,b_present=TRUE) {
  if(a_present&&b_present&&length(path)==1L&&path[[1]]%in%components) {
   a_obj<-is.list(a)&&!is.null(names(a))&&all(nzchar(names(a)))
   b_obj<-is.list(b)&&!is.null(names(b))&&all(nzchar(names(b)))
   if(a_obj&&is.list(b)&&is.null(names(b))&&length(b)==1L)b<-b[[1L]]
   if(b_obj&&is.list(a)&&is.null(names(a))&&length(a)==1L)a<-a[[1L]]
  }
  if(a_present&&b_present&&identical(a,b,num.eq=FALSE))return(invisible(NULL))
  # Descend objects and same-size component arrays, never observations.
  if(a_present&&b_present&&is.list(a)&&is.list(b)&&!inherits(a,c("JS_EVAL","vi_null"))&&!inherits(b,c("JS_EVAL","vi_null"))&&
     ((!is.null(names(a))&&!is.null(names(b)))||(is.null(names(a))&&is.null(names(b))&&length(a)==length(b)))) {
   named<-!is.null(names(a));ks<-if(named)union(names(a),names(b)) else as.character(seq_along(a)-1L)
   for(k in ks){ia<-if(named)k else as.integer(k)+1L;pa<-if(named)k%in%names(a) else TRUE;pb<-if(named)k%in%names(b) else TRUE
    walk(if(pa)a[[ia]] else NULL,if(pb)b[[ia]] else NULL,c(path,k),pa,pb)}
  } else {
   inner<-path;if(length(inner)&&inner[[1]]=="media")inner<-inner[-seq_len(3L)]
   axis_type<-length(inner)&&inner[[1]]%in%c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D")
   blocked<-c("data","source","dimensions","encode","datasetIndex","coordinateSystem","seriesIndex","id","gridIndex","gridId","xAxisIndex","xAxisId","yAxisIndex","yAxisId","polarIndex","polarId",if(axis_type)"type")
   unsafe_value<-function(v)is.list(v)&&!inherits(v,"JS_EVAL")&&(any(names(v)%in%blocked)||any(vapply(v,unsafe_value,logical(1))))
   stroke_value<-.vi_style_stroke_path(path)&&b_present&&!(is.character(b)&&length(b)==1L&&!is.na(b)&&b%in%c("solid","dashed","dotted"))
   if(!.vi_style_safe_path(path)||unsafe_value(b)||stroke_value){safe<<-FALSE;return(invisible(NULL))}
   op<-list(path=as.list(path),remove=!b_present);if(b_present)op["value"]<-list(b)
   ops[[length(ops)+1L]]<<-op
  }
 }
 walk(before,after)
 if(safe)ops else NULL
}
.vi_style_combine <- function(prior,ops) {
 for(op in ops){path<-unlist(op$path,use.names=FALSE)
  prior<-Filter(function(old){p<-unlist(old$path,use.names=FALSE);!(length(p)>=length(path)&&identical(p[seq_along(path)],path))},prior)
  prior[[length(prior)+1L]]<-op
 }
 prior
}
.vi_style_hook <- "function(el,x,data){VisualizationIntelligence.restyleFrames(el,data.wire);}"
.vi_style_widget <- function(widget,initial) {
 frames<-which(vapply(widget$jsHooks$render,function(h)identical(h$code,"function(el,x,data){VisualizationIntelligence.registerFrames(el,data.wire,x);}"),logical(1)))
 if(length(frames)!=1L||!isTRUE(attr(widget$jsHooks$render[[frames]],"vi_uniform_shape")))return(NULL)
 if(!identical(.vi_style_shape(widget$x$option),.vi_style_shape(initial$option)))return(NULL)
 ops<-.vi_style_delta(widget$x$option,initial$option);if(is.null(ops))return(NULL)
 # Callback/engine changes use the complete owned rebinding path.
 allowed<-c("theme","registerTheme")
 if(!identical(widget$x$controls[setdiff(names(widget$x$controls),allowed)],initial$controls[setdiff(names(initial$controls),allowed)]))return(NULL)
 controls<-initial$controls[allowed]
 at<-which(vapply(widget$jsHooks$render,function(h)identical(h$code,.vi_style_hook),logical(1)))
 prior<-if(length(at))attr(widget$jsHooks$render[[at]],"vi_style_ops") else list()
 ops<-.vi_style_combine(prior,ops)
 hook<-list(code=.vi_style_hook,data=list(wire=.vi_live_wire(list(contract="visualizationintelligence.update",version="1.0.0",op="frame_style",ops=ops,controls=controls))))
 attr(hook,"vi_style_ops")<-ops;attr(hook,"vi_style_controls")<-controls;attr(hook,"vi_style_intent")<-attr(initial,"vi_presentation_native")
 if(length(at))widget$jsHooks$render[[at]]<-hook else widget$jsHooks$render[[length(widget$jsHooks$render)+1L]]<-hook
 widget$x<-initial;widget
}

.vi_style_apply_r <- function(option,ops) {
 set<-function(x,path,op){key<-path[[1]];at<-if(is.null(names(x))&&grepl("^[0-9]+$",key))as.integer(key)+1L else key
  if(length(path)==1L){if(isTRUE(op$remove))x[at]<-NULL else x[at]<-list(op$value)} else x[at]<-list(set(x[[at]],path[-1L],op));x}
 for(op in ops)option<-set(option,unlist(op$path,use.names=FALSE),op)
 option
}
