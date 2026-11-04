# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("one-call flow preserves weights and caller ownership",{
 d<-data.table::data.table(from=c("A","A","B"),to=c("B","C","C"),weight=c(.1,.2,.3));before<-data.table::copy(d)
 w<-.pe_family_engines$Sankey(d,"from","to","weight",title="Flows");o<-vi_plot_option(w)
 expect_equal(vapply(o$series[[1]]$links,function(x)x$value,numeric(1)),d$weight)
 expect_identical(d,before)
 p<-tempfile(fileext=".rds");vi_save(w,p);z<-vi_open(p);expect_equal(vi_plot_option(z)$series[[1]]$links,o$series[[1]]$links)
})
test_that("one-call network retains supplied coordinates and refuses dangling ids",{
 n<-data.table::data.table(id=c("A","B"),label=c("Alpha","Beta"),x=c(-.0,1+.Machine$double.eps),y=c(1,2));e<-data.table::data.table(source="A",target="B");before<-data.table::copy(n)
 w<-.pe_family_engines$Network(n,e,x="x",y="y");o<-vi_plot_option(w)
 expect_equal(o$series[[1]]$layout,"none");expect_identical(n,before)
 expect_identical(o$series[[1]]$data[[2]]$x,n$x[2])
 err<-tryCatch(.pe_family_engines$Network(n,data.frame(source="A",target="missing")),error=identity)
 expect_s3_class(err,"vi_data_error");expect_equal(err$code,"DANGLING_ID")
})
