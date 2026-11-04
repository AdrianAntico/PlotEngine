# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("later physical axis edits survive retained designs and secondary axes", {
 d<-data.table::data.table(id=c("A","B"),region=c("A","B"),actual=c(-0,1+.Machine$double.eps),planned=c(3000,4000))
 for(horizontal in c(FALSE,TRUE)) {
  c<-.pe_family_engines$Bars(d,"region","actual",orientation=if(horizontal)"horizontal" else "vertical",x_label="Before X",y_label="Before Y",layers=list(vi_layer("planned",type="line",axis="right")),secondary_label="Supplied secondary")
  b<-vi_customize(c,x_label="After X",y_label="After Y",x_min=-1,y_min=-2)
  o<-vi_plot_option(b);x<-PlotEngine:::.vi_config_components(o$xAxis);y<-PlotEngine:::.vi_config_components(o$yAxis)
  expect_identical(x[[1]]$name,"After X");expect_identical(y[[1]]$name,"After Y")
  expect_equal(x[[1]]$min,-1);expect_equal(y[[1]]$min,-2)
  expect_identical(b$prepared$data$actual,d$actual);expect_identical(b$prepared$data$planned,d$planned)
  expect_length(if(horizontal)x else y,2)
  expect_identical((if(horizontal)x else y)[[2]]$name,"Supplied secondary")
  f<-tempfile(fileext=".rds");vi_save(b,f);expect_equal(vi_plot_option(vi_open(f)),o)
 }
})

test_that("authored native physical axes outrank named edits", {
 d<-data.table::data.table(region=c("A","B"),actual=c(1,2))
 c<-.pe_family_engines$Bars(d,"region","actual",orientation="horizontal",native=list(xAxis=list(name="Pinned",min=-9)))
 b<-vi_customize(c,x_label="Named",x_min=-1)
 expect_identical(vi_plot_option(b)$xAxis$name,"Pinned");expect_equal(vi_plot_option(b)$xAxis$min,-9)
})


test_that("public Network forwards supplied relationship identities without calculating edges", {
 n<-data.table::data.table(id=c("A","B"),label=c("A","B"));e<-data.table::data.table(edge=c("loop","ab"),source=c("A","A"),target=c("A","B"),value=c(-0,1+.Machine$double.eps))
 c<-.pe_family_engines$Network(n,e,relationship_id="edge",weight="value",layout="circular")
 o<-vi_plot_option(c);expect_identical(vapply(o$series[[1]]$links,`[[`,"", "viLabel"),e$edge)
 expect_identical(lapply(o$series[[1]]$links,`[[`,"value"),as.list(e$value))
 f<-tempfile(fileext=".rds");vi_save(c,f);expect_equal(vi_plot_option(vi_open(f))$series,o$series)
 expect_error(.pe_family_engines$Network(n,e[,edge:="same"],relationship_id="edge"),"RELATIONSHIP")
})


test_that("data-dependent native domains refresh and refused data retire the cache", {
 session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){})
 d<-data.frame(x=1:3,y=c(-0,1,2));p<-vi_proxy("plot",session,.pe_family_engines$Lines(d,"x","y"))
 for(v in list(c(-5,0,9),c(-0,1.0000000000000002,20))) {
  changed<-d;changed$y<-v;vi_update(p,data=changed)
  cached<-PlotEngine:::.vi_chart_message(p$chart,FALSE,TRUE,"auto",option=p$presentation$option)
  fresh<-PlotEngine:::.vi_chart_message(p$chart,FALSE,TRUE,"auto")
  expect_identical(cached,fresh);expect_identical(p$chart$prepared$data$y,v)
 }
 before<-p$chart;bad<-d;bad$y<-letters[1:3]
 expect_error(vi_update(p,data=bad),"numeric");expect_null(p$presentation)
 expect_identical(p$chart,before)
})
