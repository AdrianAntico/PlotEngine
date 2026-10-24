test_that("numeric bar view padding respects explicit native control", {
  d<-data.table::data.table(x=c(1,2,3),a=c(2,4,6))
  before<-serialize(d,NULL)
  bar<-vi_create(d,"x","a")
  first<-function(z)if(is.null(names(z)))z[[1L]] else z
  native<-vi_create(d,"x","a",config=vi_config(native=list(xAxis=list(boundaryGap=list(.4,.1)))))
  cleared<-vi_create(d,"x","a",config=vi_config(native=list(xAxis=list(boundaryGap=vi_clear()))))
  line<-vi_create(d,"x","a",type="line")
  expect_identical(first(vi_plot_option(native)$xAxis)$boundaryGap,list(.4,.1))
  expect_null(first(vi_plot_option(cleared)$xAxis)$boundaryGap)
  expect_null(first(vi_plot_option(line)$xAxis)$boundaryGap)
  expect_identical(serialize(d,NULL),before)
  expect_identical(bar$prepared$data$a,d$a)
})
