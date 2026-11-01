evolution_frames <- function(){
 d<-data.frame(t=c(1L,1L,3L,3L),id=c("A","B","A","C"),x=c(1,2,1,3),y=c(2,4,6,8))
 vi_prepare_frames(d,"t","id",frame_registry=data.frame(t=1:3))
}
test_that("evolution keeps registered empty states and the existing native wire", {
 f<-evolution_frames();chart<-vi_selection(vi_bar(vi_frame_data(f,1),"x","y"),"id")
 before<-serialize(f,NULL);w<-vi_evolution(chart,f,labels=c("Initial","Empty","Recovery"))
 expect_s3_class(w,"visualizationintelligence");expect_length(w$jsHooks$render,2)
 wire<-jsonlite::fromJSON(w$jsHooks$render[[2]]$data$wire,simplifyVector=FALSE)
 expect_identical(wire$x$version,"1.0.0");expect_identical(wire$x$op,"frames");expect_length(wire$x$spec$frames,3)
 expect_null(wire$x$spec$frames[[1]]$widget);expect_length(wire$x$spec$frames[[2]]$widget$option$dataset$source$x,0)
 expect_identical(wire$x$spec$frames[[2]]$metadata$frame$index,1L);expect_identical(serialize(f,NULL),before)
 expect_error(vi_evolution(chart,f,labels="short"),"label")
})
test_that("Shiny frame commands remain public messages and align exact supplied keys", {
 f<-evolution_frames();c<-vi_selection(vi_bar(vi_frame_data(f,1),"x","y"),"id")
 s<-new.env();s$input<-list();s$ns<-identity;s$wire<-NULL;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,c,frames=f);vi_bind_frames(p,f,show_controls=FALSE)
 expect_identical(jsonlite::fromJSON(s$wire)$x$op,"frames")
 vi_seek(p,frame_key=data.frame(t=3L));expect_identical(jsonlite::fromJSON(s$wire)$x$index,3L)
 vi_play(p,interval=100,loop=TRUE);expect_identical(jsonlite::fromJSON(s$wire)$x$command,"play")
 vi_pause(p);expect_identical(jsonlite::fromJSON(s$wire)$x$command,"pause")
 expect_error(vi_seek(p,index=0),"index")
 expect_error(vi_play(p,interval=0),"interval")
})
test_that("browser frame acknowledgements lazily synchronize R customization templates", {
 f<-evolution_frames();c<-vi_selection(vi_bar(vi_frame_data(f,1),"x","y"),"id")
 s<-new.env();s$input<-list();s$ns<-identity;s$wire<-NULL;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,c,frames=f)
 accept<-VisualizationIntelligence:::.vi_accept_ack
 accept(p,list(status="applied",chart_id="one",revision=4L,metadata_status="current",playback=list(id="collection",key=VisualizationIntelligence:::.vi_frame_keys(f)[3],index=3L)))
 expect_true(p$frame_dirty);vi_update(p,title="Current phase")
 packet<-jsonlite::fromJSON(s$wire,simplifyVector=FALSE)
 expect_identical(packet$x$op,"frames");expect_identical(packet$x$spec$index,3L)
 expect_identical(unlist(packet$x$spec$frames[[3]]$widget$option$dataset$source$y),c(6L,8L));expect_false(p$frame_dirty)
 accept(p,list(status="applied",chart_id="one",revision=2L,metadata_status="current",playback=list(id="collection",key=VisualizationIntelligence:::.vi_frame_keys(f)[1],index=1L)))
 expect_null(p$frame_position);expect_false(p$frame_dirty)
})


test_that("shared frame presentation equals uncached compilation without data caching", {
 f<-evolution_frames();c<-vi_selection(vi_line(vi_frame_data(f,1),"x","y",label_by="id",tooltip_fields=c("id","y")),"id")
 build<-VisualizationIntelligence:::.vi_evolution_spec
 args<-list(c,f,1L,NULL,1000,FALSE,FALSE,FALSE,NULL,"columns")
 fast<-do.call(build,c(args,list(reuse=TRUE)));slow<-do.call(build,c(args,list(reuse=FALSE)))
 # An empty registered state changes the source length. Width queries stay on each frame.
 expect_identical(fast$compilation,"per-frame");expect_identical(slow$compilation,"per-frame")
 expect_identical(fast$frames,slow$frames);expect_identical(fast$keys,slow$keys)
 expect_identical(fast$frames[[3]]$metadata$frame$index,2L)
 same<-data.frame(t=rep(1:3,each=2),id=rep(c("A","B"),3),x=1,y=1:6)
 fs<-vi_prepare_frames(same,"t","id")
 cs<-vi_selection(vi_line(vi_frame_data(fs,1),"x","y",label_by="id",tooltip_fields=c("id","y")),"id")
 same_args<-list(cs,fs,1L,NULL,1000,FALSE,FALSE,FALSE,NULL,"columns")
 fast<-do.call(build,c(same_args,list(reuse=TRUE)));slow<-do.call(build,c(same_args,list(reuse=FALSE)))
 expect_identical(fast$compilation,"shared-presentation");expect_identical(slow$compilation,"per-frame")
 expect_identical(fast$frames,slow$frames)
 mapped<-vi_scatter(vi_frame_data(f,1),"x","y",color_by="y")
 args[[1]]<-mapped;expect_identical(do.call(build,args)$compilation,"per-frame")
})


