# Semantic theme edits compile to existing portable native ECharts definitions.
.vi_theme_tokens <- function(values,strict_colors=TRUE) {
 out<-list()
 put<-function(path,value) {
  nest<-function(parts) {z<-list();z[[parts[[1L]]]]<-if(length(parts)==1L)value else nest(parts[-1L]);z}
  out<<-.vi_object_merge(out,nest(path))
 }
 for(name in names(values)) {
  value<-values[[name]];if(is.null(value))next
  if(name%in%c("background","foreground","grid_color","selection_color")) {
   if(strict_colors&&(!is.character(value)||length(value)!=1L||is.na(value)||!grepl("^#[0-9a-fA-F]{6}$",value)))stop("VI_THEME: ",name," requires #RRGGBB",call.=FALSE)
  } else if(name%in%c("font_size","title_size","line_width","corner_radius")) {
   bounds<-switch(name,font_size=c(8,72),title_size=c(8,72),line_width=c(.5,12),corner_radius=c(0,24))
   if(!is.numeric(value)||length(value)!=1L||!is.finite(value)||value<bounds[1]||value>bounds[2])stop("VI_THEME: ",name," outside supported range",call.=FALSE)
  } else if(name=="grid_type") {
   if(!is.character(value)||length(value)!=1L||!value%in%c("solid","dashed","dotted","none"))stop("VI_THEME: invalid grid_type",call.=FALSE)
  } else if(name=="font_family") .vi_hl_text(value,"font_family",FALSE) else stop("VI_THEME: unknown token ",name,call.=FALSE)
  axes<-c("xAxis","yAxis","categoryAxis","valueAxis","timeAxis","logAxis")
  if(name=="background") {
   put("backgroundColor",value);put(c("tooltip","backgroundColor"),value);put(c("dataZoom","backgroundColor"),value)
  } else if(name%in%c("foreground","font_family","font_size")) {
   key<-switch(name,foreground="color",font_family="fontFamily",font_size="fontSize")
   for(root in c("textStyle","title.textStyle","title.subtextStyle","legend.textStyle","legend.pageTextStyle","tooltip.textStyle","visualMap.textStyle","dataZoom.textStyle"))put(c(strsplit(root,".",fixed=TRUE)[[1]],key),value)
   for(axis in axes)for(part in c("axisLabel","nameTextStyle"))put(c(axis,part,key),value)
   if(name=="foreground")put(c("toolbox","iconStyle","borderColor"),value)
  } else if(name=="title_size")put(c("title","textStyle","fontSize"),value)
  else if(name%in%c("grid_color","grid_type")) {
   for(axis in axes) {
    if(name=="grid_color")put(c(axis,"splitLine","lineStyle","color"),value) else {
     put(c(axis,"splitLine","show"),value!="none");put(c(axis,"splitLine","lineStyle","type"),if(value=="none")"solid" else value)
    }
   }
  } else if(name=="line_width")put(c("line","lineStyle","width"),value)
  else if(name=="corner_radius") {
   put(c("bar","itemStyle","borderRadius"),c(value,value,0,0))
   put(c("tooltip","extraCssText"),paste0("border-radius:",value,"px;box-shadow:0 8px 24px rgba(0,0,0,.18);"))
  } else if(name=="selection_color")for(family in c("line","bar","scatter","heatmap","pie","boxplot","candlestick"))put(c(family,"select","itemStyle","borderColor"),value)
 }
 if(!is.null(values$title_size))put(c("title","textStyle","fontSize"),values$title_size)
 out
}
