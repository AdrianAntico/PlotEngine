test_that("public creation is minimal and retains data and scientific context", {
  dt<-data.table::data.table(product=c("Cedar","Pine"),revenue=c(12450,10820))
  before<-data.table::copy(dt);x<-vi_create(dt,"product","revenue")
  expect_s3_class(x,"vi_visualization");expect_identical(dt,before)
  o<-vi_plot_option(x);expect_equal(o$series[[1]]$type,"bar")
  expect_true(o$series[[1]]$label$show);expect_equal(o$series[[1]]$label$position,"outside")
  expect_true(is.null(o$title$subtext)||!nzchar(o$title$subtext))
  expect_equal(o$yAxis[[1]]$nameGap,64)
  expect_s3_class(vi_widget(x),"htmlwidget")
  file<-tempfile(fileext=".rds");saveRDS(x,file)
  expect_identical(vi_plot_option(readRDS(file)),o)
})

test_that("explicit aggregation and mixed components use the owner boundary", {
  dt<-data.table::data.table(x=c("A","A","B"),group=c("N","N","S"),value=c(2,3,4))
  x<-vi_create(dt,"x","value",type="line",group="group",mode="aggregate",method="sum",missing="reject")
  expect_equal(x$prepared$data$value,c(5,4))
  expect_error(vi_create(dt,"x","value",method="sum"),class="vi_data_error")
  expect_error(vi_create(dt,"x","value",data_settings=vi_data_settings(),missing=NULL),class="vi_parameter_error")
  wide<-data.table::data.table(x=c("A","B"),revenue=c(100,120),ratio=c(.1,.2))
  mixed<-vi_create(wide,"x",c("revenue","ratio"),type=c("bar","line"),y_axis=c(0L,1L))
  expect_equal(vapply(vi_plot_option(mixed)$series,`[[`,0L,"yAxisIndex"),c(0L,1L))
  composed<-vi_create(wide,"x",components=list(vi_series("revenue","bar"),vi_series("ratio","line",axis=1L)))
  expect_identical(vi_plot_option(mixed),vi_plot_option(composed))
  expect_error(vi_create(wide,"x",components=list(list(y="revenue"))),class="vi_parameter_error")
  expect_error(vi_create(wide,"x",components=list(vi_series("revenue")),type="bar"),class="vi_parameter_error")
})

test_that("common overrides and retained mutations are coherent", {
  dt<-data.table::data.table(x=c("A","B"),value=c(2,3));cfg<-vi_config(title="Shared",font_size=14)
  before<-serialize(cfg,NULL)
  a<-vi_create(dt,"x","value",config=cfg)
  b<-vi_create(dt,"x","value",config=cfg,title=NULL,labels=FALSE)
  expect_equal(vi_plot_option(a)$title$text,"Shared")
  expect_equal(vi_plot_option(b)$title$text,"");expect_false(vi_plot_option(b)$series[[1]]$label$show)
  expect_identical(serialize(cfg,NULL),before)
  changed<-vi_configure(a,title="Local")
  expect_equal(vi_plot_option(changed)$title$text,"Local")
  expect_equal(vi_plot_option(changed)$textStyle$fontSize,14)
  changed$specification$configuration$theme<-"midnight"
  expect_equal(vi_plot_option(changed)$backgroundColor,"#111827")
  changed$specification$configuration$font_size<-16
  o<-vi_plot_option(changed)
  expect_equal(o$xAxis[[1]]$axisLabel$fontSize,16)
  expect_equal(o$tooltip$textStyle$fontSize,16)
  expect_equal(o$title$subtextStyle$fontSize,15)
  changed$specification$configuration$x_axis$rotate<-Inf
  expect_error(vi_plot_option(changed),class="vi_parameter_error")
})

