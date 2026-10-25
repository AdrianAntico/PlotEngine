# Supplied rectangular regions use native markArea, not inferred joint geometry.
vi_rectangle_regions <- function(data,x_lower,x_upper,y_lower,y_upper,region,
                                  label=NULL,points=NULL,x=NULL,y=NULL,point_id=NULL,
                                  title="Supplied rectangular regions",x_label="x",y_label="y",
                                  palette=c("#2563eb","#d97706","#0f766e"),opacity=.16,
                                  metadata=list(),native=list(),controls=NULL) {
  z<-.vi_scientific_input(data,c(x_lower,x_upper,y_lower,y_upper),metadata);d<-z$data
  .vi_columns(d,c(region,label))
  if(length(region)!=1L||anyDuplicated(d[[region]]))
    .vi_data_stop("REGION_ID","region","supply one unique identity per rectangle")
  if(!length(palette)||!is.character(palette)||anyNA(palette)||!is.numeric(opacity)||length(opacity)!=1L||!is.finite(opacity)||opacity<0||opacity>1)
    .vi_data_stop("REGION_STYLE","palette/opacity","supply colors and opacity between zero and one")
  names<-if(is.null(label))as.character(d[[region]]) else as.character(d[[label]])
  areas<-lapply(seq_len(nrow(d)),function(i)list(
    list(id=paste0("region-",i-1L),name=names[i],viBounds=list(d[[x_lower]][i],d[[x_upper]][i],d[[y_lower]][i],d[[y_upper]][i]),xAxis=d[[x_lower]][i],yAxis=d[[y_lower]][i],
      itemStyle=list(color=palette[(i-1L)%%length(palette)+1L],opacity=opacity,borderWidth=1,borderColor=palette[(i-1L)%%length(palette)+1L])),
    list(xAxis=d[[x_upper]][i],yAxis=d[[y_upper]][i])))
  px<-py<-numeric();draws<-list();point_meta<-NULL;point_ids<-NULL
  if(!is.null(points)) {
    p<-.vi_scientific_input(points,c(x,y),list());pd<-p$data;.vi_columns(pd,point_id)
    px<-pd[[x]];py<-pd[[y]];point_meta<-p$metadata
    point_ids<-if(is.null(point_id))seq_len(nrow(pd)) else pd[[point_id]]
    draws<-lapply(seq_len(nrow(pd)),function(i)list(id=paste0("draw-",i-1L),name=as.character(point_ids[i]),value=list(px[i],py[i])))
  }
  bounds<-function(v)if(length(v))range(v) else c(0,1)
  xb<-bounds(c(d[[x_lower]],d[[x_upper]],px));yb<-bounds(c(d[[y_lower]],d[[y_upper]],py))
  m<-z$metadata;m$rectangle_regions<-list(mapping=list(x_lower=x_lower,x_upper=x_upper,y_lower=y_lower,y_upper=y_upper,region=region,label=label),
    identities=data.table::copy(d[[region]]),input_rows=seq_len(nrow(d)),
    coordinates=lapply(seq_len(nrow(d)),function(i)list(d[[x_lower]][i],d[[x_upper]][i],d[[y_lower]][i],d[[y_upper]][i])),
    point_identities=data.table::copy(point_ids),point_metadata=point_meta,
    meaning="explicit supplied axis-aligned rectangles; no joint coverage, membership, probability or marginal-to-joint inference")
  option<-list(animation=FALSE,title=list(text=title,subtext="Supplied rectangles and draws; no coverage or distribution estimation"),
    grid=list(left=80,right=35,top=85,bottom=65,containLabel=FALSE),
    xAxis=list(type="value",name=x_label,nameLocation="middle",nameGap=35,min=xb[1],max=xb[2]),
    yAxis=list(type="value",name=y_label,min=yb[1],max=yb[2]),
    tooltip=list(trigger="item",formatter=htmlwidgets::JS("function(p){function e(x){return String(x).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}if(p.componentType==='markArea'){var v=p.data.viBounds;return e(p.name)+'<br/>x: ['+v[0]+', '+v[1]+']<br/>y: ['+v[2]+', '+v[3]+']';}return e(p.name)+': ('+p.value[0]+', '+p.value[1]+')';}")),
    series=list(list(id="supplied-region-draws",name="Supplied draws",type="scatter",symbolSize=8,data=draws,
      itemStyle=list(color="#172554",opacity=.8),markArea=list(silent=FALSE,label=list(show=TRUE,position="insideTop",color="#334155",textBorderWidth=0),data=areas))))
  .vi_scientific_finish(option,native,controls,m)
}
