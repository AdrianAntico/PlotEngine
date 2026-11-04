# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
player_packet<-function(w)PlotEngine:::.vi_wire_read(w$jsHooks$render[[which(vapply(w$jsHooks$render,function(h)!is.null(h$data$wire),logical(1)))[1L]]]$data$wire)

test_that("automatic feedback placement is bounded deterministic and preserves source",{
 d<-data.frame(id=c("a","b","c","d"),label=c("Prepared inputs","Model output","Analytical result","Next stage"))
 edges<-data.frame(id=c("ab","bc","cb","cd","cc"),source=c("a","b","c","c","c"),target=c("b","c","b","d","c"))
 before<-serialize(list(d,edges),NULL)
 chart<-.pe_family_engines$Scene(d,edges)
 nodes<-chart$option$series[[which(vapply(chart$option$series,function(s)s$id=="vi-scene-nodes",logical(1)))]]$data
 x<-vapply(nodes,function(r)r$value[[1]],numeric(1));expect_lt(max(x),500)
 layers<-PlotEngine:::.vi_scene_assign_layers
 rows<-lapply(seq_len(nrow(edges)),function(i)as.list(edges[i,]))
 expect_identical(layers(d$id,rows),layers(d$id,rev(rows)))
 expect_equal(unname(layers(c("a","b"),list(list(source="a",target="b"),list(source="b",target="a")))),c(0,1))
 expect_identical(serialize(list(d,edges),NULL),before)
})
test_that("post-bound restyling updates every frame and retains exact values and JS",{
 d<-data.frame(t=c(0,0,3,3),id=c("A","B","A","B"),y=c(1,1+.Machine$double.eps,2,3))
 w<-Evolution(d,"id","y",time="t",keys="id",on_click=htmlwidgets::JS("function(p){window.before=p.value;}"))
 original<-serialize(w,NULL)
 dark<-vi_design_apply(w,vi_design(mode="dark",colors="#38bdf8"))
 out<-vi_customize(dark,title="Restyled",font_family="Georgia",padding=32,on_hover=htmlwidgets::JS("function(p){window.after=p.value;}"))
 expect_identical(out$x$option$backgroundColor,"#0f172a");expect_identical(out$x$option$textStyle$fontFamily,"Georgia")
 a<-player_packet(out);b<-player_packet(w)
 expect_identical(a$spec$keys,b$spec$keys);expect_identical(a$spec$navigation,b$spec$navigation)
 expect_identical(a$spec$frames[[2]]$metadata,b$spec$frames[[2]]$metadata)
 expect_equal(a$spec$frames[[2]]$widget$option$dataset,b$spec$frames[[2]]$widget$option$dataset)
 expect_identical(a$spec$frames[[2]]$widget$option$title$text,"Restyled")
 expect_length(a$spec$frames[[2]]$widget$controls$on,2)
 expect_s3_class(a$spec$frames[[2]]$widget$controls$on[[1]]$handler,"JS_EVAL")
 expect_identical(serialize(w,NULL),original)
})
test_that("named customization maps all ordinary display leaves",{
 d<-data.frame(x=c("A","B"),y=c(1,2))
 board<-.pe_display_engine(.pe_family_engines$Bars(d,"x","y"),.pe_family_engines$Pie(d,"x","y"),columns=2)
 revised<-vi_customize(board,font_family="Georgia",title="Shared presentation")
 expect_true(all(vapply(revised$panels,function(p)p$widget$x$option$textStyle$fontFamily=="Georgia",logical(1))))
 tabs<-vi_tabs(list(board,.pe_family_engines$Lines(d,"x","y")))
 revised<-vi_customize(tabs,background="#123456")
 expect_identical(revised$widgets[[2]]$x$option$backgroundColor,"#123456")
 expect_false(identical(board$panels[[1]]$widget$x$option$title$text,"Shared presentation"))
})
test_that("editable save and spec JSON reopen through the same lifecycle",{
 d<-data.frame(x=c("A","B"),y=c(1,1+.Machine$double.eps))
 a<-.pe_family_engines$Bars(d,"x","y",orientation="horizontal")
 f<-tempfile(fileext=".rds");on.exit(unlink(f))
 vi_save(a,f);b<-vi_open(f)
 expect_identical(a$specification,b$specification)
 expect_equal(a$prepared,b$prepared,tolerance=0)
 expect_identical(vi_plot_option(a),vi_plot_option(b))
 expect_error(vi_save(a,f),"exists");expect_s3_class(vi_customize(b,title="Reopened"),"vi_visualization")
 s<-vi_spec("Bars","supplied",mapping=list(XVar="x",YVar="y"))
 text<-vi_spec_export(s);expect_false(grepl("1.0000000000000002",text,fixed=TRUE))
 parsed<-vi_spec_import(text)
 expect_s3_class(vi_spec_render(parsed,list(supplied=d)),"htmlwidget")
 expect_error(vi_spec_import('{"contract":"unknown"}'),"SPEC")
})

