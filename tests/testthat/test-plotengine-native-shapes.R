test_that('native arrays preserve exact element types and literal aliases', {
 expect_equal(.pe_native(LineStyle(type=c(4,2)))$type,c(4,2))
 for(v in list('bad',list('bad'),list(Inf),list(TRUE)))expect_error(LineStyle(type=v),'native|requires|union/array/tuple')
 expect_equal(unlist(.pe_native(BrushStyle(toolbox=c('rect','polygon')))$toolbox),c('rect','polygon'))
 expect_error(BrushStyle(toolbox='invented'),'union/array/tuple')
 gradient<-LinearGradientObjectStyle(type='linear',x=0,y=0,x2=1,y2=0,global=FALSE,colorStops=list(GradientColorStopStyle(offset=0,color='red'),GradientColorStopStyle(offset=1,color='blue')))
 expect_equal(.pe_native(gradient)$colorStops[[2]],list(color='blue',offset=1))
 expect_error(LinearGradientObjectStyle(colorStops=list(TitleStyle(text='wrong object'))),'structurally compatible|union/array/tuple')
})


test_that('native fixed tuples and pinned GL camera unions match Python', {
 expect_equal(.pe_native(DataZoomStyle(rangeMode=c('value','percent')))$rangeMode,list('value','percent'))
 for(v in list('value',c('value','percent','value'),c('value','bad')))expect_error(DataZoomStyle(rangeMode=v),'union/array/tuple')
 control<-ViewControlStyle(projection='isometric',center=c(1,2,3),rotateSensitivity=c(.5,1.5))
 expect_equal(.pe_native(control)$center,list(1,2,3))
 expect_equal(.pe_native(Grid3DStyle(viewControl=control))$viewControl$projection,'isometric')
 expect_error(ViewControlStyle(projection='invented'),'accepted values')
 expect_error(ViewControlStyle(center=c(1,2)),'union/array/tuple')
 expect_error(ViewControlStyle(rotateSensitivity=c(1,2,3)),'union/array/tuple')
 expect_equal(.pe_native(RealisticMaterialStyle(textureTiling=c(2,3)))$textureTiling,c(2,3))
 expect_error(Grid3DStyle(boxWidth='wrong'),'native declared types')
})


test_that('native typed records and easing literals match Python', {
 expect_equal(.pe_native(LegendStyle(selected=list(A=TRUE,B=FALSE)))$selected,list(A=TRUE,B=FALSE))
 expect_error(LegendStyle(selected=list(A='yes')),'union/array/tuple')
 expect_equal(.pe_native(EChartsStyle(animationEasing='cubicInOut'))$animationEasing,'cubicInOut')
 expect_error(EChartsStyle(animationEasing='invented'),'accepted values')
 expect_equal(.pe_native(MarkLineStyle(type='min'))$type,'min')
 expect_false(.pe_native(AxisStyle(boundaryGap=FALSE))$boundaryGap)
 expect_equal(.pe_native(AxisStyle(boundaryGap=list(0,'10%')))$boundaryGap,list(0,'10%'))
 expect_identical(names(.pe_native(LegendStyle(selected=list()))$selected),character())
})


test_that('concrete generic line states construct update and reopen', {
 data<-data.table::data.table(x=c(1,2),y=c(-0,1.0000000000000002))
 state<-LineSeriesVariant1EmphasisStyle(focus='series',lineStyle=LineSeriesVariant1EmphasisLineStyle(width='bolder'))
 c<-Lines(data,x='x',y='y',LineSeriesVariant1EmphasisStyle=state)
 expect_equal(PlotOption(c)$series[[1]]$emphasis$lineStyle$width,'bolder')
 edited<-Update(c,SeriesStyle=SeriesStyle(series='y',emphasis=LineSeriesVariant1EmphasisStyle(focus='self')))
 expect_equal(PlotOption(edited)$series[[1]]$emphasis$focus,'self')
 expect_identical(edited$prepared$data,c$prepared$data)
 f<-tempfile(fileext='.rds');Save(edited,f);expect_equal(PlotOption(Open(f)),PlotOption(edited))
})


test_that("native emphasis literal retains strict basis validation", {
  expect_silent(PlotEngine:::.vi_basis_refuse(PlotEngine:::vi_config_diagnose(list(series=list(list(emphasis=list(lineStyle=list(width="bolder"))))))))
  for(value in list("invented",FALSE,Inf)) {
    expect_error(PlotEngine:::.vi_basis_refuse(PlotEngine:::vi_config_diagnose(list(series=list(list(emphasis=list(lineStyle=list(width=value))))))),"CONFIG_INVALID")
  }
  expect_error(LineStyle(width="bolder"))
})


test_that("callback-containing objects and object arrays retain native shape", {
  label<-AxisPointerOptionLabelStyle(precision="auto")
  expect_identical(PlotEngine:::.pe_native(AxisPointerStyle(label=label))$label,list(precision="auto"))
  expect_identical(PlotEngine:::.pe_native(AxisPointerStyle(seriesDataIndices=list()))$seriesDataIndices,list())
  item<-CommonAxisPointerOptionSeriesDataIndicesStyle(seriesIndex=0,dataIndex=1,dataIndexInside=1)
  expect_identical(PlotEngine:::.pe_native(AxisPointerStyle(seriesDataIndices=list(item)))$seriesDataIndices[[1]]$dataIndex,1)
  expect_error(AxisPointerStyle(seriesDataIndices=item))
})


test_that("pinned browser stroke domains are closed", {
  expect_identical(.pe_native(LineStyle(cap="round",join="bevel")),list(cap="round",join="bevel"))
  expect_error(LineStyle(cap="invented"),"accepted values")
  expect_error(LineStyle(join="invented"),"accepted values")
})
