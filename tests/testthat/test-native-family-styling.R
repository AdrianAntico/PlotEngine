# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('calendar paint preserves sparse days and authored options', {
 d<-data.table::data.table(day=c('2026-01-02','2026-02-03'),v=c(1,NA_real_))
 c<-.pe_family_engines$Calendar(d,'day','v');values<-c$option$series[[1]]$data
 for(name in c('journal','nocturne','aurora')) {
  c<-vi_customize(c,theme=name)
  expect_equal(c$option$series[[1]]$data,values)
  expect_equal(c$option$calendar$dayLabel$color,c$option$textStyle$color)
  expect_equal(c$option$calendar$itemStyle$color,c$option$backgroundColor)
  vm<-c$option$visualMap;if(is.null(names(vm)))vm<-vm[[1]]
  expect_equal(vm$inRange$color,vi_design_inspect(vi_designs(),name)$native$visualMap$inRange$color)
 }
 p<-tempfile(fileext='.rds');vi_save(c,p);expect_equal(vi_open(p)$option$calendar,c$option$calendar)
 c<-vi_customize(.pe_family_engines$Calendar(d,'day','v',native=list(calendar=list(top=177,dayLabel=list(color='#abcdef')))),theme='journal')
 expect_equal(c$option$calendar$top,177);expect_equal(c$option$calendar$dayLabel$color,'#abcdef')
})
test_that('native mark styling preserves explicit supplied geometry', {
 b<-.pe_family_engines$Bar3D(data.table::data.table(x=c(0,1),y=c(0,1),z=c(-2,3)),'x','y','z')
 expect_equal(b$option$series[[1]]$barSize,8)
 expect_true(b$option$viSpatialPlate)
 expect_length(b$option$media,3)
 expect_equal(b$option$series[[1]]$data,list(list(0,0,-2),list(1,1,3)))
 expect_equal(vi_customize(vi_customize(b,native=list(series=list(list(barSize=13)))),theme='journal')$option$series[[1]]$barSize,13)
 r<-.pe_family_engines$Radar(data.table::data.table(a=1,b=2,c=3),c('a','b','c'),list(a=c(0,4),b=c(0,4),c=c(0,4)))
 expect_equal(r$option$radar$axisName$color,r$option$textStyle$color)
 expect_equal(vapply(r$option$radar$indicator,function(x)x$max,0),rep(4,3))
 t<-.pe_family_engines$Tree(data.table::data.table(id=c('root','child'),parent=c(NA,'root'),v=c(NA_real_,-3)),value='v')
 expect_equal(t$option$series[[1]]$data[[1]]$children[[1]]$value,-3)
 expect_equal(t$option$series[[1]]$label$position,'top')
})
