# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('named themes paint secondary axes without replacing their identities or mappings', {
 d<-data.table::data.table(id=1:3,x=c(0,1,2),temperature=c(-0,1.0000000000000002,3),volume=c(1200,1800,2400))
 for(theme in names(vi_designs()$entries))for(mark in c('line','bar','area')) {
  z<-.pe_family_engines$Lines(d,'x','temperature',layers=list(vi_layer('volume',mark,axis='right',name='Volume')),secondary_label='Volume (L)',theme=theme)
  o<-vi_plot_option(z)
  expect_length(o$yAxis,2)
  expect_identical(o$series[[2]]$yAxisIndex,1L)
  expect_identical(o$yAxis[[2]]$position,'right')
  expect_identical(o$yAxis[[2]]$name,'Volume (L)')
  expect_identical(z$prepared$data$temperature,d$temperature)
  expect_identical(z$prepared$data$volume,d$volume)
 }
})

test_that('secondary axis native formatting survives theme refresh and archive', {
 d<-data.table::data.table(x=1:3,y=c(2,4,3),z=c(1200,1800,2400))
 native<-list(yAxis=list(list(axisLabel=list(color='#234567')),list(min=0,max=3000,axisLabel=list(formatter='{value} L',color='#765432'))))
 z<-.pe_family_engines$Lines(d,'x','y',layers=list(vi_layer('z','bar',axis='right',name='Volume')),secondary_label='Volume (L)',native=native)
 for(theme in c('journal','blueprint','nocturne')) {
  z<-vi_customize(z,theme=theme);o<-vi_plot_option(z)
  expect_length(o$yAxis,2);expect_identical(o$yAxis[[2]]$position,'right')
  expect_equal(o$yAxis[[2]]$min,0);expect_equal(o$yAxis[[2]]$max,3000)
  expect_identical(o$yAxis[[2]]$axisLabel$formatter,'{value} L')
  expect_identical(o$yAxis[[2]]$axisLabel$color,'#765432')
  expect_identical(o$yAxis[[1]]$axisLabel$color,'#234567')
 }
 p<-tempfile(fileext='.rds');vi_save(z,p);expect_equal(vi_plot_option(vi_open(p))$yAxis,vi_plot_option(z)$yAxis)
})

test_that('dual-axis responsive legend spacing retains authored placement', {
 d<-data.table::data.table(x=1:3,y=c(2,4,3),z=c(200,400,300))
 z<-.pe_family_engines$Lines(d,'x','y',layers=list(vi_layer('z','bar',axis='right')),theme='journal')
 media<-vi_plot_option(z)$media
 expect_true(any(vapply(media,function(m)identical(m$option$legend$top,'auto')&&identical(m$option$legend$bottom,56),logical(1))))
 direct<-vi_design_apply(z,'journal',native=list(title=list(textStyle=list(fontSize=28,lineHeight=35))))
 # Root-authored header values inherit through generated media; duplicating
 # them into every branch would make later title edits stale.
 o<-vi_plot_option(direct)
 for(m in o$media) {
  resolved<-.vi_object_merge(o,m$option)
  expect_equal(resolved$title$textStyle$fontSize,28)
  expect_equal(resolved$title$textStyle$lineHeight,35)
 }
 own<-.pe_family_engines$Lines(d,'x','y',layers=list(vi_layer('z','bar',axis='right')),theme='journal',native=list(legend=list(top=80,bottom='auto'),grid=list(bottom=140)))
 o<-vi_plot_option(own)
 for(m in o$media)if(!is.null(m$query$maxWidth)&&m$query$maxWidth<=700) {
  resolved<-.vi_object_merge(o,m$option)
  expect_equal(resolved$legend$top,80);expect_equal(resolved$legend$bottom,'auto');expect_equal(resolved$grid$bottom,140)
 }
})
