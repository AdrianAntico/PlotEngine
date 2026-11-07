testthat::test_that("mixed components retain supplied axes, stacks and source meaning", {
 d<-data.table::data.table(period=c("B","A","C"),a=c(3,-2,NA_real_),b=c(4,1,2),rate=c(.1,.2,.3))
 m<-list(units=list(list(ref=vi_ref("a"),unit="USD"),list(ref=vi_ref("b"),unit="USD"),list(ref=vi_ref("rate"),unit="ratio")),source=list(id="literal-owner"),currentness="stale")
 p<-vi_prepare_data(d,m);before<-serialize(p,NULL)
 components<-list(vi_series("a","bar",stack="money"),vi_series("b","bar",stack="money"),vi_series("rate","area",axis=1L,name="Rate"))
 z<-vi_compose(p,"period",components);o<-vi_plot_option(z)
 testthat::expect_identical(vapply(o$series,`[[`,"","type"),c("bar","bar","line"))
 testthat::expect_identical(o$series[[3]]$yAxisIndex,1L)
 testthat::expect_identical(o$series[[1]]$stackStrategy,"samesign")
 testthat::expect_identical(o$series[[3]]$areaStyle$opacity,.7)
 testthat::expect_identical(z$prepared$metadata,m);testthat::expect_identical(serialize(p,NULL),before)
 testthat::expect_identical(vi_compose(p,"period",list(vi_series("a","bar",stack="bad"),vi_series("rate","bar",stack="bad")))$prepared$metadata,m) # Explicit stacking intent is upstream-owned.
 z$specification$composition$series[[1]]$axis<-1L
 testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
})
testthat::test_that("interval components reuse supplied endpoints without inventing containment", {
 d<-data.frame(x=1:4,estimate=c(3,4,5,6),actual=c(2,3,4,5),lower=c(-2,NA,0,2),upper=c(1,NA,2,3))
 m<-list(units=lapply(c("estimate","actual","lower","upper"),function(n)list(ref=vi_ref(n),unit="USD")),uncertainty=list(list(id="pi",target=vi_ref("estimate"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="prediction",level=.8)))
 p<-vi_prepare_data(d,m)
 z<-vi_compose(p,"x",list(vi_series("estimate"),vi_series("actual","scatter")),intervals=list(vi_interval("estimate","pi",TRUE)),x_type="value")
 o<-vi_plot_option(z)
 testthat::expect_identical(vapply(o$series,`[[`,"","type"),c("line","scatter","custom","custom"))
 testthat::expect_identical(o$series[[4]]$data[[1]],list(1L,-2,1,3))
 testthat::expect_true(is.na(o$series[[4]]$data[[2]][[2]]))
 testthat::expect_match(o$title$subtext,"prediction",fixed=TRUE)
 testthat::expect_error(vi_compose(p,"x",list(vi_series("estimate")),x_type="value"),class="vi_chart_error")
 z$specification$composition$intervals[[1]]$interval<-"absent"
 testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
})
testthat::test_that("literal references and annotations preserve targets and per-reference style", {
 p<-vi_prepare_data(data.frame(x=c("A","B"),y=c(1,3)))
 z<-vi_plot(p,"x","y")
 z<-vi_reference(z,2,labels="Target",options=list(lineStyle=list(color="#ff0000")))
 z<-vi_reference(z,3,labels="Ceiling",options=list(lineStyle=list(color="#0000ff")))
 z<-vi_annotation(z,"B",3,"Observed peak")
 o<-vi_plot_option(z)
 testthat::expect_identical(o$series[[1]]$markLine$data[[1]]$yAxis,2)
 testthat::expect_identical(o$series[[1]]$markLine$data[[2]]$lineStyle$color,"#0000ff")
 testthat::expect_identical(o$series[[1]]$markPoint$data[[1]]$coord,list("B",3))
 testthat::expect_error(vi_annotation(z,"absent",3,"Invisible"),class="vi_chart_error")
 testthat::expect_error(vi_style(z,options=list(dataset=list())),class="vi_chart_error")
})
testthat::test_that("themes are reusable presentation with immutable data and visible provenance", {
 p<-vi_prepare_data(data.frame(x=c("A","B"),y=c(1,2)),list(source=list(id="owner"),currentness="unknown"))
 z<-vi_plot(p,"x","y");before<-serialize(z$prepared,NULL)
 theme<-vi_theme("midnight",font_size=15,axis=list(axisLabel=list(rotate=30)),legend=list(bottom=0),label=list(show=TRUE))
 o<-vi_plot_option(vi_style(z,theme))
 testthat::expect_identical(o$backgroundColor,"#111827")
 testthat::expect_identical(o$xAxis[[1]]$axisLabel$rotate,30)
 testthat::expect_identical(o$textStyle$fontSize,15)
 testthat::expect_match(o$title$subtext,"Source: owner; currentness: unknown",fixed=TRUE)
 testthat::expect_identical(serialize(z$prepared,NULL),before)
 theme$options$title$text<-"erase meaning"
 testthat::expect_error(vi_style(z,theme),class="vi_chart_error")
 testthat::expect_error(vi_theme(axis=list(data=c("false"))),class="vi_chart_error")
})
testthat::test_that("network and Sankey keep stable IDs and original link values", {
 p<-vi_prepare_network(data.frame(id=c("a","b","c"),label=c("Repeated","Repeated","Exit")),data.frame(source=c("a","b"),target=c("b","c"),flow=c(7.25,7.25)),metadata=list(source=list(id="network-owner")))
 z<-vi_sankey(p,weight="flow",label="label");o<-vi_plot_option(z)
 testthat::expect_identical(vapply(o$series[[1]]$data,`[[`,"","id"),c("a","b","c"))
 testthat::expect_identical(o$series[[1]]$links[[1]],list(source="a",target="b",value=7.25))
 testthat::expect_identical(z$prepared$tables$links,p$tables$links)
 testthat::expect_identical(vi_plot_option(vi_network(p,layout="circular"))$series[[1]]$layout,"circular")
 p$tables$links$target[2]<-"a"
 testthat::expect_error(vi_sankey(p,weight="flow"),class="vi_chart_error")
 testthat::expect_s3_class(vi_network(p),"vi_visualization")
 z$prepared$tables$links$flow[1]<- -1
 testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
})
testthat::test_that("hierarchy partitions never silently expand supplied parents", {
 p<-vi_prepare_hierarchy(data.frame(id=c("root","a","b"),parent=c(NA,"root","root"),value=c(10,4,6)),roots="root",additive=TRUE)
 for(build in list(vi_treemap,vi_sunburst)) {
  z<-build(p);o<-vi_plot_option(z)
  testthat::expect_identical(o$series[[1]]$data[[1]]$value,10)
  testthat::expect_identical(vapply(o$series[[1]]$data[[1]]$children,`[[`,"","id"),c("a","b"))
  z$prepared$data$value[1]<-9
  testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
 }
 p$metadata$hierarchy$additive<-FALSE
 testthat::expect_error(vi_treemap(p),class="vi_chart_error")
})
testthat::test_that("OHLC tuple roles, order and supplied currency survive", {
 p<-vi_prepare_data(data.frame(day=as.Date(c("2026-01-02","2026-01-05")),open=c(10,12),close=c(12,11),low=c(9,10),high=c(13,14)),list(units=lapply(c("open","close","low","high"),function(n)list(ref=vi_ref(n),unit="USD"))))
 z<-vi_candlestick(p,"day");o<-vi_plot_option(z)
 testthat::expect_identical(o$series[[1]]$data[[1]],list(0L,10,12,9,13))
 testthat::expect_identical(as.character(o$xAxis[[1]]$data),c("2026-01-02","2026-01-05"))
 testthat::expect_match(o$yAxis[[1]]$name,"USD",fixed=TRUE)
 z$prepared$data$high[1]<-11
 testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
})
testthat::test_that("categorical heatmap preserves explicit order, missing gaps and scale domain", {
 d<-data.frame(x=factor(c("B","A","B"),levels=c("B","A")),y=c("north","north","south"),v=c(-2,NA,3))
 z<-vi_heatmap(vi_prepare_data(d),"x","y","v",colors=c("#0000ff","#ffffff","#ff0000"));o<-vi_plot_option(z)
 testthat::expect_identical(as.character(o$xAxis[[1]]$data),c("B","A"))
 testthat::expect_identical(o$series[[1]]$data[[1]],list(0L,0L,-2))
 testthat::expect_true(is.na(o$series[[1]]$data[[2]][[3]]))
 testthat::expect_identical(c(o$visualMap$min,o$visualMap$max),c(-2,3))
 testthat::expect_identical(o$visualMap$orient,"horizontal")
 testthat::expect_identical(o$visualMap$text,c("3","-2"))
 testthat::expect_identical(o$grid$bottom,140)
 kept<-PlotOption(Update(Heatmap(d,x="x",y="y",value="v"),GridParams=GridParams(bottom=18,right=20)))
 testthat::expect_identical(kept$grid$bottom,18)
 testthat::expect_identical(kept$grid$right,20)
 testthat::expect_error(vi_heatmap(vi_prepare_data(rbind(d,d[1,])),"x","y","v"),class="vi_chart_error")
 testthat::expect_identical(vi_plot_option(vi_heatmap(vi_prepare_data(d),"x","y","v",domain=c(0,3)))$visualMap$min,0) # Explicit display limits may clip.
})
testthat::test_that("funnel order and explicit signed gauge domain do not imply rates", {
 p<-vi_prepare_data(data.frame(stage=c("Start","Return","Complete"),value=c(10,12,4)))
 o<-vi_plot_option(vi_funnel(p,"stage","value"))
 testthat::expect_identical(o$series[[1]]$sort,"none")
 testthat::expect_identical(vapply(o$series[[1]]$data,`[[`,"","name"),c("Start","Return","Complete"))
 z<-vi_gauge(vi_prepare_data(data.frame(temperature=-10)),"temperature",min=-40,max=60)
 testthat::expect_identical(vi_plot_option(z)$series[[1]]$data[[1]]$value,-10)
 z$prepared$data$temperature[1]<-61
 testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
})
testthat::test_that("declared long groups split into real series without gap filling or cross-group joins", {
 d<-data.frame(x=factor(c("A","C","A","B"),levels=c("A","B","C")),series=c("one","one","two","two"),value=c(1,3,4,NA_real_))
 m<-list(roles=list(group=vi_ref("series")),units=list(list(ref=vi_ref("value"),unit="USD")),source=list(id="long-owner"))
 p<-vi_prepare_data(d,m);before<-serialize(p,NULL)
 testthat::expect_error(vi_plot(p,"x","value"),class="vi_chart_error")
 z<-vi_grouped(p,"x","value");o<-vi_plot_option(z)
 testthat::expect_identical(vapply(o$series,`[[`,"","name"),c("one","two"))
 testthat::expect_identical(o$series[[1]]$data,list(list(0L,1),list(1L,NA_real_),list(2L,3)))
 testthat::expect_identical(o$series[[2]]$data,list(list(0L,4),list(1L,NA_real_),list(2L,NA_real_)))
 testthat::expect_identical(serialize(p,NULL),before)
 z<-vi_reference(z,2,series="one",labels="Supplied target")
 testthat::expect_identical(vi_plot_option(z)$series[[1]]$markLine$data[[1]]$yAxis,2)
 testthat::expect_error(vi_reference(z,2),class="vi_chart_error")
 z$prepared$data$series[1]<-"two"
 testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
})
testthat::test_that("grouped numeric scatter retains repeated x values without invented aggregation", {
 p<-vi_prepare_data(data.frame(x=c(1,1,2),y=c(2,3,4),g=c("a","a","b")),list(roles=list(group=vi_ref("g"))))
 z<-vi_grouped(p,"x","y",type="scatter",x_type="value")
 testthat::expect_identical(vi_plot_option(z)$series[[1]]$data,list(list(1,2),list(1,3)))
 testthat::expect_error(vi_grouped(p,"x","y",type="line",x_type="value"),class="vi_chart_error")
})


testthat::test_that("retained components cannot override admitted structural roles", {
 p<-vi_prepare_data(data.frame(x=c("a","b"),y=c(1,2)))
 for(field in c("coordinateSystem","xAxisId","yAxisId","datasetId","dimensions","seriesLayoutBy")) {
  patch<-setNames(list("foreign"),field)
  testthat::expect_error(vi_series("y",options=patch),class="vi_chart_error")
  z<-vi_compose(p,"x",list(vi_series("y")))
  z$specification$composition$series[[1]]$options<-patch
  testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
  testthat::expect_error(vi_grouped(vi_prepare_data(data.frame(x=c("a","b"),y=c(1,2),g=c("a","a"))),"x","y",group="g",series_options=patch),class="vi_chart_error")
  testthat::expect_error(vi_funnel(p,"x","y",series_options=patch),class="vi_chart_error")
 }
})

testthat::test_that("numeric and typed-time stacks refuse differing ordered domains", {
 m<-list(units=list(list(ref=vi_ref("y"),unit="count")))
 for(xs in list(c(1,2,2,3),as.Date("2026-01-01")+c(0,1,1,2))) {
  p<-vi_prepare_data(data.frame(x=xs,y=c(1,2,3,4),g=c("a","a","b","b")),m)
  xt<-if(inherits(xs,"Date"))"time" else "value"
  testthat::expect_error(vi_grouped(p,"x","y",group="g",type="area",stack=TRUE,x_type=xt),class="vi_chart_error")
  testthat::expect_s3_class(vi_grouped(p,"x","y",group="g",type="area",stack=FALSE,x_type=xt),"vi_visualization")
  p$data$x[3:4]<-p$data$x[1:2]
  z<-vi_grouped(p,"x","y",group="g",type="area",stack=TRUE,x_type=xt)
  testthat::expect_identical(vi_plot_option(z)$series[[2]]$stack,"supplied-groups")
  z$prepared$data$x[4]<-z$prepared$data$x[4]+1
  testthat::expect_error(vi_plot_option(z),class="vi_chart_error")
 }
})

testthat::test_that("grouped typed times retain their classes at the renderer boundary", {
 for(xs in list(as.Date("2026-01-01")+c(0,1,0,1),as.POSIXct("2026-01-01 00:00:00",tz="UTC")+c(0,.123456,0,.123456))) {
  p<-vi_prepare_data(data.frame(x=xs,y=c(1,2,3,4),g=c("a","a","b","b")))
  z<-vi_grouped(p,"x","y",group="g",x_type="time")
  o<-vi_plot_option(z)
  testthat::expect_identical(o$series[[1]]$data[[2]][[1]],xs[[2]])
  testthat::expect_identical(z$prepared$data$x,xs)
  testthat::expect_s3_class(vi_widget(z),"htmlwidget")
 }
})


testthat::test_that("hierarchy presentation distinguishes branches and preserves explicit native levels", {
 p<-vi_prepare_hierarchy(data.frame(id=c("root","a","b"),parent=c(NA,"root","root"),value=c(10,4,6)),roots="root",additive=TRUE)
 z<-vi_treemap(p,theme=vi_theme(palette=c("red","blue")))
 testthat::expect_identical(vi_plot_option(z)$series[[1]]$levels[[3]]$color,c("red","blue"))
 levels<-list(list(color=c("gold","navy")))
 z<-vi_treemap(p,series_options=list(levels=levels))
 testthat::expect_identical(vi_plot_option(z)$series[[1]]$levels,levels)
})


testthat::test_that("current catalog discovers real implementations and retains historical versions", {
 c<-vi_capability_catalog("0.2.0");testthat::expect_identical(c$catalog_version,"0.2.0")
 testthat::expect_identical(vi_capability_catalog("0.1.1")$catalog_version,"0.1.1")
 for(id in c("echarts.sankey","echarts.sunburst","echarts.treemap","echarts.graph","echarts.candlestick","echarts.funnel","echarts.gauge","echarts.heatmap","compose.grouped","compose.mixed_axes","config.theme")) {
  r<-Filter(function(z)identical(z$id,id),c$capabilities)[[1]]
  testthat::expect_identical(r$implementation$status,"IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED")
  testthat::expect_true(all(vapply(r$api$candidate_exports,exists,logical(1),envir=asNamespace("PlotEngine"),inherits=FALSE)))
 }
 testthat::expect_identical(c$gallery_crosswalk,vi_capability_catalog("0.1.1")$gallery_crosswalk)
 testthat::expect_identical(c$autoplots_crosswalk,vi_capability_catalog("0.1.1")$autoplots_crosswalk)
})


testthat::test_that("filled hierarchy labels do not cover cells and dark gauge labels use theme colors", {
 p<-vi_prepare_hierarchy(data.frame(id=c("root","a","b"),parent=c(NA,"root","root"),value=c(10,4,6)),roots="root",additive=TRUE)
 q<-vi_plot_option(vi_treemap(p))$series[[1]]
 # Native Treemap labels occupy tile-sized boxes: an opaque background hides
 # the palette. Outlined glyphs preserve readability and visible partition fills.
 testthat::expect_null(q$label$backgroundColor)
 testthat::expect_identical(q$label$textBorderColor,"#ffffff")
 testthat::expect_identical(q$label$textBorderWidth,3)
 g<-vi_gauge(vi_prepare_data(data.frame(y=-10)),"y",-40,60,theme=vi_theme("midnight"))
 q<-vi_plot_option(g)$series[[1]]
 testthat::expect_identical(q$detail$color,"#e5e7eb")
 testthat::expect_identical(q$title$color,"#e5e7eb")
 testthat::expect_identical(q$axisLabel$color,"#e5e7eb")
 q<-vi_plot_option(vi_gauge(g$prepared,"y",-40,60,theme=vi_theme("midnight"),series_options=list(detail=list(color="red"))))$series[[1]]
 testthat::expect_identical(q$detail$color,"red")
})


testthat::test_that("retained layouts delegate placement to the owned board without losing context", {
 p<-vi_prepare_data(data.frame(x=c("a","b"),y=c(1,2)),list(source=list(id="board-owner")))
 z<-vi_plot(p,"x","y");x<-vi_layout(list(z,z),ncol=2,height=360);before<-serialize(x,NULL)
 html<-as.character(vi_layout_widget(x))
 testthat::expect_match(html,"data-vi-board=\"0.2.0\"",fixed=TRUE)
 testthat::expect_match(html,"vi-layout-context",fixed=TRUE)
 testthat::expect_match(html,"Panel 2: Source: board-owner",fixed=TRUE)
 testthat::expect_identical(serialize(x,NULL),before)
 x$plots[[2]]$prepared$data$y[1]<-Inf
 testthat::expect_error(vi_layout_widget(x),"NONFINITE_VALUE")
})
