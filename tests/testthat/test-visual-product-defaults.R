test_that("independent layers may share a supplied measure without style leakage", {
 d<-data.table::data.table(x=c("Jan","Feb","Mar"),amount=c(10,20,15))
 c<-Bars(d,x="x",y="amount",layers=list(LineLayer(y="amount",name="amount line",LineStyleParams=LineStyleParams(width=40))))
 o<-PlotOption(c)
 expect_null(o$series[[1]]$lineStyle)
 expect_equal(o$series[[2]]$lineStyle$width,40)
 expect_error(Update(c,SeriesParams=SeriesParams(target="amount",LineStyleParams=LineStyleParams(width=4))),"not applicable")
 f<-tempfile(fileext=".rds");Save(c,f);r<-Open(f);expect_equal(PlotOption(r)$series[[2]]$lineStyle$width,40)
})
test_that("matrix category windows keep all supplied cells and explicit dimensions", {
 d<-data.table::CJ(x=paste0("C",seq_len(200)),y=paste0("R",seq_len(150)),sorted=FALSE);d[,value:=seq_len(.N)]
 c<-Heatmap(d,x="x",y="y",value="value");o<-PlotOption(c)
 expect_length(o$series[[1]]$data,30000L)
 expect_length(o$dataZoom,4L)
 expect_true(all(vapply(o$dataZoom,function(z)identical(z$filterMode,"none"),logical(1))))
 explicit<-Heatmap(d,x="x",y="y",value="value",height=520,GridParams=GridParams(top=90))
 expect_equal(PlotOption(explicit)$grid$top,90)
 expect_true(PlotOption(explicit)$grid$viLayoutOwned)
})
test_that("density uses native curve geometry and explicit straight lines remain supported", {
 d<-data.table::data.table(x=0:4,y=c(0,.5,NA,.3,0))
 c<-Distribution(d,x="x",y="y",kind="density");s<-PlotOption(c)$series[[1]]
 expect_true(s$smooth);expect_identical(s$smoothMonotone,"x")
 straight<-Distribution(d,x="x",y="y",kind="density",SeriesParams=SeriesParams(smooth=FALSE))
 expect_false(PlotOption(straight)$series[[1]]$smooth)
})
test_that("nonfinite supplied observations refuse while intentional missing rows remain gaps", {
 for(bad in c(NaN,Inf,-Inf))expect_error(Lines(data.table::data.table(x=0:1,y=c(1,bad)),x="x",y="y"),"NONFINITE")
 c<-Lines(data.table::data.table(x=0:1,y=c(1,NA_real_)),x="x",y="y")
 expect_true(is.na(PlotOption(c)$dataset[[1]]$source$y[[2]]))
})
