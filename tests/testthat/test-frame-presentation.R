test_that("presentation edits retain the original frame wire and bound memory", {
 d<-data.frame(t=rep(1:4,each=3),id=rep(letters[1:3],4),y=seq_len(12))
 w<-Evolution(d,"id","y",time="t",keys="id")
 original<-serialize(w,NULL);wire<-w$jsHooks$render[[2]]$data$wire
 out<-vi_customize(w,title="Published",font_family="Georgia",y_formatter="{value} kg")
 expect_identical(out$jsHooks$render[[2]]$data$wire,wire)
 hook<-out$jsHooks$render[[3]];expect_identical(hook$code,VisualizationIntelligence:::.vi_style_hook)
 ops<-attr(hook,"vi_style_ops");expect_true(length(ops)>0)
 f<-VisualizationIntelligence:::.vi_wire_read(wire)$spec$frames[[4]]$widget$option
 styled<-VisualizationIntelligence:::.vi_style_apply_r(f,ops)
 expect_identical(styled$dataset,f$dataset);expect_identical(styled$title$text,"Published")
 expect_identical(VisualizationIntelligence:::.vi_config_components(styled$yAxis)[[1]]$axisLabel$formatter,"{value} kg")
 for(i in 1:5)out<-vi_customize(out,title=paste("Edit",i))
 expect_length(out$jsHooks$render,3);expect_identical(out$jsHooks$render[[2]]$data$wire,wire)
 expect_identical(serialize(w,NULL),original)
 file<-tempfile(fileext=".rds");on.exit(unlink(file));vi_save(out,file)
 reopened<-vi_customize(vi_open(file),background="#fef3c7")
 expect_identical(reopened$jsHooks$render[[2]]$data$wire,wire)
 expect_identical(reopened$x$option$backgroundColor,"#fef3c7")
})
test_that("style overlays refuse analytical and structural edits", {
 delta<-VisualizationIntelligence:::.vi_style_delta
 expect_null(delta(list(dataset=list(source=list(x=1))),list(dataset=list(source=list(x=2)))))
 expect_null(delta(list(series=list(list(type="line",data=1))),list(series=list(list(type="bar",data=1)))))
 expect_null(delta(list(series=list(list(type="line",data=1))),list(series=list(list(type="line",data=2)))))
 expect_null(delta(list(series=list(list(type="line",data=-0))),list(series=list(list(type="line",data=0)))))
 expect_length(delta(list(title=list(text="a")),list(title=list(text="b"))),1)
})
test_that("acknowledged live collection style messages contain no frame observations", {
 d<-data.frame(t=rep(1:3,each=2),id=rep(c("a","b"),3),y=1:6)
 f<-vi_prepare_frames(d,"t","id");c<-Bars(vi_frame_data(f,1),"id","y")
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,c);vi_bind_frames(p,f)
 VisualizationIntelligence:::.vi_accept_ack(p,list(status="applied",revision=1L,chart_id="one",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id=p$frame_collection,key=p$frame_keys[[1]])))
 source<-p$frame_source;collection<-p$frame_collection
 vi_customize(p,title="Live edits",y_formatter="{value} kg")
 packet<-VisualizationIntelligence:::.vi_wire_read(s$wire)
 expect_identical(packet$op,"frame_style");expect_identical(packet$collection,collection)
 expect_null(packet$spec);expect_null(packet$widget);expect_true(nchar(s$wire)<6000)
 expect_identical(p$frame_source,source);expect_identical(p$frame_collection,collection)
 expect_identical(vi_plot_option(p$chart)$title$text,"Live edits")
 VisualizationIntelligence:::.vi_accept_ack(p,list(status="refused",revision=1L,chart_id="one",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id=collection,key=p$frame_keys[[1]])))
 expect_null(p$frame_style_pending_sequence);expect_identical(p$frame_template,c)
 vi_customize(p,title="Recovered edit");expect_identical(VisualizationIntelligence:::.vi_wire_read(s$wire)$op,"frame_style")
})

test_that("ordinary one-call constructors accept accessible supplied descriptions", {
 d<-data.frame(x=c("a","b"),y=c(1,2))
 for(fn in list(Bars,Lines,Areas,Points)) {
  c<-fn(d,"x","y",description="Caller supplied analytical description")
  expect_identical(vi_plot_option(c)$aria$label$description,"Caller supplied analytical description")
  c<-vi_customize(c,description="Revised description")
  expect_identical(vi_plot_option(c)$aria$label$description,"Revised description")
 }
})

test_that("tabular optional scene fields admit omission without weakening identities", {
 nodes<-data.frame(id=c("a","b"),group=c("child",NA),label=c("Input",NA))
 groups<-data.frame(id=c("root","child"),parent=c(NA,"root"))
 before<-serialize(list(nodes,groups),NULL)
 c<-Scene(nodes,data.frame(source="a",target="b"),groups=groups)
 expect_s3_class(c,"vi_chart");expect_identical(serialize(list(nodes,groups),NULL),before)
 bad<-nodes;bad$id[1]<-NA;expect_error(Scene(bad,groups=groups),"id")
 groups$parent[2]<-"missing";expect_error(Scene(nodes,groups=groups),"parent")
 groups$parent<-c("child","root");expect_error(Scene(nodes,groups=groups),"cycle")
})

test_that("widget hooks keep compact design edits when later events require full binding", {
 d<-data.frame(t=rep(c(0,3),each=2),id=rep(c("a","b"),2),value=1:4)
 w<-Evolution(d,"id","value",time="t",keys="id")
 dark<-vi_design_apply(w,vi_design(mode="dark",colors="#38bdf8"))
 expect_identical(dark$jsHooks$render[[2]]$data$wire,w$jsHooks$render[[2]]$data$wire)
 expect_length(dark$jsHooks$render,3)
 out<-vi_customize(dark,on_hover=htmlwidgets::JS("function(p){window.hover=p.value;}"))
 message<-VisualizationIntelligence:::.vi_wire_read(out$jsHooks$render[[2]]$data$wire)
 for(f in message$spec$frames)if(!is.null(f$widget)) {
  expect_identical(f$widget$controls$theme,"vi-dark")
  expect_identical(f$widget$option$backgroundColor,"#0f172a")
 }
 expect_length(out$jsHooks$render,2)
})
