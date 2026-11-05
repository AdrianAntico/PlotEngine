test_that("native parameter names are exported callable constructors", {
  authority<-PlotEngine:::.pe_authority()$public_api$constructors
  for(name in names(authority)) {
    fn<-getExportedValue("PlotEngine",name)
    expect_true(is.function(fn),info=name)
    expect_true(all(c(unlist(authority[[name]]$targets),names(authority[[name]]$properties))%in%names(formals(fn))),info=name)
    expect_false("..."%in%names(formals(fn)),info=name)
    expect_length(PlotEngine:::.pe_native(fn()),0L)
  }
  expect_false("Grid3DStyle"%in%getNamespaceExports("PlotEngine"))
  expect_equal(grid3D(viewControl=viewControl(alpha=32,beta=35,distance=260))$viewControl$distance,260)
})
test_that("native named targeted updates preserve values and saved state", {
  d<-data.table::data.table(x=c(1,2),y=c(-0,1.0000000000000002),z=c(3,4))
  a<-Lines(d,x="x",y=c("y","z"),lineStyle=lineStyle(width=3))
  b<-Update(a,series=series(target="y",lineStyle=lineStyle(width=5)))
  expect_equal(PlotOption(b)$series[[1]]$lineStyle$width,5)
  expect_equal(PlotOption(b)$series[[2]]$lineStyle$width,3)
  expect_error(Update(a,lineStyle=lineStyle(curveness=.4)),"not applicable")
  expect_error(LineLayer(y="y",lineStyle=lineStyle(curveness=.4)),"not applicable")
  path<-tempfile(fileext=".rds");on.exit(unlink(path))
  Save(b,path);expect_equal(PlotOption(Open(path)),PlotOption(b),tolerance=0)
})

test_that("axis union refuses fields belonging to a different native component", {
  expect_error(axis(axis="x",grid3DIndex=0),"not applicable")
  expect_error(axis(axis="x3D",gridIndex=0),"not applicable")
  for(selector in c("x3D","x")) {
    key<-if(selector=="x3D")"grid3DIndex" else "gridIndex"
    args<-list(axis=selector,min=-2,max=5);args[[key]]<-0
    native<-PlotEngine:::.pe_native(do.call(axis,args))
    expect_setequal(names(native),c(key,"max","min"))
    expect_identical(native[[key]],0)
    expect_identical(native$min,-2)
    expect_identical(native$max,5)
  }
})
