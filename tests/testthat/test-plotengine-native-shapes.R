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


test_that("source conditionals, intersections, dates and explicit clears preserve meaning", {
 expect_identical(.pe_native(BarSeriesStyle(seriesLayoutBy="row"))$seriesLayoutBy,"row")
 expect_error(BarSeriesStyle(seriesLayoutBy="invented"))
 cb<-htmlwidgets::JS("function(p){return 4;}")
 expect_identical(.pe_native(ChordSeriesStyle(symbolSize=cb))$symbolSize,cb)
 expect_identical(.pe_native(TitleStyle(coord=as.Date("2020-01-02")))$coord,"2020-01-02")
 expect_identical(.pe_native(TitleStyle(coord=list(as.Date("2020-01-02"),NULL)))$coord,list("2020-01-02",NULL))
 expect_identical(.pe_native(TitleStyle(text=NULL)),list(text=NULL))
 expect_identical(.pe_native(TitleStyle()),stats::setNames(list(),character()))
 expect_identical(.pe_native(SeriesAnyStyle(animation=FALSE)),list(animation=FALSE))
 expect_error(SeriesAnyStyle(animation="no"))
 expect_identical(.pe_native(Bar3DSeriesStyle(animationThreshold=42))$animationThreshold,42)
 expect_error(Bar3DSeriesStyle(animationThreshold="no"))
})


test_that("nested targeted states follow actual native series applicability", {
 d<-data.table::data.table(x=c("a","b"),y=c(-0,1.0000000000000002),volume=c(2,3))
 c<-Lines(d,x="x",y="y",layers=list(BarLayer(y="volume",id="volume")))
 before<-PlotOption(c)
 state<-LineSeriesVariant1EmphasisStyle(lineStyle=LineSeriesVariant1EmphasisLineStyle(width=5))
 expect_error(Update(c,SeriesStyle=SeriesStyle(series="volume",emphasis=state)),"nested properties not applicable")
 after<-PlotOption(Update(c,SeriesStyle=SeriesStyle(series="y",emphasis=state)))
 expect_identical(after$series[[1]]$emphasis$lineStyle$width,5)
 expect_identical(after$series[[2]],before$series[[2]])
 expect_identical(after$dataset,before$dataset)
 expect_identical(PlotOption(c),before)
})


test_that("recovered native array items preserve exact data through update and archive", {
 items<-list(BarDataItemStyle(name="A",value=-0.0,itemStyle=BarItemStyle(color="#ff5500")),BarDataItemStyle(name="B",value=1.0000000000000002))
 c<-NativeChart(series=BarSeriesVariant1Style(id="native-bars",data=items),AxisStyle=list(AxisStyle(axis="x",type="category",data=c("A","B")),AxisStyle(axis="y",type="value")))
 before<-PlotOption(c)
 edited<-Update(c,SeriesStyle=SeriesStyle(series="native-bars",itemStyle=BarItemStyle(opacity=.6)))
 after<-PlotOption(edited)
 expect_identical(after$series[[1]]$data,before$series[[1]]$data)
 f<-tempfile(fileext=".rds");Save(edited,f);reopened<-PlotOption(Open(f))
 for(i in seq_along(items))expect_identical(writeBin(reopened$series[[1]]$data[[i]]$value,raw(),size=8),writeBin(c(-0.0,1.0000000000000002)[[i]],raw(),size=8))
 expect_error(BarSeriesVariant1Style(data=list(TitleStyle(text="wrong item"))))
})


test_that("native mapped visual channels have explicit fields and preserve science", {
 range<-VisualOptionBaseStyle(color=c("#112233","#aabbcc"),opacity=c(.2,.9))
 mapping<-ContinuousVisualMapStyle(min=0,max=1,inRange=range)
 c<-NativeChart(series=HeatmapSeriesVariant1Style(id="native-map",data=list(list(0,0,-0.0),list(1,1,1.0000000000000002))),AxisStyle=list(AxisStyle(axis="x",type="category",data=c("A","B")),AxisStyle(axis="y",type="category",data=c("C","D"))),ContinuousVisualMapStyle=mapping)
 expect_identical(unlist(.vi_config_components(PlotOption(c)$visualMap)[[1]]$inRange$color),c("#112233","#aabbcc"))
 before<-PlotOption(c)$series
 updated<-Update(c,ContinuousVisualMapStyle=ContinuousVisualMapStyle(inRange=VisualOptionBaseStyle(color=c("#ff0000","#0000ff"))))
 expect_identical(PlotOption(updated)$series,before)
 restyled<-Update(updated,theme="studio")
 expect_identical(unlist(.vi_config_components(PlotOption(restyled)$visualMap)[[1]]$inRange$color),c("#ff0000","#0000ff"))
 f<-tempfile(fileext=".rds");Save(updated,f);expect_identical(PlotOption(Open(f))$series,before)
 expect_error(VisualOptionBaseStyle(opacity=c("low","high")))
})


