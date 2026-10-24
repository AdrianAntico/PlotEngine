test_that("data-to-chart core consumes the agreed owner preparation boundary", {
  dt<-data.table::data.table(week=as.Date("2026-08-03")+c(0,0,7,7),region=c("North","North","North","North"),orders=c(32,28,34,31))
  before<-data.table::copy(dt)
  ds<-vi_data_settings(mode="aggregate",by=c("week","region"),
    statistics=list(orders=list(column="orders",method="sum")),missing="reject")
  chart<-VisualizationIntelligence:::.vi_create_chart(dt,"week","orders",type="line",group="region",data_settings=ds,
    metadata=list(source=list(id="literal-planning-example"),units=list(list(ref=vi_ref("orders"),unit="count"))))
  expect_identical(dt,before)
  expect_equal(chart$prepared$data$orders,c(60,65))
  expect_s3_class(chart$prepared$data$week,"Date")
  expect_equal(vi_plot_option(chart)$xAxis[[1]]$type,"time")
  expect_identical(chart$prepared$metadata$roles$group,vi_ref("region"))
})

test_that("simple and mixed charts retain mapping and unit admission", {
  dt<-data.table::data.table(period=c("Q1","Q2"),revenue=c(100000,115000),rate=c(.18,.22))
  meta<-list(units=list(list(ref=vi_ref("revenue"),unit="USD"),list(ref=vi_ref("rate"),unit="ratio")))
  make<-VisualizationIntelligence:::.vi_create_chart
  simple<-make(dt,"period","revenue")
  expect_equal(vi_plot_option(simple)$series[[1]]$type,"bar")
  mixed<-make(dt,"period",c("revenue","rate"),type=c("bar","line"),y_axis=c(0L,1L),metadata=meta)
  o<-vi_plot_option(mixed)
  expect_equal(length(o$yAxis),2)
  expect_equal(vapply(o$series,`[[`,0L,"yAxisIndex"),c(0L,1L))
  expect_error(make(dt,"period",c("revenue","rate"),metadata=meta),"UNKNOWN_OR_UNLIKE_UNITS")
  components<-list(vi_series("revenue","bar"),vi_series("rate","line",axis=1L))
  explicit<-make(dt,"period",components=components,metadata=meta)
  expect_identical(vi_plot_option(explicit),o)
  expect_error(make(dt,"period","revenue",components=components),"conflicts",class="vi_parameter_error")
})

test_that("retain does not silently aggregate duplicate x or discard metadata", {
  dt<-data.table::data.table(x=c(1,1,2),y=c(2,3,4))
  make<-VisualizationIntelligence:::.vi_create_chart
  scatter<-make(dt,"x","y",type="scatter")
  expect_identical(scatter$prepared$data$y,dt$y)
  meta<-list(source=list(id="literal-witness"),custom_scientific_note="Retain this witness")
  prepared<-vi_prepare_data(dt,meta)
  retained<-make(prepared,"x","y",type="scatter")
  expect_identical(retained$prepared$metadata,prepared$metadata)
  expect_error(make(prepared,"x","y",type="scatter",metadata=list(source=list(id="replacement"))),"metadata")
  repeated<-data.table::data.table(category=c("A","A"),value=c(2,3))
  expect_error(make(repeated,"category","value"),"CATEGORY_IDENTITY")
  settings<-vi_data_settings(mode="aggregate",by="category",statistics=list(value=list(column="value",method="sum")),missing="reject")
  fixed<-make(repeated,"category","value",data_settings=settings)
  expect_equal(fixed$prepared$data$value,5)
})
