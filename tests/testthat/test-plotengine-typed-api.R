test_that("typed public API preserves direct scientific construction and targeted edits", {
for(n in c('Lines','LineStyle','AxisStyle','SeriesStyle','BarLayer','Update'))stopifnot(!'...'%in%names(formals(get(n))))
stopifnot(!any(startsWith(getNamespaceExports('PlotEngine'),'vi_')))
d<-data.table(Month=c('Jan','Feb','Mar'),Revenue=c(-0,1.0000000000000002,3),Forecast=c(1,2,4),Volume=c(5,6,7))
c<-Lines(d,x='Month',y=c('Revenue','Forecast'),y_axis=c(0L,1L),TitleStyle=TitleStyle(text='Revenue Performance',fontSize=22),LineStyle=LineStyle(width=3),AxisStyle=list(AxisStyle(axis='y',index=0L,name='Revenue'),AxisStyle(axis='y',index=1L,name='Rate')),SeriesStyle=SeriesStyle(series='Forecast',LineStyle=LineStyle(width=2,type='dashed')),layers=list(BarLayer(y='Volume',axis=1L,id='volume',ItemStyle=ItemStyle(opacity=.65))))
o<-PlotOption(c);stopifnot(length(o$series)==3L,length(o$yAxis)==2L,o$title$textStyle$fontSize==22)
stopifnot(identical(vapply(o$series,function(x)as.integer(x$yAxisIndex),0L),c(0L,1L,1L)))
stopifnot(o$series[[1L]]$lineStyle$width==3,o$series[[2L]]$lineStyle$width==2,o$series[[3L]]$id=='volume')
changed<-Update(c,SeriesStyle=SeriesStyle(series='Forecast',LineStyle=LineStyle(width=5)))
stopifnot(identical(PlotOption(changed)$series[[1L]],o$series[[1L]]),PlotOption(changed)$series[[2L]]$lineStyle$width==5)
f<-tempfile(fileext='.rds');Save(changed,f);opened<-Open(f);stopifnot(identical(PlotOption(opened),PlotOption(changed)))


})
