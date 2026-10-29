motion_proxy <- function() {
 d<-data.frame(branch=rep(c("tight","wide"),each=3),t=rep(c(0,7,21),2),id="A",x=1,y=1:6)
 f<-vi_prepare_frames(d,"t","id",scenario="branch");s<-new.env();s$input<-list();s$ns<-identity;s$messages<-list();s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message
 p<-vi_proxy("plot",s,vi_line(vi_frame_data(f,1),"x","y"),frames=f)
 p$frame_collection<-"test";p$ack<-list(status="applied",playback=list(id="test",key=p$frame_keys[[5L]],playing=FALSE,in_sync=TRUE));p
}
test_that("R step and rewind reuse current scenario supplied keys",{
 p<-motion_proxy();vi_step(p);expect_identical(jsonlite::fromJSON(tail(p$session$messages,1)[[1]])$x$index,6L)
 p<-motion_proxy();vi_step(p,-1L);expect_identical(jsonlite::fromJSON(tail(p$session$messages,1)[[1]])$x$index,4L)
 p<-motion_proxy();vi_rewind(p);expect_identical(jsonlite::fromJSON(tail(p$session$messages,1)[[1]])$x$index,4L)
})
test_that("R navigation refuses pending, playing and unsupplied boundaries",{
 p<-motion_proxy();p$sequence<-1L;expect_error(vi_step(p),"VI_NAV_STATE")
 p<-motion_proxy();p$ack$playback$playing<-TRUE;expect_error(vi_rewind(p),"VI_NAV_STATE")
 p<-motion_proxy();p$ack$playback$key<-p$frame_keys[[6L]];expect_error(vi_step(p),"VI_STEP_BOUNDARY")
 p<-motion_proxy();expect_error(vi_step(p,0),"VI_STEP");expect_length(p$session$messages,0)
 p$ack$playback$key<-"unknown";expect_error(vi_rewind(p),"VI_NAV_STATE")
 p<-motion_proxy();p$ack$playback$key<-NULL;expect_error(vi_step(p),"VI_NAV_STATE")
})
