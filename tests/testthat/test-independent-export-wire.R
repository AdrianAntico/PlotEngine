test_that("long numeric coordinate packing preserves exact native wire values", {
  pairs<-rep(list(list(1, 0)), 256)
  pairs[[1]]<-list(1, -0);pairs[[2]]<-list(2,1.0000000000000002)
  pairs[[3]]<-list(3,NA_real_);pairs[[4]]<-list(4,.Machine$double.xmin)
  option<-list(series=list(list(type="line",data=pairs)))
  compact<-VisualizationIntelligence:::.vi_compact_coordinate_rows(option)
  expect_true(is.matrix(compact$series[[1]]$data))
  expect_identical(compact$series[[1]]$data[2,2],pairs[[2]][[2]])
  expect_identical(1/compact$series[[1]]$data[1,2],-Inf)
  expect_identical(option$series[[1]]$data,pairs)
  json<-function(x)as.character(do.call(jsonlite::toJSON,c(list(x=x,auto_unbox=TRUE,null="null",na="null"),VisualizationIntelligence:::vi_json_args())))
  expect_identical(json(compact),json(option))
})

test_that("packing leaves dates, named items, callbacks and identity rows alone", {
  native<-list(series=list(list(type="scatter",data=rep(list(list(value=list(1,2),id="a")),256))))
  expect_identical(VisualizationIntelligence:::.vi_compact_coordinate_rows(native),native)
  for(pair in list(list(as.Date("2026-01-01"),1),list(1,2,"key"),list(1,htmlwidgets::JS("function(){return 1}")))) {
    option<-list(series=list(list(type="line",data=rep(list(pair),256))))
    expect_identical(VisualizationIntelligence:::.vi_compact_coordinate_rows(option),option)
  }
})


test_that("columnar grouped row construction retains the public row objects exactly", {
  y<-c(-0,1.0000000000000002,NA_real_,.Machine$double.xmin)
  for(x in list(1:4,c(1,2,NA_real_,4),as.Date("2026-01-01")+0:3,as.POSIXct("2026-01-01",tz="America/New_York")+0:3)) {
    names(x)<-letters[1:4]
    expected<-lapply(seq_along(x),function(i)list(x[[i]],y[[i]]))
    expect_identical(VisualizationIntelligence:::.vi_coordinate_rows(x,y),expected)
  }
  expect_identical(VisualizationIntelligence:::.vi_coordinate_rows(integer(),numeric()),list())
})
