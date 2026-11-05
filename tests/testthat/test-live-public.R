test_that("direct customization is discoverable and does not mutate supplied charts", {
 d<-data.table::data.table(x=1:3,a=c(2,4,6),b=c(.1,.2,.3))
 c<-vi_bar(d,"x","a",layers=list(vi_layer("b",axis=1L)),secondary_label="Rate",x_rotate=30,tooltip_digits=3)
 before<-serialize(c$prepared,NULL)
 z<-vi_customize(c,title="Updated",x_label="Period",secondary_label="New rate",legend="bottom",background="#112233",tooltip_formatter="function(p){return p.name;}")
 o<-vi_plot_option(z)
 expect_identical(o$xAxis[[1]]$name,"Period");expect_identical(o$xAxis[[1]]$axisLabel$rotate,30)
 expect_identical(o$yAxis[[2]]$name,"New rate");expect_identical(o$backgroundColor,"#112233")
 expect_s3_class(o$tooltip$formatter,"JS_EVAL")
 expect_identical(serialize(c$prepared,NULL),before)
 expect_null(vi_plot_option(vi_customize(z,tooltip_formatter=NULL))$tooltip$formatter)
 expect_true(all(c("secondary_label","tooltip_formatter","x_rotate")%in%names(formals(vi_bar))))
})
live_session <- function() {
 s<-new.env(parent=emptyenv());s$messages<-list();s$input<-list();s$ns<-function(id)paste0("module-",id)
 s$sendCustomMessage<-function(type,message){s$messages[[length(s$messages)+1L]]<-list(type=type,wire=message)}
 s
}
packet <- function(s)jsonlite::fromJSON(tail(s$messages,1)[[1]]$wire,simplifyVector=FALSE)
test_that("proxy queues exact wire and distinguishes applied browser acknowledgement", {
 set.seed(9);before<-.Random.seed
 s<-live_session();c<-vi_bar(data.frame(x=1:3,a=c(2,4,6),b=c(.1,.2,.3)),"x","a")
 p<-vi_proxy("plot",s,c);expect_identical(.Random.seed,before);expect_identical(p$id,"module-plot")
 expect_null(vi_state(p))
 s$input[['plot_vi_state']]<-'not-json';expect_identical(vi_state(p)$status,"invalid_ack");s$input<-list()
 values<-c(1.0000000000000002,.30000000000000004,-.9999999999999999)
 vi_update(p,data=data.frame(x=1:3,a=values,b=c(.1,.2,.3)),metadata=list(source=list(id="new")))
 w<-packet(s);expect_identical(w$x$id,"module-plot");expect_identical(w$x$request,1L)
 expect_identical(unlist(w$x$widget$option$dataset$source$a),values)
 expect_identical(w$x$metadata$source$id,"new");expect_true(w$x$metadata_known)
 expect_null(vi_state(p));expect_identical(s$messages[[1]]$type,"vi-live-1.0")
 s$input[['plot_vi_state']]<-' {"revision":1,"status":"applied","stage":"model_applied"}'
 expect_identical(vi_state(p)$status,"applied")
 s$input[['plot_vi_state']]<-'{"metadata":{"negative_zero":-0.0}}'
 expect_identical(1/vi_state(p)$metadata$negative_zero,-Inf)
 vi_events(p,click="function(p){window.foo=p.value;}")
 expect_length(packet(s)$evals,1);expect_length(p$chart$specification$controls$on,1)
 vi_update(p,title="After events");expect_length(packet(s)$x$widget$controls$on,1)
 vi_events(p,list());vi_update(p,title="Cleared");expect_length(packet(s)$x$widget$controls$on,0)
 vi_action(p,"dataZoom",start=10,end=90);expect_identical(packet(s)$x$action$start,10L)
 vi_readback(p);expect_identical(packet(s)$x$op,"readback")
 vi_update(p,metadata=list(source=list(id="meta-only")));expect_identical(packet(s)$x$metadata$source$id,"meta-only")
})
test_that("public series and frame updates preserve supplied scientific ownership", {
 s<-live_session();d<-data.table::data.table(x=1:2,a=c(2,4),b=c(.2,.4));p<-vi_proxy("plot",s,vi_reference(vi_bar(d,"x","a"),3))
 vi_add_series(p,"b",axis=1L);expect_length(packet(s)$x$widget$option$series,2)
 expect_length(packet(s)$x$widget$option$series[[1]]$markLine$data,1)
 vi_remove_series(p,"a");expect_identical(packet(s)$x$widget$option$series[[1]]$name,"b")
 vi_remove_series(p,"b");expect_length(packet(s)$x$widget$option$series,0);expect_null(p$chart)
 expect_error(vi_update(p,data=d),"template")
 p<-vi_proxy("plot",s,vi_line(d,"x","a"));f<-vi_prepare_frames(data.frame(t=c(1,1,3,3),id=c("A","B","A","B"),x=c(1,2,1,2),a=c(2,4,3,7)),"t","id")
 vi_update_frame(p,f,2);expect_identical(packet(s)$x$metadata$frame$index,1L)
 expect_identical(unlist(packet(s)$x$widget$option$dataset$source$a),c(3L,7L))
 expect_identical(f$prepared$data$a,c(2,4,3,7))
 vi_patch(p,list(series=list()),replace_merge="series");expect_identical(packet(s)$x$settings$replaceMerge,list("series"))
 vi_append(p,base::matrix(c(1,2,3,4),ncol=2,byrow=TRUE));expect_length(packet(s)$x$params$data,2)
})
test_that("invalid structure and serialization fail before sending", {
 s<-live_session();p<-vi_proxy("plot",s,vi_bar(data.frame(x=1,a=2),"x","a"))
 expect_error(vi_update(p,data=data.frame(x=1,wrong=2)),class="vi_chart_error")
 expect_length(s$messages,0)
 expect_error(vi_patch(p,list(title=list(text=Inf))),"JSON numbers")
 expect_length(s$messages,0)
 expect_error(vi_proxy("x",list()),"session")
})

