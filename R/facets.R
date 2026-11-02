# Public faceting reuses the data owner's typed partition and the existing board.
.vi_facet_range <- function(v) {
 if(!length(v)||!any(!is.na(v)))return(NULL)
 r<-range(v,na.rm=TRUE,finite=TRUE)
 if(any(!is.finite(r)))return(NULL)
 r
}
.vi_facet_wire_scalar <- function(v) {
 if(inherits(v,c("Date","POSIXct")))return(jsonlite::fromJSON(.vi_live_wire(list(value=v)),simplifyVector=FALSE)$x$value)
 unname(v)
}
.vi_facet_y_extent <- function(charts,axis) {
 ranges<-list()
 for(chart in charts){
  s<-chart$specification;d<-chart$prepared$data
  axes<-if(is.null(s$y_axis))rep(0L,length(s$y)) else s$y_axis
  columns<-s$y[axes==axis]
  intervals<-s$composition$intervals
  if(identical(s$kind,"uncertainty"))intervals<-list(list(y=s$y,interval=s$interval))
  for(part in intervals)if(part$y%in%columns){
   u<-Filter(function(z)identical(z$id,part$interval),chart$prepared$metadata$uncertainty)[[1L]]
   columns<-unique(c(columns,u$lower$column,u$upper$column))
  }
  ranges<-c(ranges,lapply(columns,function(n).vi_facet_range(d[[n]])))
  # Display extents for explicit native samesign stacks. No input is changed.
  if(identical(s$kind,"grouped")&&isTRUE(s$stack)&&axis==0L){
   rows<-d[,list(list(.I)),by=eval(s$x)][[2L]];v<-d[[s$y]]
   totals<-unlist(lapply(rows,function(at)c(sum(pmax(v[at],0),na.rm=TRUE),sum(pmin(v[at],0),na.rm=TRUE))),use.names=FALSE)
   if(any(!is.finite(totals)))stop("VI_FACET_RANGE: stacked display extent exceeds finite representation",call.=FALSE)
   ranges<-c(ranges,list(.vi_facet_range(totals)))
  }
  components<-s$composition$series
  stacks<-unique(Filter(Negate(is.null),lapply(components,function(p)if(p$axis==axis)p$stack else NULL)))
  for(stack in stacks){
   cols<-vapply(Filter(function(p)p$axis==axis&&identical(p$stack,stack),components),`[[`,"","y")
   side<-function(positive){values<-lapply(cols,function(n){v<-if(positive)pmax(d[[n]],0) else pmin(d[[n]],0);v[is.na(v)]<-0;v});Reduce(`+`,values)}
   totals<-c(side(TRUE),side(FALSE))
   if(any(!is.finite(totals)))stop("VI_FACET_RANGE: stacked display extent exceeds finite representation",call.=FALSE)
   ranges<-c(ranges,list(.vi_facet_range(totals)))
  }
 }
 values<-unlist(ranges,use.names=FALSE)
 if(!length(values))NULL else range(values)
}
.vi_facet_bounds <- function(charts,widgets,scales) {
 bounds<-list();s<-charts[[1]]$specification
 fixed_x<-scales%in%c("fixed","free_y");fixed_y<-scales%in%c("fixed","free_x")
 for(key in c(if(fixed_x)"xAxis",if(fixed_y)"yAxis")){
  types<-lapply(widgets,function(w)vapply(.vi_config_components(w$x$option[[key]]),`[[`,"","type"))
  if(!all(vapply(types,identical,logical(1),types[[1]])))stop("VI_FACET_SCALES: shared axes require matching axis types/counts; use free scales",call.=FALSE)
 }
 if(fixed_x){
  if(s$x_type=="category"){
   categories<-unique(unlist(lapply(charts,function(c).vi_category_levels(c$prepared$data[[c$specification$x]],"x")),use.names=FALSE))
   bounds$xAxis<-list(list(data=as.list(categories)))
  } else {
   vectors<-lapply(charts,function(c)c$prepared$data[[c$specification$x]])
   classes<-vapply(vectors,function(v)if(inherits(v,"Date"))"Date" else if(inherits(v,"POSIXct"))"POSIXct" else "number","")
   if(length(unique(classes))!=1L)stop("VI_FACET_SCALES: mixed temporal storage needs explicit native bounds or free_x",call.=FALSE)
   ranges<-Filter(Negate(is.null),lapply(vectors,.vi_facet_range))
   r<-if(length(ranges)).vi_facet_range(do.call(c,ranges)) else NULL
   if(!is.null(r)&&r[1]!=r[2]){
    bar<-any(vapply(charts,function(c){q<-c$specification;any(q$type=="bar")||any(vapply(q$composition$series,function(z)z$type=="bar",logical(1)))},logical(1)))
    if(bar){pad<-(as.numeric(r[2])-as.numeric(r[1]))*.2;if(inherits(r,"Date"))pad<-ceiling(pad);if(is.finite(pad))r<-c(r[1]-pad,r[2]+pad)}
    bounds$xAxis<-list(list(min=.vi_facet_wire_scalar(r[1]),max=.vi_facet_wire_scalar(r[2])))
   }
  }
 }
 if(fixed_y){
  axes<-.vi_config_components(widgets[[1]]$x$option$yAxis)
  bounds$yAxis<-lapply(seq_along(axes),function(i){
   r<-.vi_facet_y_extent(charts,i-1L);if(is.null(r))return(list())
   include_zero<-any(vapply(widgets,function(w)!isTRUE(.vi_config_components(w$x$option$yAxis)[[i]]$scale),logical(1)))
   if(include_zero)r<-range(c(r,0));if(r[1]==r[2])return(list())
   span<-r[2]-r[1]
   if(is.finite(span)){pad<-span*.05;if(r[1]<0&&is.finite(r[1]-pad))r[1]<-r[1]-pad;if(r[2]>0&&is.finite(r[2]+pad))r[2]<-r[2]+pad}
   list(min=r[1],max=r[2])
  })
 }
 bounds
}
.vi_facet_axes <- function(option,bounds,native) {
 if(!length(bounds))return(option)
 axes<-option[intersect(c("xAxis","yAxis"),names(bounds))]
 if(!is.null(bounds$xAxis[[1]]$data)){
  x<-.vi_config_components(axes$xAxis);x[[1]]$data<-NULL
  axes$xAxis<-if(!is.null(names(axes$xAxis)))x[[1]] else x
 }
 # Resolve only the tiny axis trees. Full data/callback options are not walked
 # a second time; native NULL/clear/replace intent is reapplied at top priority.
 user<-native[intersect(names(native),names(axes))]
 resolved<-.vi_basis_resolve(user=user,family=vi_config_family(option=axes),
  reusable=vi_config_reuse("facet-shared-display",bounds),defaults=FALSE,allow_unknown=TRUE,validate=TRUE)$option
 for(n in names(axes))option[n]<-list(resolved[[n]])
 option
}
.vi_facet_category_rows <- function(option,part,s) {
 if(!identical(s$kind,"grouped")||s$x_type!="category")return(option)
 old<-.vi_category_levels(part$data[[s$x]],"x")
 target<-unlist(.vi_config_components(option$xAxis)[[1]]$data,use.names=FALSE)
 at<-match(old,target)-1L
 if(anyNA(at))stop("VI_FACET_CATEGORY: native category domain must include every supplied panel label",call.=FALSE)
 for(i in seq_along(option$series))option$series[[i]]$data<-lapply(option$series[[i]]$data,function(point){point[[1L]]<-at[point[[1L]]+1L];point})
 option
}
.vi_facet_colors <- function(option,chart,groups,palette) {
 cfg<-chart$specification$configuration
 if(is.null(chart$specification$group)||is.null(cfg)||!length(palette)||!is.character(palette)||
    !is.null(cfg$native$series)||.vi_chart_has_callback(cfg$native$color)||!is.null(cfg$native_series$colorBy)||!is.null(cfg$native_series$itemStyle$color)||!is.null(cfg$native_series$lineStyle$color)||
    !is.null(chart$specification$series_options$itemStyle$color))return(option)
 for(i in seq_along(option$series)){
  q<-option$series[[i]];at<-match(q$name,groups)
  if(is.na(at)||!is.null(cfg$series[[q$name]]$color))next
  color<-palette[(at-1L)%%length(palette)+1L]
  q$itemStyle$color<-if(q$type=="bar"&&is.null(q$stack)).vi_bar_gradient(color) else color
  if(q$type=="line")q$lineStyle$color<-color
  option$series[[i]]<-q
 }
 option
}
#' Generate comparable panels from an ordinary supplied-data chart
#' @param chart A retained ordinary/grouped Cartesian chart, or an R function receiving one owned partition and returning a retained/native VI chart.
#' @param by Supplied primary-table facet column names; typed tuples identify panels.
#' @param columns Optional board column count.
#' @param scales fixed (default), free, free_x or free_y. Explicit native/typed bounds keep their priority.
#' @param height Panel CSS height.
#' @param titles Optional readable panel titles, one per observed facet.
#' @param link Optional existing board interaction group.
#' @param link_mode all shares native positional actions and identities; selection shares only identities.
#' @param transport auto, columns or callback-compatible rows.
#' @param gap Existing board CSS spacing.
#' @param data Supplied table or prepared envelope when chart is a function.
#' @param metadata Optional supplied metadata for a raw input table.
#' @return An ordinary vi_board with facets$keys/ids/charts for source inspection and vi_update_many. No observations are estimated or aggregated.
#' @export
vi_facet <- function(chart,by,columns=NULL,scales=c("fixed","free","free_x","free_y"),height="360px",titles=NULL,link=NULL,transport="auto",gap="16px",data=NULL,metadata=list(),link_mode=c("all","selection")) {
 link_mode<-match.arg(link_mode)
 builder<-is.function(chart)
 if(builder){
  if(is.null(data))stop("VI_FACET: a chart builder requires supplied data",call.=FALSE)
  if(inherits(data,"vi_prepared_data")){if(length(metadata))stop("VI_FACET: prepared input retains its metadata",call.=FALSE);.vi_chart_structure(data);prepared<-data} else prepared<-vi_data_snapshot(data,metadata)
 } else {
  if(!inherits(chart,"vi_visualization"))stop("VI_FACET: use a retained Cartesian chart or an R builder with data",call.=FALSE)
  if(!is.null(data)||length(metadata))stop("VI_FACET: a retained chart already owns its supplied data/metadata",call.=FALSE)
  prepared<-chart$prepared
 }
 scales<-match.arg(scales);transport<-match.arg(transport,c("auto","columns","rows"))
 columns<-.vi_board_positive(columns,"columns");height<-.vi_css_length(height,"height");gap<-.vi_css_length(gap,"gap")
 if(!builder&&!is.null(chart$specification$group)){
  values<-prepared$data[[chart$specification$group]]
  groups<-.vi_category_levels(values,"group");groups<-groups[groups%in%as.character(values)]
  if(!is.null(chart$specification$configuration)).vi_config_targets(.vi_config_validate(chart$specification$configuration),groups)
 }
 parts<-vi_partition_series(prepared,by,retain_groups=TRUE)
 if(!length(parts))stop("VI_FACET: no supplied facet groups; an empty registry does not invent panels",call.=FALSE)
 keys<-prepared$data[vapply(parts,function(p)p$metadata$partition$input_rows[1L],1L),by,with=FALSE]
 ids<-.vi_entity_keys(keys,by,"facet")
 if(is.null(titles)){
  labels<-lapply(keys,function(v){
   text<-as.character(v)
   if(is.numeric(v)&&is.null(attr(v,"class"))){
    u<-unique(v);t<-as.character(u);ambiguous<-unique(t[duplicated(t)|duplicated(t,fromLast=TRUE)])
    at<-text%in%ambiguous;if(any(at))text[at]<-vapply(v[at],function(z)format(z,digits=17,trim=TRUE),"")
   }
   text
  })
  titles<-vapply(seq_along(parts),function(i)paste(vapply(by,function(n)paste0(n,"=",labels[[n]][i]),""),collapse=", "),"")
 }
 if(!is.character(titles)||length(titles)!=length(parts)||anyNA(titles)||any(!nzchar(titles)))stop("VI_FACET: supply one readable title per observed facet",call.=FALSE)
 titles<-unname(titles)
 children<-lapply(seq_along(parts),function(i){
  child<-if(builder)chart(parts[[i]]) else chart
  if(!inherits(child,c("vi_visualization","vi_chart")))stop("VI_FACET: a builder must return a retained or native VI chart",call.=FALSE)
  if(inherits(child,"vi_visualization")){
   if(!builder)child$prepared<-parts[[i]]
   if(!is.null(child$specification$kind)&&!child$specification$kind%in%c("cartesian","bars","grouped","uncertainty"))stop("VI_FACET: use row-separable retained Cartesian charts",call.=FALSE)
   if(is.null(child$specification$configuration))child$specification$title<-titles[i] else {
    child$specification$configuration$title<-titles[i]
    if(!builder&&!is.null(child$specification$group)){
     active<-.vi_category_levels(parts[[i]]$data[[child$specification$group]],"group")
     cfg<-child$specification$configuration;cfg$series<-cfg$series[intersect(names(cfg$series),active)];child$specification$configuration<-cfg
    }
   }
  } else {
   if(scales!="free")stop("VI_FACET_SCALES: native builders keep their own bounds; use scales='free' and set shared native bounds in the builder",call.=FALSE)
   title<-.vi_config_components(child$option$title);if(!length(title))title<-list(list());title[[1]]$text<-titles[i]
   child$option$title<-if(is.null(child$option$title)||!is.null(names(child$option$title)))title[[1]] else title
  }
  child
 })
 widgets<-lapply(children,function(c)vi_widget(c,transport=transport))
 bounds<-if(scales=="free")list() else .vi_facet_bounds(children,widgets,scales)
 groups<-unique(unlist(lapply(children,function(c)if(inherits(c,"vi_visualization")&&!is.null(c$specification$group))as.character(c$prepared$data[[c$specification$group]]) else character()),use.names=FALSE))
 palette<-unlist(widgets[[1]]$x$option$color,use.names=FALSE)
 for(i in seq_along(widgets)){
  child<-children[[i]]
  if(inherits(child,"vi_visualization")){
   native<-child$specification$configuration$native;if(is.null(native))native<-list()
   option<-.vi_facet_axes(widgets[[i]]$x$option,bounds,native)
   option<-.vi_facet_category_rows(option,child$prepared,child$specification)
   widgets[[i]]$x$option<-.vi_facet_colors(option,child,groups,palette)
  }
 }
 panels<-lapply(widgets,function(w)vi_panel(w,height=height));names(panels)<-titles
 out<-vi_board(panels,columns=columns,link=link,gap=gap,link_mode=link_mode)
 charts<-lapply(seq_along(children),function(i){
  c<-children[[i]];w<-out$panels[[i]]$widget
  controls<-vi_as_controls(if(inherits(c,"vi_visualization"))c$specification$controls else c$controls)
  if(!is.null(link)){controls$group<-link;controls$connect<-identical(link_mode,"all")}
  meta<-if(inherits(c,"vi_visualization"))c$prepared$metadata else c$metadata
  # Reuse the existing exact-script provenance bridge after widget publication.
  # This restores only previously admitted callbacks, never changed scripts.
  vi_chart(.vi_message_widget(w,c)$option,controls,metadata=meta)
 })
 names(charts)<-ids;out$facets<-list(by=by,keys=keys,ids=ids,scales=scales,charts=charts)
 out
}
