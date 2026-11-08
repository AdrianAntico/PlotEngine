test_that("native parameter names are exported callable constructors", {
  authority<-PlotEngine:::.pe_authority()$public_api$constructors
  for(name in names(authority)) {
    public<-paste0(toupper(substr(name,1L,1L)),substring(name,2L),"Params")
    fn<-getExportedValue("PlotEngine",public)
    expect_true(is.function(fn),info=name)
    fields<-PlotEngine:::.pe_authority()$public_api$interface$constructors[[name]]
    covered<-vapply(fields,function(field)field$native,character(1))
    if(name=='dataZoom')covered<-c('type',unlist(lapply(authority[c('insideZoom','sliderZoom','toolboxZoom')],function(r)names(r$properties)),use.names=FALSE))
    if(name=='axis'){
      roles<-c('xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis','xAxis3D','yAxis3D','zAxis3D')
      role_props<-unique(unlist(lapply(authority[roles],function(r)names(r$properties)),use.names=FALSE))
      expect_true(all(names(authority[[name]]$properties)%in%role_props),info=name)
    } else expect_true(all(c(unlist(authority[[name]]$targets),names(authority[[name]]$properties))%in%covered),info=name)
    expect_true(all(names(fields)%in%names(formals(fn))),info=public)
    expect_false("..."%in%names(formals(fn)),info=name)
    if(name=='axis')expect_error(fn(),"axis types")
    else if(name%in%c('insideZoom','sliderZoom'))expect_identical(PlotEngine:::.pe_native(fn())$type,if(name=='insideZoom')'inside' else 'slider')
    else expect_length(PlotEngine:::.pe_native(fn()),0L)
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
  expect_error(XAxisParams(grid3DIndex=0),"unused argument")
  expect_error(XAxis3DParams(gridIndex=0),"unused argument")
  native3d<-PlotEngine:::.pe_native(AxisParams(
    axis = "x3D",
    grid3DIndex = 0,
    min = -2,
    max = 5,
  ))
  expect_identical(native3d$xAxis3D[c("grid3DIndex","min","max")],list(grid3DIndex=0,min=-2,max=5))
  native<-PlotEngine:::.pe_native(AxisParams(
    axis = "x",
    gridIndex = 0,
    min = -2,
    max = 5,
  ))
  expect_identical(native$xAxis[c("gridIndex","min","max")],list(gridIndex=0,min=-2,max=5))
  expect_true("axis"%in%names(formals(AxisParams)))
  expect_false("XAxis3DParams"%in%names(formals(AxisParams)))
  expect_true(exists("XAxis3DParams", mode="function"))
})
