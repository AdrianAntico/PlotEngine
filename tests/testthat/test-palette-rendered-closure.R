# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("supplied palette seeds generated gradients while explicit series colors win", {
 d<-data.frame(x=c("A","B"),first=c(1,2),second=c(2,1));pal<-c("#ff00ff","#00ff00")
 c<-.pe_family_engines$Bars(d,"x",c("first","second"),palette=pal);o<-vi_plot_option(c)
 expect_equal(vapply(o$color,function(color)if(is.list(color))color$colorStops[[2]]$color else color,""),pal)
 expect_equal(vapply(o$series,function(s)s$itemStyle$color$colorStops[[2]]$color,""),pal)
 expect_equal(as.list(c$prepared$data),as.list(d))
 plain<-vi_plot_option(.pe_family_engines$Bars(d,"x","first"));expect_equal(plain$series[[1]]$itemStyle$color$colorStops[[2]]$color,vi_design_inspect(vi_designs(),"nocturne")$settings$colors[[1]])
 changed<-vi_customize(c,palette=rev(pal));expect_equal(vapply(vi_plot_option(changed)$series,function(s)s$itemStyle$color$colorStops[[2]]$color,""),rev(pal))
 explicit<-.pe_family_engines$Bars(d,"x","first",palette=pal,series_options=list(itemStyle=list(color="#123456")))
 expect_equal(vi_plot_option(explicit)$series[[1]]$itemStyle$color,"#123456")
 native<-.pe_family_engines$Bars(d,"x","first",palette=pal,native=list(series=list(list(itemStyle=list(color="#654321")))))
 expect_equal(vi_plot_option(native)$series[[1]]$itemStyle$color,"#654321")
})
