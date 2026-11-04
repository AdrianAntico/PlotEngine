# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("saved mapped players edit supplied data with current styling and identities", {
 d<-data.frame(t=rep(c(0,2,7),each=2),id=rep(c("A","B"),3),x=rep(c(-0,1.0000000000000002),3),y=1:6)
 template<-.pe_family_engines$Points(d[1:2,],"x","y",native=list(animation=FALSE))
 p<-vi_evolution(template,d,time="t",keys="id",interval=700,loop=TRUE)
 path<-tempfile(fileext=".rds");vi_save(p,path);opened<-vi_open(path)
 styled<-vi_customize(opened,title="Revised",palette=c("#123456","#abcdef"))
 changed<-d;changed$y[6]<-6.9
 edited<-vi_evolution(styled,changed,interval=250)
 read<-function(x){h<-getFromNamespace(".vi_evolution_hook","PlotEngine")(x);getFromNamespace(".vi_wire_read","PlotEngine")(x$jsHooks$render[[h]]$data$wire)$spec}
 spec<-read(edited)
 expect_identical(spec$interval,250L);expect_true(spec$loop)
 expect_identical(spec$frames[[3]]$metadata$frame$entity_index,list(0L,1L))
 expect_identical(attr(edited,"vi_evolution_recipe")$chart$specification$configuration$title,"Revised")
 expect_identical(d$y,1:6);expect_identical(opened$x,p$x)
 expect_identical(attr(edited,"vi_evolution_recipe")$roles$keys,"id")
 again<-tempfile(fileext=".rds");vi_save(edited,again);expect_identical(vi_open(again),edited)
})

test_that("timing and authored position edits preserve the existing frame wire", {
 d<-data.frame(t=1:3,id="A",x=1,y=1:3)
 p<-vi_evolution(.pe_family_engines$Points(d[1,],"x","y"),d,time="t",keys="id")
 edited<-vi_evolution(p,interval=200,show_controls=FALSE,index=3)
 hook<-getFromNamespace(".vi_evolution_hook","PlotEngine")(edited)
 spec<-getFromNamespace(".vi_wire_read","PlotEngine")(edited$jsHooks$render[[hook]]$data$wire)$spec
 expect_identical(spec$interval,200L);expect_false(spec$show_controls);expect_equal(spec$index,3)
 expect_true(!is.null(edited$x$controls));expect_null(spec$frames[[3]]$widget)
 expect_true(!is.null(spec$frames[[1]]$widget))
 attach<-Filter(function(h)identical(h$code,"function(el,x,data){PlotEngine.attach(el,x.controls,data);}"),edited$jsHooks$render)[[1]]
 expect_identical(attach$data,spec$frames[[3]]$metadata)
 legacy<-p;attr(legacy,"vi_evolution_recipe")<-NULL
 expect_s3_class(vi_evolution(legacy,interval=500),"plotengine")
 expect_error(vi_evolution(legacy,d),"VI_EVOLUTION_EDIT")
 expect_error(vi_evolution(p,interval=0),"interval")
 expect_error(vi_evolution(p,time="new"),"replacement frames")
})

test_that("compositions edit only players without copying a full collection", {
 d<-data.frame(t=rep(1:50,each=2),id=rep(c("A","B"),50),x=rep(1:2,50),y=seq_len(100))
 p<-vi_evolution(.pe_family_engines$Points(d[1:2,],"x","y"),d,time="t",keys="id")
 recipe<-attr(p,"vi_evolution_recipe")
 expect_identical(nrow(recipe$chart$prepared$data),2L)
 expect_false(any(c("frames","data","prepared")%in%names(recipe)))
 static<-vi_widget(.pe_family_engines$Points(d[1:2,],"x","y"))
 board<-vi_board(list(static,p))
 edited<-vi_evolution(board,interval=250)
 expect_identical(edited$panels[[1]]$widget,board$panels[[1]]$widget)
 expect_identical(attr(edited$panels[[2]]$widget,"vi_evolution_recipe")$settings$interval,250)
 expect_error(vi_evolution(vi_board(list(static)),interval=250),"no|existing")
})

test_that("saved process players reuse supplied relationship structures and current styling", {
 old_trust<-PlotEngine:::.vi_trust_enabled();vi_config(trust=FALSE);on.exit(vi_config(trust=old_trust))
 nodes<-data.frame(t=rep(1:2,each=2),id=rep(c("A","B"),2),x=c(0,1,0,2),y=c(0,0,0,1),origin="simulated")
 links<-data.frame(t=1:2,id="edge",from="A",to="B")
 supplied<-function(n)vi_prepare_relationship_frames(vi_prepare_frames(n,"t","id",state_kind="origin"),vi_prepare_frames(links,"t","id"),"from","to")
 frames<-supplied(nodes);before<-serialize(frames,NULL)
 player<-vi_evolution(vi_process_scene(frames,transition=FALSE),frames)
 file<-tempfile(fileext=".rds");vi_save(player,file)
 opened<-vi_customize(vi_open(file),title="Revised process",palette="#123456")
 nodes$x[4]<-2.5;changed<-supplied(nodes)
 edited<-vi_evolution(opened,changed,index=2)
 recipe<-attr(edited,"vi_evolution_recipe")
 expect_s3_class(recipe$chart,"vi_process_scene")
 expect_identical(edited$x$option$title$text,"Revised process")
 se<-Filter(function(s)identical(s$id,"vi-scene-nodes"),edited$x$option$series)[[1]]
 expect_identical(se$data[[2]]$value[[1]],2.5)
 expect_identical(recipe$chart$metadata$identities$nodes$id,c("A","B"))
 expect_identical(serialize(frames,NULL),before)
 expect_null(recipe$chart$scene$frames)
 expect_error(vi_evolution(opened,nodes),"supplied node/relationship frames")
 inventory<-attr(player,"vi_message_callbacks");expect_gt(length(inventory),0)
 replace<-function(x,path){if(!length(path))return(htmlwidgets::JS("function(){return 'changed';}"));x[[path[[1L]]]]<-replace(x[[path[[1L]]]],path[-1L]);x}
 bad<-player;bad$x<-replace(bad$x,inventory[[1]]$path)
 expect_error(vi_customize(bad,title="Unsafe"),"VI_CALLBACK")
 expect_false(PlotEngine:::.vi_trust_enabled())
})

test_that("experience guidance is shared catalog data with no analytical inference", {
 guide<-vi_discover()
 expect_identical(vapply(guide$experience_choices,`[[`,"","kind"),c("static","interactive","timeline","scenario_comparison","linked_views"))
 expect_match(guide$experience_limits,"No observation scans")
 expect_match(guide$experience_choices[[2]]$r,"vi_select\\(proxy")
})
