# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('compact heat readings retain values, overrides and archives', {
 d<-data.table::data.table(x=c('a','b','c'),y='one',v=c(1/3,1e12,NA_real_))
 c<-.pe_family_engines$Heatmap(d,'x','y','v');supplied<-vi_plot_option(c)$series[[1]]$data
 expect_match(as.character(vi_plot_option(c)$series[[1]]$label$formatter),'viHeatCell',fixed=TRUE)
 for(theme in c('studio','editorial','nocturne')) {
  c<-vi_customize(c,theme=theme)
  expect_equal(vi_plot_option(c)$series[[1]]$data,supplied)
 }
 path<-tempfile(fileext='.rds');vi_save(c,path);reopened<-vi_open(path)
 expect_equal(vi_plot_option(reopened)$series[[1]]$data,supplied)
 for(text in c('Authored','{@[2]}')) {
  own<-vi_customize(c,native=list(series=list(list(label=list(formatter=text,show=FALSE)))))
  own<-vi_customize(own,theme='journal')
  expect_identical(vi_plot_option(own)$series[[1]]$label$formatter,text)
  expect_false(vi_plot_option(own)$series[[1]]$label$show)
 }
})

test_that('scientific narrow header clearance leaves geometry intact', {
 d<-data.table::data.table(x=c(0,1),y=c(0,1),xe=c(1,2),ye=c(1,2))
 c<-.pe_family_engines$Vectors(d,'x','y','xe','ye')
 narrow<-Filter(function(x)identical(x$query$maxWidth,420),c$option$media)[[1]]$option
 expect_equal(narrow$grid$top,124)
 expect_equal(narrow$grid$width,280)
 own<-.pe_family_engines$Vectors(d,'x','y','xe','ye',native=list(media=list(list(query=list(maxWidth=420),option=list(grid=list(top=199))))))
 expect_equal(own$option$media[[1]]$option$grid$top,199)
})
