# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("curated native themes and snapshot inheritance reuse the design contract", {
 r<-vi_designs();expect_true(all(c("studio","nocturne","editorial","aurora","copper","ink")%in%names(vi_design_inspect(r))))
 expect_gte(length(r$entries),30)
 d<-data.frame(month=c("Jan","Feb","Mar"),value=c(4,7,6))
 for(n in names(r$entries)){
  c<-.pe_family_engines$Bars(d,"month","value",design=n);o<-vi_plot_option(c)
  expect_equal(o$backgroundColor,r$entries[[n]]$native$backgroundColor)
  f<-tempfile(fileext=".rds");vi_save(c,f);expect_equal(vi_plot_option(vi_open(f)),o)
 }
 custom<-vi_design_register(r,"my-lab",settings=list(colors=c("#FF5500","#223344")),extends="aurora")
 expect_false("my-lab"%in%names(r$entries));expect_equal(custom$entries[["my-lab"]]$kind,"theme")
 c<-.pe_family_engines$Bars(d,"month","value",design="my-lab",registry=custom,palette="#112233")
 expect_equal(vi_plot_option(c)$color[[1]]$colorStops[[2]]$color,"#112233")
 expect_equal(vi_design_export(vi_design_import(text=vi_design_export(custom))),vi_design_export(custom))
})

test_that("dense automatic controls respect explicit choices and native paths", {
 d<-data.frame(x=1:300,value=1:300)
 c<-.pe_family_engines$Lines(d,"x","value");o<-vi_plot_option(c)
 expect_length(o$dataZoom,2);expect_false(o$series[[1]]$showSymbol)
 s<-.pe_family_engines$Bars(head(d,6),"x","value");expect_null(vi_plot_option(s)$dataZoom)
 explicit<-.pe_family_engines$Lines(d,"x","value",zoom=FALSE,show_symbol=TRUE,native=vi_options(toolbox.show=FALSE))
 o<-vi_plot_option(explicit);expect_true(is.null(o$dataZoom));expect_true(o$series[[1]]$showSymbol);expect_false(o$toolbox$show)
 p<-vi_options(`series[1].lineStyle.width`=4,tooltip.confine=TRUE)
 expect_equal(p$series[[2]]$lineStyle$width,4)
 expect_error(vi_options(tooltip=list(),tooltip.show=TRUE),"VI_OPTIONS")
})


test_that("explicit palettes repaint retained line series after theme changes", {
 d<-data.frame(x=1:4,y=c(1,3,2,4))
 c<-.pe_family_engines$Lines(d,"x","y",theme="paper",palette="#167D9A")
 changed<-vi_customize(c,theme="midnight",palette="#56D6C9")
 expect_identical(vi_plot_option(changed)$series[[1]]$lineStyle$color,"#56D6C9")
 expect_identical(vi_plot_option(changed)$series[[1]]$itemStyle$color,"#56D6C9")
 f<-tempfile(fileext=".rds");vi_save(changed,f);expect_equal(vi_plot_option(vi_open(f)),vi_plot_option(changed))
 explicit<-.pe_family_engines$Lines(d,"x","y",palette="#56D6C9",native=vi_options(`series[0].lineStyle.color`="#C00000"))
 expect_identical(vi_plot_option(explicit)$series[[1]]$lineStyle$color,"#C00000")
})


test_that("many short supplied groups do not imply a dense navigator", {
 d<-data.frame(x=rep(1:3,100),group=rep(as.character(1:100),each=3),y=rep(c(1,2,3),100))
 c<-.pe_family_engines$Lines(d,"x","y",group="group")
 expect_null(vi_plot_option(c)$dataZoom)
})


test_that("registered theme family definitions stay out of ordinary options", {
 c<-.pe_family_engines$Lines(data.frame(x=1:3,y=c(1,3,2)),"x","y",design="copper")
 option<-vi_plot_option(c)
 expect_null(option$categoryAxis);expect_null(option$valueAxis);expect_null(option$line)
 expect_true(length(c$specification$controls$register_theme$theme$line)>0L)
})


test_that("frame cache preserves density-dependent automatic bar labels", {
 d<-data.frame(t=c(rep(0,3),rep(1,30)),id=c(as.character(1:3),as.character(1:30)),y=c(1:3,1:30))
 f<-vi_prepare_frames(d,"t","id")
 chart<-.pe_family_engines$Bars(vi_frame_data(f,1),"id","y")
 w<-vi_evolution(chart,f)
 hook<-w$jsHooks$render[[length(w$jsHooks$render)]]
 spec<-jsonlite::fromJSON(hook$data$wire,simplifyVector=FALSE)$x$spec
 expect_identical(spec$compilation,"per-frame")
 expect_true(w$x$option$series[[1]]$label$show)
 expect_false(spec$frames[[2]]$widget$option$series[[1]]$label$show)
 explicit<-vi_evolution(vi_customize(chart,labels=TRUE),f)
 hook<-explicit$jsHooks$render[[length(explicit$jsHooks$render)]]
 spec<-jsonlite::fromJSON(hook$data$wire,simplifyVector=FALSE)$x$spec
 expect_true(spec$frames[[2]]$widget$option$series[[1]]$label$show)
})
