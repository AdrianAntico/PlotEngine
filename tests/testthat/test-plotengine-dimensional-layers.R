test_that('native dimensional layers retain explicit supplied roles through data updates', {
 d<-data.table::data.table(x=c('A','B'),base=c(.5,.75),open=c(1,2),close=c(2,1),low=c(-0,1),high=c(4,5),q1=c(1,2),median=c(2,3),q3=c(3,4))
 for(kind in c('CandlestickLayer','BoxplotLayer')) {
  columns<-if(kind=='CandlestickLayer')c('open','close','low','high') else c('low','q1','median','q3','high')
  native<-if(kind=='CandlestickLayer')'candlestick' else 'boxplot'
  layer<-get(kind)(columns,id='supplied',name='Supplied geometry',axis=1L)
  c<-Lines(d,x='x',y='base',layers=list(layer));o<-PlotOption(c);s<-o$series[[2L]]
  expect_equal(s$type,native);expect_equal(s$id,'supplied');expect_equal(s$yAxisIndex,1L)
  expect_equal(unlist(s$encode$y,use.names=FALSE),columns)
  expect_identical(writeBin(c$prepared$data$low,raw()),writeBin(d$low,raw()))
  changed<-data.table::copy(d);changed[,high:=high+1]
  edited<-Update(c,data=changed)
  expect_identical(edited$prepared$data$high,c(5,6));expect_equal(unlist(PlotOption(edited)$series[[2L]]$encode$y,use.names=FALSE),columns)
  f<-tempfile(fileext='.rds');Save(edited,f);expect_equal(PlotOption(Open(f)),PlotOption(edited))
  styled<-Update(edited,SeriesStyle=SeriesStyle(series='supplied',ItemStyle=ItemStyle(borderWidth=3)))
  expect_equal(PlotOption(styled)$series[[2L]]$itemStyle$borderWidth,3)
  expect_identical(styled$prepared$data,edited$prepared$data)
  expect_error(get(kind)(columns[-1L]),'distinct supplied column')
 }
})
