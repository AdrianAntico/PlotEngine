# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("named marker and stroke edits reuse retained configuration and native precedence", {
 d<-data.frame(x=c(-0,1),y=c(1.0000000000000002,2));old<-d
 c<-.pe_family_engines$Lines(d,"x","y");o<-vi_customize(c,symbol_size=17,show_symbol=FALSE,line_width=5)
 a<-vi_plot_option(o);expect_equal(a$series[[1]]$symbolSize,17);expect_false(a$series[[1]]$showSymbol);expect_equal(a$series[[1]]$lineStyle$width,5)
 expect_equal(d,old);expect_false(identical(vi_plot_option(c),a))
 f<-tempfile(fileext=".rds");vi_save(o,f);expect_equal(vi_plot_option(vi_open(f)),a)
 expect_equal(vi_plot_option(vi_customize(c,symbol_size=17,native=list(series=list(list(symbolSize=23)))))$series[[1]]$symbolSize,23)
 expect_error(vi_customize(c,symbol_size=-1),"VI_STYLE");expect_error(vi_customize(c,show_symbol=1),"VI_STYLE")
 expect_error(vi_customize(.pe_family_engines$Bars(d,"x","y"),line_width=2),"VI_STYLE")
})

test_that("paused supplied frames retain presentation across navigation and archives", {
 d<-data.frame(t=c(0,0,1,1),id=rep(c("a","b"),2),x=c(-0,1,0,1),y=c(1,2,3,4))
 c<-vi_evolution(.pe_family_engines$Points(d,"x","y"),d,time="t",keys="id",index=2)
 o<-vi_customize(c,symbol_size=19)
 expect_equal(o$x$option$series[[1]]$symbolSize,19)
 n<-vi_evolution(o,index=1)
 overlay<-Filter(function(h)identical(h$code,PlotEngine:::.vi_style_hook),n$jsHooks$render)[[1]]
 applied<-PlotEngine:::.vi_style_apply_r(n$x$option,attr(overlay,"vi_style_ops"))
 expect_equal(applied$series[[1]]$symbolSize,19)
 expect_equal(vi_evolution(o,frames=d)$x$option$series[[1]]$symbolSize,19)
 expect_equal(o$x$frames$index,c$x$frames$index)
})
