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
  styled<-Update(edited,SeriesParams=SeriesParams(target='supplied',ItemStyleParams=ItemStyleParams(borderWidth=3)))
  expect_equal(PlotOption(styled)$series[[2L]]$itemStyle$borderWidth,3)
  expect_identical(styled$prepared$data,edited$prepared$data)
  expect_error(get(kind)(columns[-1L]),'distinct supplied column')
 }
})


test_that("grouped native-dimensional layers preserve supplied tuples and identities", {
 d<-data.table::data.table(x=c("A","B","A"),g=c("one","one","two"),id=c("a","b","c"),base=c(.5,.75,1),open=c(1,2,3),close=c(2,1,4),low=c(-0,1,2),high=c(4,5,6),q1=c(1,2,3),median=c(2,3,4),q3=c(3,4,5))
 for(kind in c("CandlestickLayer","BoxplotLayer")) {
  columns<-if(kind=="CandlestickLayer")c("open","close","low","high") else c("low","q1","median","q3","high")
  layer<-get(kind)(columns,id="supplied",name="Supplied",axis=1L)
  chart<-Lines(d,x="x",y="base",group="g",keys="id",layers=list(layer))
  option<-PlotOption(chart);expect_length(option$series,4L)
  ids<-vapply(option$series,function(s)if(is.null(s$id))s$name else s$id,character(1));expect_false(anyDuplicated(ids)>0L)
  root_keys<-.pe_render_widget(Lines(d,x="x",y="base",group="g",keys="id"))$x$option$series[[1L]]$data
  mounted<-.pe_render_widget(chart)$x$option
  native<-mounted$series[[3L]];expect_equal(native$viKeyDimension,length(columns)+1L)
  expect_equal(unlist(native$encode$y),seq_along(columns));expect_equal(native$yAxisIndex,1L)
  for(i in 1:2) {
   observed<-unlist(native$data[[i]][seq_along(columns)+1L],use.names=FALSE)
   supplied<-unlist(d[i,columns,with=FALSE],use.names=FALSE)
   expect_identical(writeBin(observed,raw()),writeBin(supplied,raw()))
   expect_identical(native$data[[i]][[length(columns)+2L]],root_keys[[i]][[3L]])
  }
  absent<-mounted$series[[4L]]$data[[2L]]
  expect_true(all(is.na(unlist(absent[seq_along(columns)+1L]))))
  expect_true(is.na(absent[[length(columns)+2L]]))
  expect_identical(writeBin(chart$prepared$data$low,raw()),writeBin(d$low,raw()))
  styled<-Update(chart,SeriesParams=SeriesParams(target=native$id,ItemStyleParams=ItemStyleParams(borderWidth=3)))
  expect_equal(PlotOption(styled)$series[[3L]]$itemStyle$borderWidth,3)
  expect_identical(vapply(PlotOption(styled)$series,function(s)if(is.null(s$id))s$name else s$id,character(1)),ids)
  expect_identical(styled$prepared$data,chart$prepared$data)
  changed<-data.table::copy(d);changed[,high:=high+1]
  edited<-Update(styled,data=changed)
  expect_equal(PlotOption(edited)$series[[3L]]$data[[1L]][[match("high",columns)+1L]],5)
  f<-tempfile(fileext=".rds");Save(edited,f);expect_equal(PlotOption(Open(f)),PlotOption(edited))
 }
})
