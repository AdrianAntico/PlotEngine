# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("native interval lines include supplied bounds without curvature", {
 d<-data.frame(label=c("reversed","bound only","outside"), estimate=c(1,NA,-4),lo=c(3,-20,5),hi=c(-2,20,9))
 before<-d;o<-data_only_option(d,label="label",estimate="estimate",lower="lo",upper="hi",reference=-30)
 expect_identical(d,before);expect_equal(o$xAxis[[1]]$min,-30);expect_equal(o$xAxis[[1]]$max,20)
 expect_identical(o$series[[1]]$lineStyle$curveness,0);expect_length(o$series[[1]]$data,3)
 expect_identical(o$series[[1]]$data[[1]]$coords,list(list(3,"reversed"),list(-2,"reversed")))
 expect_length(o$series[[2]]$data,2)
})
test_that("editable and supplied-frame discovery reports existing public lifecycle", {
 a<-vi_discover("save chart as editable file and reopen",limit=1,compact=TRUE)
 expect_identical(a[[1]]$id,"workflow.editable_archive");expect_true("vi_save"%in%unlist(a[[1]]$public_api$r))
 b<-vi_discover("evolution visualization",limit=1,compact=TRUE)
 expect_identical(b[[1]]$id,"compose.timeline");expect_match(b[[1]]$workflow$r,"vi_evolution")
})

test_that("the discoverable editable route reopens and accepts named edits", {
 path<-tempfile(fileext=".rds");on.exit(unlink(path))
 chart<-.pe_family_engines$Lines(data.frame(x=1:3,y=c(-0,1.2345678901234567,2)),"x","y")
 vi_save(chart,path,format="rds");restored<-vi_open(path)
 expect_identical(restored,chart);edited<-vi_customize(restored,title="Restored")
 expect_identical(vi_plot_option(edited)$title$text,"Restored")
 expect_identical(restored,chart)
})