test_that("refused frame rebinding restores the acknowledged supplied collection", {
 f<-evolution_frames();c<-vi_line(vi_frame_data(f,1),"x","y")
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)NULL
 p<-vi_proxy("plot",s,c,frames=f);p$frame_collection<-"original"
 short<-vi_prepare_frames(data.frame(t=3L,id="A",x=1,y=6),"t","id")
 vi_bind_frames(p,short)
 VisualizationIntelligence:::.vi_accept_ack(p,list(status="refused",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id="original",key=VisualizationIntelligence:::.vi_frame_keys(f)[1],index=1L)))
 expect_identical(p$frame_source,f);expect_identical(p$frame_collection,"original");expect_null(p$frame_pending_sequence)
 vi_seek(p,frame_key=data.frame(t=2L));expect_identical(p$sequence,2L)
})


test_that("overlapping rebind refusal does not invent an unacknowledged R source", {
 f<-evolution_frames();c<-vi_line(vi_frame_data(f,1),"x","y")
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)NULL
 p<-vi_proxy("plot",s,c,frames=f);p$frame_collection<-"original"
 vi_bind_frames(p,f);vi_bind_frames(p,f)
 VisualizationIntelligence:::.vi_accept_ack(p,list(status="refused",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id="unretained-intermediate",key="other",index=1L)))
 expect_null(p$frame_source);expect_null(p$frame_collection);expect_null(p$frame_pending_sequence)
})


test_that("scenario navigation orders only supplied registry keys and preserves typed time", {
 d<-data.frame(policy=c("base","base","alt","alt"),t=c(10,0,0,4.5),id="A",x=1,y=1:4)
 f<-vi_prepare_frames(d,"t","id",scenario="policy");before<-serialize(f,NULL)
 nav<-VisualizationIntelligence:::.vi_frame_navigation(f)
 expect_identical(unlist(nav$positions[[1]]),c(2L,1L));expect_identical(unlist(nav$positions[[2]]),c(3L,4L))
 expect_identical(unlist(nav$time_labels),c("10","0","0","4.5"))
 expect_identical(nav$time_keys[[2]],nav$time_keys[[3]])
 expect_identical(serialize(f,NULL),before)
 expect_identical(unlist(VisualizationIntelligence:::.vi_frame_navigation(f,frame_order="supplied")$positions[[1]]),1:2)
 expect_null(VisualizationIntelligence:::.vi_frame_navigation(f,"frames"))
 expect_error(vi_evolution(vi_line(vi_frame_data(f,1),"x","y"),f,navigation="guess"),"arg")
 f$frame_keys$t<-as.POSIXct("2026-10-25",tz="UTC")+f$frame_keys$t
 expect_match(VisualizationIntelligence:::.vi_frame_navigation(f)$time_labels[[1]],"2026-10-25")
})


test_that("named Shiny navigation uses exact supplied roles and acknowledged current state", {
 f<-vi_prepare_frames(data.frame(policy=c("base","base","stress"),t=c(0,.25,.25),id="A",x=1,y=1:3),"t","id",scenario="policy")
 c<-vi_line(vi_frame_data(f,1),"x","y");s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,c,frames=f)
 expect_error(vi_seek(p,time=.25),"await")
 vi_seek(p,time=.25,scenario="stress");expect_identical(jsonlite::fromJSON(s$wire)$x$index,3L)
 p$frame_position<-3L
 vi_seek(p,scenario=list(policy="base"));expect_identical(jsonlite::fromJSON(s$wire)$x$index,2L)
 vi_seek(p,time=.25);expect_identical(jsonlite::fromJSON(s$wire)$x$index,3L)
 expect_error(vi_seek(p,time=0),"frame_key")
 expect_error(vi_seek(p,time=1:2),"one supplied")
 expect_error(vi_seek(p,index=1,time=.25),"without index")
 expect_error(vi_seek(p,time=.25,scenario=list(unknown="base")),"scenario")
})
