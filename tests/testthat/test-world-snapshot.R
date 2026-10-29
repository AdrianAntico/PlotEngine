capture_fixture <- function(family="line") {
 d<-data.frame(branch=rep(c("tight","wide"),each=6),t=rep(rep(c(0,7,21),each=2),2),id=rep(c("A","B"),6),x=rep(c(1,2),6),y=seq_len(12))
 f<-vi_prepare_frames(d,"t","id",scenario="branch")
 c<-vi_selection(if(family=="bar")vi_bar(vi_frame_data(f,1),"id","y") else vi_line(vi_frame_data(f,1),"x","y"),keys="id",scope="entity")
 w<-vi_evolution(c,f,playback_group="capture-linked",interval=400,height=540)
 s<-new.env();s$input<-list();s$ns<-identity;s$messages<-list();s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message
 p<-vi_proxy("plot",s,chart=w,frames=f)
 spec<-VisualizationIntelligence:::.vi_wire_read(w$jsHooks$render[[VisualizationIntelligence:::.vi_evolution_hook(w)]]$data$wire)$spec
 ack<-list(chart_id="native-engine",revision=3L,status="applied",stage="render_finished",metadata_status="current",selection=list(keys=list("node:19:character:character2:VA")),
   playback=list(id=spec$id,key=spec$keys[[4L]],index=4L,playing=FALSE,in_sync=TRUE,interval=400,loop=FALSE))
 publish<-function(a=ack){s$input$plot_vi_state<-as.character(jsonlite::toJSON(a,auto_unbox=TRUE,null="null",digits=NA));invisible(a)}
 publish();list(p=p,w=w,f=f,s=s,ack=ack,publish=publish)
}
capture_spec <- function(w)VisualizationIntelligence:::.vi_wire_read(w$jsHooks$render[[VisualizationIntelligence:::.vi_evolution_hook(w)]]$data$wire)$spec
capture_values <- function(w){s<-capture_spec(w);lapply(s$frames,function(m){o<-if(is.null(m$widget))VisualizationIntelligence:::.vi_message_widget(w,NULL)$option else m$widget$option;VisualizationIntelligence:::.vi_wire_read(VisualizationIntelligence:::.vi_live_wire(list(option=o)))$option})}
capture_display <- function(w){o<-w$x$option;for(h in w$jsHooks$render)if(identical(h$code,VisualizationIntelligence:::.vi_style_hook))o<-VisualizationIntelligence:::.vi_style_apply_r(o,attr(h,"vi_style_ops"));o}

test_that("R captures paused supplied position and selection without rebuilding observations",{
 z<-capture_fixture();before<-serialize(z$w,NULL);wire<-z$w$jsHooks$render[[VisualizationIntelligence:::.vi_evolution_hook(z$w)]]$data$wire
 out<-vi_snapshot(z$p);s<-capture_spec(out)
 expect_equal(s$index,4);expect_false(s$autoplay);expect_equal(s$interval,400)
 expect_equal(capture_values(out),capture_values(z$w),tolerance=0)
 expect_identical(serialize(z$w,NULL),before)
 expect_identical(attr(out,"vi_capture_state")$selection,z$ack$selection$keys)
 hook<-Filter(function(h)identical(h$code,VisualizationIntelligence:::.vi_snapshot_selection_hook),out$jsHooks$render)
 expect_length(hook,1);expect_identical(hook[[1]]$data$keys,z$ack$selection$keys)
 path<-tempfile(fileext=".rds");vi_save(z$p,path);opened<-vi_open(path)
 expect_equal(capture_spec(opened)$index,4);expect_equal(capture_values(opened),capture_values(out),tolerance=0)
 expect_equal(capture_spec(vi_customize(opened,title="Edited capture"))$index,4)
})

test_that("capture refuses unpainted playing pending and mismatched receipts",{
 for(field in c("playing","paint","pending","key","selection")) {
  z<-capture_fixture();a<-z$ack
  if(field=="playing")a$playback$playing<-TRUE
  if(field=="paint")a$stage<-"model_applied"
  if(field=="pending")z$p$sequence<-1L
  if(field=="key")a$playback$key<-"unsupplied"
  if(field=="selection")a$selection$keys<-list(42)
  z$publish(a);expect_error(vi_snapshot(z$p),"VI_SNAPSHOT")
 }
 z<-capture_fixture();vi_patch(z$p,list(title=list(text="Native edit")));expect_error(vi_snapshot(z$p),"VI_SNAPSHOT_RECIPE")
 expect_error(vi_snapshot(list()),"VI_SNAPSHOT")
})

