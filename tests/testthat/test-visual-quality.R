# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("theme appearance does not create an area or alter slice values", {
 d<-data.table::data.table(x=1:36,value=101:136)
 for(name in names(vi_design_inspect(vi_designs()))) {
  entry<-vi_design_inspect(vi_designs(),name)
  expect_null(entry$native$line$areaStyle)
  option<-vi_plot_option(.pe_family_engines$Lines(d,"x","value",theme=name))
  expect_null(option$series[[1]]$areaStyle)
 }
 pie<-.pe_family_engines$Pie(data.table::data.table(region=c("North","East","South","West"),value=c(38,27,21,14)),"region","value")
 p<-pie$option
 expect_identical(p$title$text,"Value by region")
 expect_equal(vapply(p$series[[1]]$data,function(x)x$value,numeric(1)),c(38,27,21,14))
})
test_that("explicit native reading choices remain authoritative", {
 d<-data.table::data.table(x=c("A","B","C"),value=c(3,8,5))
 b<-.pe_family_engines$Bars(d,"x","value",native=list(series=list(barMaxWidth=23),aria=list(decal=list(show=TRUE))))
 o<-vi_plot_option(b)
 expect_equal(o$series[[1]]$barMaxWidth,23)
 expect_true(o$aria$decal$show)
 expect_false(vi_plot_option(.pe_family_engines$Bars(d,"x","value"))$aria$decal$show)
})
