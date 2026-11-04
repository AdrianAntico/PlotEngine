# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('ternary corners follow current theme while retaining labels and coordinates', {
 d<-data.table::data.table(a=c(.7,.2,.1),b=c(.2,.5,.3),c=c(.1,.3,.6))
 chart<-.pe_family_engines$Ternary(d,'a','b','c');points<-lapply(chart$option$series[[4]]$data,function(x)x$value)
 for(theme in c('nocturne','journal','blueprint')) {
  chart<-vi_customize(chart,theme=theme)
  expect_equal(lapply(chart$option$series[[4]]$data,function(x)x$value),points)
  corners<-chart$option$series[[3]]$data
  expect_equal(vapply(corners,function(x)x$label$formatter,''),c('a','b','c'))
  expect_equal(vapply(corners,function(x)x$label$color,''),rep(vi_designs()$entries[[theme]]$native$textStyle$color,3))
 }
})