test_that("common named formatting respects physical axes and native overrides",{
 d<-data.frame(x=c("A","B"),y=c(1,2))
 a<-vi_plot_option(.pe_family_engines$Bars(d,"x","y",orientation="horizontal",x_formatter="{value} kg",labels=TRUE,label_overlap=TRUE,label_width=70))
 axes<-PlotEngine:::.vi_config_components
 expect_identical(axes(a$xAxis)[[1]]$axisLabel$formatter,"{value} kg")
 expect_true(a$series[[1]]$labelLayout$hideOverlap);expect_equal(a$series[[1]]$label$width,70)
 b<-vi_customize(.pe_family_engines$Bars(d,"x","y"),y_formatter="{value}%",native=list(yAxis=list(axisLabel=list(formatter="explicit"))))
 expect_identical(axes(vi_plot_option(b)$yAxis)[[1]]$axisLabel$formatter,"explicit")
 f<-data.frame(x=c(0,1,0,1),y=c(0,0,1,1),z=c(0,.25,.5,1))
 surface<-vi_customize(.pe_family_engines$Surface3D(f,"x","y","z",z_formatter="{value} m"),z_label="Supplied",z_min=-1,z_max=2)
 expect_identical(axes(surface$option$zAxis3D)[[1]]$name,"Supplied")
 expect_identical(axes(surface$option$zAxis3D)[[1]]$axisLabel$formatter,"{value} m")
 expect_equal(axes(surface$option$zAxis3D)[[1]]$min,-1)
 expect_error(vi_customize(.pe_family_engines$Pie(d,"x","y"),x_formatter="{value}"),"matching axis")
})
test_that("bound live collection customization updates every future frame",{
 d<-data.frame(t=c(0,0,3,3),id=c("A","B","A","B"),y=c(1,2,3,4))
 f<-vi_prepare_frames(d,"t","id");chart<-.pe_family_engines$Bars(vi_frame_data(f,1),"id","y")
 session<-new.env();session$input<-list();session$ns<-identity;session$wire<-NULL;session$sendCustomMessage<-function(type,message)session$wire<-message
 proxy<-vi_proxy("plot",session,chart);vi_bind_frames(proxy,f,interval=230,loop=TRUE)
 vi_customize(proxy,title="All future states",y_formatter="{value}%",font_family="Georgia")
 packet<-PlotEngine:::.vi_wire_read(session$wire)
 expect_identical(packet$op,"frames");expect_equal(packet$spec$interval,230);expect_true(packet$spec$loop)
 for(m in packet$spec$frames)expect_identical(m$widget$option$title$text,"All future states")
 vi_design_apply(proxy,vi_design(mode="dark",colors="#38bdf8"))
 packet<-PlotEngine:::.vi_wire_read(session$wire)
 expect_identical(packet$spec$frames[[2]]$widget$option$backgroundColor,"#0f172a")
 expect_identical(packet$spec$keys,as.list(PlotEngine:::.vi_frame_keys(f)))
})
test_that("validator accepts the same explicit design registry as rendering",{
 r<-vi_design_register(vi_design_registry(),"team",list(mode="dark"))
 s<-vi_spec("Bars","d",mapping=list(XVar="x",YVar="y"),design="team")
 expect_true(vi_spec_validate(s,data=list(d=data.frame(x="A",y=1)),designs=r))
 expect_error(vi_spec_validate(vi_spec_modify(s,design="missing"),designs=r),"Unknown design")
})

