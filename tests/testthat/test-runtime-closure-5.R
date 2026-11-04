# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("derived live fragments equal the complete authoritative serializer", {
 old_wire <- function(x) {
  x <- PlotEngine:::.vi_publish_javascript(PlotEngine:::.vi_admit_javascript(x))
  PlotEngine:::vi_reject_nonfinite(x)
  attr(x,"TOJSON_ARGS") <- PlotEngine:::vi_json_args()
  as.character(htmlwidgets:::toJSON(list(x=x,evals=htmlwidgets::JSEvals(x))))
 }
 prior <- PlotEngine:::.vi_trust_enabled()
 on.exit(vi_config(trust=prior),add=TRUE); vi_config(trust=TRUE)
 for(i in 1:5) {
  d <- data.frame(id=c("A","B","C"),x=c("a","b","c"),y=c(-0,1+.Machine$double.eps,i/3))
  chart <- vi_selection(.pe_family_engines$Bars(d,"x","y",title=paste("revision",i),on_click=htmlwidgets::JS("function(p){return p.name;}")),"id")
  for(transport in c("auto","rows","columns")) {
   x <- PlotEngine:::.vi_chart_message(chart,FALSE,TRUE,transport)
   expect_identical(PlotEngine:::.vi_live_wire(x),old_wire(x))
  }
 }
 # Arbitrary native subtrees, literal escapes, arrays, callbacks, typed leaves,
 # and changing data in nested media must never reuse another value's bytes.
 for(i in 1:3) {
  x <- list(widget=list(option=list(title=list(text=paste0("literal {c} ",i,"\n\\\"")),
   media=list(list(query=list(maxWidth=390),option=list(series=list(list(data=list(c(i,-0,1+.Machine$double.eps))))))),
   xAxis=list(data=c("a","b")), series=list(list(type="line",data=list(c(i,NA_real_)),lineStyle=list(width=i))),
   tooltip=list(formatter=htmlwidgets::JS("function(p){return p.name;}"))),
   controls=list(on=list(click=htmlwidgets::JS("function(p){return p.value;}")))),
   metadata=list(t=as.POSIXct("2026-03-08 06:00:00",tz="UTC"),date=as.Date("2026-03-08"),f=factor(c("b","a"))))
  expect_identical(PlotEngine:::.vi_live_wire(x),old_wire(x))
 }
 vi_config(trust=FALSE)
 expect_error(PlotEngine:::.vi_live_wire(list(widget=list(option=list(tooltip=list(formatter=htmlwidgets::JS("function(){return 4;}")))))),"VI_CALLBACK")
 bad <- list(widget=list(option=list(series=list(list(data=c(1,Inf))))))
 expect_error(PlotEngine:::.vi_live_wire(bad),"cannot be JSON")
 expect_error(vi_customize(.pe_family_engines$Bars(data.frame(x="a",y=1),"x","y"),padding=c(1,2)),"INVALID_CHART_SPEC")
})

test_that("spec validation reuses required public alias roles", {
 expect_error(vi_spec("Bars","d",list(x="x")),"missing required")
 expect_error(vi_spec("Histogram","d",list(lower="lo",upper="hi")),"missing required")
 d <- data.frame(x=c("a","b"),y=c(-0,1+.Machine$double.eps))
 for(mapping in list(list(XVar="x",YVar="y"),list(x="x",y="y"))) {
  s <- vi_spec("Bars","d",mapping)
  expect_true(vi_spec_validate(s,list(d=d)))
  expect_identical(vi_spec_render(s,list(d=d),render=FALSE)$prepared$data$y,d$y)
 }
 s <- vi_spec("Histogram","d",list(Lower="lo",Upper="hi",Count="n"))
 expect_error(vi_spec_patch(s,mapping=list(Lower=NULL)),"missing required")
 expect_error(vi_spec_modify(s,mapping=list(Lower="lo")),"missing required")
})

test_that("scene data updates retain engine initialization and admitted events", {
 d <- data.table::data.table(t=c(0,0,1,1),id=c("A","B","B","C"),x=c(0,100,100,200),y=0)
 f <- vi_prepare_frames(d,"t","id"); c <- .pe_family_engines$Scene(f)
 session <- new.env();session$input<-list();session$ns<-identity;session$sendCustomMessage<-function(type,message)NULL
 p <- vi_proxy("scene",session,c);before<-c$controls
 for(i in 1:3) {
  vi_update(p,data=vi_frame_data(f,2),theme="midnight",labels=FALSE)
  expect_identical(p$chart$controls$theme,before$theme)
  expect_identical(p$chart$controls$register_theme,before$register_theme)
 }
 expect_false(p$chart$option$series[[1]]$itemPayload$labelShow)
})
