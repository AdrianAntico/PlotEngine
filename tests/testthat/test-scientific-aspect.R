test_that("vector aspect is explicit, retained and persistent", {
 d<-data.table::data.table(x=c(-0,0),y=c(0,0),xe=c(4,0),ye=c(0,1+2^-52))
 g<-Vectors(data=d,x="x",y="y",xend="xe",yend="ye")
 before<-PlotOption(g)
 expect_true(before$viEqualUnit)
 auto<-Update(g,aspect="auto");expect_false(PlotOption(auto)$viEqualUnit)
 equal<-Update(auto,aspect="equal");expect_true(PlotOption(equal)$viEqualUnit)
 expect_identical(PlotOption(equal)$series,before$series)
 f<-tempfile(fileext=".rds");on.exit(unlink(f));Save(equal,f)
 expect_true(PlotOption(Open(f))$viEqualUnit)
 expect_error(Update(g,aspect="stretch"),"equal or auto")
 expect_error(Update(Points(data=d,x="x",y="y"),aspect="equal"),"Vectors only")
 expect_error(Update(g,AxisParams=AxisParams(XAxisParams=XAxisParams(type="log"))),"linear value axes")
 axis<-PlotOption(Update(g,aspect="auto",AxisParams=AxisParams(XAxisParams=XAxisParams(type="log"))))$xAxis
 if(is.null(names(axis)))axis<-axis[[1L]]
 expect_identical(axis$type,"log")
 configured<-Update(g,aspect="auto",GridParams=GridParams(left=64,width="60%",height="30%"))
 expect_true(all(vapply(PlotOption(configured)$media,function(m)identical(m$option$grid$width,"60%"),logical(1))))
})