test_that("reusable theme objects inherit unless deliberately overridden", {
  dt<-data.table::data.table(x=c("A","B"),value=c(2,3))
  theme<-vi_theme("midnight",font_size=18,palette=c("#67b7ff","#fbbf24"))
  a<-vi_create(dt,"x","value",config=vi_config(theme=theme))
  expect_equal(vi_plot_option(a)$textStyle$fontSize,18)
  b<-vi_create(dt,"x","value",config=vi_config(theme=theme,font_size=14,background="#101010"))
  o<-vi_plot_option(b);expect_equal(o$textStyle$fontSize,14)
  expect_equal(o$xAxis[[1]]$axisLabel$fontSize,14)
  expect_equal(o$backgroundColor,"#101010")
  child<-vi_config_theme(name="child",extends=theme,option=list(textStyle=list(fontFamily="Arial")))
  c<-vi_create(dt,"x","value",config=vi_config(theme=child))
  expect_equal(vi_plot_option(c)$textStyle$fontFamily,"Arial")
  expect_equal(vi_plot_option(c)$textStyle$fontSize,18)
  defaults<-vi_configure(c,theme=NULL)
  expect_false(is.null(vi_plot_option(defaults)$color))
  expect_identical(theme$options$textStyle$fontSize,18)
})

test_that("native precedence, clear and refusal protect analytical mappings", {
  dt<-data.table::data.table(x=c("A","B"),value=c(2,3))
  native<-list(series=list(list(itemStyle=list(color="#09846f"))))
  cfg<-vi_config(legend=vi_legend("bottom"),series=list(value=vi_series_style(color="#b74d35")),
    native_series=list(itemStyle=list(color="#145b7d")),native=native)
  x<-vi_create(dt,"x","value",metadata=list(source=list(id="literal-owner")),config=cfg)
  o<-vi_plot_option(x)
  expect_equal(o$series[[1]]$itemStyle$color,"#09846f")
  expect_identical(o$legend$top,"auto");expect_equal(o$legend$bottom,12)
  x$specification$configuration$native<-list(customFutureOption=list(enabled=TRUE))
  expect_true(vi_plot_option(x)$customFutureOption$enabled)
  expect_match(jsonlite::toJSON(vi_configuration_report(x),auto_unbox=TRUE),"customFutureOption")
  x$specification$configuration$native<-list(series=list(list(encode=list(y="x"))))
  expect_error(vi_plot_option(x),class="vi_parameter_error")
  x$specification$configuration$native<-list(title=list(show=FALSE))
  expect_error(vi_plot_option(x),class="vi_parameter_error")
})

test_that("zoom and axis spacing distinguish omission, FALSE and zero", {
  dt<-data.table::data.table(x=1:3,value=c(2,3,4))
  old<-vi_plot(vi_prepare_data(dt),"x","value",x_type="value",options=vi_zoom_options())
  inherited<-vi_configure(old)
  expect_true(length(vi_plot_option(inherited)$dataZoom)>0L)
  removed<-vi_configure(inherited,config=vi_config(zoom=FALSE,x_axis=vi_axis(name_gap=0)))
  expect_null(vi_plot_option(removed)$dataZoom)
  expect_equal(vi_plot_option(removed)$xAxis[[1]]$nameGap,0)
  added<-vi_create(dt,"x","value",config=vi_config(zoom=TRUE))
  expect_true(length(vi_plot_option(added)$dataZoom)>0L)
})

test_that("configured charts retain annotations, layouts and legacy styling", {
  dt<-data.table::data.table(x=1:3,value=c(2,3,4))
  x<-vi_create(dt,"x","value",type="line",title="Keep this title")
  noted<-vi_annotation(vi_reference(x,3,labels="Target"),2,3,"Observed")
  o<-vi_plot_option(noted);expect_equal(length(o$series[[1]]$markLine$data),1)
  expect_equal(length(o$series[[1]]$markPoint$data),1)
  styled<-vi_style(x,vi_theme("midnight"))
  expect_equal(vi_plot_option(styled)$backgroundColor,"#111827")
  expect_equal(vi_plot_option(styled)$title$text,"Keep this title")
  expect_identical(styled$prepared$metadata,x$prepared$metadata)
  layout<-vi_layout(list(x,styled),ncol=2L)
  expect_s3_class(layout,"vi_chart_layout")
})


test_that("secondary convenience styling cannot relabel further axes", {
  dt<-data.table::data.table(x=c("A","B"),revenue=c(100,120),conversion=c(.1,.2),mass=c(4,5))
  x<-vi_create(dt,"x",c("revenue","conversion","mass"),type=c("bar","line","line"),
    y_axis=c(0L,1L,2L),config=vi_config(secondary_axis=vi_axis("Conversion ratio")))
  o<-vi_plot_option(x)
  expect_equal(o$yAxis[[2]]$name,"Conversion ratio")
  expect_match(o$yAxis[[3]]$name,"mass")
  expect_false(identical(o$yAxis[[3]]$name,o$yAxis[[2]]$name))
  expect_equal(o$yAxis[[3]]$offset,60)
})


