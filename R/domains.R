# Named supplied-data domains over the existing native chart lifecycle.

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
MapDefinition <- function(name, geojson) {
 if(!is.character(name)||length(name)!=1L||is.na(name)||!nzchar(name))stop('MapDefinition.name requires a nonempty string',call.=FALSE)
 if(!is.list(geojson)||!identical(geojson$type,'FeatureCollection')||!length(geojson$features))stop('MapDefinition requires a GeoJSON FeatureCollection',call.=FALSE)
 check<-function(v) {
  if(is.numeric(v)||(is.list(v)&&length(v)&&all(vapply(v,is.numeric,logical(1)))&&all(lengths(v)==1L))) {
   v<-unlist(v);if(length(v)<2L||any(!is.finite(v))||abs(v[1])>180||abs(v[2])>90)stop('Coordinates use geographic longitude/latitude',call.=FALSE)
  } else {if(!is.list(v)||!length(v))stop('Invalid geographic coordinates',call.=FALSE);lapply(v,check)}
 }
 names<-vapply(geojson$features,function(f) {
  if(!identical(f$type,'Feature')||!f$geometry$type%in%c('Polygon','MultiPolygon')||!is.character(f$properties$name)||length(f$properties$name)!=1L||!nzchar(f$properties$name))stop('Map features require named Polygon/MultiPolygon geometry',call.=FALSE)
  check(f$geometry$coordinates);f$properties$name
 },character(1))
 if(anyDuplicated(names))stop('Map region names must be unique',call.=FALSE)
 encoded<-jsonlite::toJSON(geojson,auto_unbox=TRUE,digits=NA,null='null')
 list(name=name,id=paste0('pe-map-',digest::digest(encoded,algo='sha256',serialize=FALSE)),geoJSON=data.table::copy(geojson))
}

.pe_map_resource <- function(map) {
 if(!is.list(map))stop('map requires MapDefinition(...)',call.=FALSE)
 checked<-MapDefinition(map$name,map$geoJSON)
 if(!identical(checked,map))stop('MapDefinition resource identity mismatch',call.=FALSE)
 checked
}

.pe_domain_table <- function(data,columns,numeric=character()) {
 if(!data.table::is.data.table(data))stop('data requires a data.table',call.=FALSE)
 if(!all(columns%in%names(data)))stop('Choose existing supplied columns',call.=FALSE)
 for(n in numeric)if(!is.numeric(data[[n]])||any(!is.finite(data[[n]])))stop(paste(n,'requires finite supplied numeric values'),call.=FALSE)
 if(!nrow(data))stop('Supply at least one observation',call.=FALSE)
 data.table::copy(data)
}

.pe_domain_series <- function(base,config) {
 for(key in setdiff(names(base),c('data','type','id','name')))if(!.pe_supports_native_property(base$type,key,base[[key]]))stop(paste('Invalid native',base$type,key),call.=FALSE)
 if(is.null(config))return(base)
 if(!inherits(config,'pe_configuration')||!identical(attr(config,'pe_constructor'),'series'))stop('SeriesParams requires SeriesParams(...)',call.=FALSE)
 patch<-.pe_native(config)
 if(!is.null(config$target)&&!all(unlist(config$target,use.names=FALSE)%in%c(base$id,base$name,patch$id,patch$name)))stop('SeriesParams target does not resolve to this supplied series',call.=FALSE)
 for(k in intersect(names(patch),c('type','data','datasetId','datasetIndex','encode','dimensions','coordinateSystem','map')))
  if(!identical(patch[[k]],base[[k]]))stop(paste('SeriesParams cannot replace constructor-owned',k),call.=FALSE)
 for(k in names(patch))if(!.pe_supports_native_property(base$type,k,patch[[k]]))stop(paste('Option',k,'is incompatible with',base$type),call.=FALSE)
 .vi_presentation_merge(base,patch)
}

