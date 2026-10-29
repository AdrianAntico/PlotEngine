test_that("normalized native path conflicts refuse before assembly", {
 cases<-list(c("xAxis.min","xAxis[0].max"),c("series[0].label.color","series.label.show"),c("xAxis[0]","xAxis[00].name"),c("xAxis[00].name","xAxis[0].name"),c("series[0].label","series[00].label.color"))
 for(keys in cases)for(order in list(1:2,2:1))expect_error(do.call(vi_options,stats::setNames(list(0,1),keys)[order]),"VI_OPTIONS")
})
test_that("disjoint object and array native edits remain supported", {
 out<-vi_options(`series[00].lineStyle.color`="#B01133",`series[1].label.show`=TRUE,`xAxis[0].min`=-0,`xAxis[1].max`=1.0000000000000002)
 expect_identical(out$series[[1]]$lineStyle$color,"#B01133")
 expect_true(out$series[[2]]$label$show)
 expect_identical(out$xAxis[[2]]$max,1.0000000000000002)
 expect_identical(vi_options(),list())
})
