# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("event changes retain option resolution but never cache callback admission", {
 prior<-PlotEngine:::.vi_trust_enabled();on.exit(vi_config(trust=prior),add=TRUE);vi_config(trust=TRUE)
 d<-data.table::data.table(x=c("a","b"),y=c(-0,1+.Machine$double.eps))
 c<-.pe_family_engines$Bars(d,"x","y");before<-vi_plot_option(c)
 changed<-vi_customize(c,on_click=htmlwidgets::JS("function(p){return p.name;}"))
 expect_identical(PlotEngine:::.vi_option_stamp(c),PlotEngine:::.vi_option_stamp(changed))
 expect_identical(vi_plot_option(changed),before)
 expect_identical(vi_plot_option(vi_customize(changed,on_click=NULL)),before)
 vi_config(trust=FALSE)
 expect_s3_class(vi_render(changed),"htmlwidget")
 expect_error(vi_customize(changed,on_click=htmlwidgets::JS("function(p){return 9;}")),"VI_CALLBACK")
 moved<-changed;moved$prepared$data$y[2]<-9
 expect_false(identical(PlotEngine:::.vi_option_stamp(changed),PlotEngine:::.vi_option_stamp(moved)))
 expect_identical(changed$prepared$data$y,d$y)
})
test_that("OHLC non-finite values refuse while ordinary NA remains an explicit gap", {
 d<-data.table::data.table(day=as.Date("2026-01-01")+0:1,open=c(1,2),close=c(2,3),low=c(0,1),high=c(3,4))
 for(n in c("open","close","low","high"))for(value in c(Inf,-Inf,NaN)) {
  bad<-data.table::copy(d);bad[[n]][2]<-value
  expect_error(.pe_family_engines$Candles(bad,"day"),"NONFINITE")
  expect_true(is.nan(bad[[n]][2])||is.infinite(bad[[n]][2]))
 }
 missing<-data.table::copy(d);missing$open[2]<-NA_real_
 o<-vi_plot_option(.pe_family_engines$Candles(missing,"day"));expect_true(all(is.na(unlist(o$series[[1]]$data[[2]][-1]))))
 expect_identical(missing$close,d$close)
})

test_that("native widget transformations retain only admitted callback bytes", {
 prior<-PlotEngine:::.vi_trust_enabled();on.exit(vi_config(trust=prior),add=TRUE);vi_config(trust=FALSE)
 d<-data.table::data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(-0,1+.Machine$double.eps,2,3))
 b<-.pe_family_engines$SurfaceViews(d,"x","y","z")
 expect_s3_class(vi_customize(b,theme="nocturne"),"vi_board")
 c<-vi_chart(list(series=list(list(type="scatter",data=list(list(1,2)))),tooltip=list(formatter=PlotEngine:::.vi_js("function(p){return p.name;}"))))
 w<-vi_render(c);expect_length(attr(w,"vi_message_callbacks"),1)
 changed<-w;changed$x$option$tooltip$formatter<-htmlwidgets::JS("function(p){return 'changed';}")
 expect_error(vi_customize(changed,title="No escalation"),"VI_CALLBACK")
})

test_that("constructor reuse equals full resolution for changed supplied observations", {
 env<-get(".vi_cfg_env",asNamespace("PlotEngine"));old<-env$force_resolve;on.exit(env$force_resolve<-old,add=TRUE)
 for(fn in list(.pe_family_engines$Bars,.pe_family_engines$Lines,.pe_family_engines$Areas,.pe_family_engines$Points)) {
  env$force_resolve<-FALSE
  first<-fn(data.table::data.table(x=c("a","b","c"),y=c(1001,1001.5,1001+1/3)),"x","y",title="first")
  for(values in list(c(1002,1002.5,1002+1/3),c(-0,1+.Machine$double.eps,3),c(-9,-8,-7))) {
   d<-data.table::data.table(x=c("a","b","c"),y=values)
   fast<-fn(d,"x","y",title="next");env$force_resolve<-TRUE;full<-fn(d,"x","y",title="next");env$force_resolve<-FALSE
   expect_identical(vi_plot_option(fast),vi_plot_option(full));expect_identical(fast$prepared$data,d)
   d$y[1]<-999;expect_false(identical(fast$prepared$data,d))
  }
  d<-data.table::data.table(x=c("c","a"),y=c(10,20));fast<-fn(d,"x","y",title="changed categories")
  env$force_resolve<-TRUE;full<-fn(d,"x","y",title="changed categories");env$force_resolve<-FALSE
  expect_identical(vi_plot_option(fast),vi_plot_option(full))
 }
})