test_that("upstream open values are portable and native callbacks are client JavaScript", {
 c<-CustomSeriesStyle(data=list(list(0,NULL,1.0000000000000002),list(value=NULL)))
 expect_null(.pe_native(c)$data[[1]][[2]])
 expect_error(CustomSeriesStyle(data=list(list(Inf))))
 expect_error(CustomSeriesStyle(data=list(new.env())))
 wrapped<-TooltipStyle(formatter=htmlwidgets::JS('function(){return "value";}'))
 expect_s3_class(.pe_native(GridStyle(tooltip=wrapped))$tooltip$formatter,"JS_EVAL")
 expect_error(GridStyle(tooltip=list(formatter="bad bag")),"typed nested")
 expect_error(TooltipStyle(formatter=function(x)x))
})


test_that("GL arrays and positive geometry dimensions preserve supplied values", {
 expect_equal(unlist(.pe_native(SurfaceSeriesStyle(dataShape=c(2,3)))$dataShape),c(2,3))
 for(bad in list(2,c(2,3,4),c(0,2),c(1.5,2)))expect_error(SurfaceSeriesStyle(dataShape=bad))
 expect_equal(unlist(.pe_native(Scatter3DSeriesStyle(symbolSize=c(4,6)))$symbolSize),c(4,6))
 expect_identical(unlist(.pe_native(Grid3DOptionSplitAreaAreaStyle(color=c("#112233","#aabbcc")))$color),c("#112233","#aabbcc"))
 expect_error(Scatter3DSeriesStyle(symbolSize=list(4,"bad")))
})


test_that("native browser expressions stay explicit and unsafe for data-only export", {
 value<-ImagePatternObjectStyle(image=htmlwidgets::JS("document.createElement('canvas')"),`repeat`="repeat")
 c<-NativeChart(series=BarSeriesVariant1Style(id="host-bars",data=c(1,2)),AxisStyle=list(AxisStyle(axis="x",type="category",data=c("A","B")),AxisStyle(axis="y",type="value")),ItemStyle=ItemStyle(color=value))
 changed<-Update(c,ItemStyle=ItemStyle(color=value))
 expect_s3_class(PlotOption(changed)$series[[1]]$itemStyle$color$image,"JS_EVAL")
 expect_error(DataOnlyOption(changed))
 expect_error(ImagePatternObjectStyle(image=new.env()))
 expect_identical(.pe_native(ImagePatternObjectStyle(image="literal-url"))$image,"literal-url")
})


test_that("native callback methods keep canonical property names", {
 expect_true("mapper"%in%names(formals(AxisPointerLinkStyle)))
 expect_false("targetAxisInfo"%in%names(formals(AxisPointerLinkStyle)))
 expect_true(all(c("project","unproject","stream")%in%names(formals(GeoProjectionStyle))))
 expect_false(any(c("point","outStream")%in%names(formals(GeoProjectionStyle))))
 expect_false(any(c("ZRTextStyle","PathStyle","CallbackDataParamsStyle","TooltipPositionCallbackParamsStyle")%in%getNamespaceExports("PlotEngine")))
 cb<-htmlwidgets::JS("function(v){return v;}")
 expect_identical(.pe_native(AxisPointerLinkStyle(mapper=cb))$mapper,cb)
 expect_identical(.pe_native(GeoProjectionStyle(project=cb,unproject=cb))$project,cb)
})


test_that("finite native mapped keys and supplied category values are typed", {
 axis<-AxisStyle(axis="x",type="category",data=list(AngleAxisOptionDataStyle(value=1.0000000000000002)))
 expect_identical(.pe_native(axis)$data[[1]]$value,1.0000000000000002)
 legend<-LegendStyle(itemStyle=LegendItemStyle(color="inherit",borderWidth="auto"),lineStyle=LegendLineStyle(width="auto",color="inherit"))
 expect_identical(.pe_native(legend)$itemStyle$borderWidth,"auto")
 formatter<-TimeAxisLabelFormatterDictionaryStyle(year="{yyyy}",month=TimeAxisLabelFormatterUpperDictionaryStyle(day="{dd}"))
 expect_identical(.pe_native(AxisLabelStyle(formatter=formatter))$formatter$month$day,"{dd}")
 expect_error(TimeAxisLabelFormatterDictionaryStyle(year=42))
 magic<-ToolboxMagicTypeFeatureStyle(option=list(line=LineSeriesStyle(smooth=TRUE)),title=list(line="Lines"))
 expect_true(.pe_native(magic)$option$line$smooth)
 expect_error(ToolboxMagicTypeFeatureStyle(title=list(invented="No")))
 cb<-htmlwidgets::JS("function(event){return false;}")
 expect_identical(.pe_native(GroupPropsStyle(onclick=cb))$onclick,cb)
 expect_error(GraphGLSeriesStyle(center=c(0,0)))
 expect_error(GraphGLSeriesOptionForceAtlas2Style(initLayout="random"))
})