test_that("semantic and explicit scientific colors survive registered designs",{
 d<-data.frame(x=c(0,1),y=c(1,2),xend=c(1,2),yend=c(2,3))
 a<-vi_design_apply(vi_scatter(d,"x","y"),vi_design(colors="#b45309"))
 expect_identical(vi_plot_option(a)$series[[1]]$itemStyle$color,"#b45309")
 b<-vi_design_apply(vi_vector_field(d,"x","y","xend","yend",color="#b45309"),vi_design(colors="#185c74"))
 expect_identical(b$option$series[[1]]$lineStyle$color,"#b45309")
 expect_identical(b$option$series[[1]]$data[[1]]$coords,list(list(0,1),list(1,2)))
})
test_that("scientific frame specs compile only the selected supplied grid",{
 d<-data.frame(t=rep(c(0,3),each=4),id=rep(1:4,2),x=rep(c(0,1,0,1),2),y=rep(c(0,0,1,1),2),z=c(0,.25,.5,1,0,.5,1,2))
 s<-vi_spec("Surface3D","field",mapping=list(x="x",y="y",z="z"),frames=list(data_ref="field",time="t",keys="id"),style=list(mode="dark"))
 w<-vi_spec_render(s,list(field=d))
 packet<-player_packet(w)
 expect_s3_class(w,"htmlwidget");expect_length(w$x$option$series[[1]]$data[,1],4)
 expect_length(packet$spec$frames,2);expect_equal(packet$spec$frames[[2]]$widget$option$series[[1]]$data[[4]][[3]],2)
})

test_that("mixed primary and secondary formatters stay separate",{
 d<-data.frame(x=c("A","B"),y=c(10,20),rate=c(.1,.2))
 a<-vi_plot_option(.pe_family_engines$Bars(d,"x","y",layers=list(vi_layer("rate",type="line",axis="right")),y_formatter="{value} orders",secondary_formatter="{value} ratio"))
 axes<-PlotEngine:::.vi_config_components(a$yAxis)
 expect_identical(axes[[1]]$axisLabel$formatter,"{value} orders")
 expect_identical(axes[[2]]$axisLabel$formatter,"{value} ratio")
})

test_that("explicit presentation intent survives native and retained materialization",{
 d<-data.frame(x=c(0,1),y=c(1,2),xend=c(1,2),yend=c(2,3))
 a<-vi_render(vi_vector_field(d,"x","y","xend","yend",color="#b45309"))
 expect_identical(vi_design_apply(a,vi_design(colors="#185c74"))$x$option$series[[1]]$lineStyle$color,"#b45309")
 b<-vi_widget(.pe_family_engines$Bars(d,"x","y",palette="#b45309"))
 expect_identical(vi_design_apply(b,vi_design(colors="#185c74"))$x$option$series[[1]]$itemStyle$color,"#b45309")
})

test_that("shared specs update an existing live frame collection through public binding",{
 d<-data.frame(t=c(0,0,3,3),id=c("A","B","A","B"),y=c(1,2,3,4))
 session<-new.env();session$input<-list();session$ns<-identity;session$wire<-NULL;session$sendCustomMessage<-function(type,message)session$wire<-message
 proxy<-vi_proxy("plot",session,.pe_family_engines$Bars(d[1:2,],"id","y"))
 s<-vi_spec("Bars","d",mapping=list(XVar="id",YVar="y"),args=list(title="Spec states"),frames=list(data_ref="d",time="t",keys="id",interval=230))
 vi_spec_update(proxy,s,list(d=d))
 packet<-PlotEngine:::.vi_wire_read(session$wire)
 expect_identical(packet$op,"frames");expect_equal(packet$spec$interval,230)
 expect_identical(packet$spec$frames[[2]]$widget$option$title$text,"Spec states")
 expect_equal(unlist(packet$spec$frames[[2]]$widget$option$dataset$source$y),c(3,4))
 expect_identical(vi_spec_inspect(s)$binding,"unbound specification")
 expect_identical(vi_spec_inspect(s)$update_api,"vi_spec_update")
})

