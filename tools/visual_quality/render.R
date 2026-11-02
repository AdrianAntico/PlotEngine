args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]];provider<-args[[3]];dir.create(out,recursive=TRUE,showWarnings=FALSE)
library(data.table)
trend<-data.table(day=as.Date('2026-01-01')+0:35,value=round(100+1.6*(0:35)+14*sin((0:35)/4),1))
bars<-data.table(region=c('North','East','Central','South','West'),value=c(72,93,61,84,106))
points<-data.table(x=round(seq(18,92,length.out=80),1),y=round(20+.64*seq(18,92,length.out=80)+9*sin((1:80)*1.7),1))
pie<-data.table(region=c('North','East','South','West'),value=c(38,27,21,14))
if(provider=='autoplots') {
 library(AutoPlots)
 charts<-list(lines=Line(trend,XVar='day',YVar='value',PreAgg=FALSE),bars=Bar(bars,XVar='region',YVar='value',PreAgg=FALSE),areas=Area(trend,XVar='day',YVar='value',PreAgg=FALSE),points=Scatter(points,XVar='x',YVar='y'),pie=Pie(pie,XVar='region',YVar='value',PreAgg=FALSE))
 # Strong published treatments, using only the built-in theme argument.
 charts$areas_chatgpt<-Area(trend,XVar='day',YVar='value',PreAgg=FALSE,Theme='chatgpt')
 charts$areas_royal<-Area(trend,XVar='day',YVar='value',PreAgg=FALSE,Theme='royal')
} else {
 library(VisualizationIntelligence)
 charts<-list(lines=Lines(trend,'day','value'),bars=Bars(bars,'region','value'),areas=Areas(trend,'day','value'),points=Points(points,'x','y'),pie=Pie(pie,'region','value'))
 for(theme in intersect(c('nocturne','journal','aurora','blueprint','contrast-light'),names(vi_design_inspect(vi_designs()))))charts[[paste0('areas_',theme)]]<-Areas(trend,'day','value',theme=theme)
}
for(n in names(charts)) {
 widget<-if(provider=='autoplots')charts[[n]] else vi_render(charts[[n]])
 htmlwidgets::saveWidget(widget,file.path(out,paste0(n,'.html')),selfcontained=FALSE)
}
jsonlite::write_json(list(trend=trend,bars=bars,points=points,pie=pie),file.path(out,'supplied-data.json'),dataframe='rows',auto_unbox=TRUE)
cat('Rendered',length(charts),'installed',provider,'fixtures\n')