.pe_domain_defaults <- function(base,authored) {
 if(is.null(authored))return(base)
 if(!inherits(authored,'pe_configuration')||!identical(attr(base,'pe_constructor'),attr(authored,'pe_constructor')))stop('Use the matching typed Params constructor',call.=FALSE)
 values<-unclass(base)
 for(key in names(authored)) {
  value<-authored[[key]]
  if(inherits(value,'pe_configuration')&&inherits(values[[key]],'pe_configuration'))value<-.pe_domain_defaults(values[[key]],value)
  values[key]<-list(value)
 }
 .pe_configuration(attr(base,'pe_constructor'),values)
}

.pe_domain_finish <- function(data,series,components,theme,width,height,resources=NULL) {
 option<-list(series=series,dataset=list(dimensions=as.list(names(data)),source=unname(lapply(seq_len(nrow(data)),function(i)unname(as.list(data[i]))))))
 for(n in names(components)) {
  config<-components[[n]];if(is.null(config))next
  if(is.list(config)&&!inherits(config,'pe_configuration')) {
   if(!length(config)||any(!vapply(config,inherits,logical(1),'pe_configuration')))stop(paste(n,'requires its matching typed configuration'),call.=FALSE)
   if(any(vapply(config,function(item)!identical(attr(item,'pe_constructor'),n),logical(1))))stop(paste(n,'requires its matching typed configuration'),call.=FALSE)
   option[[n]]<-lapply(config,.pe_native)
   next
  }
  if(!inherits(config,'pe_configuration'))stop(paste(n,'requires its matching typed configuration'),call.=FALSE)
  key<-attr(config,'pe_constructor');if(!identical(key,n))stop(paste(n,'requires its matching typed configuration'),call.=FALSE);option[[key]]<-.pe_native(config)
 }
 if(!is.null(option$xAxis)&&!is.null(option$yAxis))option$grid<-list(top=75,bottom=65,left=65,right=30,containLabel=TRUE)
 chart<-vi_chart(option);chart$presentation_native<-option
 chart<-vi_design_apply(chart,theme)
 chart$display<-list(width=width,height=height,renderer='canvas')
 chart$supplied_data<-data
 if(length(resources))chart$controls$register_maps<-resources
 chart
}