test_that("browser acknowledgements recover refused R templates without pretending sends applied", {
 s<-live_session();original<-vi_bar(data.frame(x=1:2,a=c(2,4)),"x","a");p<-vi_proxy("plot",s,original)
 vi_update(p,data=data.frame(x=1:2,a=c(3,5)))
 s$input[['plot_vi_state']]<-jsonlite::toJSON(list(status="applied",metadata_status="current",request=list(token=p$token,sequence=1)),auto_unbox=TRUE)
 vi_state(p);expect_identical(p$applied_chart$prepared$data$a,c(3,5))
 bad<-vi_bar(data.frame(x=1:2,a=c(99,99)),"x","a",controls=vi_controls(renderer="svg"));vi_update(p,bad)
 expect_identical(p$chart$prepared$data$a,c(99,99))
 s$input[['plot_vi_state']]<-jsonlite::toJSON(list(status="refused",metadata_status="current",request=list(token=p$token,sequence=2)),auto_unbox=TRUE)
 vi_state(p);expect_identical(p$chart$prepared$data$a,c(3,5))
 expect_identical(p$sequence,2L)
})


test_that("late failed or refused acknowledgements do not discard newer applied templates", {
 s<-live_session();p<-vi_proxy("plot",s,vi_bar(data.frame(x=1,a=2),"x","a"))
 vi_update(p,data=data.frame(x=1,a=3));vi_update(p,data=data.frame(x=1,a=4))
 ack<-function(seq,status)jsonlite::toJSON(list(status=status,metadata_status="current",request=list(token=p$token,sequence=seq)),auto_unbox=TRUE)
 s$input[['plot_vi_state']]<-ack(2,"applied");vi_state(p)
 before<-serialize(p$chart,NULL)
 for(status in c("failed","refused","applied")){
  s$input[['plot_vi_state']]<-ack(1,status);current<-vi_state(p)
  expect_identical(current$request$sequence,2L);expect_identical(current$status,"applied")
  expect_identical(serialize(p$chart,NULL),before);expect_identical(p$applied_sequence,2L)
  expect_identical(p$applied_chart$prepared$data$a,4)
 }
})
