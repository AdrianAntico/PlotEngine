# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("presentation edits retain the original frame wire and bound memory", {
 d<-data.frame(t=rep(1:4,each=3),id=rep(letters[1:3],4),y=seq_len(12))
 w<-Evolution(d,"id","y",time="t",keys="id")
 original<-serialize(w,NULL);wire<-w$jsHooks$render[[2]]$data$wire
 out<-vi_customize(w,title="Published",font_family="Georgia",y_formatter="{value} kg")
 expect_identical(out$jsHooks$render[[2]]$data$wire,wire)
 hook<-out$jsHooks$render[[3]];expect_identical(hook$code,PlotEngine:::.vi_style_hook)
 ops<-attr(hook,"vi_style_ops");expect_true(length(ops)>0)
 f<-PlotEngine:::.vi_wire_read(wire)$spec$frames[[4]]$widget$option
 styled<-PlotEngine:::.vi_style_apply_r(f,ops)
 expect_identical(styled$dataset,f$dataset);expect_identical(styled$title$text,"Published")
 expect_identical(PlotEngine:::.vi_config_components(styled$yAxis)[[1]]$axisLabel$formatter,"{value} kg")
 for(i in 1:5)out<-vi_customize(out,title=paste("Edit",i))
 expect_length(out$jsHooks$render,3);expect_identical(out$jsHooks$render[[2]]$data$wire,wire)
 expect_identical(serialize(w,NULL),original)
 file<-tempfile(fileext=".rds");on.exit(unlink(file));vi_save(out,file)
 reopened<-vi_customize(vi_open(file),background="#fef3c7")
 expect_identical(reopened$jsHooks$render[[2]]$data$wire,wire)
 expect_identical(reopened$x$option$backgroundColor,"#fef3c7")
})
test_that("style overlays refuse analytical and structural edits", {
 delta<-PlotEngine:::.vi_style_delta
 expect_null(delta(list(dataset=list(source=list(x=1))),list(dataset=list(source=list(x=2)))))
 expect_null(delta(list(series=list(list(type="line",data=1))),list(series=list(list(type="bar",data=1)))))
 expect_null(delta(list(series=list(list(type="line",data=1))),list(series=list(list(type="line",data=2)))))
 expect_null(delta(list(series=list(list(type="line",data=-0))),list(series=list(list(type="line",data=0)))))
 expect_length(delta(list(title=list(text="a")),list(title=list(text="b"))),1)
})
test_that("acknowledged live collection style messages contain no frame observations", {
 d<-data.frame(t=rep(1:3,each=2),id=rep(c("a","b"),3),y=1:6)
 f<-vi_prepare_frames(d,"t","id");c<-.pe_family_engines$Bars(vi_frame_data(f,1),"id","y")
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,c);vi_bind_frames(p,f)
 PlotEngine:::.vi_accept_ack(p,list(status="applied",revision=1L,chart_id="one",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id=p$frame_collection,key=p$frame_keys[[1]])))
 source<-p$frame_source;collection<-p$frame_collection
 vi_customize(p,title="Live edits",y_formatter="{value} kg")
 packet<-PlotEngine:::.vi_wire_read(s$wire)
 expect_identical(packet$op,"frame_style");expect_identical(packet$collection,collection)
 expect_null(packet$spec);expect_null(packet$widget);expect_true(nchar(s$wire)<6000)
 expect_identical(p$frame_source,source);expect_identical(p$frame_collection,collection)
 expect_identical(vi_plot_option(p$chart)$title$text,"Live edits")
 PlotEngine:::.vi_accept_ack(p,list(status="refused",revision=1L,chart_id="one",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id=collection,key=p$frame_keys[[1]])))
 expect_null(p$frame_style_pending_sequence);expect_identical(p$frame_template,c)
 vi_customize(p,title="Recovered edit");expect_identical(PlotEngine:::.vi_wire_read(s$wire)$op,"frame_style")
})

test_that("ordinary one-call constructors accept accessible supplied descriptions", {
 d<-data.frame(x=c("a","b"),y=c(1,2))
 for(fn in list(.pe_family_engines$Bars,.pe_family_engines$Lines,.pe_family_engines$Areas,.pe_family_engines$Points)) {
  c<-fn(d,"x","y",AriaStyle=AriaStyle(enabled=TRUE,label=AriaLabelStyle(description="Caller supplied analytical description")))
  expect_identical(vi_plot_option(c)$aria$label$description,"Caller supplied analytical description")
  c<-Update(c,AriaStyle=AriaStyle(label=AriaLabelStyle(description="Revised description")))
  expect_identical(vi_plot_option(c)$aria$label$description,"Revised description")
 }
})

