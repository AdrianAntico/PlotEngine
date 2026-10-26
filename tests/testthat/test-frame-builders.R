builder_frames <- function(){vi_prepare_frames(data.frame(t=c(0,0,5,5),id=c("A","B","A","B"),x=c(1,2,1,2),y=c(1+2^-52,-0,6,8)),"t","id",frame_registry=data.frame(t=c(0,2,5)))}
builder_native <- function(frame){vi_chart(list(animation=FALSE,xAxis=list(type="category",data=as.list(frame$data$id)),yAxis=list(type="value"),series=list(list(type="bar",data=as.list(frame$data$y)))),metadata=frame$metadata)}

test_that("ordinary R builders compile each supplied state once into the common player", {
 f<-builder_frames();before<-serialize(f,NULL);calls<-0L
 build<-function(frame){calls<<-calls+1L;builder_native(frame)}
 w<-vi_evolution(build,f,index=2)
 expect_identical(calls,3L);expect_s3_class(w,"visualizationintelligence")
 spec<-jsonlite::fromJSON(w$jsHooks$render[[2]]$data$wire,simplifyVector=FALSE)$x$spec
 expect_identical(spec$compilation,"per-frame");expect_length(spec$frames,3)
 expect_identical(spec$frames[[1]]$metadata$frame$index,0L)
 expect_identical(spec$frames[[3]]$widget$option$series[[1]]$data,list(6L,8L))
 expect_length(w$x$option$series[[1]]$data,0)
 expect_identical(serialize(f,NULL),before)
 expect_error(vi_evolution(function(frame)list(data=frame$data),f),"builder must return")
})

test_that("builder proxies retain callbacks across native frame and multi-output updates", {
 f<-builder_frames();session<-new.env();session$input<-list();session$ns<-identity;session$messages<-list();session$sendCustomMessage<-function(type,message)session$messages[[length(session$messages)+1L]]<-message
 p<-vi_proxy("a",session,builder_native,frames=f);q<-vi_proxy("b",session,builder_native,frames=f)
 expect_true(is.function(p$frame_template));expect_s3_class(p$chart,"vi_chart")
 expect_error(vi_proxy("bad",session,builder_native),"require supplied frames")
 vi_events(p,click="function(p){window.builderClick=p.dataIndex;}")
 vi_update_frame(p,f,3)
 packet<-jsonlite::fromJSON(tail(session$messages,1)[[1]],simplifyVector=FALSE)$x
 expect_identical(packet$op,"chart");expect_identical(packet$widget$option$series[[1]]$data,list(6L,8L))
 expect_length(packet$widget$controls$on,1);expect_identical(packet$metadata$frame$index,2L)
 vi_update_many(list(p,q),frames=f,index=c(1,3))
 packet<-jsonlite::fromJSON(tail(session$messages,1)[[1]],simplifyVector=FALSE)$x
 expect_identical(packet$op,"batch");expect_identical(packet$updates[[1]]$metadata$frame$index,0L)
 expect_identical(packet$updates[[2]]$metadata$frame$index,2L);expect_length(packet$updates[[1]]$widget$controls$on,1)
 vi_bind_frames(p,f,show_controls=FALSE)
 packet<-jsonlite::fromJSON(tail(session$messages,1)[[1]],simplifyVector=FALSE)$x
 expect_identical(packet$op,"frames");expect_true(is.function(p$frame_template))
})

test_that("acknowledged native builder frames synchronize the current R customization template", {
 f<-builder_frames();s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("a",s,builder_native,frames=f)
 VisualizationIntelligence:::.vi_accept_ack(p,list(status="applied",chart_id="one",revision=2L,metadata_status="current",playback=list(id="frames",key=VisualizationIntelligence:::.vi_frame_keys(f)[3],index=3L)))
 vi_update(p,title="Current supplied native state")
 x<-jsonlite::fromJSON(s$wire,simplifyVector=FALSE)$x
 expect_identical(x$op,"frames");expect_identical(x$spec$index,3L)
 expect_identical(x$spec$frames[[3]]$widget$option$series[[1]]$data,list(6L,8L));expect_identical(x$spec$frames[[3]]$metadata$frame$index,2L)
 expect_identical(x$spec$frames[[3]]$widget$option$title$text,"Current supplied native state")
 expect_false(p$frame_dirty)
})


test_that("native builders without metadata do not invent scientific readback", {
 f<-builder_frames();build<-function(frame)vi_chart(list(series=list(list(type="gauge",data=list(list(value=1))))))
 w<-vi_evolution(build,f)
 x<-jsonlite::fromJSON(w$jsHooks$render[[2]]$data$wire,simplifyVector=FALSE)$x$spec
 expect_false(x$frames[[1]]$metadata_known);expect_null(x$frames[[1]]$metadata)
})