test_that("combined font and formatter edits persist across process frame identity replay",{
 d<-data.frame(t=rep(c(0,3),each=2),id=rep(c("A","B"),2),x=rep(c(0,100),2),y=20,value=1:4)
 f<-vi_prepare_frames(d,"t","id")
 scene<-vi_customize(.pe_family_engines$Scene(f),labels=FALSE,font_family="Georgia")
 rebuilt<-PlotEngine:::.vi_frame_chart(scene,f,2)
 i<-which(vapply(rebuilt$option$series,function(s)s$id=="vi-scene-nodes",logical(1)))
 expect_identical(rebuilt$option$series[[i]]$data[[1]]$viKey,PlotEngine:::.vi_entity_keys(d[1,,drop=FALSE],"id","node")[[1]])
 expect_false(is.null(rebuilt$metadata));expect_false(rebuilt$scene$native_data_override)
 chart<-vi_customize(.pe_family_engines$Bars(d[1:2,],"id","value"),font_family="Georgia",y_formatter="{value} units")
 axes<-PlotEngine:::.vi_config_components(vi_plot_option(chart)$yAxis)
 expect_identical(axes[[1]]$axisLabel$formatter,"{value} units")
 expect_identical(axes[[1]]$axisLabel$fontFamily,"Georgia")
})

test_that("sparse GL formatting does not freeze semantic colors or lose bounds",{
 d<-data.frame(x=c(0,1,0,1),y=c(0,0,1,1),z=c(0,.25,.5,1))
 a<-.pe_family_engines$Surface3D(d,"x","y","z",zlim=c(-1,3),z_formatter="{value} m")
 b<-vi_design_apply(a,vi_design(mode="dark"))
 b<-vi_customize(b,z_label="Supplied",font_family="Georgia")
 c<-vi_design_apply(b,vi_design(mode="light"))
 axis<-PlotEngine:::.vi_config_components
 expect_identical(axis(b$option$zAxis3D)[[1]]$nameTextStyle$color,"#f1f5f9")
 expect_identical(axis(c$option$zAxis3D)[[1]]$nameTextStyle$color,"#14253d")
 expect_equal(axis(c$option$zAxis3D)[[1]]$min,-1);expect_equal(axis(c$option$zAxis3D)[[1]]$max,3)
 expect_identical(axis(c$option$zAxis3D)[[1]]$axisLabel$formatter,"{value} m")
 expect_identical(c$option$series[[1]]$data,a$option$series[[1]]$data)
})

test_that("combined native label width and visibility keep both requests",{
 a<-vi_customize(.pe_family_engines$Scene(data.frame(id=c("A","B")),data.frame(source="A",target="B")),labels=FALSE,label_width=60,font_family="Georgia")
 nodes<-a$option$series[[which(vapply(a$option$series,function(s)s$id=="vi-scene-nodes",logical(1)))]]
 expect_false(nodes$itemPayload$labelShow);expect_equal(nodes$itemPayload$labelWidth,60)
 expect_match(nodes$itemPayload$font,"Georgia",fixed=TRUE)
})

test_that("ready distinguishes queued models and actual collection acknowledgements",{
 d<-data.frame(t=c(0,3),id=c("A","A"),y=c(1,2));f<-vi_prepare_frames(d,"t","id")
 session<-new.env();session$input<-list();session$ns<-identity;session$sendCustomMessage<-function(type,message)NULL
 p<-vi_proxy("plot",session,.pe_family_engines$Bars(d[1,,drop=FALSE],"id","y"))
 expect_false(vi_ready(p));vi_bind_frames(p,f);expect_false(vi_ready(p))
 session$input$plot_vi_state<-jsonlite::toJSON(list(status="applied",stage="model_applied",chart_id="actual",revision=1,metadata_status="current",playback=list(id=p$frame_collection,key=p$frame_keys[[1]],index=1)),auto_unbox=TRUE)
 expect_true(vi_ready(p))
 vi_bind_frames(p,f);expect_false(vi_ready(p))
})

