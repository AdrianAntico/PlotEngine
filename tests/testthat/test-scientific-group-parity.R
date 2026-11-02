test_that("scientific public constructors reuse Group and Display", {
 d<-data.table::data.table(a=c(1,0),b=c(0,1),c=c(0,0),g=c("L","R"),x=c(0,1),y=c(0,1),xe=c(-1,2),ye=c(2,-1),z=c(1,-0))
 for (mode in c("grid","tabs","sections")) {
  t<-Ternary(data=d,a="a",b="b",c="c",group="g",display=mode)
  v<-Vectors(data=d,x="x",y="y",xend="xe",yend="ye",group="g",display=mode)
  s<-SurfaceViews(data=d,x="x",y="y",z="z",group="g",display=mode)
  cls<-switch(mode,grid="vi_board",tabs="vi_tabs",sections="vi_sections")
  expect_s3_class(t,cls);expect_s3_class(v,cls);expect_s3_class(s,cls)
 }
 expect_error(Ternary(d,"a","b","c",group="g"),"VI_DISPLAY")
 expect_error(Vectors(d,"x","y","xe","ye",group="g"),"VI_DISPLAY")
 expect_error(SurfaceViews(d,"x","y","z",group="g"),"VI_DISPLAY")
 v<-Vectors(d,"x","y","xe","ye")
 expect_equal(v$option$series[[1]]$data[[1]]$coords,list(list(0,0),list(-1,2)))
 p<-tempfile(fileext=".rds");vi_save(v,p);r<-vi_open(p)
 expect_equal(r$option$series,v$option$series)
})
