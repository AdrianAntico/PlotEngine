.vi_quickstart_defaults <- function(option,rows,zoom=NULL,native=list(),legend_auto=TRUE,quiet=FALSE,legend_bottom=FALSE,paper=NULL,table=NULL,y_locked=FALSE) {
 if(!length(option$xAxis)||!length(option$yAxis))return(list())
 ss<-.vi_config_components(option$series);cart<-vapply(ss,function(s)s$type%in%c("bar","line","scatter","candlestick"),logical(1))
 if(!any(cart))return(list())
 # Grouped sources already exist in the compiled option: inspect lengths only.
 if(length(option$dataset)) {
  datasets<-.vi_config_components(option$dataset)
  counts<-vapply(datasets,function(d){z<-d$source;if(is.list(z)&&length(z)&&!is.null(names(z)))length(z[[1L]]) else if(is.matrix(z))nrow(z) else rows},numeric(1))
  if(length(counts))rows<-max(counts)
 }
 if(!length(option$dataset)&&length(ss)&&all(vapply(ss,function(s)!is.null(s$data),logical(1))))rows<-max(vapply(ss,function(s)length(s$data),integer(1)))
 dense<-rows>240L&&any(vapply(ss,function(s)identical(s$type,"line"),logical(1)))
 pure_scatter<-length(ss)&&all(vapply(ss,function(s)identical(s$type,"scatter"),logical(1)))
 if(!is.character(paper)||length(paper)!=1L||is.na(paper)||!nzchar(paper))paper<-"#ffffff"
 patch<-list(tooltip=list(confine=TRUE,borderWidth=0,padding=vi_array(c(12,16))),toolbox=list(show=TRUE,right=20,top=18,itemSize=15,feature=list(saveAsImage=list(title="Save image",pixelRatio=2))))
 if(!quiet) {
  patch$tooltip$axisPointer<-list(type="cross")
  patch$toolbox$top<-74;patch$toolbox$itemSize<-17;patch$toolbox$itemGap<-10
  patch$grid<-list(top=126)
 }
 if(pure_scatter&&is.null(native$tooltip$axisPointer))patch$tooltip$axisPointer<-list(type="cross")
 # NULL, TRUE and "x" keep the existing horizontal pair. "y" and "both" replace it.
 if(dense&&(is.null(zoom)||isTRUE(zoom)||identical(zoom,"x"))) {
  patch$dataZoom<-list(list(type="inside",filterMode="none",xAxisIndex=0L),list(type="slider",filterMode="none",xAxisIndex=0L,height=22,bottom=12))
  patch$grid<-list(bottom=96)
  if(legend_auto&&is.null(native$legend))patch$legend<-list(top="auto",bottom=50)
  patch$toolbox$feature$dataZoom<-list(title=list(zoom="Select range",back="Previous range"),yAxisIndex="none",filterMode="none")
 }
 # A modest line or area keeps the horizontal navigator on the first call.
 # Width queries still belong to bars and candles. More than eight series stay quiet.
 line_family<-length(ss)>=1L&&length(ss)<=8L&&all(vapply(ss,function(s)identical(s$type,"line"),logical(1)))
 first_x<-FALSE
 if(line_family&&is.null(zoom)&&!quiet&&is.null(native$dataZoom)&&is.null(native$media)) {
  patch$dataZoom<-list(
    list(id="vi-nav-x-inside",type="inside",filterMode="none",xAxisIndex=0L),
    list(id="vi-nav-x-slider",type="slider",filterMode="none",xAxisIndex=0L,height=22,bottom=12))
  if(is.null(patch$grid))patch$grid<-list()
  patch$grid$bottom<-96
  if(legend_auto&&is.null(native$legend))patch$legend<-list(top="auto",bottom=50)
  patch$toolbox$feature$dataZoom<-list(show=TRUE,title=list(zoom="Select range",back="Previous range"),yAxisIndex="none",filterMode="none")
  if(is.null(native$toolbox$feature$restore))patch$toolbox$feature$restore<-list(title="Reset view")
  first_x<-TRUE
 }
 axes<-.vi_zoom_explicit_axes(zoom)
 if(!is.null(axes)) {
  parts<-list()
  if("x"%in%axes) {
   xpair<-vi_zoom_options()$dataZoom
   for(i in seq_along(xpair)) { if(is.null(xpair[[i]]$filterMode))xpair[[i]]$filterMode<-"none"; xpair[[i]]$viNavLiteral<-TRUE }
   parts<-c(parts,xpair)
   if(is.null(patch$grid))patch$grid<-list()
   patch$grid$bottom<-96
   if(legend_auto&&is.null(native$legend))patch$legend<-list(top="auto",bottom=50)
  }
  if("y"%in%axes) {
   parts<-c(parts,.vi_nav_pair("y",literal=TRUE,id="vi-nav-y"))
   if(is.null(patch$grid))patch$grid<-list()
   if(is.null(patch$grid$right)||(is.numeric(patch$grid$right)&&length(patch$grid$right)==1L&&patch$grid$right<56))patch$grid$right<-56
  }
  patch$dataZoom<-parts
  feature<-list(title=list(zoom="Select range",back="Previous range"),filterMode="none")
  if(!all(c("x","y")%in%axes))feature[[if("y"%in%axes)"xAxisIndex" else "yAxisIndex"]]<-"none"
  patch$toolbox$feature$dataZoom<-feature
  if(is.null(native$toolbox$feature$restore))patch$toolbox$feature$restore<-list(title="Reset view")
 }
 patch$series<-lapply(ss,function(s){
  z<-list(type=s$type)
  if(s$type%in%c("line","scatter"))z$emphasis<-list(focus=if(length(ss)>1L)"series" else "self")
  if(s$type=="line") {xa<-.vi_config_components(option$xAxis);category<-length(xa)&&identical(xa[[1]]$type,"category");z$showSymbol<-!is.null(s$viKeyDimension);if(category)z$showAllSymbol<-"auto";z$symbolSize<-7;z$emphasis$lineStyle<-list(width=4)}
  if(identical(s$type,"scatter")) {
   if(is.null(s$itemStyle$borderWidth))z$itemStyle$borderWidth<-1
   if(is.null(s$itemStyle$borderColor))z$itemStyle$borderColor<-paper
   # ECharts paints an unset scatter opacity at 0.8. Small pure scatters stay solid.
   if(pure_scatter&&is.null(s$itemStyle$opacity))z$itemStyle$opacity<-if(rows>48L)0.8 else 1
   z$emphasis$scale<-1.45
   z$emphasis$itemStyle$borderWidth<-1.5
   if(is.null(s$labelLayout))z$labelLayout<-list(hideOverlap=TRUE)
  }
  if(s$type=="bar") {z$barMaxWidth<-if(length(ss)==1L&&rows<=8L)96 else 52;z$emphasis<-list(focus=if(length(ss)>1L)"series" else "self",itemStyle=list(shadowBlur=12,shadowColor="rgba(20,40,70,0.18)"))}
  z
 })
 if(pure_scatter)for(key in c("xAxis","yAxis")) {
  parts<-.vi_config_components(option[[key]])
  if(length(parts)==1L&&identical(parts[[1L]]$type,"value")&&is.null(parts[[1L]]$scale)&&is.null(parts[[1L]]$min)&&is.null(parts[[1L]]$max))patch[[key]]<-list(scale=TRUE)
 }
 # Scatter keeps wheel and box zoom on both axes. A slider would move the named legend.
 if(pure_scatter&&length(ss)<=8L&&is.null(zoom)&&!quiet&&is.null(native$dataZoom)&&is.null(native$media)&&!length(patch$dataZoom)) {
  patch$dataZoom<-list(
    list(id="vi-nav-x-inside",type="inside",filterMode="none",xAxisIndex=0L),
    list(id="vi-nav-y-inside",type="inside",filterMode="none",yAxisIndex=0L))
  patch$toolbox$feature$dataZoom<-list(show=TRUE,title=list(zoom="Select range",back="Previous range"),filterMode="none")
  if(is.null(native$toolbox$feature$restore))patch$toolbox$feature$restore<-list(title="Reset view")
 }
 # Native media queries are presentation only and explicitly reversible.
 if(!first_x&&!quiet&&is.null(native$media)&&is.null(zoom)&&is.null(native$dataZoom)&&any(vapply(ss,function(s)s$type%in%c("line","bar","candlestick"),logical(1)))) {
  # Candles use their own mark spacing. A bar still uses 24 and a line still uses 4.
  spacing<-if(any(vapply(ss,function(s)identical(s$type,"bar"),logical(1))))24 else if(any(vapply(ss,function(s)identical(s$type,"line"),logical(1))))4 else 18
  threshold<-rows*spacing+140
  if(threshold>280+spacing) {
   xa<-.vi_config_components(option$xAxis);ya<-.vi_config_components(option$yAxis)
   horizontal<-length(xa)&&length(ya)&&identical(xa[[1]]$type,"value")&&identical(ya[[1]]$type,"category")
   axis<-if(horizontal)"yAxisIndex" else "xAxisIndex"
   zi<-list(id="vi-adaptive-inside",type="inside",filterMode="none",disabled=TRUE);zi[[axis]]<-0L
   zs<-list(id="vi-adaptive-slider",type="slider",filterMode="none",disabled=TRUE,show=FALSE,height=22,bottom=12);zs[[axis]]<-0L
   patch$dataZoom<-list(zi,zs);media<-list()
   candle<-any(vapply(ss,function(s)identical(s$type,"candlestick"),logical(1)))
   xa0<-.vi_config_components(option$xAxis)
   rot0<-if(candle&&length(xa0)&&is.list(xa0[[1L]]$axisLabel))xa0[[1L]]$axisLabel$rotate else NULL
   candle_rotated<-is.numeric(rot0)&&length(rot0)==1L&&is.finite(rot0)&&rot0!=0
   for(active in c(TRUE,FALSE)) {
    z1<-zi;z2<-zs;z1$disabled<-FALSE;z2$disabled<-!active;z2$show<-active;p<-list(dataZoom=list(z1,z2))
    grids<-.vi_config_components(option$grid);ng<-.vi_config_components(native$grid)
    rest<-if(length(grids)&&is.numeric(grids[[1L]]$bottom)&&length(grids[[1L]]$bottom)==1L)grids[[1L]]$bottom else 65
    # The family bottom is 40. A centered category name needs more, and
    # rotated dates need still more. The wide query must not put 40 back.
    if(candle&&!candle_rotated&&rest<72)rest<-72
    if(candle_rotated&&rest<108)rest<-108
    if(!length(ng)||is.null(ng[[1]]$bottom))p$grid<-list(bottom=if(active) if(candle_rotated)120 else 96 else rest)
    legends<-.vi_config_components(option$legend)
    if(legend_auto&&is.null(native$legend))p$legend<-list(bottom=if(active)50 else if(legend_bottom)12 else if(length(legends)&&!is.null(legends[[1]]$bottom))legends[[1]]$bottom else 12,top=if(active||legend_bottom)"auto" else if(length(legends)&&!is.null(legends[[1]]$top))legends[[1]]$top else "auto")
    if(is.null(native$toolbox$feature$dataZoom)){p$toolbox$feature$dataZoom<-list(show=active,title=list(zoom="Select range",back="Previous range"),filterMode="none");p$toolbox$feature$dataZoom[[if(horizontal)"xAxisIndex" else "yAxisIndex"]]<-"none"}
    media[[length(media)+1L]]<-list(query=if(active)list(maxWidth=threshold) else list(minWidth=threshold+1),option=p)
   }
   patch$media<-c(option$media,media)
   # The phone rule supplies its own x nameGap. That pulls a rotated candle name
   # back through the dates. An authored gap is copied instead of raised.
   authored_axis<-native$xAxis
   authored_one<-if(is.list(authored_axis)&&is.null(names(authored_axis)))authored_axis[[1L]] else authored_axis
   authored_gap<-if(is.list(authored_one)&&is.numeric(authored_one$nameGap)&&length(authored_one$nameGap)==1L)authored_one$nameGap else NULL
   if(candle_rotated||!is.null(authored_gap)) {
    target<-if(!is.null(authored_gap))authored_gap else 64
    patch$media<-lapply(patch$media,function(m) {
     ax<-m$option$xAxis
     if(is.list(ax)&&!is.null(names(ax))&&is.numeric(ax$nameGap)&&length(ax$nameGap)==1L&&( !is.null(authored_gap)||ax$nameGap<target))
      m$option$xAxis$nameGap<-target
     m
    })
   }
   if(is.null(native$toolbox$feature$restore))patch$toolbox$feature$restore<-list(title="Reset view")
  }
 }
 # A thin value band is worth opening even when the series is short.
 # Bars keep a zero baseline. Explicit limits and caller zoom stay authoritative.
 if(is.null(zoom)&&!quiet&&is.null(native$media)&&is.null(native$dataZoom)&&!isTRUE(y_locked)) {
  ya<-.vi_config_components(option$yAxis)
  band<-.vi_nav_band(.vi_nav_numbers(option,table))
  if(length(ya)&&identical(ya[[1L]]$type,"value")&&isTRUE(band$on)) {
   if(identical(band$reason,"values occupy a thin band")&&is.null(ya[[1L]]$scale)&&is.null(ya[[1L]]$min)&&is.null(ya[[1L]]$max)&&is.null(native$yAxis$scale)&&is.null(native$yAxis$min)&&is.null(native$yAxis$max))patch$yAxis<-list(scale=TRUE)
   yparts<-.vi_nav_pair("y",id="vi-nav-y")
   patch$dataZoom<-c(if(length(patch$dataZoom)).vi_config_components(patch$dataZoom) else list(),yparts)
   if(length(patch$media))patch$media<-lapply(patch$media,function(m) {
    dz<-if(is.list(m$option))m$option$dataZoom else NULL
    if(!length(dz))return(m)
    ids<-vapply(.vi_config_components(dz),function(z)if(is.character(z$id)&&length(z$id)==1L)z$id else "","")
    if(!any(startsWith(ids,"vi-adaptive-")))return(m)
    m$option$dataZoom<-c(.vi_config_components(dz),lapply(yparts,function(z){out<-z;out$start<-z$start;out}))
    if(is.list(m$option$grid)&&(is.null(m$option$grid$right)||(is.numeric(m$option$grid$right)&&length(m$option$grid$right)==1L&&m$option$grid$right<56)))m$option$grid$right<-56
    feat<-m$option$toolbox$feature$dataZoom
    if(is.list(feat)){feat$xAxisIndex<-NULL;feat$yAxisIndex<-NULL;m$option$toolbox$feature$dataZoom<-feat}
    m
   })
   if(is.null(patch$grid))patch$grid<-list()
   if(is.null(native$grid$right)&&(is.null(patch$grid$right)||(is.numeric(patch$grid$right)&&length(patch$grid$right)==1L&&patch$grid$right<56)))patch$grid$right<-56
   if(is.null(native$toolbox$feature$restore))patch$toolbox$feature$restore<-list(title="Reset view")
   if(is.null(native$toolbox$feature$dataZoom)) {
    feat<-if(is.list(patch$toolbox$feature$dataZoom))patch$toolbox$feature$dataZoom else list(title=list(zoom="Select range",back="Previous range"),filterMode="none")
    if(is.null(feat$filterMode))feat$filterMode<-"none"
    feat$xAxisIndex<-NULL;feat$yAxisIndex<-NULL
    patch$toolbox$feature$dataZoom<-feat
   }
  }
 }
 if(!quiet&&is.null(native$media)) {
  small<-list()
  if(is.null(native$grid$top))small$grid<-list(top=156)
  if(is.null(native$toolbox$itemSize))small$toolbox$itemSize<-14
  if(is.null(native$toolbox$itemGap))small$toolbox$itemGap<-7
  patch$media<-c(patch$media,list(list(query=list(maxWidth=480),option=small)))
 }
 if(is.null(native$dataZoom)&&length(patch$dataZoom))for(i in seq_along(patch$dataZoom)) {
  z<-patch$dataZoom[[i]]
  if(identical(z$type,"slider")&&!is.null(z$yAxisIndex)){z$top<-126;z$bottom<-96;patch$dataZoom[[i]]<-z}
 }
 patch<-.vi_interaction_chrome(patch,ss,native,quiet)
 patch
}

