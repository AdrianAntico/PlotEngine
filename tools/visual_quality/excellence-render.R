args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]];provider<-args[[3]];dir.create(out,recursive=TRUE,showWarnings=FALSE)
library(data.table)
trend<-data.table(day=as.Date('2026-01-01')+0:35,value=round(100+1.6*(0:35)+14*sin((0:35)/4),1))
bars<-data.table(region=c('North','East','Central','South','West'),value=c(72,93,61,84,106))
points<-data.table(x=round(seq(18,92,length.out=80),1),y=round(20+.64*seq(18,92,length.out=80)+9*sin((1:80)*1.7),1))
pie<-data.table(region=c('North','East','South','West'),value=c(38,27,21,14))
if(provider=='autoplots') {
 library(AutoPlots)
 charts<-list(lines=Line(trend,XVar='day',YVar='value',PreAgg=FALSE,Height=560),bars=Bar(bars,XVar='region',YVar='value',PreAgg=FALSE,Height=560),areas=Area(trend,XVar='day',YVar='value',PreAgg=FALSE,Height=560),points=Scatter(points,XVar='x',YVar='y',Height=560),pie=Pie(pie,XVar='region',YVar='value',PreAgg=FALSE,Height=560))
 # Strong published treatments, using only the built-in theme argument.
 charts$areas_chatgpt<-Area(trend,XVar='day',YVar='value',PreAgg=FALSE,Theme='chatgpt')
 charts$areas_royal<-Area(trend,XVar='day',YVar='value',PreAgg=FALSE,Theme='royal')
} else {
 library(VisualizationIntelligence)
 charts<-list(lines=Lines(trend,'day','value',height=560),bars=Bars(bars,'region','value',height=560),areas=Areas(trend,'day','value',height=560),points=Points(points,'x','y',height=560),pie=Pie(pie,'region','value',height=560))
 for(theme in intersect(c('nocturne','journal','aurora','blueprint','contrast-light'),names(vi_design_inspect(vi_designs()))))charts[[paste0('areas_',theme)]]<-Areas(trend,'day','value',theme=theme)
}
if(provider!='autoplots') {
 grouped<-rbind(copy(trend)[,cohort:="North"],copy(trend)[,`:=`(cohort="South",value=value+12)])
 charts$navigation_both<-Lines(trend,'day','value',zoom='both',height=560)
 charts$grouped<-Lines(grouped,'day','value',group='cohort',height=560)
 charts$faceted<-Lines(grouped,'day','value',group='cohort',display=list(type='grid',columns=2))
 charts$nested<-Display(Display(charts$grouped),design='editorial')
 charts$customized<-vi_customize(charts$grouped,series='North',line_width=5)
 for(nm in names(vi_design_inspect(vi_designs()))) {
  charts[[paste0('theme_',nm)]]<-Display(Lines(trend,'day','value',design=nm,height=360),Bars(bars,'region','value',design=nm,height=360),Pie(pie,'region','value',design=nm,height=360),columns=1)
 }
}
if(provider!='autoplots') {
 heat<-fread('inst/examples/visual-excellence-2/heatmap.csv');counts<-fread('inst/examples/distributions-atlas/counts.csv');forest<-fread('inst/examples/geometry-atlas/forest-sparse.csv')
 surface<-CJ(y=0:3,x=0:4);surface[,z:=(x-2)*(y-1.5)/3]
 ohlc<-data.table(day=c('A','B','C','D'),open=c(8,9,7,10),close=c(9,7,10,12),low=c(7,6,6,9),high=c(10,10,11,13))
 charts$heatmap<-Heatmap(heat,'period','feature','intensity',height=560)
 density<-fread('inst/examples/distributions-atlas/density-north.csv');charts$distribution<-vi_design_apply(vi_distribution(vi_prepare_distribution(density,'density'),'density'),'nocturne');charts$distribution$display$height<-560
 charts$forest<-Forest(forest,'label','estimate','lower','upper',height=560)
 charts$surface<-Surface3D(surface,'x','y','z',height=560)
 charts$candles<-Candles(ohlc,'day',height=560)
}
for(n in names(charts)) {
 if(inherits(charts[[n]],'vi_board')){htmltools::save_html(charts[[n]],file.path(out,paste0(n,'.html')));next}
 widget<-if(provider=='autoplots')charts[[n]] else vi_render(charts[[n]])
 htmlwidgets::saveWidget(widget,file.path(out,paste0(n,'.html')),selfcontained=FALSE)
}
jsonlite::write_json(list(trend=trend,bars=bars,points=points,pie=pie),file.path(out,'supplied-data.json'),dataframe='rows',auto_unbox=TRUE)
cat('Rendered',length(charts),'installed',provider,'fixtures\n')
