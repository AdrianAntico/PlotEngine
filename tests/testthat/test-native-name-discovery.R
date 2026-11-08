test_that("native parameter names are exported callable constructors", {
  authority<-PlotEngine:::.pe_authority()$public_api$constructors
  for(name in names(authority)) {
    public<-paste0(toupper(substr(name,1L,1L)),substring(name,2L),"Params")
    fn<-getExportedValue("PlotEngine",public)
    expect_true(is.function(fn),info=name)
    fields<-PlotEngine:::.pe_authority()$public_api$interface$constructors[[name]]
    covered<-vapply(fields,function(field)field$native,character(1))
    if(name=='dataZoom')covered<-c('type',unlist(lapply(authority[c('insideZoom','sliderZoom','toolboxZoom')],function(r)names(r$properties)),use.names=FALSE))
    expect_true(all(c(unlist(authority[[name]]$targets),names(authority[[name]]$properties))%in%covered),info=name)
    expect_true(all(names(fields)%in%names(formals(fn))),info=public)
    expect_false("..."%in%names(formals(fn)),info=name)
    if(name%in%c('insideZoom','sliderZoom'))expect_identical(PlotEngine:::.pe_native(fn())$type,if(name=='insideZoom')'inside' else 'slider')else expect_length(PlotEngine:::.pe_native(fn()),0L)
  }
  expect_false("Grid3DStyle"%in%getNamespaceExports("PlotEngine"))
  expect_equal(Grid3DParams(ViewControlParams=ViewControlParams(alpha=32,beta=35,distance=260))$viewControl$distance,260)
})
test_that("native named targeted updates preserve values and saved state", {
  d<-data.table::data.table(x=c(1,2),y=c(-0,1.0000000000000002),z=c(3,4))
  a<-Lines(d,x="x",y=c("y","z"),LineStyleParams=LineStyleParams(width=3))
  b<-Update(a,SeriesParams=SeriesParams(target="y",LineStyleParams=LineStyleParams(width=5)))
  expect_equal(PlotOption(b)$series[[1]]$lineStyle$width,5)
  expect_equal(PlotOption(b)$series[[2]]$lineStyle$width,3)
  expect_error(Update(a,LineStyleParams=LineStyleParams(curveness=.4)),"not applicable")
  expect_error(LineLayer(y="y",LineStyleParams=LineStyleParams(curveness=.4)),"not applicable")
  path<-tempfile(fileext=".rds");on.exit(unlink(path))
  Save(b,path);expect_equal(PlotOption(Open(path)),PlotOption(b),tolerance=0)
})

test_that("axis union refuses fields belonging to a different native component", {
  expect_error(AxisParams(axis="x",grid3DIndex=0),"not applicable")
  expect_error(AxisParams(axis="x3D",gridIndex=0),"not applicable")
  for(selector in c("x3D","x")) {
    key<-if(selector=="x3D")"grid3DIndex" else "gridIndex"
    args<-list(axis=selector,min=-2,max=5);args[[key]]<-0
    native<-PlotEngine:::.pe_native(do.call(AxisParams,args))
    expect_setequal(names(native),c(key,"max","min"))
    expect_identical(native[[key]],0)
    expect_identical(native$min,-2)
    expect_identical(native$max,5)
  }
})
