test_that('native arrays preserve exact element types and literal aliases', {
 expect_equal(.pe_native(lineStyle(type=c(4,2)))$type,c(4,2))
 expect_error(Update(Lines(data.table::data.table(x=1,y=2),x='x',y='y'),lineStyle=lineStyle(type='bad')),'not applicable')
 for(v in list(list('bad'),list(Inf),list(TRUE)))expect_error(lineStyle(type=v),'native|requires|union/array/tuple')
 expect_equal(unlist(.pe_native(brush(toolbox=c('rect','polygon')))$toolbox),c('rect','polygon'))
 expect_error(brush(toolbox='invented'),'union/array/tuple')
 gradient<-areaColor(type='linear',x=0,y=0,x2=1,y2=0,global=FALSE,colorStops=list(colorStops(offset=0,color='red'),colorStops(offset=1,color='blue')))
 expect_equal(.pe_native(gradient)$colorStops[[2]],list(color='blue',offset=1))
 expect_error(areaColor(colorStops=list(title(text='wrong object'))),'structurally compatible|union/array/tuple')
})


test_that('native fixed tuples and pinned GL camera unions match Python', {
 expect_equal(.pe_native(dataZoom(rangeMode=c('value','percent')))$rangeMode,list('value','percent'))
 for(v in list('value',c('value','percent','value'),c('value','bad')))expect_error(dataZoom(rangeMode=v),'union/array/tuple')
 control<-viewControl(projection='isometric',center=c(1,2,3),rotateSensitivity=c(.5,1.5))
 expect_equal(.pe_native(control)$center,list(1,2,3))
 expect_equal(.pe_native(grid3D(viewControl=control))$viewControl$projection,'isometric')
 expect_error(viewControl(projection='invented'),'accepted values')
 expect_error(viewControl(center=c(1,2)),'union/array/tuple')
 expect_error(viewControl(rotateSensitivity=c(1,2,3)),'union/array/tuple')
 expect_equal(.pe_native(realisticMaterial(textureTiling=c(2,3)))$textureTiling,c(2,3))
 expect_error(grid3D(boxWidth='wrong'),'native declared types')
})


test_that('native typed records and easing literals match Python', {
 expect_equal(.pe_native(legend(selected=list(A=TRUE,B=FALSE)))$selected,list(A=TRUE,B=FALSE))
 expect_error(legend(selected=list(A='yes')),'union/array/tuple')
 expect_equal(.pe_native(option(animationEasing='cubicInOut'))$animationEasing,'cubicInOut')
 expect_error(option(animationEasing='invented'),'accepted values')
 expect_equal(.pe_native(data(type='min'))$type,'min')
 expect_false(.pe_native(axis(boundaryGap=FALSE))$boundaryGap)
 expect_equal(.pe_native(axis(boundaryGap=list(0,'10%')))$boundaryGap,list(0,'10%'))
 expect_identical(names(.pe_native(legend(selected=list()))$selected),character())
})


test_that('concrete generic line states construct update and reopen', {
 data<-data.table::data.table(x=c(1,2),y=c(-0,1.0000000000000002))
 state<-emphasis(focus='series',lineStyle=lineStyle(width='bolder'))
 c<-Lines(data,x='x',y='y',emphasis=state)
 expect_equal(PlotOption(c)$series[[1]]$emphasis$lineStyle$width,'bolder')
 edited<-Update(c,series=series(target='y',emphasis=emphasis(focus='self')))
 expect_equal(PlotOption(edited)$series[[1]]$emphasis$focus,'self')
 expect_identical(edited$prepared$data,c$prepared$data)
 f<-tempfile(fileext='.rds');Save(edited,f);expect_equal(PlotOption(Open(f)),PlotOption(edited))
})


test_that("native emphasis literal retains strict basis validation", {
  expect_silent(PlotEngine:::.vi_basis_refuse(PlotEngine:::vi_config_diagnose(list(series=list(list(emphasis=list(lineStyle=list(width="bolder"))))))))
  for(value in list("invented",FALSE,Inf)) {
    expect_error(PlotEngine:::.vi_basis_refuse(PlotEngine:::vi_config_diagnose(list(series=list(list(emphasis=list(lineStyle=list(width=value))))))),"CONFIG_INVALID")
  }
  expect_error(Update(Lines(data.table::data.table(x=1,y=2),x="x",y="y"),lineStyle=lineStyle(width="bolder")),"not applicable")
})