test_that("explicit summary provenance remains visible and protected", {
  dt<-data.table::data.table(x=c("A","A","B"),group=c("N","N","S"),value=c(2,4,8))
  x<-vi_create(dt,"x","value",type="line",group="group",mode="aggregate",method="mean",missing="reject")
  o<-vi_plot_option(x)
  expect_match(o$title$subtext,"Recorded preparation: value = mean(value)",fixed=TRUE)
  expect_match(o$title$subtext,"groups: x, group; missing: reject",fixed=TRUE)
  expect_false(grepl("Source: unspecified",o$title$subtext,fixed=TRUE))
  expect_identical(o$legend$top,"auto")
  expect_equal(o$legend$bottom,50)
  expect_equal(x$prepared$data$value,c(3,8))
  x$specification$configuration$native<-list(title=list(subtext="Source: unspecified; currentness: unknown"))
  expect_error(vi_plot_option(x),class="vi_parameter_error")
})


test_that("ordinary native styling cannot obviously hide required context", {
  dt<-data.table::data.table(x=c("A","B"),value=c(2,3))
  for(title in list(list(subtextStyle=list(color="transparent")),
                    list(subtextStyle=list(color="rgba(1,2,3,0)")),
                    list(subtextStyle=list(color="#12345600")),
                    list(subtextStyle=list(color="rgba(0,0,0,.0)")),
                    list(subtextStyle=list(fontSize=0)),list(top=-10000),
                    list(left="100%"))) {
    expect_error(vi_create(dt,"x","value",metadata=list(source=list(id="literal-owner")),config=vi_config(native=list(title=title))),
      class="vi_parameter_error")
  }
  recovered<-vi_create(dt,"x","value",metadata=list(source=list(id="literal-owner")),config=vi_config(native=list(title=list(subtextStyle=list(color="#304050")))))
  expect_match(vi_plot_option(recovered)$title$subtext,"Source:",fixed=TRUE)
})


test_that("default discovery preserves historical IDs and explicitly appends implemented scientific capabilities", {
  current<-vi_capability_catalog();historical<-vi_capability_catalog("0.2.0")
  expect_identical(current$catalog_version,"0.3.0")
  current_ids<-vapply(current$capabilities,`[[`,"","id");historical_ids<-vapply(historical$capabilities,`[[`,"","id")
  expect_identical(current_ids[seq_along(historical_ids)],historical_ids)
  # New analytical capabilities may be appended; ordinary API arguments are not new plot types.
  expect_setequal(setdiff(current_ids,historical_ids),c("analytical.ternary","analytical.effect_intervals","analytical.event_time","analytical.phase_space","analytical.joint_geometry","analytical.surface_sections","experience.inquiry","experience.network","experience.probability","experience.forecast","experience.mathematical","experience.decision","experience.ranking","experience.measurement","experience.structural","experience.survey","experience.financial","scientific.data_only_option","workflow.editable_archive"))
  expect_identical(current$parameter_management$selected_design,"C_REFINED_WITH_B_TYPED_CORE")
  expect_true(all(vapply(current$parameter_management$public_exports,exists,logical(1),envir=asNamespace("PlotEngine"),inherits=FALSE)))
  expect_identical(attr(vi_capabilities(),"catalog_version"),"0.3.0")
})


test_that("heatmap renderer wording is distinct from recorded upstream summaries", {
  d<-data.table::data.table(x=c("A","A","B"),g=c("N","N","S"),v=c(2,4,8))
  summary<-vi_create(d,"x","v",type="line",group="g",mode="aggregate",method="mean",missing="reject")$prepared
  before<-serialize(summary,NULL)
  h<-vi_configure(vi_heatmap(summary,"x","g","v"))
  caption<-vi_plot_option(h)$title$subtext
  expect_match(caption,"the renderer adds no aggregation",fixed=TRUE)
  expect_match(caption,"Recorded preparation: v = mean(v)",fixed=TRUE)
  expect_identical(before,serialize(summary,NULL))
  expect_identical(h$prepared$metadata,summary$metadata)
  expect_equal(h$prepared$data$v,c(3,8))
})
