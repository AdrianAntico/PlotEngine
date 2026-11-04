# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("generated categorical formatters survive Evolution without script trust", {
 session<-new.env(parent=emptyenv())
 PlotEngine:::.vi_with_session(session, {
  d<-data.frame(time=c(0,3,11),id="A",x=1,y=c(42,45,53))
  before<-d
  w<-vi_evolution(function(z).pe_family_engines$Bars(z,"id","y"),d,time="time",keys="id")
  expect_s3_class(w,"plotengine")
  target<-tempfile("vi-generated-")
  on.exit(unlink(target,recursive=TRUE),add=TRUE)
  expect_silent(vi_export(w,target))
  expect_identical(d,before)
  expect_false(PlotEngine:::.vi_trust_enabled())
  expect_error(vi_evolution(function(z).pe_family_engines$Bars(z,"id","y",native=list(tooltip=list(formatter=htmlwidgets::JS("function(){return 'untrusted';}")))),d,time="time",keys="id"),"VI_CALLBACK")
 })
})

test_that("second wire boundary retains only identical admitted callbacks", {
 session<-new.env(parent=emptyenv())
 PlotEngine:::.vi_with_session(session, {
  chart<-.pe_family_engines$Bars(data.frame(id="A",y=42),"id","y")
  w<-vi_widget(chart)
  good<-PlotEngine:::.vi_chart_message(chart,FALSE,TRUE,"auto",widget=w)
  expect_type(PlotEngine:::.vi_live_wire(good),"character")
  expect_gt(length(attr(w,"vi_message_callbacks")),0L)
  expect_true(all(vapply(attr(w,"vi_message_callbacks"),function(x)inherits(x$handler,"JS_EVAL"),logical(1))))
  path<-attr(w,"vi_message_callbacks")[[1L]]$path
  replace<-function(x,p){if(!length(p))return(htmlwidgets::JS("function(){return 'changed';}"));x[[p[[1L]]]]<-replace(x[[p[[1L]]]],p[-1L]);x}
  w$x<-replace(w$x,path)
  bad<-PlotEngine:::.vi_chart_message(chart,FALSE,TRUE,"auto",widget=w)
  expect_error(PlotEngine:::.vi_live_wire(bad),"VI_CALLBACK")
  vi_config(trust=TRUE)
  native<-vi_chart(list(tooltip=list(formatter=htmlwidgets::JS("function(){return 'authorized';}"))))
  vi_config(trust=FALSE)
  native_message<-PlotEngine:::.vi_chart_message(native,FALSE,TRUE,"auto")
  expect_type(PlotEngine:::.vi_live_wire(native_message),"character")
 })
})
