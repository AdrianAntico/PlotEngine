# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("presentation literal reuse matches ordinary wire and never reuses data or admission", {
 prior<-PlotEngine:::.vi_trust_enabled();on.exit(vi_config(trust=prior),add=TRUE)
 vi_config(trust=TRUE)
 ordinary<-function(x){
  publish<-function(v){
   if(inherits(v,"JS_EVAL"))return(PlotEngine:::.vi_publish_javascript(PlotEngine:::.vi_authorize_handler(v)))
   if(is.list(v)&&!is.data.frame(v)&&!inherits(v,"POSIXlt")){out<-lapply(v,publish);mostattributes(out)<-attributes(v);return(out)}
   PlotEngine:::vi_reject_nonfinite(v);v
  }
  x<-publish(x);evals<-htmlwidgets::JSEvals(x);attr(x,"TOJSON_ARGS")<-vi_json_args()
  as.character(htmlwidgets:::toJSON(list(x=x,evals=evals)))
 }
 x<-list(widget=list(option=list(title=list(text="Supplied"),grid=list(left=44),xAxis=list(axisLabel=list(formatter="{value} units")),dataset=list(source=list(x=c(-0,1.0000000000000002))))))
 wire<-PlotEngine:::.vi_live_wire
 expect_identical(wire(x),ordinary(x));expect_identical(wire(x),ordinary(x))
 changed<-x;changed$widget$option$dataset$source$x<-c(4,5)
 expect_identical(wire(changed),ordinary(changed));expect_false(identical(wire(changed),wire(x)))
 changed<-x;changed$widget$option$grid$left<-91
 expect_identical(wire(changed),ordinary(changed))
 vi_config(trust=FALSE)
 x$widget$option$xAxis$axisLabel$formatter<-"function(){return 19;}"
 wire(x)
 data.table::setattr(x$widget$option$xAxis$axisLabel$formatter,"class","JS_EVAL")
 expect_error(wire(x),"VI_CALLBACK")
 bad<-list(widget=list(option=list(grid=list(left=Inf))))
 expect_error(wire(bad),"cannot be JSON")
})

test_that("retained palette edits refresh generated gradients and preserve authored paint", {
 d<-data.frame(x=c("A","B"),first=c(-0,1.0000000000000002),second=c(2,3))
 a<-.pe_family_engines$Bars(d,"x",c("first","second"),palette=c("#ff00ff","#00ff00"))
 b<-vi_customize(a,palette=c("#00ff00","#ff00ff"))
 colors<-function(c)vapply(vi_plot_option(c)$series,function(s)s$itemStyle$color$colorStops[[2]]$color,"")
 expect_identical(colors(a),c("#ff00ff","#00ff00"));expect_identical(colors(b),c("#00ff00","#ff00ff"))
 expect_identical(lapply(a$prepared$data,serialize,NULL),lapply(b$prepared$data,serialize,NULL))
 native<-.pe_family_engines$Bars(d,"x","first",native=list(series=list(list(itemStyle=list(color="#123456")))))
 expect_identical(vi_plot_option(vi_customize(native,palette="#abcdef"))$series[[1]]$itemStyle$color,"#123456")
 f<-tempfile(fileext=".rds");on.exit(unlink(f),add=TRUE);vi_save(b,f)
 expect_identical(vi_plot_option(vi_open(f)),vi_plot_option(b))
})