test_that("default painted readings retain compact columns and exact series values",{
 d<-data.frame(x=c("A","B"),y=c(1,1+.Machine$double.eps),z=c(3,4))
 chart<-vi_selection(.pe_family_engines$Bars(d,"x",c("y","z")),"x")
 widget<-vi_widget(chart)
 expect_identical(widget$x$option$dataset$source$y,d$y)
 expect_identical(widget$x$option$dataset$source$z,d$z)
 expect_true(isTRUE(attr(widget$x$option$series[[1]]$label$formatter,"vi_columns_safe")))
})

test_that("shared frame updates preserve callback row contracts when events are retained",{
 d<-data.frame(t=c(0,0,3,3),id=c("A","B","A","B"),y=1:4,extra=5:8)
 session<-new.env();session$input<-list();session$ns<-identity;session$wire<-NULL;session$sendCustomMessage<-function(type,message)session$wire<-message
 b<-.pe_family_engines$Bars(d[1:2,],"id","y",on_click=htmlwidgets::JS("function(p){window.extra=p.value.extra;}"))
 proxy<-vi_proxy("plot",session,b)
 spec<-vi_spec("Bars","d",mapping=list(XVar="id",YVar="y"),frames=list(data_ref="d",time="t",keys="id"))
 vi_spec_update(proxy,spec,list(d=d))
 message<-PlotEngine:::.vi_wire_read(session$wire)
 expect_equal(message$spec$frames[[2]]$widget$option$dataset$source[[1]]$extra,7)
 controls<-if(is.null(message$spec$frames[[2]]$widget$controls))message$spec$controls else message$spec$frames[[2]]$widget$controls
 expect_length(controls$on,1)
 expect_match(as.character(controls$on[[1]]$handler),"p.value.extra",fixed=TRUE)
})

test_that("repeated semantic restyling preserves axis contrast and explicit typography",{
 chart<-.pe_family_engines$Bars(data.frame(id=c("A","B"),value=c(1,2)),"id","value")
 for(mode in c("dark","dark","light","dark")) {
  chart<-vi_design_apply(chart,vi_design(mode=mode,colors="#38bdf8"))
  chart<-vi_customize(chart,font_family="Georgia",y_formatter="{value} units",label_overlap=TRUE)
  o<-vi_plot_option(chart);axes<-PlotEngine:::.vi_config_components(o$yAxis)
  expect_identical(axes[[1]]$axisLabel$color,if(mode=="dark")"#f1f5f9" else "#14253d")
  expect_identical(axes[[1]]$nameTextStyle$color,if(mode=="dark")"#f1f5f9" else "#14253d")
  expect_identical(axes[[1]]$axisLabel$fontFamily,"Georgia")
  expect_identical(axes[[1]]$axisLabel$formatter,"{value} units")
 }
})

test_that("one-call named typography and native precedence match later customization",{
 d<-data.frame(x=c("A","B"),y=c(1,2))
 for(fn in list(.pe_family_engines$Bars,.pe_family_engines$Lines,.pe_family_engines$Areas,.pe_family_engines$Points)) {
  o<-vi_plot_option(fn(d,"x","y",font_family="Georgia",design=vi_design(mode="dark"),y_formatter="{value} units",native=list(yAxis=list(axisLabel=list(formatter="native")))))
  axes<-PlotEngine:::.vi_config_components(o$yAxis)
  expect_identical(axes[[1]]$axisLabel$fontFamily,"Georgia")
  expect_identical(axes[[1]]$nameTextStyle$fontFamily,"Georgia")
  expect_identical(axes[[1]]$axisLabel$formatter,"native")
 }
})
