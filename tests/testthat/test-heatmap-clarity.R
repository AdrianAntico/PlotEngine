# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('Heatmap continuous color cells use untextured native contrast defaults', {
 d<-data.table::data.table(x=c('A','B','A','B'),y=c('P','P','Q','Q'),v=c(-0,1.0000000000000002,NA,-1))
 for(theme in c('nocturne','editorial','copper')) {
  p<-.pe_family_engines$Heatmap(data=d,x='x',y='y',value='v',domain=c(-1,1),theme=theme)
  o<-vi_plot_option(p)
  expect_true(o$aria$enabled)
  expect_false(o$aria$decal$show)
  expect_equal(o$series[[1]]$label$color,o$textStyle$color)
  expect_equal(o$series[[1]]$label$backgroundColor,o$backgroundColor)
  expect_equal(o$series[[1]]$label$textBorderWidth,0)
  expect_equal(o$yAxis$nameGap,64)
  expect_identical(lapply(p$prepared$data,serialize,NULL),lapply(d,serialize,NULL))
  path<-tempfile(fileext='.rds');vi_save(p,path);q<-vi_open(path)
  expect_equal(vi_plot_option(q),o)
  z<-vi_customize(q,theme='aurora');oz<-vi_plot_option(z)
  expect_false(oz$aria$decal$show);expect_equal(oz$series[[1]]$label$color,oz$textStyle$color)
  expect_equal(oz$series[[1]]$label$backgroundColor,oz$backgroundColor)
 }
})
test_that('native Heatmap theme styling keeps per-cell ink and authored overrides', {
 p<-vi_chart(list(xAxis=list(type='category',data=c('A','B')),yAxis=list(type='category',data='P'),visualMap=list(min=-1,max=1),series=list(list(type='heatmap',data=list(list(0,0,-1),list(1,0,1)),label=list(show=TRUE)))))
 q<-vi_design_apply(p,'nocturne',vi_designs());expect_null(q$option$series[[1]]$label$color);expect_equal(q$option$series[[1]]$label$textBorderWidth,0)
 r<-vi_design_apply(p,'nocturne',vi_designs(),native=list(series=list(list(label=list(color='#ff00ff',textBorderWidth=2)))))
 expect_equal(r$option$series[[1]]$label$color,'#ff00ff');expect_equal(r$option$series[[1]]$label$textBorderWidth,2)
})
test_that('explicit Heatmap texture and label treatments retain priority', {
 d<-data.table::data.table(x=c('A','B'),y=c('P','P'),v=c(-1,1))
 p<-.pe_family_engines$Heatmap(data=d,x='x',y='y',value='v',theme='nocturne',native=list(aria=list(decal=list(show=TRUE)),series=list(list(label=list(color='#ff00ff',textBorderWidth=2,textBorderColor='#000000')))))
 for(q in list(p,vi_customize(p,theme='editorial'))) {
  o<-vi_plot_option(q);expect_true(o$aria$decal$show)
  expect_equal(o$series[[1]]$label$color,'#ff00ff')
  expect_equal(o$series[[1]]$label$textBorderWidth,2)
 }
 b<-.pe_family_engines$Bars(data=d,x='x',y='v');expect_false(vi_plot_option(b)$aria$decal$show)
 q<-.pe_family_engines$Heatmap(data=d,x='x',y='y',value='v',native=list(yAxis=list(nameGap=90)))
 expect_equal(vi_plot_option(q)$yAxis$nameGap,90)
})
