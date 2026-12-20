test_that("all declared public configuration surfaces have installed signatures", {
 s<-getFromNamespace('.pe_authority','PlotEngine')();seen<-0L
 for(kind in c('constructors','operations'))for(owner in names(s$public_api$interface[[kind]])) {
  public<-if(kind=='constructors')paste0(toupper(substr(owner,1,1)),substring(owner,2),'Params')else owner
  fields<-s$public_api$interface[[kind]][[owner]];expect_setequal(names(formals(getExportedValue('PlotEngine',public))),names(fields))
  for(key in names(fields)) {
   f<-fields[[key]];if(!identical(f$kind,'params'))next
   ctor<-paste0(toupper(substr(f$constructor,1,1)),substring(f$constructor,2),'Params')
   child<-if(identical(ctor,'AxisParams'))AxisParams(axis='y') else getExportedValue('PlotEngine',ctor)()
   context<-paste0(if(kind=='constructors')'config:'else'operation:',owner)
   admitted<-tryCatch(PlotEngine:::.pe_public_values(context,stats::setNames(list(list(child)),key)),error=function(e)e)
   if(identical(owner,'axis')){
    # A raw list is the per-axis form: one matching child for each targeted axis.
    expect_false(inherits(admitted,'error'))
    stored<-admitted[[f$native]]
    expect_true(is.list(stored))
    expect_true(all(vapply(stored,function(item)inherits(item,'pe_configuration')&&identical(attr(item,'pe_constructor'),f$constructor),logical(1))))
   } else {
    expect_s3_class(admitted,'error')
    expect_match(conditionMessage(admitted),'matching')
   }
   if(isTRUE(f$record)) {
    named <- NamedComponentsParams(names="label", ComponentsParams=ComponentsParams(child))
    expect_error(PlotEngine:::.pe_public_values(context,stats::setNames(list(named),key)), 'requires matching')
    wrapped <- getExportedValue('PlotEngine',ctor)(NamedComponentsParams=named)
    got <- PlotEngine:::.pe_public_values(context,stats::setNames(list(wrapped),key))
    expect_named(got[[f$native]], 'label')
   }
   if(isTRUE(f$array)&&f$constructor!='dataZoom') {
    group <- ComponentsParams(child)
    expect_error(PlotEngine:::.pe_public_values(context,stats::setNames(list(group),key)), 'requires matching')
    wrapped <- getExportedValue('PlotEngine',ctor)(ComponentsParams=group)
    got<-PlotEngine:::.pe_public_values(context,stats::setNames(list(wrapped),key));expect_true(is.list(got[[f$native]]));seen<-seen+1L
   }
  }
 }
 expect_gt(seen,1300L)
})
test_that("zoom children and native lowering preserve independent supplied settings", {
 expect_named(formals(DataZoomParams),c('InsideZoomParams','SliderZoomParams','ComponentsParams'))
 expect_error(DataZoomParams(type='inside'),'unused argument')
 expect_error(InsideZoomParams(bottom=38),'unused argument')
 d<-data.table::data.table(x=1:120,y=c(-0,1.0000000000000002,as.numeric(3:120)))
 z<-DataZoomParams(InsideZoomParams=InsideZoomParams(id='inside',filterMode='none',start=5),SliderZoomParams=SliderZoomParams(id='slider',filterMode='none',bottom=38))
 chart<-Lines(d,'x','y',DataZoomParams=z);o<-PlotOption(chart)
 expect_identical(vapply(o$dataZoom,`[[`,'','type'),c('inside','slider'));expect_equal(o$dataZoom[[2]]$bottom,38)
 path<-tempfile(fileext='.rds');Save(chart,path);expect_equal(PlotOption(Open(path)),o)
 expect_error(ComponentsParams(TitleParams(id='same'),TitleParams(id='same')),'duplicate')
 expect_error(ComponentsParams(list(TitleParams())),'typed')
 lab<-LabelParams(RichParams=RichParams(NamedComponentsParams=NamedComponentsParams(names=c('loud','quiet'),ComponentsParams=ComponentsParams(RichParams(fontSize=18),RichParams(fontSize=12)))))
 expect_equal(PlotEngine:::.pe_native(lab)$rich$loud$fontSize,18)
 expect_error(LabelParams(RichParams=list(loud=RichParams())),'matching')
 expect_error(AreaStyleParams(color=list(type='linear')),'named Params')
 expect_equal(PlotEngine:::.pe_native(FeatureParams(ToolboxZoomParams=ToolboxZoomParams(filterMode='none')))$dataZoom$filterMode,'none')
})

test_that("explicit per-target typed collections lower without losing native arrays", {
 stops<-ColorStopsParams(ComponentsParams=ComponentsParams(ColorStopsParams(offset=0,color='#112233'),ColorStopsParams(offset=1,color='#445566')))
 values<-PlotEngine:::.pe_public_values('config:color',list(ColorStopsParams=perTarget(list(stops,stops))))
 expect_length(values$colorStops$values,2L);expect_true(all(lengths(values$colorStops$values)==2L))
 d<-data.table::data.table(x=1:2,a=c(2,3),b=c(-0,1.0000000000000002))
 gradient<-ColorParams(type='linear',ColorStopsParams=perTarget(list(stops,stops)))
 chart<-Areas(d,'x',c('a','b'),SeriesParams=SeriesParams(target=c('a','b'),AreaStyleParams=AreaStyleParams(ColorParams=gradient)))
 expect_true(all(vapply(PlotOption(chart)$series,function(s)length(s$areaStyle$color$colorStops)==2L,logical(1))))
})

test_that("Atlas graphics require matching constructors for computed collections", {
 marks <- lapply(1:3, function(i) GraphicParams(type="text", StyleParams=StyleParams(text=as.character(i))))
 group <- GraphicParams(ComponentsParams=ComponentsParams(items=marks))
 expect_identical(PlotEngine:::.pe_native(group),lapply(marks,PlotEngine:::.pe_native))
 expect_error(NativeChart(SeriesParams=SeriesParams(type="line"), GraphicParams=ComponentsParams(items=marks)), "matching")
 expect_error(GraphicParams(ComponentsParams=ComponentsParams(items=list(group))))
 expect_error(ComponentsParams(marks[[1]],items=marks))
 expect_error(GraphicParams(type="text", ComponentsParams=ComponentsParams(items=marks)))
})

test_that("text marks broadcast only scalars and preserve order", {
 labels <- function(y) NativeChart(
  SeriesParams = SeriesParams(type="line", data=list(c(0,1), c(1,2))),
  GraphicParams = GraphicParams(
   type="text", x=c(25,50), y=y,
   StyleParams = StyleParams(text=c("West","East"), fill="#5588ff")
  )
 )
 rows <- PlotOption(labels(15))$graphic
 expect_equal(vapply(rows, function(row) row$x, numeric(1)), c(25,50))
 expect_equal(vapply(rows, function(row) row$y, numeric(1)), c(15,15))
 expect_equal(vapply(rows, function(row) row$style$text, character(1)), c("West","East"))
 expect_equal(vapply(rows, function(row) row$style$fill, character(1)), rep("#5588ff",2))
 expect_error(labels(1:3), "equal lengths")
 expect_error(labels(perTarget(values=list(unknown=15))), "positional")
})
