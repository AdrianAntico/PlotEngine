live_position_fixture <- function() {
 d<-data.frame(policy="wide",t=c(-.5,0,.5,1),id="A",x=c(-.5,0,.5,1),y=c(1,2,3,4))
 f<-vi_prepare_frames(d,"t","id",scenario="policy")
 w<-vi_evolution(vi_scatter(d,"x","y"),f,index=3L)
 s<-new.env();s$input<-list();s$ns<-identity;s$messages<-list()
 s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message
 p<-vi_proxy("plot",s,chart=w,frames=f)
 spec<-VisualizationIntelligence:::.vi_wire_read(w$jsHooks$render[[VisualizationIntelligence:::.vi_evolution_hook(w)]]$data$wire)$spec
 ack<-list(chart_id="engine",revision=0L,status="applied",stage="render_finished",metadata_status="current",selection=list(keys=list()),playback=list(id=spec$id,key=spec$keys[[3]],index=3L,playing=FALSE,in_sync=TRUE,interval=1000,loop=FALSE))
 publish<-function(a=ack)s$input$plot_vi_state<-as.character(jsonlite::toJSON(a,auto_unbox=TRUE,null="null",digits=NA))
 publish();list(p=p,s=s,d=d,f=f,ack=ack,publish=publish)
}
test_that("opt-in live binding follows observed typed state through reordered registries",{
 z<-live_position_fixture();before<-serialize(z$f,NULL)
 g<-vi_prepare_frames(z$d[-1,],"t","id",scenario="policy")
 vi_bind_frames(z$p,g,index=NULL)
 m<-VisualizationIntelligence:::.vi_wire_read(z$s$messages[[1]])
 expect_equal(m$spec$index,2);expect_equal(m$spec$frames[[2]]$metadata$frame$key$t,list(.5))
 expect_identical(serialize(z$f,NULL),before);expect_length(z$s$messages,1)
 z<-live_position_fixture();g<-vi_prepare_frames(z$d,"t","id",scenario="policy",frame_registry=z$d[4:1,c("policy","t")])
 vi_bind_frames(z$p,g,index=NULL);m<-VisualizationIntelligence:::.vi_wire_read(z$s$messages[[1]])
 expect_equal(m$spec$index,2)
})
test_that("missing or differently typed live state refuses before admission",{
 for(kind in c("missing","type")) {
  z<-live_position_fixture();d<-z$d
  if(kind=="missing")d<-d[d$t!=.5,] else d$t<-as.character(d$t)
  g<-vi_prepare_frames(d,"t","id",scenario="policy")
  expect_error(vi_bind_frames(z$p,g,index=NULL),"VI_UPDATE_POSITION")
  expect_identical(z$p$sequence,0L);expect_length(z$s$messages,0)
  vi_bind_frames(z$p,g,index=1L);expect_length(z$s$messages,1)
 }
})
test_that("position preservation requires paused painted settled observation",{
 for(kind in c("playing","paint","pending","style","unknown")) {
  z<-live_position_fixture();a<-z$ack
  if(kind=="playing")a$playback$playing<-TRUE
  if(kind=="paint")a$stage<-"model_applied"
  if(kind=="pending")z$p$sequence<-1L
  if(kind=="style")z$p$frame_style_pending_sequence<-1L
  if(kind=="unknown")a$playback$key<-"unknown"
  z$publish(a)
  expect_error(vi_bind_frames(z$p,z$f,index=NULL),"VI_(NAV_STATE|UPDATE_POSITION)")
  expect_length(z$s$messages,0)
 }
})
test_that("default first state and explicit empty registry states retain their contracts",{
 z<-live_position_fixture();vi_bind_frames(z$p,z$f)
 expect_equal(VisualizationIntelligence:::.vi_wire_read(z$s$messages[[1]])$spec$index,1)
 z<-live_position_fixture();g<-vi_prepare_frames(z$d[z$d$t!=.5,],"t","id",scenario="policy",frame_registry=z$d[,c("policy","t")])
 vi_bind_frames(z$p,g,index=NULL)
 m<-VisualizationIntelligence:::.vi_wire_read(z$s$messages[[1]])
 expect_equal(m$spec$index,3);expect_named(m$spec$frames[[3]]$widget$option$dataset$source,c("x","y"));expect_length(m$spec$frames[[3]]$widget$option$dataset$source$x,0);expect_length(m$spec$frames[[3]]$widget$option$dataset$source$y,0)
})
