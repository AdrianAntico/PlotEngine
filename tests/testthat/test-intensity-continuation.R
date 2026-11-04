# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("generated intensity follows theme/palette edits while science and native ramps persist", {
 d<-data.frame(x=c("a","b"),y=c("u","v"),z=c(-0,1.0000000000000002))
 c<-.pe_family_engines$Heatmap(d,"x","y","z",design="aurora");before<-vi_plot_option(c)
 q<-vi_customize(c,theme="copper");o<-vi_plot_option(q)
 expect_equal(tail(unlist(o$visualMap$inRange$color),1),"#EAA76C")
 expect_identical(o$visualMap$min,before$visualMap$min);expect_identical(o$visualMap$max,before$visualMap$max)
 q<-vi_customize(c,palette=c("#ffb454","#452c63"));expect_equal(unname(unlist(vi_plot_option(q)$visualMap$inRange$color)),c("#ffb454","#452c63"))
 f<-tempfile(fileext=".rds");vi_save(q,f);expect_equal(vi_plot_option(vi_open(f)),vi_plot_option(q))
 custom<-.pe_family_engines$Heatmap(d,"x","y","z",design="aurora",native=list(visualMap=list(inRange=list(color=c("#112233","#ddeeff")))))
 expect_equal(unname(unlist(vi_plot_option(vi_customize(custom,theme="copper"))$visualMap$inRange$color)),c("#112233","#ddeeff"))
 expect_equal(vi_plot_option(c),before)
})