test_that("presentation edits and refusal recovery keep the matching retained player",{
 z<-capture_fixture();vi_customize(z$p,title="Live retained title");expect_error(vi_snapshot(z$p),"VI_SNAPSHOT_UNSETTLED")
 a<-z$ack;a$request<-list(token=z$p$token,sequence=z$p$sequence);z$publish(a)
 out<-vi_snapshot(z$p);expect_equal(capture_display(out)$title$text,"Live retained title")
 z<-capture_fixture();original<-z$p$frame_widget;vi_customize(z$p,title="Refused title")
 a<-z$ack;a$status<-"refused";a$request<-list(token=z$p$token,sequence=z$p$sequence);z$publish(a);vi_state(z$p)
 expect_identical(z$p$frame_widget,original)
})

test_that("linked multi-view snapshots refuse divergent supplied positions",{
 a<-capture_fixture();b<-capture_fixture()
 out<-vi_snapshot(list(a$p,b$p));expect_s3_class(out,"vi_board")
 spec<-capture_spec(b$w);ack<-b$ack;ack$playback$key<-spec$keys[[5L]];ack$playback$index<-5L;b$publish(ack)
 expect_error(vi_snapshot(list(a$p,b$p)),"VI_SNAPSHOT_LINKED")
})

test_that("new frame binding retains a current editable player",{
 z<-capture_fixture();vi_bind_frames(z$p,z$f,chart=z$p$chart,playback_group="capture-linked",interval=500)
 spec<-capture_spec(z$p$frame_widget);a<-z$ack;a$playback$id<-spec$id;a$playback$key<-spec$keys[[1L]];a$playback$index<-1L;a$playback$interval<-500
 a$request<-list(token=z$p$token,sequence=z$p$sequence);z$publish(a)
 out<-vi_snapshot(z$p);expect_equal(capture_spec(out)$interval,500);expect_equal(capture_spec(out)$index,1)
})


test_that("rebinding preserves authored group and panel dimensions for restoration",{
 z<-capture_fixture();vi_bind_frames(z$p,z$f,chart=z$p$chart,interval=500)
 expect_identical(capture_spec(z$p$frame_widget)$group,"capture-linked")
 expect_equal(z$p$frame_widget$height,z$w$height)
 expect_identical(z$p$frame_widget$sizingPolicy,z$w$sizingPolicy)
})


test_that("generated bar formatters survive capture but changed scripts stay refused",{
 old_trust<-VisualizationIntelligence:::.vi_trust_enabled();vi_config(trust=FALSE)
 on.exit(vi_config(trust=old_trust),add=TRUE)
 expect_false(VisualizationIntelligence:::.vi_trust_enabled())
 z<-capture_fixture("bar");out<-vi_snapshot(z$p)
 expect_equal(capture_spec(out)$index,4);expect_equal(capture_values(out),capture_values(z$w),tolerance=0)
 z<-capture_fixture("bar")
 z$p$frame_widget$x$option$series[[1]]$label$formatter<-htmlwidgets::JS("function(){return 'untrusted replacement';}")
 expect_error(vi_snapshot(z$p),"VI_CALLBACK")
})


test_that("capture preserves an existing selection group instead of replacing it",{
 a<-capture_fixture();b<-capture_fixture()
 a$p$frame_widget$x$controls$group<-"existing-selection";b$p$frame_widget$x$controls$group<-"existing-selection"
 # Controls are restored from the supplied target frame during capture.
 for(z in list(a,b)){hook<-VisualizationIntelligence:::.vi_evolution_hook(z$p$frame_widget);m<-VisualizationIntelligence:::.vi_wire_read(z$p$frame_widget$jsHooks$render[[hook]]$data$wire);m$spec$controls$group<-"existing-selection";z$p$frame_widget$jsHooks$render[[hook]]$data$wire<-VisualizationIntelligence:::.vi_live_wire(m)}
 out<-vi_snapshot(list(a$p,b$p));expect_identical(out$link,"existing-selection")
})


test_that("composition cannot silently replace a captured view selection",{
 a<-capture_fixture();b<-capture_fixture();ack<-b$ack;ack$selection$keys<-list("node:19:character:character2:VB");b$publish(ack)
 expect_error(vi_snapshot(list(a$p,b$p)),"VI_SNAPSHOT_LINKED_SELECTION")
 expect_s3_class(vi_snapshot(list(a$p,b$p),linked_selection=FALSE),"vi_board")
})


test_that("captured responsive players retain a concrete standalone panel height",{
 a<-capture_fixture();b<-capture_fixture()
 for(z in list(a,b)){z$p$frame_widget$height<-"100%";z$p$frame_widget$sizingPolicy$defaultHeight<-540}
 out<-vi_snapshot(list(a$p,b$p));expect_identical(out$panels[[1]]$height,"540px");expect_identical(out$panels[[2]]$height,"540px")
})
