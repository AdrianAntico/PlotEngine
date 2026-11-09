test_that("ordinary configuration is reusable with explicit replacement", {
  original<-vi_config(title="Shared",x_axis=vi_axis(label="Week",grid=FALSE),
    series=list(actual=vi_series_style(color="#1763b1",labels=vi_labels(show=TRUE))))
  before<-serialize(original,NULL)
  changed<-vi_config_update(original,title=NULL,font_size=14)
  expect_null(changed$title);expect_equal(changed$font_size,14)
  expect_identical(before,serialize(original,NULL))
  expect_identical(changed$x_axis,original$x_axis)
  expect_identical(vi_config_update(original),original)
  expect_error(vi_config_update(original,font_szie=14),"Available:.*font_size",class="vi_parameter_error")
  expect_error(vi_config_update(original,title="a",title="b"),"distinct known",class="vi_parameter_error")
})

test_that("saved nested mutations cannot evade parameter validation", {
  cfg<-vi_config(series=list(actual=vi_series_style(labels=vi_labels(color="#1763b1"))))
  cases<-list(
    function(x){x$x_axis$rotate<-Inf;x},
    function(x){x$legend$position<-"typo";x},
    function(x){x$tooltip$digits<- -1;x},
    function(x){x$labels$show<-NA;x},
    function(x){x$series$actual$width<- -1;x},
    function(x){x$series$actual$labels$size<-100;x},
    function(x){x$y_axis$unknown<-1;x},
    function(x){x$theme<-c("report","paper");x},
    function(x){x$title<-c(TRUE,FALSE);x},
    function(x){x$native<-list(1);x})
  for(change in cases)expect_error(vi_config_update(change(cfg)),class="vi_parameter_error")
})

test_that("misnamed rendered style targets refuse with available names", {
  cfg<-vi_config(series=list(actaul=vi_series_style(color="#1763b1")))
  expect_error(PlotEngine:::.vi_config_targets(cfg,c("actual","planned")),
    "unknown target actaul.*Available rendered targets: actual, planned",class="vi_parameter_error")
  good<-vi_config(series=list(actual=vi_series_style(color="#1763b1")))
  expect_identical(PlotEngine:::.vi_config_targets(good,c("actual","planned")),good)
})

test_that("configuration has explicit independent axes and bounded display controls", {
  cfg<-vi_config(x_axis=vi_axis(grid=FALSE),y_axis=vi_axis(grid=TRUE),
    secondary_axis=vi_axis(label="Conversion",min=0,max=1),
    tooltip=vi_tooltip(digits=3),labels=vi_labels(show=TRUE,position="top"))
  expect_false(cfg$x_axis$grid);expect_true(cfg$y_axis$grid)
  expect_equal(cfg$secondary_axis$max,1)
  expect_error(vi_axis(min=1,max=1),"minimum must be smaller",class="vi_parameter_error")
  expect_error(vi_tooltip(digits=1.5),"integer",class="vi_parameter_error")
  expect_error(vi_config(palette=character()),"explicit display colors",class="vi_parameter_error")
  expect_error(vi_config(font_size=-2),"font_size",class="vi_parameter_error")
})


test_that("display settings reject containers that change serialized shape", {
  for(bad in list(base::matrix(14,1,1),structure(14,class="scientific_quantity"))) {
    expect_error(vi_config(font_size=bad),class="vi_parameter_error")
    cfg<-vi_config();cfg$font_size<-bad
    expect_error(vi_config_update(cfg),class="vi_parameter_error")
  }
  for(bad in list(c(named="#1763b1"),base::matrix("#1763b1",1,1),I("#1763b1"))) {
    expect_error(vi_config(palette=bad),class="vi_parameter_error")
    cfg<-vi_config();cfg$palette<-bad
    expect_error(vi_config_update(cfg),class="vi_parameter_error")
  }
  expect_error(vi_config(native=data.frame(animation=FALSE)),class="vi_parameter_error")
  expect_error(vi_config(native_series=data.frame(opacity=.5)),class="vi_parameter_error")
  expect_error(vi_axis(label=base::matrix("Week",1,1)),class="vi_parameter_error")
  expect_error(vi_tooltip(show=base::matrix(TRUE,1,1)),class="vi_parameter_error")
})


test_that("presentation resolution cannot silently replace analytical mappings", {
  data<-vi_prepare_data(data.table::data.table(x=c("A","B"),value=c(2,3)),
    metadata=list(source=list(id="literal-admission-witness")))
  before<-vi_plot_option(vi_plot(data,"x","value",type="bar"))
  guard<-PlotEngine:::.vi_config_mapping_check
  styled<-before;styled$series[[1]]$itemStyle<-list(color="#1763b1")
  styled$xAxis[[1]]$axisLabel<-list(rotate=30)
  styled$title$text<-"Custom title"
  expect_identical(guard(before,styled),styled)
  for(change in list(
    function(x){x$dataset<-list(source=list(list(x="A",value=999)));x},
    function(x){x$series[[1]]$encode$y<-"x";x},
    function(x){x$series[[1]]$coordinateSystem<-"polar";x},
    function(x){x$xAxis[[1]]$type<-"time";x}))
    expect_error(guard(before,change(before)),class="vi_parameter_error")
  extra<-before;extra$yAxis[[2]]<-list(type="value")
  expect_identical(guard(before,extra)$series,before$series)
  hidden<-before;hidden$title$subtext<-NULL
  expect_error(guard(before,hidden),"source context",class="vi_parameter_error")
  hidden<-before;hidden$title$show<-FALSE
  expect_error(guard(before,hidden),"source context",class="vi_parameter_error")
  subtitle<-before;subtitle$title$subtext<-paste("Local planning note",before$title$subtext,sep="\n")
  expect_identical(guard(before,subtitle),subtitle)
})