test_that("tabular optional scene fields admit omission without weakening identities", {
 nodes<-data.frame(id=c("a","b"),group=c("child",NA),label=c("Input",NA))
 groups<-data.frame(id=c("root","child"),parent=c(NA,"root"))
 before<-serialize(list(nodes,groups),NULL)
 c<-.pe_family_engines$Scene(nodes,data.frame(source="a",target="b"),groups=groups)
 expect_s3_class(c,"vi_chart");expect_identical(serialize(list(nodes,groups),NULL),before)
 bad<-nodes;bad$id[1]<-NA;expect_error(.pe_family_engines$Scene(bad,groups=groups),"id")
 groups$parent[2]<-"missing";expect_error(.pe_family_engines$Scene(nodes,groups=groups),"parent")
 groups$parent<-c("child","root");expect_error(.pe_family_engines$Scene(nodes,groups=groups),"cycle")
})

test_that("widget hooks keep compact design edits when later events require full binding", {
 d<-data.frame(t=rep(c(0,3),each=2),id=rep(c("a","b"),2),value=1:4)
 w<-Evolution(d,"id","value",time="t",keys="id")
 dark<-vi_design_apply(w,vi_design(mode="dark",colors="#38bdf8"))
 expect_identical(dark$jsHooks$render[[2]]$data$wire,w$jsHooks$render[[2]]$data$wire)
 expect_length(dark$jsHooks$render,3)
 out<-vi_customize(dark,on_hover=htmlwidgets::JS("function(p){window.hover=p.value;}"))
 message<-PlotEngine:::.vi_wire_read(out$jsHooks$render[[2]]$data$wire)
 for(f in message$spec$frames)if(!is.null(f$widget)) {
  expect_identical(f$widget$controls$theme,"vi-dark")
  expect_identical(f$widget$option$backgroundColor,"#0f172a")
 }
 expect_length(out$jsHooks$render,2)
})

test_that("responsive defaults contain axis names and retain explicit native layouts", {
 d<-data.frame(x=c("a","b"),y=c(1,2))
 c<-vi_plot_option(.pe_family_engines$Bars(d,"x","y",AxisStyle=AxisStyle(axis="y",axisLabel=AxisLabelStyle(formatter="{value} very long units"))))
 expect_false(c$grid$containLabel);expect_identical(c$grid$outerBoundsContain,"all")
 expect_true(all(vapply(c$media,function(m){g<-PlotEngine:::.vi_object_merge(c$grid,if(is.null(m$option$grid))list()else m$option$grid);identical(g$outerBoundsContain,"all")&&!g$containLabel},logical(1))))
 explicit<-list(grid=list(left=91,containLabel=TRUE,outerBoundsMode="none"))
 c<-vi_plot_option(.pe_family_engines$Bars(d,"x","y",GridStyle=GridStyle(left=91,containLabel=TRUE,outerBoundsMode="none")))
 expect_true(c$grid$containLabel);expect_identical(c$grid$outerBoundsMode,"none")
 expect_true(all(vapply(c$media,function(m){g<-PlotEngine:::.vi_object_merge(c$grid,if(is.null(m$option$grid))list()else m$option$grid);identical(g$left,91)&&isTRUE(g$containLabel)&&identical(g$outerBoundsMode,"none")},logical(1))))
 designed<-vi_plot_option(vi_design_apply(.pe_family_engines$Bars(d,"x","y"),vi_design(mode="dark")))
 expect_identical(designed$grid$outerBoundsContain,"all");expect_false(designed$grid$containLabel)
 expect_equal(designed$media[[2]]$option$grid$left,4)
})

