# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('ten dimensional phone axes retain data, labels and authored orientation', {
 d<-data.table::as.data.table(setNames(lapply(0:9,function(i)as.double(0:11)*10^i),paste('Long dimension',0:9)))
 c<-.pe_family_engines$Parallel(d,names(d));source<-c$option$dataset
 expect_equal(c$option$media[[1]]$option$parallel$layout,'vertical')
 expect_equal(c$option$media[[2]]$option$parallel$layout,'horizontal')
 expect_length(c$option$media[[1]]$option$parallelAxis,10)
 for(i in 1:10)expect_equal(gsub('[[:space:]]','',c$option$media[[1]]$option$parallelAxis[[i]]$name),gsub('[[:space:]]','',names(d)[i]))
 for(theme in c('journal','blueprint','nocturne')) {
  c<-vi_customize(c,theme=theme);expect_equal(c$option$dataset,source)
  expect_equal(c$option$media[[1]]$option$parallel$layout,'vertical')
 }
 own<-vi_customize(c,native=list(parallel=list(layout='horizontal',left=70)))
 expect_equal(own$option$media[[1]]$option$parallel$layout,'horizontal')
 expect_equal(own$option$media[[1]]$option$parallel$left,70)
})

test_that('dense parallel keeps exact data and all dimensions', {
 d<-data.table::as.data.table(setNames(lapply(0:5,function(i)as.double(0:639)*10^i),paste('Long dimension',0:5)))
 c<-.pe_family_engines$Parallel(d,names(d));source<-c$option$dataset
 expect_equal(c$option$series[[1]]$lineStyle$opacity,.12)
 expect_equal(c$option$series[[1]]$lineStyle$width,.9)
 axes<-c$option$media[[1]]$option$parallelAxis
 expect_equal(vapply(axes,function(a)a$nameLocation,''),rep(c('end','start'),3))
 expect_equal(axes[[1]]$nameTextStyle$align,'left')
 expect_equal(axes[[6]]$nameTextStyle$align,'right')
 for(i in seq_along(axes)) {
  expect_equal(gsub('[[:space:]]','',axes[[i]]$name),gsub('[[:space:]]','',names(d)[i]))
  expect_null(axes[[i]]$splitNumber);expect_null(axes[[i]]$min);expect_null(axes[[i]]$max)
 }
 c<-vi_customize(c,theme='journal');expect_equal(c$option$dataset,source)
 p<-tempfile(fileext='.rds');vi_save(c,p);expect_equal(vi_open(p)$option$dataset,source)
 own<-.pe_family_engines$Parallel(d,names(d),opacity=.7,line_width=3,native=list(media=list(list(query=list(maxWidth=500),option=list(parallel=list(left=90))))))
 expect_equal(own$option$series[[1]]$lineStyle$opacity,.7)
 expect_equal(own$option$media[[1]]$option$parallel$left,90)
 own<-vi_customize(c,native=list(parallelAxis=list(list(axisLabel=list(formatter='OWN',fontSize=15)))))
 expect_equal(own$option$media[[1]]$option$parallelAxis[[1]]$axisLabel$formatter,'OWN')
 expect_equal(vi_customize(own,theme='aurora')$option$media[[1]]$option$parallelAxis[[1]]$axisLabel$fontSize,15)
})

test_that('quiet themes clear generated Cartesian axis glow', {
 d<-data.table::data.table(day=c('a','b'),open=c(2,3),close=c(3,2),low=c(1,1),high=c(4,4))
 c<-vi_customize(.pe_family_engines$Candles(d,'day'),theme='journal')
 expect_equal(vi_plot_option(c)$xAxis$nameTextStyle$textShadowBlur,0)
 expect_false(identical(vi_plot_option(c)$series[[1]]$itemStyle$color,vi_plot_option(.pe_family_engines$Candles(d,'day'))$series[[1]]$itemStyle$color))
 marked<-vi_customize(.pe_family_engines$Candles(d,'day',native=list(series=list(list(itemStyle=list(color='#123456'))))),theme='journal')
 expect_equal(vi_plot_option(marked)$series[[1]]$itemStyle$color,'#123456')
 own<-vi_customize(.pe_family_engines$Candles(d,'day',native=list(xAxis=list(nameTextStyle=list(textShadowBlur=7)))),theme='journal')
 expect_equal(vi_plot_option(own)$xAxis$nameTextStyle$textShadowBlur,7)
})
