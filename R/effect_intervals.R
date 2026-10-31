# Supplied horizontal effects and intervals; no pooling or significance inference.
vi_forest <- function(data,label,estimate,lower,upper,id=NULL,
                      kind="supplied interval",level=NULL,reference=NULL,
                      title="Supplied effect intervals",x_label=estimate,
                      color="#2563eb",point_size=9,line_width=2,xlim=NULL,
                      metadata=list(),native=list(),controls=NULL) {
 if(inherits(data,"vi_prepared_data")) {
  vi_validate_data_structure(data)
  if(length(metadata)).vi_data_stop("METADATA_REPLACEMENT","metadata","prepared input retains its metadata")
  metadata<-data$metadata;data<-data$data
 }
 .vi_table_check(data);.vi_columns(data,c(label,estimate,lower,upper,id))
 for(n in c(label,estimate,lower,upper))if(length(n)!=1L||is.na(n))
  .vi_data_stop("FOREST_MAPPING","columns","select one column per displayed role")
 for(n in unique(c(estimate,lower,upper))) {
  v<-data[[n]]
  if(!.vi_plain_numeric(v)||any(is.nan(v)|is.infinite(v)))
   .vi_data_stop("FOREST_COORDINATES",n,"use finite plain numeric coordinates or ordinary NA")
 }
 if(any(xor(is.na(data[[lower]]),is.na(data[[upper]]))))
  .vi_data_stop("FOREST_ONE_SIDED","interval","one-sided bounds need a supported open-ended glyph; supply both endpoints or both missing")
 if(!is.null(reference)&&(!is.numeric(reference)||length(reference)!=1L||!is.finite(reference)))
  .vi_data_stop("FOREST_REFERENCE","reference","supply one finite display reference or NULL")
 if(!is.character(kind)||length(kind)!=1L||is.na(kind)||(!is.null(level)&&length(level)!=1L))
  .vi_data_stop("FOREST_MEANING","kind/level","supply one interval description and optional level")
 n<-nrow(data);labels<-as.character(data[[label]])
 if(anyNA(labels)).vi_data_stop("FOREST_LABEL","label","supply display labels for every row")
 keys<-if(is.null(id))seq_len(n) else data[[id]]
 if(!is.null(id)&&(length(id)!=1L||anyDuplicated(keys)))
  .vi_data_stop("FOREST_ID","id","select unique supplied identities; display labels may repeat")
 desc<-paste0(kind,if(is.null(level))"; level unspecified" else paste0("; level ",level))
 items<-lapply(seq_len(n),function(i){
  item<-list(id=paste0("effect-",i-1L),name=labels[i],viMeaning=desc,
   viEstimate=data[[estimate]][i],viLower=data[[lower]][i],viUpper=data[[upper]][i],
   value=list(data[[estimate]][i],i-1L))
  if(!is.null(id))item$viIdentity<-keys[[i]]
  item
 })
 segments<-list();k<-0L
 for(i in which(!is.na(data[[lower]]))) {
  a<-data[[lower]][i];b<-data[[upper]][i];y<-i-1L
  for(coords in list(list(list(a,y),list(b,y)),list(list(a,y-.12),list(a,y+.12)),list(list(b,y-.12),list(b,y+.12)))) {
   k<-k+1L;segments[[k]]<-c(items[[i]][setdiff(names(items[[i]]),c("id","value"))],list(id=paste0("interval-",i-1L,"-",k),coords=coords))
  }
 }
 formatter<-.vi_js("function(p){var d=p.data;function e(x){return String(x).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}function v(x){return x===null||x===undefined?'not supplied':Object.is(x,-0)?'-0':e(x);}return e(d.name)+(Object.prototype.hasOwnProperty.call(d,'viIdentity')?'<br/>Supplied ID: '+v(d.viIdentity):'')+'<br/>'+e(d.viMeaning)+'<br/>Estimate: '+v(d.viEstimate)+'<br/>Lower: '+v(d.viLower)+'<br/>Upper: '+v(d.viUpper);}")
 series<-list(list(id="supplied-effect-intervals",name=kind,type="lines",coordinateSystem="cartesian2d",polyline=FALSE,large=FALSE,
  lineStyle=list(color=color,width=line_width,curveness=0,opacity=1),data=segments,tooltip=list(formatter=formatter)),
  list(id="supplied-effect-estimates",name="Supplied estimates",type="scatter",symbolSize=point_size,itemStyle=list(color=color),data=items,tooltip=list(formatter=formatter)))
 if(!is.null(reference))series[[2]]$markLine<-list(silent=TRUE,symbol="none",data=list(list(xAxis=reference)),label=list(formatter=paste("Reference",reference)),lineStyle=list(type="dashed",color="#64748b"))
 values<-c(data[[estimate]],data[[lower]],data[[upper]],reference);values<-values[!is.na(values)]
 if(is.null(xlim))xlim<-if(length(values))range(values) else c(0,1)
 label_json<-as.character(jsonlite::toJSON(as.list(labels),auto_unbox=FALSE))
 axis_label<-.vi_js(paste0("function(v){var a=",label_json,";return Number.isInteger(v)&&v>=0&&v<a.length?a[v]:'';}"))
 m<-metadata;m$effect_intervals<-list(mapping=list(label=label,estimate=estimate,lower=lower,upper=upper,id=id),
  identities=data.table::copy(keys),input_rows=seq_len(n),kind=kind,level=level,reference=reference,
  meaning="Supplied row order and endpoints; missing interval is not zero uncertainty. No pooling, ranking, significance test or interval estimation.")
 reading<-.vi_reading_policy(c(data[[estimate]],data[[lower]],data[[upper]],reference))
 x_axis<-list(type="value",min=xlim[1],max=xlim[2],name=x_label,nameLocation="middle",nameGap=35,scale=TRUE,
  axisLabel=list(margin=12,hideOverlap=TRUE,formatter=.vi_reading_formatter(reading)))
 option<-list(animation=FALSE,title=list(text=title,subtext=desc),grid=list(left=25,right=55,top=85,bottom=55,containLabel=TRUE),
  xAxis=x_axis,media=.vi_responsive_media(contain_labels=TRUE),
  yAxis=list(type="value",min=-1,max=max(1,n),inverse=TRUE,interval=1,axisLabel=list(formatter=axis_label),splitLine=list(show=FALSE)),
  tooltip=list(trigger="item"),series=series)
 chart<-.vi_scientific_finish(option,native,controls,m)
 if(!missing(color)) chart$presentation_native<-.vi_object_merge(list(series=list(
  list(type="lines",lineStyle=list(color=color)),
  list(type="scatter",itemStyle=list(color=color)))),chart$presentation_native)
 chart
}
