# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('3D theme reading preserves native axis object and array shapes', {
 axis<-list(id='depth',type='value',name='Depth',min=-1,max=3,axisLabel=list(formatter='{value} m'))
 for(array in c(FALSE,TRUE)) {
  original<-if(array)list(axis,modifyList(axis,list(id='other',min=-7))) else axis
  option<-list(zAxis3D=original,textStyle=list(fontSize=13))
  explicit<-list(zAxis3D=if(array)list(list(axisLabel=list(fontSize=21)),list(nameTextStyle=list(fontSize=25))) else list(axisLabel=list(fontSize=21)))
  result<-PlotEngine:::.vi_spatial_reading(option,vi_design(),explicit)
  expect_identical(is.null(names(result$zAxis3D)),array)
  parts<-PlotEngine:::.vi_config_components(result$zAxis3D)
  expect_length(parts,if(array)2L else 1L)
  expect_equal(parts[[1]]$axisLabel$fontSize,21)
  expect_identical(parts[[1]]$axisLabel$formatter,'{value} m')
  expect_equal(parts[[1]]$min,-1);expect_equal(parts[[1]]$max,3)
  if(array){expect_equal(parts[[2]]$min,-7);expect_equal(parts[[2]]$nameTextStyle$fontSize,25)}
 }
})

test_that('Surface3D theme-customize chains retain supplied scales and can reopen', {
 d<-data.table::data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(0,1,2,3))
 a<-.pe_family_engines$Surface3D(d,'x','y','z',zlim=c(-1,3),z_formatter='{value} m')
 for(theme in list(vi_design(mode='dark'),'nocturne','studio','editorial')) {
  b<-vi_design_apply(a,theme)
  b<-vi_customize(b,z_label='Supplied',font_family='Georgia')
  b<-vi_design_apply(b,theme)
  axes<-PlotEngine:::.vi_config_components(b$option$zAxis3D)
  expect_length(axes,1L);expect_equal(axes[[1]]$min,-1);expect_equal(axes[[1]]$max,3)
  expect_identical(axes[[1]]$axisLabel$formatter,'{value} m')
  expect_identical(axes[[1]]$name,'Supplied')
  expect_identical(axes[[1]]$axisLabel$fontFamily,'Georgia')
  expect_equal(b$option$series[[1]]$data,a$option$series[[1]]$data)
  path<-tempfile(fileext='.rds');vi_save(b,path);reopened<-vi_open(path)
  expect_equal(reopened$option$zAxis3D,b$option$zAxis3D)
 }
})

test_that('multiline calendar dates keep their family gap below explicit native intent', {
 d<-data.table::data.table(date=as.Date('2026-01-01')+0:3,value=1:4)
 for(theme in c('nocturne','studio','editorial')) {
  chart<-.pe_family_engines$Lines(d,'date','value',theme=theme)
  expect_equal(vi_plot_option(chart)$xAxis$nameGap,60)
  chart<-vi_customize(chart,theme='journal')
  expect_equal(vi_plot_option(chart)$xAxis$nameGap,60)
  authored<-.pe_family_engines$Lines(d,'date','value',theme=theme,native=list(xAxis=list(nameGap=79)))
  expect_equal(vi_plot_option(authored)$xAxis$nameGap,79)
 }
})
