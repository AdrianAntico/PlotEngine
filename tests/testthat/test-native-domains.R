test_that("native domains preserve supplied rows and typed coordinates", {
 d<-data.table::data.table(a=c(0,90,180,270),r=c(1,3,2,4),g=c('A','B','C','D'))
 for(fun in list(PolarLines,PolarBars,PolarScatter)) {
  c<-fun(d,'a','r');expect_equal(c$option$series[[1]]$data[[2]],list(3,90))
  file<-tempfile(fileext='.rds');Save(c,file);o<-Open(file)
  expect_identical(o$supplied_data,d)
  expect_equal(o$option$series,c$option$series)
 }
 expect_equal(PictorialBar(d,'g','r')$option$series[[1]]$type,'pictorialBar')
 expect_equal(EffectScatter(d,'a','r')$option$series[[1]]$type,'effectScatter')
 expect_error(PolarBars(d,'a','r',SeriesParams=SeriesParams(type='line')),'constructor-owned')
 river<-data.table::data.table(x=c(0,0,1,1),v=c(1,2,2,3),g=c('A','B','A','B'))
 expect_equal(ThemeRiver(river,'x','v','g')$option$series[[1]]$type,'themeRiver')
 expect_error(ThemeRiver(river[-1],'x','v','g'),'complete')
})

test_that("map definitions remain local and portable", {
 geo<-jsonlite::fromJSON(system.file('examples/plotengine/domains/regions.geojson',package='PlotEngine'),simplifyVector=FALSE)
 m<-MapDefinition('local',geo)
 d<-data.table::data.table(region=c('West','East','North'),v=c(1.0000000000000002,2,3),x=c(5,17,11),y=c(5,5,17))
 for(c in list(Choropleth(d,'region','v',m),GeoPoints(d,'x','y',m),GeoRoutes(d,'x','y','x','y',m))) {
  expect_equal(c$controls$register_maps[[1]]$geoJSON,geo)
  file<-tempfile(fileext='.rds');Save(c,file);o<-Open(file)
  expect_identical(o$supplied_data,d)
  expect_equal(o$controls$register_maps,c$controls$register_maps)
 }
 expect_error(Choropleth(d[c(1,1)],'region','v',m),'one value')
})


test_that("matrix and named variants use shared native family implementations", {
 d<-data.table::data.table(x=c('A','B','A','B'),y=c('p','p','q','q'),v=c(1,2,3,4),g=c('one','one','two','two'))
 c<-MatrixHeatmap(d,'x','y','v');expect_equal(c$option$series[[1]]$coordinateSystem,'matrix')
 expect_length(PlotOption(Bars(d,'x','v',group='g',barGap='10%'))$series,2L)
 expect_identical(PlotOption(Bars(d,'x','v',group='g',stacked=TRUE))$series[[1]]$stack,'supplied')
 expect_identical(PlotOption(Areas(d,'x','v',group='g',stacked=TRUE))$series[[1]]$stack,'supplied')
 expect_identical(PlotOption(Lines(d,'x','v',group='g',step='end'))$series[[1]]$step,'end')
 expect_true(PlotOption(Lines(d,'x','v',group='g',smooth=TRUE))$series[[1]]$smooth)
})


test_that("new matrix ink respects theme and authored configuration", {
 d<-data.table::data.table(x='a',y='b',v=1)
 c<-MatrixHeatmap(d,'x','y','v')
 expect_equal(c$option$matrix$x$label$color,c$option$textStyle$color)
 custom<-MatrixHeatmap(d,'x','y','v',MatrixParams=MatrixParams(XParams=XParams(data=list('a'),LabelParams=LabelParams(color='#123456')),YParams=YParams(data=list('b'))))
 expect_equal(custom$option$matrix$x$label$color,'#123456')
 f<-data.table::data.table(x=c(0,1,0,1),y=c(0,0,1,1),u=1,v=.5)
 c<-FlowGL(f,'x','y','u','v');expect_identical(c$supplied_data,f)
 expect_equal(c$option$series[[1]]$type,'flowGL')
})


test_that("partial typed configuration retains mandatory coordinate settings", {
 geo<-jsonlite::fromJSON(system.file('examples/plotengine/domains/regions.geojson',package='PlotEngine'),simplifyVector=FALSE)
 map<-MapDefinition('local',geo);d<-data.table::data.table(x=5,y=5)
 c<-GeoPoints(d,'x','y',map=map,GeoParams=GeoParams(roam=FALSE))
 expect_identical(c$option$geo$map,map$id);expect_false(c$option$geo$roam)
 expect_error(GeoPoints(d,'x','y',map=map,GeoParams=GeoParams(map='unknown')),'MapDefinition')
 cells<-data.table::data.table(x='a',y='b',v=1)
 c<-MatrixHeatmap(cells,'x','y','v',MatrixParams=MatrixParams(XParams=XParams(LabelParams=LabelParams(color='red'))))
 expect_equal(unlist(c$option$matrix$x$data,use.names=FALSE),'a')
 c<-PolarLines(d,'x','y',AngleAxisParams=AngleAxisParams(startAngle=30))
 expect_equal(c$option$angleAxis$type,'value');expect_equal(c$option$angleAxis$max,360)
})


test_that("ordinary pictorial symbol values follow native shapes", {
 d<-data.table::data.table(x='a',v=10)
 expect_equal(PictorialBar(d,'x','v',symbolSize=12)$option$series[[1]]$symbolSize,12)
 expect_error(PictorialBar(d,'x','v',symbolClip='not-a-boolean'),'symbolClip')
 expect_error(Update(PolarLines(data.table::data.table(a=0,r=1),'a','r'),data=data.table::data.table(a=0,r=9)),'replacement')
})


test_that("typed calendar dates select native time axes", {
 d<-data.table::data.table(x=as.Date(c('2026-01-01','2026-01-01','2026-01-02','2026-01-02')),v=c(1,2,3,4),g=c('a','b','a','b'))
 c<-ThemeRiver(d,'x','v','g');expect_equal(c$option$singleAxis$type,'time')
 file<-tempfile(fileext='.rds');Save(c,file);expect_identical(Open(file)$supplied_data,d)
})
