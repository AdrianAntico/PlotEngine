test_that("box partitions preserve supplied points and remap local categories", {
  d <- data.table::data.table(panel=c("B","A","B"),id=c("x","y","z"),
    lower_whisker=c(9,8,7),q1=c(4,3,2),median=c(1+2^-52,NA,-0),q3=1,upper_whisker=0)
  o <- data.table::data.table(id=c("z","y","x","z"),value=c(Inf,-0,1+2^-52,NA))
  p <- vi_prepare_box_geometry(d,"id",outliers=o,metadata=list(source=list(id="owner")))
  before <- data.table::copy(p);parts <- vi_partition_series(p,"panel")
  expect_identical(parts[[1]]$data$id,c("x","z"))
  expect_identical(parts[[1]]$tables$outliers$id,c("z","x","z"))
  expect_identical(parts[[1]]$tables$outliers$value,o$value[c(1,3,4)])
  expect_identical(parts[[1]]$metadata$geometry$outliers$category_index,c(1L,0L,1L))
  expect_identical(parts[[2]]$metadata$geometry$outliers$category_index,0L)
  expect_identical(parts[[1]]$metadata$partition$outlier_input_rows,c(1L,3L,4L))
  expect_identical(parts[[1]]$metadata$source,p$metadata$source)
  expect_identical(parts[[1]]$data$median,d$median[c(1,3)])
  parts[[1]]$tables$outliers[,value:=42];parts[[1]]$data[,median:=42]
  expect_equal(p,before);expect_identical(o$value,c(Inf,-0,1+2^-52,NA_real_))
})
test_that("box groups without points keep an owned typed empty table", {
  d <- data.frame(g=c("a","b"),id=c(1L,2L),lower_whisker=0,q1=1,median=2,q3=3,upper_whisker=4)
  p <- vi_prepare_box_geometry(d,"id",outliers=data.frame(id=1L,value=9))
  z <- vi_partition_series(p,"g")
  expect_equal(nrow(z[[2]]$tables$outliers),0)
  expect_identical(z[[2]]$tables$outliers$id,integer())
  expect_identical(z[[2]]$metadata$geometry$outliers$category_index,integer())
  p$metadata$geometry$outliers$category_index <- 9L
  expect_error(vi_partition_series(p,"g"),class="vi_data_error")
})
