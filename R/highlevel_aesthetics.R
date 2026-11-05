# Native visual encodings of supplied columns, not analytical transformations.
.vi_aesthetic_names <- c("color_by","size_by","label_by","tooltip_fields","color_limits","size_limits","size_range","color_scale")
.vi_aesthetic_option <- function(option,chart) {
 a<-chart$specification$aesthetics
 if(is.null(a)||all(vapply(a[c("color_by","size_by","label_by","tooltip_fields")],is.null,logical(1))))return(option)
 if(!is.null(chart$specification$group)||!is.null(option$dataset)||!chart$specification$kind%in%c("cartesian","bars"))
  stop("VI_AESTHETICS: column mappings require a direct primary-table Cartesian chart",call.=FALSE)
 d<-chart$prepared$data
 for(n in c("color_by","size_by","label_by"))if(!is.null(a[[n]])){.vi_parameter_text(a[[n]],n,FALSE);.vi_columns(d,a[[n]],n)}
 if(!is.null(a$tooltip_fields)){if(!is.character(a$tooltip_fields)||anyNA(a$tooltip_fields)||anyDuplicated(a$tooltip_fields))stop("VI_AESTHETICS: tooltip_fields requires distinct column names",call.=FALSE);.vi_columns(d,a$tooltip_fields,"tooltip_fields",empty=TRUE)}
 series<-.vi_config_components(option$series);targets<-which(vapply(series,function(s)is.null(s$data)&&is.null(s$nodes)&&!is.null(s$encode),logical(1)))
 if(!length(targets))stop("VI_AESTHETICS: mapped dataset series required",call.=FALSE)
 for(i in targets){
  if(!is.null(a$label_by)){
   series[[i]]$encode$label<-a$label_by
   asked<-chart$specification$configuration$labels$show
   series[[i]]$label$show<-if(identical(asked,FALSE))FALSE else isTRUE(asked)||nrow(d)<=24L
   if(is.null(series[[i]]$labelLayout))series[[i]]$labelLayout<-list(hideOverlap=TRUE)
  }
  if(!is.null(a$tooltip_fields))series[[i]]$encode$tooltip<-as.list(a$tooltip_fields)
 }
 maps<-list()
 extent<-function(column,limits,field){
  v<-d[[column]]
  if(!is.numeric(v)||!is.null(attr(v,"class")))stop(paste0("VI_AESTHETICS: ",field," requires a numeric column"),call.=FALSE)
  if(!is.null(limits)){if(!is.numeric(limits)||length(limits)!=2L||anyNA(limits)||any(!is.finite(limits))||limits[1]>limits[2])stop(paste0("VI_AESTHETICS: ",field," limits require two ordered finite display bounds"),call.=FALSE);return(limits)}
  # One display extent pass; explicit bounds avoid it. Values stay unchanged.
  if(!length(v))return(c(0,1))
  z<-suppressWarnings(range(v,na.rm=TRUE,finite=TRUE));if(any(!is.finite(z)))c(0,1) else z
 }
 if(!is.null(a$color_by)){
  v<-d[[a$color_by]];colors<-a$color_scale
  if(is.null(colors))colors<-chart$specification$configuration$palette
  if(!is.null(colors)&&(!is.character(colors)||!length(colors)||anyNA(colors)))stop("VI_AESTHETICS: color_scale requires colors",call.=FALSE)
  m<-list(id="vi-color",dimension=match(a$color_by,names(d))-1L,seriesIndex=as.list(targets-1L))
  if(is.numeric(v)&&is.null(attr(v,"class"))){
   z<-extent(a$color_by,a$color_limits,"color_by");m$type<-"continuous";m$min<-z[1];m$max<-z[2]
   m$orient<-"horizontal";m$left<-"center";m$right<-"auto";m$top<-"auto";m$bottom<-16
   m$itemWidth<-12;m$itemHeight<-168;m$calculable<-TRUE
  }
  else if(is.character(v)||is.factor(v)||is.logical(v)){
   m$type<-"piecewise";m$categories<-as.list(if(is.factor(v))base::levels(v) else unique(v[!is.na(v)]))
   if(length(m$categories)<=8L){m$orient<-"horizontal";m$left<-"center";m$right<-"auto";m$top<-"auto";m$bottom<-12}
   else {m$orient<-"vertical";m$right<-8;m$left<-"auto";m$top<-"middle";m$bottom<-"auto"}
  }
  else stop("VI_AESTHETICS: color_by requires numeric, categorical or logical data",call.=FALSE)
  if(!is.null(colors))m$inRange<-list(color=colors)
  maps[[length(maps)+1L]]<-m
 }
 if(!is.null(a$size_by)){
  scatter<-targets[vapply(series[targets],function(s)identical(s$type,"scatter"),logical(1))]
  if(!length(scatter))stop("VI_AESTHETICS: size_by requires a scatter layer",call.=FALSE)
  sizes<-a$size_range;if(is.null(sizes))sizes<-c(6,24)
  if(!is.numeric(sizes)||length(sizes)!=2L||anyNA(sizes)||any(!is.finite(sizes))||any(sizes<0)||sizes[1]>sizes[2])stop("VI_AESTHETICS: size_range requires two ordered nonnegative sizes",call.=FALSE)
  z<-extent(a$size_by,a$size_limits,"size_by")
  maps[[length(maps)+1L]]<-list(id="vi-size",type="continuous",dimension=match(a$size_by,names(d))-1L,seriesIndex=as.list(scatter-1L),show=FALSE,min=z[1],max=z[2],inRange=list(symbolSize=as.list(sizes)))
 }
 option$series<-series;if(length(maps))option$visualMap<-maps
 color_map<-Filter(function(m)identical(m$id,"vi-color"),maps)
 if(length(color_map)&&is.list(option$grid)&&!is.null(names(option$grid))) {
  native_grid<-chart$specification$configuration$native$grid
  if(identical(color_map[[1L]]$orient,"vertical")) {
   if(is.null(native_grid$right))option$grid$right<-max(if(is.numeric(option$grid$right))option$grid$right else 0,128)
  } else if(is.null(native_grid$bottom))option$grid$bottom<-max(if(is.numeric(option$grid$bottom))option$grid$bottom else 0,112)
 }
 option
}

.vi_aesthetic_dataset <- function(option,chart) {
 a<-chart$specification$aesthetics;if(is.null(a)||is.null(option$dataset))return(option)
 dimensions<-unlist(option$dataset$dimensions,use.names=FALSE)
 if(!is.character(dimensions))return(option)
 native<-chart$specification$configuration$native$visualMap
 if(!is.null(native))return(option) # Explicit native dimensions retain the full table order.
 maps<-.vi_config_components(option$visualMap)
 for(i in seq_along(maps)){key<-switch(maps[[i]]$id,"vi-color"=a$color_by,"vi-size"=a$size_by,NULL)
  if(!is.null(key)){at<-match(key,dimensions);if(is.na(at))stop("VI_AESTHETICS: transported display dimension missing",call.=FALSE);maps[[i]]$dimension<-at-1L}}
 if(length(maps))option$visualMap<-maps;option
}