test_that("callback-containing objects and object arrays retain native shape", {
  label<-label(precision="auto")
  expect_identical(PlotEngine:::.pe_native(axisPointer(label=label))$label,list(precision="auto"))
  expect_identical(PlotEngine:::.pe_native(axisPointer(seriesDataIndices=list()))$seriesDataIndices,list())
  item<-seriesDataIndices(seriesIndex=0,dataIndex=1,dataIndexInside=1)
  expect_identical(PlotEngine:::.pe_native(axisPointer(seriesDataIndices=list(item)))$seriesDataIndices[[1]]$dataIndex,1)
  expect_error(Update(Lines(data.table::data.table(x=1,y=2),x="x",y="y"),axisPointer=axisPointer(seriesDataIndices=item)),"not applicable")
})


test_that("pinned browser stroke domains are closed", {
  expect_identical(.pe_native(lineStyle(cap="round",join="bevel")),list(cap="round",join="bevel"))
  expect_error(lineStyle(cap="invented"),"accepted values")
  expect_error(lineStyle(join="invented"),"accepted values")
})


test_that("source conditionals, intersections, dates and explicit clears preserve meaning", {
 expect_identical(.pe_native(series(type='bar', seriesLayoutBy="row"))$seriesLayoutBy,"row")
 expect_error(series(type='bar', seriesLayoutBy="invented"))
 cb<-htmlwidgets::JS("function(p){return 4;}")
 expect_identical(.pe_native(series(type='chord', symbolSize=cb))$symbolSize,cb)
 expect_identical(.pe_native(title(coord=as.Date("2020-01-02")))$coord,"2020-01-02")
 expect_identical(.pe_native(title(coord=list(as.Date("2020-01-02"),NULL)))$coord,list("2020-01-02",NULL))
 expect_identical(.pe_native(title(text=NULL)),list(text=NULL))
 expect_identical(.pe_native(title()),stats::setNames(list(),character()))
 expect_identical(.pe_native(series(animation=FALSE)),list(animation=FALSE))
 expect_error(series(animation="no"))
 expect_identical(.pe_native(series(type='bar3D', animationThreshold=42))$animationThreshold,42)
 expect_error(series(type='bar3D', animationThreshold="no"))
})


test_that("nested targeted states follow actual native series applicability", {
 d<-data.table::data.table(x=c("a","b"),y=c(-0,1.0000000000000002),volume=c(2,3))
 c<-Lines(d,x="x",y="y",layers=list(BarLayer(y="volume",id="volume")))
 before<-PlotOption(c)
 state<-emphasis(lineStyle=lineStyle(width=5))
 expect_error(Update(c,series=series(target="volume",emphasis=state)),"nested properties not applicable")
 after<-PlotOption(Update(c,series=series(target="y",emphasis=state)))
 expect_identical(after$series[[1]]$emphasis$lineStyle$width,5)
 expect_identical(after$series[[2]],before$series[[2]])
 expect_identical(after$dataset,before$dataset)
 expect_identical(PlotOption(c),before)
})


test_that("recovered native array items preserve exact data through update and archive", {
 items<-list(data(name="A",value=-0.0,itemStyle=itemStyle(color="#ff5500")),data(name="B",value=1.0000000000000002))
 c<-NativeChart(series=series(type='bar', id="native-bars",data=items),axis=list(axis(axis="x",type="category",data=c("A","B")),axis(axis="y",type="value")))
 before<-PlotOption(c)
 edited<-Update(c,series=series(target="native-bars",itemStyle=itemStyle(opacity=.6)))
 after<-PlotOption(edited)
 expect_identical(after$series[[1]]$data,before$series[[1]]$data)
 f<-tempfile(fileext=".rds");Save(edited,f);reopened<-PlotOption(Open(f))
 for(i in seq_along(items))expect_identical(writeBin(reopened$series[[1]]$data[[i]]$value,raw(),size=8),writeBin(c(-0.0,1.0000000000000002)[[i]],raw(),size=8))
 expect_error(series(type='bar', data=list(title(text="wrong item"))))
})


test_that("native mapped visual channels have explicit fields and preserve science", {
 range<-inRange(color=c("#112233","#aabbcc"),opacity=c(.2,.9))
 mapping<-visualMap(min=0,max=1,inRange=range)
 c<-NativeChart(series=series(type='heatmap', id="native-map",data=list(list(0,0,-0.0),list(1,1,1.0000000000000002))),axis=list(axis(axis="x",type="category",data=c("A","B")),axis(axis="y",type="category",data=c("C","D"))),visualMap=mapping)
 expect_identical(unlist(.vi_config_components(PlotOption(c)$visualMap)[[1]]$inRange$color),c("#112233","#aabbcc"))
 before<-PlotOption(c)$series
 updated<-Update(c,visualMap=visualMap(inRange=inRange(color=c("#ff0000","#0000ff"))))
 expect_identical(PlotOption(updated)$series,before)
 restyled<-Update(updated,theme="studio")
 expect_identical(unlist(.vi_config_components(PlotOption(restyled)$visualMap)[[1]]$inRange$color),c("#ff0000","#0000ff"))
 f<-tempfile(fileext=".rds");Save(updated,f);expect_identical(PlotOption(Open(f))$series,before)
 expect_error(inRange(opacity=c("low","high")))
})