# Native toolbox and brush. Colors stay with the theme. Explicit features win.
.vi_interaction_chrome <- function(patch,ss,native,quiet) {
 if(isTRUE(quiet)||identical(native$toolbox$show,FALSE)||!length(ss))return(patch)
 types<-vapply(ss,function(s)if(is.character(s$type)&&length(s$type)==1L)s$type else "",character(1))
 if(!any(types%in%c("line","bar","scatter","candlestick")))return(patch)
 if(!is.list(patch$toolbox))patch$toolbox<-list(show=TRUE,feature=list())
 if(!is.list(patch$toolbox$feature))patch$toolbox$feature<-list()
 nf<-native$toolbox$feature
 if(is.null(nf$dataView))
  patch$toolbox$feature$dataView<-list(show=TRUE,readOnly=TRUE,title="Data",lang=list("Data","Close","Refresh"))
 if(length(types)<=8L&&all(types%in%c("line","bar"))&&is.null(nf$magicType))
  patch$toolbox$feature$magicType<-list(show=TRUE,type=list("line","bar","stack"),title=list(line="Line",bar="Bar",stack="Stack"))
 if(is.null(nf$restore)&&is.null(patch$toolbox$feature$restore))
  patch$toolbox$feature$restore<-list(title="Reset view")
 if(is.null(native$brush)&&length(types)<=8L&&any(types%in%c("line","bar","scatter"))&&!any(types=="candlestick"))
  patch$brush<-list(toolbox=list("rect","polygon","lineX","lineY","keep","clear"),xAxisIndex=0L,brushLink="all",throttleType="debounce",throttleDelay=80L)
 if(is.null(native$tooltip$axisPointer)&&any(types%in%c("line","bar","scatter"))) {
  if(!is.list(patch$tooltip))patch$tooltip<-list()
  if(is.null(patch$tooltip$axisPointer))patch$tooltip$axisPointer<-list(type="cross")
 }
 patch
}