.pe_geo_base <- function(id) {
 get('GeoParams',mode='function')(map=id,roam=TRUE,top=75,bottom=60,aspectScale=0.75,layoutCenter=list('50%','52%'),layoutSize='92%',animation=FALSE,
  ItemStyleParams=ItemStyleParams(areaColor='#1c2e3d',borderColor='#9ec3d6',borderWidth=0.6),
  LabelParams=LabelParams(show=FALSE,color='#e7f2f8'),
  EmphasisParams=EmphasisParams(ItemStyleParams=ItemStyleParams(areaColor='#31556f'),LabelParams=LabelParams(show=TRUE,color='#f7fbff')),
  ScaleLimitParams=ScaleLimitParams(min=1,max=16))
}
.pe_item_tooltip <- function(authored) .pe_domain_defaults(get('TooltipParams',mode='function')(trigger='item'),authored)
.pe_quiet_legend <- function(authored) .pe_domain_defaults(get('LegendParams',mode='function')(show=FALSE),authored)
.pe_domain_names <- function(data,column) {
 if(is.null(column))return(NULL)
 if(!is.character(data[[column]])||anyNA(data[[column]])||any(!nzchar(data[[column]])))stop('name requires nonempty strings',call.=FALSE)
 data[[column]]
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
Choropleth <- function(data,region,value,map,theme='nocturne',width='100%',height=460,SeriesParams=NULL,VisualMapParams=NULL,TitleParams=NULL,TooltipParams=NULL,LegendParams=NULL) {
 d<-.pe_domain_table(data,c(region,value),value);resource<-.pe_map_resource(map)
 known<-vapply(resource$geoJSON$features,function(f)f$properties$name,character(1))
 if(anyNA(d[[region]])||anyDuplicated(d[[region]])||!all(d[[region]]%in%known))stop('Supply one value per known region; no implicit aggregation',call.=FALSE)
 ss<-list(type='map',id='regions',name='Regions',map=resource$id,roam=TRUE,top=75,bottom=60,selectedMode='multiple',showLegendSymbol=FALSE,aspectScale=0.75,layoutCenter=list('50%','48%'),layoutSize='90%',animation=FALSE,itemStyle=list(borderColor='#d7e7f0',borderWidth=0.6),label=list(show=FALSE,color='#e7f2f8'),emphasis=list(itemStyle=list(borderColor='#f7fbff',borderWidth=1),label=list(show=TRUE,color='#f7fbff')),data=lapply(seq_len(nrow(d)),function(i)list(name=d[[region]][i],value=d[[value]][i])))
 ss<-.pe_domain_series(ss,SeriesParams)
 ramp<-InRangeParams(color=list('#16324F','#1D6A9A','#3EC6E0','#F4E04D'))
 vm<-.pe_domain_defaults(get('VisualMapParams',mode='function')(id='pe-domain-values',min=min(d[[value]]),max=max(d[[value]]),orient='horizontal',left='center',bottom=8,InRangeParams=ramp),VisualMapParams)
 .pe_domain_finish(d,list(ss),list(visualMap=vm,title=TitleParams,tooltip=.pe_item_tooltip(TooltipParams),legend=.pe_quiet_legend(LegendParams)),theme,width,height,list(resource))
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
GeoPoints <- function(data,longitude,latitude,map,value=NULL,symbolSize=12,theme='nocturne',width='100%',height=460,SeriesParams=NULL,GeoParams=NULL,VisualMapParams=NULL,TitleParams=NULL,name=NULL,TooltipParams=NULL,LegendParams=NULL) {
 cols<-c(longitude,latitude,value);d<-.pe_domain_table(data,c(cols,name),cols);resource<-.pe_map_resource(map)
 if(any(abs(d[[longitude]])>180)||any(abs(d[[latitude]])>90))stop('Coordinates use geographic longitude/latitude',call.=FALSE)
 labels<-.pe_domain_names(d,name)
 marker<-list(borderColor='#10202c',borderWidth=1);if(is.null(VisualMapParams))marker$color<-'#f6c445'
 ss<-list(type='scatter',id='locations',name='Locations',coordinateSystem='geo',symbolSize=symbolSize,selectedMode='multiple',animation=FALSE,itemStyle=marker,data=lapply(seq_len(nrow(d)),function(i){item<-list(id=as.character(i-1L),value=unname(as.list(d[i,..cols])));if(!is.null(labels))item$name<-labels[i];item}))
 if(!is.null(labels)){ss$label<-list(show=TRUE,formatter='{b}',color='#f7fbff',fontSize=11,position='right');ss$labelLayout<-list(hideOverlap=TRUE);ss$emphasis<-list(label=list(show=TRUE),itemStyle=list(borderColor='#f8fafc',borderWidth=1.5))}
 ss<-.pe_domain_series(ss,SeriesParams)
 geo<-.pe_domain_defaults(.pe_geo_base(resource$id),GeoParams)
 if(!identical(geo$map,resource$id))stop('GeoParams.map must match the supplied MapDefinition',call.=FALSE)
 .pe_domain_finish(d,list(ss),list(geo=geo,visualMap=VisualMapParams,title=TitleParams,tooltip=.pe_item_tooltip(TooltipParams),legend=.pe_quiet_legend(LegendParams)),theme,width,height,list(resource))
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
.pe_route_colors <- c('#67e8f9','#fbbf24','#fb7185','#a3e635','#c4b5fd','#fb923c','#34d399','#f9a8d4','#38bdf8','#fde047','#f472b6','#93c5fd','#fdba74','#e879f9','#bef264','#5eead4','#fca5a5','#fcd34d')

GeoRoutes <- function(data,from_longitude,from_latitude,to_longitude,to_latitude,map,theme='nocturne',width='100%',height=460,SeriesParams=NULL,GeoParams=NULL,TitleParams=NULL,name=NULL,TooltipParams=NULL,LegendParams=NULL,group=NULL) {
 cols<-c(from_longitude,from_latitude,to_longitude,to_latitude);d<-.pe_domain_table(data,c(cols,name,group),cols);resource<-.pe_map_resource(map)
 for(i in seq_along(cols))if(any(abs(d[[cols[i]]])>c(180,90,180,90)[i]))stop('Routes require geographic longitude/latitude',call.=FALSE)
 pack <- function(frame,ident) {
  labels<-.pe_domain_names(frame,name)
  lapply(seq_len(nrow(frame)),function(i){item<-list(id=paste0(ident,i-1L),coords=list(unname(as.list(frame[i,cols[1:2],with=FALSE])),unname(as.list(frame[i,cols[3:4],with=FALSE]))));if(!is.null(labels))item$name<-labels[i];item})
 }
 if(is.null(group)) {
  ss<-list(.pe_domain_series(list(type='lines',id='routes',name='Segments',coordinateSystem='geo',symbol=list('none','arrow'),symbolSize=8,animation=FALSE,lineStyle=list(width=1.6,opacity=0.92,curveness=0.18,color='#67e8f9'),data=pack(d,'')),SeriesParams))
  legend<-.pe_quiet_legend(LegendParams)
 } else {
  if(!is.character(d[[group]])||anyNA(d[[group]])||any(!nzchar(d[[group]])))stop('group requires nonempty strings',call.=FALSE)
  categories<-unique(d[[group]])
  ss<-vector('list',length(categories))
  for(index in seq_along(categories)) {
   part<-d[d[[group]]==categories[[index]]]
   paint<-.pe_route_colors[((index-1L)%%length(.pe_route_colors))+1L]
   ss[[index]]<-.pe_domain_series(list(type='lines',id=paste0('routes-',index-1L),name=categories[[index]],coordinateSystem='geo',symbol=list('none','arrow'),symbolSize=8,animation=FALSE,lineStyle=list(width=1.6,opacity=0.92,curveness=0.18,color=paint),data=pack(part,paste0(index-1L,'-'))),SeriesParams)
  }
  legend<-.pe_domain_defaults(get('LegendParams',mode='function')(show=TRUE,type='scroll',top=64,left='center'),LegendParams)
 }
 geo<-.pe_domain_defaults(.pe_geo_base(resource$id),GeoParams)
 if(!identical(geo$map,resource$id))stop('GeoParams.map must match the supplied MapDefinition',call.=FALSE)
 .pe_domain_finish(d,ss,list(geo=geo,title=TitleParams,tooltip=.pe_item_tooltip(TooltipParams),legend=legend),theme,width,height,list(resource))
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
ThemeRiver <- function(data,x,value,group,theme='nocturne',width='100%',height=460,SeriesParams=NULL,SingleAxisParams=NULL,LegendParams=NULL,TitleParams=NULL) {
 d<-.pe_domain_table(data,c(x,value,group),value)
 if(any(d[[value]]<0))stop('ThemeRiver requires nonnegative magnitudes',call.=FALSE)
 if(anyNA(d[[x]])||anyNA(d[[group]])||!is.character(d[[group]])||anyDuplicated(d[,c(x,group),with=FALSE]))stop('Unique nonmissing x/category observations required',call.=FALSE)
 groups<-unique(d[[group]])
 if(nrow(d)!=data.table::uniqueN(d[[x]])*length(groups))stop('Supply complete x/category states; missing magnitudes are not zeros',call.=FALSE)
 temporal<-inherits(d[[x]],c('Date','POSIXct','POSIXlt'));axis_type<-if(temporal)'time' else 'value'
 if(!temporal&&!is.numeric(d[[x]])&&(is.null(SingleAxisParams)||!identical(SingleAxisParams$type,'time')))stop('ThemeRiver textual x requires explicit SingleAxisParams(type="time")',call.=FALSE)
 ss<-list(type='themeRiver',id='river',data=lapply(seq_len(nrow(d)),function(i)unname(as.list(d[i,c(x,value,group),with=FALSE]))))
 ss<-.pe_domain_series(ss,SeriesParams)
 axis<-.pe_domain_defaults(get('SingleAxisParams',mode='function')(type=axis_type,bottom=45,top=65),SingleAxisParams)
 legend<-.pe_domain_defaults(get('LegendParams',mode='function')(data=as.list(groups),top=8),LegendParams)
 .pe_domain_finish(d,list(ss),list(singleAxis=axis,legend=legend,title=TitleParams),theme,width,height)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
PictorialBar <- function(data,x,y,symbol='roundRect',symbolRepeat=TRUE,symbolSize=c(18,6),symbolMargin=2,symbolClip=TRUE,theme='nocturne',width='100%',height=460,SeriesParams=NULL,XAxisParams=NULL,YAxisParams=NULL,TitleParams=NULL) {
 d<-.pe_domain_table(data,c(x,y),y)
 ss<-list(type='pictorialBar',id='pictorial',symbol=symbol,symbolRepeat=symbolRepeat,symbolSize=if(length(symbolSize)==1L)unname(symbolSize) else as.list(symbolSize),symbolMargin=symbolMargin,symbolClip=symbolClip,data=as.list(d[[y]]))
 ss<-.pe_domain_series(ss,SeriesParams)
 xa<-.pe_domain_defaults(get('XAxisParams',mode='function')(type='category',data=as.list(d[[x]])),XAxisParams)
 ya<-.pe_domain_defaults(get('YAxisParams',mode='function')(type='value'),YAxisParams)
 .pe_domain_finish(d,list(ss),list(xAxis=xa,yAxis=ya,title=TitleParams),theme,width,height)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
EffectScatter <- function(data,x,y,symbolSize=12,theme='nocturne',width='100%',height=460,SeriesParams=NULL,XAxisParams=NULL,YAxisParams=NULL,TitleParams=NULL) {
 d<-.pe_domain_table(data,c(x,y),c(x,y))
 ss<-list(type='effectScatter',id='effects',showEffectOn='emphasis',symbolSize=symbolSize,data=lapply(seq_len(nrow(d)),function(i)unname(as.list(d[i,c(x,y),with=FALSE]))))
 ss<-.pe_domain_series(ss,SeriesParams)
 xa<-.pe_domain_defaults(get('XAxisParams',mode='function')(type='value'),XAxisParams)
 ya<-.pe_domain_defaults(get('YAxisParams',mode='function')(type='value'),YAxisParams)
 .pe_domain_finish(d,list(ss),list(xAxis=xa,yAxis=ya,title=TitleParams),theme,width,height)
}

.pe_polar_domain <- function(kind,data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams) {
 d<-.pe_domain_table(data,c(angle,radius),c(angle,radius))
 ss<-list(type=kind,id='polar',coordinateSystem='polar',data=lapply(seq_len(nrow(d)),function(i)unname(as.list(d[i,c(radius,angle),with=FALSE]))))
 ss<-.pe_domain_series(ss,SeriesParams)
 polar<-.pe_domain_defaults(get('PolarParams',mode='function')(radius='70%'),PolarParams)
 aa<-.pe_domain_defaults(get('AngleAxisParams',mode='function')(type='value',min=0,max=360),AngleAxisParams)
 ra<-.pe_domain_defaults(get('RadiusAxisParams',mode='function')(type='value'),RadiusAxisParams)
 .pe_domain_finish(d,list(ss),list(polar=polar,angleAxis=aa,radiusAxis=ra,title=TitleParams),theme,width,height)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
PolarLines <- function(data,angle,radius,theme='nocturne',width='100%',height=460,SeriesParams=NULL,PolarParams=NULL,AngleAxisParams=NULL,RadiusAxisParams=NULL,TitleParams=NULL) {
 .pe_polar_domain('line',data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
PolarBars <- function(data,angle,radius,theme='nocturne',width='100%',height=460,SeriesParams=NULL,PolarParams=NULL,AngleAxisParams=NULL,RadiusAxisParams=NULL,TitleParams=NULL) {
 .pe_polar_domain('bar',data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
PolarScatter <- function(data,angle,radius,theme='nocturne',width='100%',height=460,SeriesParams=NULL,PolarParams=NULL,AngleAxisParams=NULL,RadiusAxisParams=NULL,TitleParams=NULL) {
 .pe_polar_domain('scatter',data,angle,radius,theme,width,height,SeriesParams,PolarParams,AngleAxisParams,RadiusAxisParams,TitleParams)
}


#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
MatrixHeatmap <- function(data,x,y,value,theme='nocturne',width='100%',height=460,SeriesParams=NULL,MatrixParams=NULL,VisualMapParams=NULL,TitleParams=NULL) {
 d<-.pe_domain_table(data,c(x,y,value),value)
 if(anyNA(d[[x]])||anyNA(d[[y]])||anyDuplicated(d[,c(x,y),with=FALSE]))stop('Supply unique nonmissing matrix cells',call.=FALSE)
 xs<-unique(d[[x]]);ys<-unique(d[[y]])
 if(!is.character(xs)||!is.character(ys))stop('Matrix categories must be strings',call.=FALSE)
 ss<-.pe_domain_series(list(type='heatmap',id='matrix-cells',coordinateSystem='matrix',data=lapply(seq_len(nrow(d)),function(i)unname(as.list(d[i,c(x,y,value),with=FALSE])))),SeriesParams)
 matrix<-.pe_domain_defaults(get('MatrixParams',mode='function')(XParams=XParams(data=as.list(xs)),YParams=YParams(data=as.list(ys)),top=75,bottom=70,left=65,right=30),MatrixParams)
 if(!identical(unlist(matrix$x$data,use.names=FALSE),xs)||!identical(unlist(matrix$y$data,use.names=FALSE),ys))stop('MatrixParams categories must match supplied cell identities',call.=FALSE)
 vm<-.pe_domain_defaults(get('VisualMapParams',mode='function')(id='pe-domain-values',min=min(d[[value]]),max=max(d[[value]]),dimension=2,orient='horizontal',left='center',bottom=10),VisualMapParams)
 .pe_domain_finish(d,list(ss),list(matrix=matrix,visualMap=vm,title=TitleParams),theme,width,height)
}


#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
GeoBubbles <- function(data,longitude,latitude,value,map,symbolSize=c(8,40),theme='nocturne',width='100%',height=460,SeriesParams=NULL,GeoParams=NULL,VisualMapParams=NULL,TitleParams=NULL,name=NULL,TooltipParams=NULL,LegendParams=NULL,color_value=NULL) {
 numeric_cols<-c(longitude,latitude,value,color_value)
 d<-.pe_domain_table(data,c(longitude,latitude,value,color_value,name),numeric_cols)
 if(any(d[[value]]<0))stop('GeoBubbles requires nonnegative supplied magnitudes',call.=FALSE)
 if(!is.numeric(symbolSize)||length(symbolSize)!=2L||any(!is.finite(symbolSize))||any(symbolSize<=0)||symbolSize[1]>symbolSize[2])stop('symbolSize requires an ordered positive diameter range',call.=FALSE)
 if(is.null(color_value)) {
  encoding<-InRangeParams(symbolSize=as.list(symbolSize),color=list('#7dd3fc','#fbbf24','#f97316'))
  vm<-.pe_domain_defaults(get('VisualMapParams',mode='function')(dimension=2,min=min(d[[value]]),max=max(d[[value]]),show=TRUE,orient='horizontal',left='center',bottom=8,InRangeParams=encoding),VisualMapParams)
  return(GeoPoints(d,longitude,latitude,map=map,value=value,name=name,theme=theme,width=width,height=height,SeriesParams=SeriesParams,GeoParams=GeoParams,VisualMapParams=vm,TitleParams=TitleParams,TooltipParams=TooltipParams,LegendParams=LegendParams))
 }
 size_vm<-get('VisualMapParams',mode='function')(id='pe-bubble-size',dimension=2,min=min(d[[value]]),max=max(d[[value]]),show=FALSE,InRangeParams=InRangeParams(symbolSize=as.list(symbolSize)))
 color_vm<-.pe_domain_defaults(get('VisualMapParams',mode='function')(id='pe-bubble-color',dimension=3,min=min(d[[color_value]]),max=max(d[[color_value]]),show=TRUE,orient='horizontal',left='center',bottom=8,InRangeParams=InRangeParams(color=list('#7dd3fc','#fbbf24','#f97316'))),VisualMapParams)
 resource<-.pe_map_resource(map)
 labels<-.pe_domain_names(d,name)
 cols<-c(longitude,latitude,value,color_value)
 ss<-list(type='scatter',id='locations',name='Locations',coordinateSystem='geo',symbolSize=symbolSize,selectedMode='multiple',animation=FALSE,itemStyle=list(borderColor='#10202c',borderWidth=1),data=lapply(seq_len(nrow(d)),function(i){item<-list(id=as.character(i-1L),value=unname(as.list(d[i,..cols])));if(!is.null(labels))item$name<-labels[i];item}))
 if(!is.null(labels)){ss$label<-list(show=TRUE,formatter='{b}',color='#f7fbff',fontSize=11,position='right');ss$labelLayout<-list(hideOverlap=TRUE);ss$emphasis<-list(label=list(show=TRUE),itemStyle=list(borderColor='#f8fafc',borderWidth=1.5))}
 ss<-.pe_domain_series(ss,SeriesParams)
 geo<-.pe_domain_defaults(.pe_geo_base(resource$id),GeoParams)
 if(!identical(geo$map,resource$id))stop('GeoParams.map must match the supplied MapDefinition',call.=FALSE)
 .pe_domain_finish(d,list(ss),list(geo=geo,visualMap=list(size_vm,color_vm),title=TitleParams,tooltip=.pe_item_tooltip(TooltipParams),legend=.pe_quiet_legend(LegendParams)),theme,width,height,list(resource))
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
FlowGL <- function(data,x,y,u,v,particleDensity=32L,particleSpeed=1,theme='nocturne',width='100%',height=460,SeriesParams=NULL,XAxisParams=NULL,YAxisParams=NULL,TitleParams=NULL) {
 d<-.pe_domain_table(data,c(x,y,u,v),c(x,y,u,v))
 if(!is.numeric(particleDensity)||length(particleDensity)!=1L||!is.finite(particleDensity)||particleDensity!=as.integer(particleDensity)||particleDensity<1||particleDensity>512)stop('particleDensity requires an integer from 1 to 512',call.=FALSE)
 if(!is.numeric(particleSpeed)||length(particleSpeed)!=1L||!is.finite(particleSpeed)||particleSpeed<0)stop('particleSpeed requires a nonnegative finite value',call.=FALSE)
 ss<-.pe_domain_series(list(type='flowGL',id='supplied-flow',coordinateSystem='cartesian2d',particleDensity=particleDensity,particleSpeed=particleSpeed,data=lapply(seq_len(nrow(d)),function(i)unname(as.list(d[i,c(x,y,u,v),with=FALSE])))),SeriesParams)
 xa<-.pe_domain_defaults(get('XAxisParams',mode='function')(type='value'),XAxisParams)
 ya<-.pe_domain_defaults(get('YAxisParams',mode='function')(type='value'),YAxisParams)
 .pe_domain_finish(d,list(ss),list(xAxis=xa,yAxis=ya,title=TitleParams),theme,width,height)
}
