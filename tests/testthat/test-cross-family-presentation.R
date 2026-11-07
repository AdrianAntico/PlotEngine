# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("prepared density defaults to the shared identity without changing supplied values", {
 d<-data.frame(x=c(1,2,3),y=c(.1,.4,.2))
 chart<-vi_distribution(vi_prepare_distribution(d,"density"),"density")
 expect_identical(vi_plot_option(chart)$backgroundColor,"#100C2A")
 expect_identical(chart$prepared$data$x,d$x)
 own<-vi_distribution(vi_prepare_distribution(d,"density"),"density",options=list(backgroundColor="#123456"))
 expect_identical(vi_plot_option(own)$backgroundColor,"#123456")
})
test_that("box summary categories and values remain explicit", {
 d<-data.frame(label=c("A","B"),lo=c(1,2),q1=c(2,3),mid=c(3,4),q3=c(4,5),hi=c(5,6))
 b<-.pe_family_engines$Boxes(d,"label","lo","q1","mid","q3","hi")
 expect_gte(b$option$grid$top,126)
 expect_identical(b$option$xAxis$axisLabel$interval,0L)
})

test_that("caption control spacing preserves authored native placement", {
 d<-data.frame(a=1:3,b=c(2,4,3))
 p<-.pe_family_engines$Diagnostics(d,x="a",y="b",title="Residuals")
 expect_lte(vi_plot_option(p)$toolbox$top+vi_plot_option(p)$toolbox$itemSize,vi_plot_option(p)$grid$top)
 own<-.pe_family_engines$Diagnostics(d,x="a",y="b",native=list(toolbox=list(top=19),grid=list(top=43)))
 expect_identical(vi_plot_option(own)$toolbox$top,19)
 expect_identical(vi_plot_option(own)$grid$top,43)
})
