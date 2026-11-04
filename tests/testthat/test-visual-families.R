# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("matrix mapping/defaults preserve supplied missing values and custom domain",{
 d<-data.table::data.table(x=c("A","B","A","B"),y=c("P","P","Q","Q"),v=c(-0,1.0000000000000002,NA,-1))
 c<-.pe_family_engines$Heatmap(data=d,x="x",y="y",value="v",theme="nocturne",domain=c(-1,1));o<-vi_plot_option(c)
 expect_equal(o$visualMap$min,-1);expect_equal(o$visualMap$max,1);expect_equal(o$visualMap$orient,"horizontal")
 expect_true(o$series[[1]]$label$show);expect_true(identical(as.list(c$prepared$data),as.list(d),num.eq=FALSE))
 p<-tempfile(fileext=".rds");vi_save(c,p);expect_equal(vi_plot_option(vi_open(p)),o)
 a<-.pe_family_engines$Heatmap(d,"x","y","v",cell_border_width=1,native=list(series=list(list(itemStyle=list(borderWidth=3)))))
 expect_equal(vi_plot_option(a)$series[[1]]$itemStyle$borderWidth,3)
 expect_error(.pe_family_engines$Heatmap(d,data=d,x="x",y="y",value="v"),"VI_ARGUMENT")
})
test_that("area fills fade and customize without changing exact data",{
 d<-data.table::data.table(x=0:2,a=c(-0,1.0000000000000002,3),b=c(2,NA,4))
 c<-.pe_family_engines$Areas(data=d,x="x",y=c("a","b"),theme="nocturne");o<-vi_plot_option(c)
 expect_match(o$series[[1]]$areaStyle$color$colorStops[[2]]$color,",0\\)$")
 q<-vi_customize(c,series="b",fill_opacity=.8,area_gradient=FALSE);z<-vi_plot_option(q)
 expect_equal(z$series[[2]]$areaStyle$opacity,.8);expect_type(z$series[[2]]$areaStyle$color,"character")
 expect_true(identical(as.list(q$prepared$data),as.list(d),num.eq=FALSE))
 p<-tempfile(fileext=".rds");vi_save(q,p);expect_equal(vi_plot_option(vi_open(p)),z)
 expect_error(vi_customize(c,fill_opacity=1.1),"fill_opacity")
})

test_that("area constructor fill names match public Python roles",{
 d<-data.table::data.table(x=0:2,y=c(1,2,3))
 c<-.pe_family_engines$Areas(data=d,x="x",y="y",fill_opacity=.7,area_gradient=FALSE)
 expect_equal(vi_plot_option(c)$series[[1]]$areaStyle$opacity,.7)
 expect_type(vi_plot_option(c)$series[[1]]$areaStyle$color,"character")
 expect_error(.pe_family_engines$Areas(d,"x","y",opacity=.2,fill_opacity=.7),"VI_ARGUMENT")
})
