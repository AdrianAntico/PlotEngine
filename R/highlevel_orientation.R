# Category media is built before the axis swap. Move it onto the category axis
# and keep long names horizontal in the left margin.
.vi_orient_media <- function(media) {
  if (!length(media)) return(media)
  lapply(media, function(m) {
    opt <- m$option
    if (!is.list(opt)) return(m)
    x <- opt$xAxis
    y <- opt$yAxis
    opt$xAxis <- y
    opt$yAxis <- x
    ya <- opt$yAxis
    if (is.list(ya) && is.list(ya$axisLabel) && is.numeric(ya$axisLabel$rotate)) {
      gap <- if (is.numeric(ya$nameGap) && length(ya$nameGap) == 1L) ya$nameGap else 120
      opt$yAxis <- list(
        nameGap = 12L,
        axisLabel = list(
          width = 128L, overflow = "break", lineHeight = 14L, hideOverlap = FALSE,
          margin = 4L, fontSize = 11L, formatter = .vi_category_plain_formatter()
        )
      )
      if (is.list(opt$grid)) {
        opt$grid$left <- as.integer(min(176L, max(132L, gap)))
        if (is.numeric(opt$grid$bottom) && opt$grid$bottom < 48) opt$grid$bottom <- NULL
      }
    } else if (is.list(ya) && is.list(ya$axisLabel) && identical(ya$axisLabel$overflow, "break")) {
      ya$axisLabel$formatter <- .vi_category_plain_formatter()
      ya$axisLabel$hideOverlap <- FALSE
      opt$yAxis <- ya
      width <- ya$axisLabel$width
      if (is.list(opt$grid)) {
        reserve <- if (is.numeric(width) && length(width) == 1L) as.integer(width + 36L) else 120L
        current <- if (is.numeric(opt$grid$left) && length(opt$grid$left) == 1L) opt$grid$left else 8
        opt$grid$left <- as.integer(max(current, reserve))
        if (is.numeric(opt$grid$bottom)) opt$grid$bottom <- NULL
      }
    }
    opt <- opt[!vapply(opt, is.null, logical(1L))]
    m$option <- opt
    m
  })
}
# A display-coordinate adapter: supplied data, identities and values stay unchanged.
.vi_orient_option <- function(option,orientation=NULL,native=list()) {
 if(is.null(orientation)||orientation=="vertical")return(option)
 series<-.vi_config_components(option$series)
 if(any(!vapply(series,function(s)s$type%in%c("bar","line","scatter"),logical(1))))stop("VI_ORIENTATION: horizontal orientation supports Cartesian bar/line/scatter layers",call.=FALSE)
 category<-option$xAxis;option$xAxis<-option$yAxis;option$yAxis<-category
 option$xAxis<-lapply(.vi_config_components(option$xAxis),function(a){if(!is.null(a$position))a$position<-if(a$position=="right")"top" else "bottom";a})
 option$yAxis<-lapply(.vi_config_components(option$yAxis),function(a){a$position<-"left";a})
 for(i in seq_along(series)) {
  s<-series[[i]]
  xa<-s$xAxisIndex;ya<-s$yAxisIndex;s$xAxisIndex<-if(is.null(ya))0L else ya;s$yAxisIndex<-if(is.null(xa))0L else xa
  if(!is.null(s$encode)){x<-s$encode$x;s$encode$x<-s$encode$y;s$encode$y<-x}
  else if(length(s$data))s$data<-lapply(s$data,function(r){record<-is.list(r)&&!is.null(r$value);v<-if(record)r$value else r;if(length(v)>=2L)v[c(1L,2L)]<-v[c(2L,1L)];if(record){r$value<-v;r}else v})
  series[[i]]<-s
 }
 option$series<-series
 if(length(option$dataZoom))option$dataZoom<-lapply(.vi_config_components(option$dataZoom),function(z){
  if(isTRUE(z$viNavLiteral))return(z)
  x<-z$xAxisIndex;z$xAxisIndex<-if(is.null(z$yAxisIndex))list() else z$yAxisIndex;z$yAxisIndex<-if(is.null(x))0L else x;z$orient<-"vertical"
  if(identical(z$type,"slider")){z$left<-NULL;z$right<-2;z$top<-60;z$bottom<-50;z$height<-NULL;z$width<-18}
  z
 })
 option$media <- .vi_orient_media(option$media)
 if(length(native)) {
  after<-.vi_basis_resolve(defaults=option,user=native,allow_unknown=TRUE,validate=TRUE)$option
  .vi_config_mapping_check(option,after);option<-after
 }
 option
}
