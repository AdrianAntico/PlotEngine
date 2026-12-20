test_that("generated phone viewports retain native camera geometry and exact data", {
 d<-data.table::data.table(x=c(-0,1,0,1),y=c(0,0,1,1),z=c(1.0000000000000002,2,3,4))
 for(family in c('Points3D','Surface3D','Bar3D')){
  f<-getExportedValue('PlotEngine',family);c<-f(d,x='x',y='y',z='z');o<-PlotOption(c)
  at<-which(vapply(o$media,function(m)identical(as.numeric(m$query$maxWidth),420),logical(1)));phone<-o$media[[at]]$option$grid3D
  expect_equal(c(phone$left,phone$right),c(24,24));expect_equal(c(phone$boxWidth,phone$boxDepth,phone$boxHeight),c(72,72,50));expect_equal(phone$viewControl$distance,220)
  path<-tempfile(fileext='.rds');Save(c,path);expect_identical(PlotOption(Open(path)),o)
  native<-f(d,x='x',y='y',z='z',XAxis3DParams=XAxis3DParams(min=-2,max=2),MediaParams=MediaParams(ComponentsParams=ComponentsParams(MediaParams(QueryParams=QueryParams(maxWidth=420),OptionParams=OptionParams(Grid3DParams=Grid3DParams(left=64,right=18,ViewControlParams=ViewControlParams(distance=310)))))))
  n<-PlotOption(native);expect_equal(n$xAxis3D$min,-2);expect_equal(n$xAxis3D$max,2)
  at<-which(vapply(n$media,function(m)identical(as.numeric(m$query$maxWidth),420),logical(1)));v<-n$media[[at]]$option$grid3D
  expect_equal(c(v$left,v$right,v$viewControl$distance),c(64,18,310));expect_identical(n$series[[1]]$data,o$series[[1]]$data)
 }
})
