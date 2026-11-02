# Theme-owned visual channel over the already admitted Y role. The native
# admission check sees this generated structure before caller options resolve.
.vi_theme_value_option <- function(chart,option,palette=NULL) {
 colors<-chart$specification$theme_value$colors
 if(length(colors)&&!is.null(palette))colors<-palette
 ss<-.vi_config_components(option$series)
 if(!length(colors)||length(ss)!=1L||!identical(ss[[1L]]$type,"line")||!is.null(ss[[1L]]$areaStyle))return(option)
 y<-ss[[1L]]$encode$y
 if(!is.character(y)||length(y)!=1L)return(option)
 values<-chart$prepared$data[[y]]
 if(!is.numeric(values))return(option)
 values<-values[is.finite(values)]
 if(!length(values))return(option)
 option$visualMap<-list(id="vi-theme-value",show=FALSE,type="continuous",dimension=match(y,names(chart$prepared$data))-1L,seriesIndex=0L,min=min(values),max=max(values),inRange=list(color=colors))
 option
}
