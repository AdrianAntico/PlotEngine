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
  expect_identical(make(dt,"period",c("revenue","rate"),metadata=meta)$prepared$metadata,meta)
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
  expect_identical(make(repeated,"category","value")$prepared$data$value,c(2,3)) # Retain supplied observations; no implicit aggregation.
  settings<-vi_data_settings(mode="aggregate",by="category",statistics=list(value=list(column="value",method="sum")),missing="reject")
  fixed<-make(repeated,"category","value",data_settings=settings)
  expect_equal(fixed$prepared$data$value,5)
})


test_that("whole axis containers and complete domains validate before extraction", {
  dt<-data.table::data.table(x=c("A","B"),a=c(1,2),b=c(3,4))
  meta<-list(units=lapply(c("a","b"),function(n)list(ref=vi_ref(n),unit="count")))
  make<-VisualizationIntelligence:::.vi_create_chart
  for(bad in list(matrix(c(0L,1L),1,2),structure(c(0L,1L),class="index_class"),c(a=0L,b=1L)))
    expect_error(make(dt,"x",c("a","b"),y_axis=bad,metadata=meta),class="vi_parameter_error")
  for(bad in list(c(0,1.5),c(0,Inf),c(0,-1),c(0,2)))
    expect_error(make(dt,"x",c("a","b"),y_axis=bad,metadata=meta))
})

test_that("supplied interval metadata is preserved and cannot be silently omitted", {
  dt<-data.table::data.table(x=c(1,2,3),estimate=c(3,4,5),lower=c(-2,0,1),upper=c(1,2,3))
  meta<-list(units=lapply(c("estimate","lower","upper"),function(n)list(ref=vi_ref(n),unit="USD")),
    uncertainty=list(list(id="prediction",target=vi_ref("estimate"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="prediction",level=.8)),
    source=list(id="supplied-model-witness"),currentness="stale")
  prepared<-vi_prepare_data(dt,meta);before<-serialize(prepared,NULL)
  make<-VisualizationIntelligence:::.vi_create_chart
  chart<-make(prepared,"x","estimate",type="line",intervals=list(vi_interval("estimate","prediction",connect=TRUE)))
  expect_identical(chart$prepared$metadata,prepared$metadata)
  expect_identical(chart$prepared$data,prepared$data)
  expect_gte(length(vi_plot_option(chart)$series),2)
  expect_match(vi_plot_option(chart)$title$subtext,"prediction")
  expect_identical(vi_plot_option(chart),vi_plot_option(chart))
  expect_identical(serialize(prepared,NULL),before)
  expect_error(make(prepared,"x","estimate",type="line"),"UNSUPPORTED_UNCERTAINTY")
  expect_error(make(prepared,"x","estimate",type="line",intervals=list(vi_interval("estimate","absent"))))
  expect_error(make(prepared,"x","lower",type="line",intervals=list(vi_interval("estimate","prediction"))),"INTERVAL_TARGET")
})

test_that("components and aggregation output names retain explicit semantics", {
  make<-VisualizationIntelligence:::.vi_create_chart
  dt<-data.table::data.table(category=c("A","A","B"),region=c("N","N","S"),amount=c(2,3,4))
  ds<-vi_data_settings(mode="aggregate",by="category",statistics=list(total=list(column="amount",method="sum")),missing="reject")
  chart<-make(dt,"category","total",data_settings=ds,
    metadata=list(units=list(list(ref=vi_ref("amount"),unit="USD"))))
  expect_equal(chart$prepared$data$total,c(5,4))
  expect_identical(chart$prepared$metadata$units[[1]]$ref,vi_ref("total"))
  extra<-vi_data_settings(mode="aggregate",by=c("category","region"),statistics=list(total=list(column="amount",method="sum")),missing="reject")
  expect_error(make(dt,"category","total",data_settings=extra),class="vi_data_error")
  mutated<-vi_series("amount","line");mutated$axis<-1.5
  expect_error(make(dt,"category",components=list(mutated)))
  mutated<-vi_series("amount","line");mutated$options$encode<-list(y="region")
  expect_error(make(dt,"category",components=list(mutated)),"SERIES_MAPPING")
  grouped<-vi_prepare_data(dt,list(roles=list(group=vi_ref("region"))))
  expect_error(make(grouped,"category","amount",type="line"),class="vi_data_error")
  grouped$data$other<-rep("all",3)
  expect_error(make(grouped,"category","amount",type="line",group="other"),class="vi_data_error")
})
