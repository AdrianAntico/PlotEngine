test_that("ordinary plotting trusts prepared values and needs no analytical envelope", {
  d<-data.table::data.table(x=c(3,1,2),a=c(2,4,6),b=c(3,5,7),unused=c(11,12,13))
  original<-data.table::copy(d)
  for(f in list(vi_bar,vi_line,vi_area,vi_scatter)) {
    z<-f(d,"x",c("a","b"));w<-vi_widget(z)
    expect_identical(w$x$option$dataset$source$x,d$x)
    expect_identical(w$x$option$dataset$source$a,d$a)
    expect_identical(names(w$x$option$dataset$source),c("x","a","b"))
  }
  expect_identical(d,original)
  z<-vi_line(d,"x","a");data.table::set(d,1L,"a",99)
  expect_identical(z$prepared$data$a,c(2,4,6))
  w<-vi_widget(z);data.table::set(z$prepared$data,1L,"a",88)
  expect_identical(w$x$option$dataset$source$a,c(2,4,6))
})

test_that("hybrid composition and native presentation remain explicit", {
  d<-data.table::data.table(x=1:3,a=c(2,4,6),b=c(.1,.2,.3))
  z<-vi_create(d,"x",c("a","b"),type=c("bar","line"),y_axis=c(0L,1L))
  o<-vi_plot_option(z)
  expect_identical(vapply(o$series,`[[`,"","type"),c("bar","line"))
  expect_equal(o$series[[2]]$yAxisIndex,1L)
  z<-vi_area(d,"x","a",smooth=TRUE,opacity=.4,line_width=3,x_label="Time",y_label="Amount",legend="bottom",font_size=15,native=list(title=list(text="Native title")))
  o<-vi_plot_option(z)
  expect_true(o$series[[1]]$smooth)
  expect_identical(o$series[[1]]$areaStyle$opacity,.4)
  first<-function(z)if(is.null(names(z)))z[[1L]] else z
  expect_identical(first(o$title)$text,"Native title")
  expect_identical(first(o$xAxis)$name,"Time")
  expect_identical(first(o$yAxis)$name,"Amount")
  expect_error(vi_area(d,"x","a",opacity=2),class="vi_parameter_error")
  expect_error(vi_line(d,"missing","a"),class="vi_data_error")
})

test_that("column transport preserves array boundaries, native types and legacy callbacks", {
  d<-data.table::data.table(x=1:2,a=c(1+2^-52,.3+2^-54))
  expect_identical(vi_widget(vi_line(d[1],"x","a"))$x$option$dataset$source$a,list(d$a[[1]]))
  expect_identical(vi_widget(vi_line(d[0],"x","a"))$x$option$dataset$source$a,list())
  cb<-htmlwidgets::JS("function(p){return p.value.a;}")
  z<-vi_line(d,"x","a",native=list(tooltip=list(formatter=cb)))
  w<-vi_widget(z)
  expect_identical(w$x$option$dataset$source[[1]]$a,d$a[[1]])
  expect_identical(vi_widget(z,transport="columns")$x$option$dataset$source$a,d$a)
  expect_identical(vi_widget(vi_line(d,"x","a"),transport="rows")$x$option$dataset$source[[1]]$a,d$a[[1]])
  expect_identical(vi_widget(vi_line(d,"x","a"))$x$option$dataset$dimensions,list("x","a"))
  td<-data.table::data.table(x=as.POSIXct("2026-10-24",tz="UTC")+c(0,60),a=c(2,4))
  expect_identical(vi_widget(vi_line(td,"x","a"))$x$option$dataset$source$x,td$x)
})

test_that("transport refuses unsupported numbers while the chart API avoids scientific validation", {
  d<-data.table::data.table(x=1:2,a=c(2,Inf))
  z<-vi_line(d,"x","a")
  expect_error(vi_widget(z),"cannot be JSON numbers")
  d$a<-c(2,4)
  testthat::local_mocked_bindings(vi_validate_data=function(...)stop("analytical validation should not be called"),.package="VisualizationIntelligence")
  z<-vi_create(d,"x","a")
  expect_s3_class(vi_widget(z),"htmlwidget")
  bad<-z;bad$specification$x<-"absent"
  expect_error(vi_widget(bad),class="vi_chart_error")
})

test_that("supplied factor category order reaches the displayed axis", {
  d<-data.table::data.table(x=factor(c("b","a"),levels=c("a","b")),y=c(4,2))
  z<-vi_bar(d,"x","y");o<-vi_plot_option(z)
  axis<-if(is.null(names(o$xAxis)))o$xAxis[[1L]] else o$xAxis
  expect_identical(unlist(axis$data,use.names=FALSE),c("a","b"))
  expect_identical(vi_widget(z)$x$option$dataset$source$x,c("b","a"))
})

test_that("legacy callbacks retain fields outside visual encode mappings", {
  d<-data.table::data.table(x=1:2,a=c(2,4),extra=c(10,20))
  z<-vi_line(d,"x","a",native=list(tooltip=list(formatter=htmlwidgets::JS("function(p){return p.value.extra;}"))))
  expect_identical(vi_widget(z)$x$option$dataset$source[[2]]$extra,20)
  expect_identical(vi_widget(z,transport="columns")$x$option$dataset$source$extra,c(10,20))
  expect_identical(vi_widget(vi_line(d,"x","a"),transport="rows")$x$option$dataset$source[[2]]$extra,20)
  event<-vi_line(d,"x","a",controls=vi_controls(on=list(vi_on("click","function(p){window.extra=p.value.extra;}"))))
  expect_identical(vi_widget(event)$x$option$dataset$source[[2]]$extra,20)
})

test_that("specialized adapters guard geometry storage and identities without scientific scans", {
  code<-function(expr,id){e<-tryCatch(force(expr),vi_data_error=identity);expect_s3_class(e,"vi_data_error");expect_identical(e$code,id)}
  p<-vi_data_snapshot(data.frame(unrelated=1),list(shape="histogram"))
  expect_error(vi_distribution(p,"histogram"),class="vi_data_error")
  n<-vi_data_snapshot(data.frame(id=c("a","b")),list(shape="network"),tables=list(links=data.frame(source="a",target="missing")))
  code(vi_network(n),"DANGLING_ID")
  n<-vi_data_snapshot(data.frame(id=c("a","a")),list(shape="network"),tables=list(links=data.frame(source="a",target="a")))
  code(vi_network(n),"INVALID_NODE_ID")
  m<-list(shape="hierarchy",hierarchy=list(roots="a",additive=TRUE,parent_values="supplied",sibling_order="input"))
  h<-vi_data_snapshot(data.frame(id=c("a","b"),parent=c("b","a"),value=c(2,1)),m)
  code(vi_treemap(h),"CYCLE")
  h$data$parent<-c(NA_character_,"missing")
  code(vi_treemap(h),"DANGLING_ID")
})
