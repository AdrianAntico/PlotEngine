direct_frame_builder<-function(frame)vi_scatter(frame,"x","value",label_by="id")
direct_session<-function(){s<-new.env();s$input<-list();s$ns<-identity;s$messages<-list();s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message;s}
test_that("direct tables delegate exact Date/scenario/empty-state roles to the existing frame helper", {
 d<-data.table::data.table(t=as.Date(c("2026-01-01","2026-01-05","2026-01-01","2026-01-05")),model=c("A","A","B","B"),id="entity",x=1,value=c(1+2^-52,-1/Inf,4,7))
 registry<-data.table::CJ(model=c("A","B"),t=as.Date(c("2026-01-01","2026-01-02","2026-01-05")))
 before<-serialize(d,NULL)
 w<-vi_evolution(direct_frame_builder,d,time="t",keys="id",scenario="model",frame_registry=registry,metadata=list(source=list(id="direct-supplied")))
 spec<-jsonlite::fromJSON(w$jsHooks$render[[2]]$data$wire,simplifyVector=FALSE)$x$spec
 expect_length(spec$keys,6);expect_identical(spec$navigation$time_name,"t");expect_length(spec$navigation$scenarios,2)
 expect_identical(w$jsHooks$render[[1]]$data$source$id,"direct-supplied")
 expect_identical(serialize(d,NULL),before)
 f<-vi_prepare_frames(d,"t","id",scenario="model",frame_registry=registry)
 expect_error(vi_evolution(direct_frame_builder,f,time="t"),"existing frame container")
 expect_error(vi_evolution(direct_frame_builder,d),"time and keys")
})
test_that("direct raw roles work for proxies and frame binding without extra data grammars", {
 d<-data.table::data.table(t=c(0,5),id="A",x=1,value=c(1+2^-52,-1/Inf));s<-direct_session()
 p<-vi_proxy("plot",s,direct_frame_builder,frames=d,time="t",keys="id")
 expect_s3_class(p$frame_source,"vi_supplied_frames");expect_true(is.function(p$frame_template))
 vi_seek(p,time=5);x<-jsonlite::fromJSON(tail(s$messages,1)[[1]],simplifyVector=FALSE)$x
 expect_identical(x$index,2L);expect_identical(x$op,"playback")
 vi_bind_frames(p,d,time="t",keys="id",frame_registry=data.frame(t=c(0,2,5)),metadata=list(source=list(id="rebound")))
 x<-jsonlite::fromJSON(tail(s$messages,1)[[1]],simplifyVector=FALSE)$x
 expect_length(x$spec$frames,3);expect_identical(x$spec$frames[[2]]$metadata$source$id,"rebound")
 d[1,value:=999];expect_identical(p$frame_source$prepared$data$value[1],1+2^-52)
 n<-length(s$messages);expect_error(vi_bind_frames(p,p$frame_source,keys="id"),"existing frame container");expect_length(s$messages,n)
 expect_error(vi_proxy("plot",s,direct_frame_builder,frames=d,keys="id"),"time and keys")
})