test_that("upstream open values are portable and native callbacks are client JavaScript", {
 c<-series(type='custom', data=list(list(0,NULL,1.0000000000000002),list(value=NULL)))
 expect_null(.pe_native(c)$data[[1]][[2]])
 expect_error(series(type='custom', data=list(list(Inf))))
 expect_error(series(type='custom', data=list(new.env())))
 wrapped<-tooltip(formatter=htmlwidgets::JS('function(){return "value";}'))
 expect_s3_class(.pe_native(grid(tooltip=wrapped))$tooltip$formatter,"JS_EVAL")
 expect_error(grid(tooltip=list(formatter="bad bag")),"typed nested")
 expect_error(tooltip(formatter=function(x)x))
})


test_that("GL arrays and positive geometry dimensions preserve supplied values", {
 expect_equal(unlist(.pe_native(series(type='surface', dataShape=c(2,3)))$dataShape),c(2,3))
 for(bad in list(2,c(2,3,4),c(0,2),c(1.5,2)))expect_error(series(type='surface', dataShape=bad))
 expect_equal(unlist(.pe_native(series(type='scatter3D', symbolSize=c(4,6)))$symbolSize),c(4,6))
 expect_identical(unlist(.pe_native(areaStyle(color=c("#112233","#aabbcc")))$color),c("#112233","#aabbcc"))
 expect_error(series(type='scatter3D', symbolSize=list(4,"bad")))
})


test_that("native browser expressions stay explicit and unsafe for data-only export", {
 value<-areaColor(image=htmlwidgets::JS("document.createElement('canvas')"),`repeat`="repeat")
 c<-NativeChart(series=series(type='bar', id="host-bars",data=c(1,2)),axis=list(axis(axis="x",type="category",data=c("A","B")),axis(axis="y",type="value")),itemStyle=itemStyle(color=value))
 changed<-Update(c,itemStyle=itemStyle(color=value))
 expect_s3_class(PlotOption(changed)$series[[1]]$itemStyle$color$image,"JS_EVAL")
 expect_error(DataOnlyOption(changed))
 expect_error(areaColor(image=new.env()))
 expect_identical(.pe_native(areaColor(image="literal-url"))$image,"literal-url")
})


test_that("native callback methods keep canonical property names", {
 expect_true("mapper"%in%names(formals(link)))
 expect_false("targetAxisInfo"%in%names(formals(link)))
 expect_true(all(c("project","unproject","stream")%in%names(formals(projection))))
 expect_false(any(c("point","outStream")%in%names(formals(projection))))
 expect_false(any(c("ZRTextStyle","PathStyle","CallbackDataParamsStyle","TooltipPositionCallbackParamsStyle")%in%getNamespaceExports("PlotEngine")))
 cb<-htmlwidgets::JS("function(v){return v;}")
 expect_identical(.pe_native(link(mapper=cb))$mapper,cb)
 expect_identical(.pe_native(projection(project=cb,unproject=cb))$project,cb)
})


test_that("finite native mapped keys and supplied category values are typed", {
 axis<-axis(axis="x",type="category",data=list(data(value=1.0000000000000002)))
 expect_identical(.pe_native(axis)$data[[1]]$value,1.0000000000000002)
 legend<-legend(itemStyle=itemStyle(color="inherit",borderWidth="auto"),lineStyle=lineStyle(width="auto",color="inherit"))
 expect_identical(.pe_native(legend)$itemStyle$borderWidth,"auto")
 formatter<-formatter(year="{yyyy}",month=day(day="{dd}"))
 expect_identical(.pe_native(axisLabel(formatter=formatter))$formatter$month$day,"{dd}")
 expect_error(formatter(year=42))
 magic<-magicType(option=list(line=series(type='line', smooth=TRUE)),title=list(line="Lines"))
 expect_true(.pe_native(magic)$option$line$smooth)
 expect_error(magicType(title=list(invented="No")))
 cb<-htmlwidgets::JS("function(event){return false;}")
 expect_identical(.pe_native(enterFrom(onclick=cb))$onclick,cb)
 expect_error(series(type='graphGL', center=c(0,0)))
 expect_error(forceAtlas2(initLayout="random"))
})
