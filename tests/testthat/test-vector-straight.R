test_that("supplied vectors explicitly draw straight displacements", {
 d<-data.table::data.table(x=c(0,2),y=c(1,3),xe=c(.5,1),ye=c(2,3))
 before<-data.table::copy(d)
 chart<-vi_vector_field(d,"x","y","xe","ye")
 expect_identical(chart$option$series[[1]]$lineStyle$curveness,0)
 expect_identical(chart$option$series[[1]]$data[[1]]$coords,list(list(0,1),list(.5,2)))
 expect_identical(chart$option$series[[1]]$data[[2]]$coords,list(list(2,3),list(1,3)))
 expect_identical(d,before)
})
