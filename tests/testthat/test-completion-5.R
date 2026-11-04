# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("named font removal reaches retained native and restored presentations", {
 d<-data.frame(x=c("a","b"),y=c(1,2))
 for(c in list(.pe_family_engines$Bars(d,"x","y"),vi_chart(vi_plot_option(.pe_family_engines$Bars(d,"x","y"))))) {
  styled<-vi_customize(c,font_family="Georgia")
  out<-vi_customize(styled,font_family=NULL)
  option<-if(inherits(out,"vi_chart"))out$option else vi_plot_option(out)
  expect_true(is.null(option$textStyle$fontFamily)||inherits(option$textStyle$fontFamily,"vi_null"))
  for(key in c("xAxis","yAxis"))for(a in PlotEngine:::.vi_config_components(option[[key]])) {
   expect_true(is.null(a$axisLabel$fontFamily)||inherits(a$axisLabel$fontFamily,"vi_null"))
   expect_true(is.null(a$nameTextStyle$fontFamily)||inherits(a$nameTextStyle$fontFamily,"vi_null"))
  }
  file<-tempfile(fileext=".rds");vi_save(out,file)
  expect_identical(vi_open(file),out);unlink(file)
 }
})
test_that("native tooltip precision and scene typography can be cleared", {
 c<-vi_chart(list(series=list(list(type="pie",data=list(list(value=1,name="a"))))))
 styled<-vi_customize(c,tooltip_digits=2)
 expect_s3_class(styled$option$tooltip$valueFormatter,"JS_EVAL")
 out<-vi_customize(styled,tooltip_digits=NULL)
 expect_null(out$option$tooltip$valueFormatter)
 scene<-.pe_family_engines$Scene(data.frame(id="a"))
 scene<-vi_customize(scene,font_family="Georgia",font_size=19)
 out<-vi_customize(scene,font_family=NULL,font_size=NULL)
 for(s in out$option$series)if(!is.null(s$itemPayload$font)) {
  expect_match(s$itemPayload$font,"13px sans-serif",fixed=TRUE)
 }
})
test_that("font removal keeps future player frames on compact overlays", {
 d<-data.frame(t=rep(c(0,3,11),each=2),id=rep(c("a","b"),3),y=1:6)
 w<-Evolution(d,"id","y",time="t",keys="id")
 styled<-vi_customize(w,font_family="Georgia")
 out<-vi_customize(styled,font_family=NULL)
 expect_identical(out$jsHooks$render[[2]]$data$wire,w$jsHooks$render[[2]]$data$wire)
 ops<-attr(out$jsHooks$render[[3]],"vi_style_ops")
 for(f in PlotEngine:::.vi_wire_read(w$jsHooks$render[[2]]$data$wire)$spec$frames) {
  expect_warning(p<-PlotEngine:::.vi_style_apply_r(f$widget$option,ops),NA)
  expect_false(identical(p$textStyle$fontFamily,"Georgia"))
  expect_identical(p$dataset,f$widget$option$dataset)
 }
})

test_that("style materialization can add object paths absent in a future frame", {
 f<-list(series=list(list(type="line",data=c(1,2))))
 ops<-list(list(path=as.list(c("textStyle","fontFamily")),value="Georgia",remove=FALSE))
 expect_warning(out<-PlotEngine:::.vi_style_apply_r(f,ops),NA)
 expect_identical(out$textStyle$fontFamily,"Georgia")
 expect_identical(out$series,f$series)
})

test_that("native 2D and 3D named typography and paint support explicit removal", {
 d<-data.frame(x=c(1,2),y=c(2,3),z=c(3,4))
 for(c in list(vi_chart(vi_plot_option(.pe_family_engines$Bars(d,"x","y"))),vi_points_3d(d,"x","y","z"))) {
  styled<-vi_customize(c,font_size=23,background="#123456",foreground="#abcdef")
  out<-vi_customize(styled,font_size=NULL,background=NULL,foreground=NULL)
  p<-out$option
  for(v in list(p$textStyle$fontSize,p$textStyle$color,p$backgroundColor))expect_true(is.null(v)||inherits(v,"vi_null"))
  for(k in intersect(c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D"),names(p)))for(a in PlotEngine:::.vi_config_components(p[[k]])) {
   expect_true(is.null(a$axisLabel$fontSize)||inherits(a$axisLabel$fontSize,"vi_null"))
   expect_true(is.null(a$axisLabel$color)||inherits(a$axisLabel$color,"vi_null"))
  }
  explicit<-vi_customize(out,font_size=NULL,native=list(textStyle=list(fontSize=31)))
  expect_identical(explicit$option$textStyle$fontSize,31)
 }
})