test_that("compatible constructor continuation actually avoids full recompilation", {
 .pe_family_engines$Bars(data.frame(x=c("a","b","c"),y=c(1001,1001.5,1001+1/3)),"x","y",title="rev 1001")
 testthat::local_mocked_bindings(.vi_plot_option_compute=function(x)stop("unexpected full resolution"),.package="PlotEngine")
 d<-data.frame(x=c("a","b","c"),y=c(1002,1002.5,1002+1/3))
 next_chart<-.pe_family_engines$Bars(d,"x","y",title="rev 1002")
 expect_identical(vi_plot_option(next_chart)$title$text,"rev 1002")
 expect_identical(next_chart$prepared$data$y,d$y)
})

test_that("false legend and ambiguous currency use explicit public policies", {
 c<-.pe_family_engines$Bars(data.frame(x=c("a","b"),y=c(1,2)),"x","y",legend=FALSE)
 expect_false(vi_plot_option(c)$legend$show)
 expect_error(vi_customize(c,y_formatter="currency"),"VI_FORMATTER")
 expect_identical(vi_plot_option(vi_customize(c,y_formatter="{value} USD"))$yAxis[[1]]$axisLabel$formatter,"{value} USD")
})

test_that("time instants render in UTC unless native intent overrides", {
 d<-data.table::data.table(t=as.POSIXct(c("2026-03-08 01:00:00","2026-03-08 03:00:00"),tz="America/New_York"),v=c(1,2))
 c<-.pe_family_engines$Lines(d,"t","v");expect_true(vi_plot_option(c)$useUTC)
 expect_false(vi_plot_option(.pe_family_engines$Lines(d,"t","v",native=list(useUTC=FALSE)))$useUTC)
 expect_identical(c$prepared$data$t,d$t)
})

test_that("direct live payload and fused wire retain the existing serialized protocol", {
 prior<-PlotEngine:::.vi_trust_enabled();on.exit(vi_config(trust=prior),add=TRUE);vi_config(trust=TRUE)
 d<-data.table::data.table(id=c("A","B","C"),x=c("a","b","c"),y=c(-0,1+.Machine$double.eps,NA_real_))
 charts<-list(.pe_family_engines$Bars(d,"x","y",on_click=htmlwidgets::JS("function(p){return p.name;}")),vi_selection(.pe_family_engines$Lines(d,"x","y"),"id"))
 old_wire<-function(x){x<-PlotEngine:::.vi_publish_javascript(PlotEngine:::.vi_admit_javascript(x));PlotEngine:::vi_reject_nonfinite(x);attr(x,"TOJSON_ARGS")<-PlotEngine:::vi_json_args();as.character(htmlwidgets:::toJSON(list(x=x,evals=htmlwidgets::JSEvals(x))))}
 for(c in charts)for(transport in c("auto","rows","columns")) {
  legacy<-PlotEngine:::.vi_message_widget(vi_widget(c,transport=transport),c)
  direct<-PlotEngine:::.vi_chart_message_payload(c,transport=transport)
  expect_identical(PlotEngine:::.vi_live_wire(direct),old_wire(legacy))
 }
 vi_config(trust=FALSE)
 expect_error(PlotEngine:::.vi_live_wire(list(nested=list(handler=htmlwidgets::JS("function(){return 1;}")))),"VI_CALLBACK")
 expect_error(PlotEngine:::.vi_live_wire(list(nested=c(1,Inf))),"cannot be JSON")
})


test_that("partial retained native series styling preserves untouched scientific series", {
 d<-data.table::data.table(x=1:3,temperature=c(-0,1+.Machine$double.eps,3),volume=c(1000,2000,3000))
 c<-vi_customize(.pe_family_engines$Lines(d,"x","temperature",layers=list(vi_layer("volume","bar",axis="right",name="Volume")),secondary_label="Volume (L)"),theme="journal")
 before<-vi_plot_option(c)
 for(patch in list(list(series=list(list(lineStyle=list(width=4)))),list(series=list(lineStyle=list(width=4))))) {
  next_chart<-vi_customize(c,native=patch);after<-vi_plot_option(next_chart)
  expect_length(after$series,2L)
  expect_identical(after$series[[1L]]$lineStyle$width,4)
  expect_identical(after$series[[2L]],before$series[[2L]])
  expect_identical(PlotEngine:::.vi_config_projection(after),PlotEngine:::.vi_config_projection(before))
  expect_identical(next_chart$prepared$data,d)
 }
 for(patch in list(list(series=list(list(encode=list(y="volume")))),list(series=list(list(type="bar"))),list(series=list(list(data=list(999))))))
  expect_error(vi_customize(c,native=patch),"cannot replace admitted")
 expect_error(vi_customize(c,native=list(series=vi_replace(list(list(type="line"))))),"cannot replace admitted")
})