test_that("registered designs follow changing supplied groups and empty frames", {
 d<-data.frame(t=c(1L,1L,2L,2L,2L),id=letters[1:5],x=c(0,1,0,1,2),y=c(1,2,3,4,5),series=c("A","B","C","D","E"))
 f<-vi_prepare_frames(d,"t","id",frame_registry=data.frame(t=1:3))
 r<-vi_design_register(vi_design_registry(),"review",list(mode="dark"))
 chart<-vi_design_apply(vi_line(vi_frame_data(f,1),"x","y",group="series"),"review",r)
 before<-serialize(f,NULL);w<-vi_evolution(chart,f)
 spec<-PlotEngine:::.vi_wire_read(w$jsHooks$render[[2]]$data$wire)$spec
 second<-spec$frames[[2]]$widget$option;empty<-spec$frames[[3]]$widget$option
 expect_identical(vapply(second$series,`[[`,"","name"),c("C","D","E"))
 expect_identical(vapply(second$series,function(s)s$data[[1]][[2]],numeric(1)),c(3,4,5))
 expect_length(empty$series,1);expect_length(empty$series[[1]]$data,0)
 expect_identical(second$backgroundColor,"#0f172a");expect_identical(serialize(f,NULL),before)
 spec<-vi_spec("vi_line","counts",mapping=list(x="x",y="y",group="series"),frames=list(data_ref="counts",time="t",keys="id"),design="review")
 expect_s3_class(vi_spec_render(spec,list(counts=d),designs=r),"htmlwidget")
})

test_that("live replacement data refreshes generated group styles through the same lifecycle", {
 d<-data.frame(x=c(0,1),y=c(1,2),series=c("A","B"))
 chart<-vi_design_apply(vi_line(d,"x","y",group="series"),vi_design(mode="dark"))
 session<-new.env();session$input<-list();session$ns<-identity;session$sendCustomMessage<-function(type,message)session$wire<-message
 proxy<-vi_proxy("plot",session,chart)
 supplied<-data.frame(x=c(0,1,2),y=c(3,4,5),series=c("C","D","E"))
 vi_update(proxy,data=supplied)
 msg<-PlotEngine:::.vi_wire_read(session$wire)
 expect_identical(vapply(msg$widget$option$series,`[[`,"","name"),c("C","D","E"))
 expect_identical(msg$widget$option$backgroundColor,"#0f172a")
 expect_identical(msg$widget$controls$theme,"vi-dark")
 expect_identical(proxy$chart$prepared$data$y,supplied$y)
})

test_that("merged title wrapping distinguishes semantic defaults from authored native overrides", {
 d<-data.frame(x=c("a","b"),y=c(1,2))
 c<-PlotOption(.pe_family_engines$Bars(d,"x","y"))
 # Generated responsive wrapping remains a default; no historical fixed pixel
 # measure is part of the replacement public API.
 expect_true(any(vapply(c$media,function(m)identical(m$option$title$textStyle$overflow,"break"),logical(1))))
 c<-PlotOption(.pe_family_engines$Bars(d,"x","y",TitleStyle=TitleStyle(textStyle=TitleTextStyle(width=144,overflow="truncate"))))
 root<-.vi_config_components(c$title)[[1L]]
 expect_equal(root$textStyle$width,144)
 for(m in c$media) {
  parts<-.vi_config_components(m$option$title)
  shown<-.vi_object_merge(root,if(length(parts))parts[[1L]] else list())
  expect_equal(shown$textStyle$width,144);expect_identical(shown$textStyle$overflow,"truncate")
 }
})

test_that("responsive presentation changes remain compact without admitting media data or queries", {
 delta<-PlotEngine:::.vi_style_delta
 a<-list(media=list(list(query=list(maxWidth=420),option=list(grid=list(top=80)))))
 b<-a;b$media[[1]]$option$grid$top<-100
 expect_length(delta(a,b),1)
 b<-a;b$media[[1]]$query$maxWidth<-500;expect_null(delta(a,b))
 b<-a;b$media[[1]]$option$dataset<-list(source=list(y=1));expect_null(delta(a,b))
 d<-data.frame(t=rep(1:2,each=2),id=rep(c("a","b"),2),y=1:4)
 f<-vi_prepare_frames(d,"t","id");chart<-.pe_family_engines$Bars(vi_frame_data(f,1),"id","y")
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,chart);vi_bind_frames(p,f)
 PlotEngine:::.vi_accept_ack(p,list(status="applied",revision=1L,chart_id="one",metadata_status="current",request=list(token=p$token,sequence=p$sequence),playback=list(id=p$frame_collection,key=p$frame_keys[[1]])))
 vi_design_apply(p,vi_design(mode="dark",colors="#38bdf8"))
 expect_identical(PlotEngine:::.vi_wire_read(s$wire)$op,"frame_style")
})
