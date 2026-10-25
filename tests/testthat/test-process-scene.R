scene_fixture <- function() {
  n<-data.frame(t=c(1,1,2,2),id=c("a","b","b","c"),px=c(10,40,45,70),py=c(20,20,25,25),
    label=c("A","B","B","C"),member=c("child",NA,"root","root"),role="supplied",
    origin=c("observed","simulated","visual_interpolation","observed"))
  e<-data.frame(t=1,id="ab",from="a",to="b")
  f<-vi_prepare_relationship_frames(vi_prepare_frames(n,"t","id",state_kind="origin"),
    vi_prepare_frames(e,"t","id"),"from","to")
  vi_process_structure(f,node_type="role",node_label="label",group="member",
    groups=data.frame(id=c("root","child","inactive"),parent=c(NA,"root","root")))
}
scene_series <- function(c,id)Filter(function(s)identical(s$id,id),c$option$series)[[1]]
test_that("supplied process structures render directly with persistent identities and group metadata", {
 f<-scene_fixture();before<-serialize(f,NULL)
 c<-vi_process_scene(f,x="px",y="py",node_fill="#aa1122",transition=FALSE)
 expect_length(vi_config_validate(c$option)$invalid,0)
 expect_s3_class(c,"vi_chart");expect_s3_class(c,"vi_process_scene")
 expect_identical(serialize(f,NULL),before)
 expect_identical(vapply(scene_series(c,"vi-scene-nodes")$data,`[[`,"","id"),c("node:0","node:1"))
 expect_identical(scene_series(c,"vi-scene-nodes")$data[[1]]$viLabel,"A")
 expect_length(scene_series(c,"vi-scene-groups")$data,2)
 expect_identical(c$metadata$process$groups$id,c("root","child","inactive"))
 expect_identical(c$metadata$process$node_type,vi_ref("role","nodes"))
 expect_identical(c$metadata$identities$nodes$id,c("a","b"))
 expect_identical(c$metadata$supplied$state_kind,c("observed","simulated"))
 expect_true(scene_series(c,"vi-scene-groups")$data[[1]]$value[[3]]>scene_series(c,"vi-scene-groups")$data[[2]]$value[[3]])
 expect_null(c$scene$data);expect_null(c$option$dataset)
 expect_identical(vi_widget(c,elementId="scene")$elementId,"scene")
 expect_identical(vi_widget(vi_bar(data.frame(x=1,a=2),"x","a"),elementId="ordinary")$elementId,"ordinary")
 w<-vi_render(c);expect_length(w$jsHooks$render,1)
 expect_identical(w$jsHooks$render[[1]]$data$nodes$frame$entity_index,c(0L,1L))
 b<-vi_process_scene(vi_relationship_frame(f,2),x="px",y="py",transition=FALSE)
 expect_identical(vapply(scene_series(b,"vi-scene-nodes")$data,`[[`,"","id"),c("node:1","node:2"))
 expect_false(any(vapply(b$option$series,`[[`,"","id")=="vi-scene-edges"))
 expect_null(b$metadata$links$frame)
 expect_identical(b$metadata$nodes$frame$state_kind$column,"origin")
 expect_s3_class(vi_tabs(list(c,b)),"vi_tabs")
 expect_s3_class(vi_sections(list(list(c,b))),"vi_sections")
})
test_that("process frames use the public bridge and retain native options and event replacement", {
 f<-scene_fixture();c<-vi_process_scene(f,x="px",y="py",transition=FALSE,
   native=list(tooltip=list(formatter=htmlwidgets::JS("function(p){return p.name;}"))))
 s<-new.env();s$messages<-list();s$input<-list();s$ns<-identity
 s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message
 p<-vi_proxy("scene",s,c)
 vi_events(p,click="function(p){window.hit=p.name;}")
 vi_update_frame(p,f,2)
 m<-jsonlite::fromJSON(tail(s$messages,1)[[1]],simplifyVector=FALSE)
 expect_identical(m$x$op,"chart");expect_true(m$x$metadata_known)
 expect_identical(m$x$metadata$nodes$frame$index,1L)
 expect_length(m$x$widget$controls$on,1);expect_length(m$x$widget$controls$registerSeries,4)
 expect_true(any(grepl("tooltip.formatter",unlist(m$evals),fixed=TRUE)))
 vi_update(p,title="Now",background="#ffffff")
 expect_identical(p$chart$option$title$text,"Now")
 vi_update_frame(p,f,1)
 expect_identical(p$chart$option$title$text,"Now")
 vi_events(p,list());vi_update_frame(p,f,2)
 expect_length(p$chart$controls$on,0)
 expect_identical(p$chart$metadata$process$parent_index,c(NA_integer_,0L,0L))
 z<-vi_customize(c,title="Local",tooltip_formatter=NULL)
 expect_identical(z$option$title$text,"Local");expect_null(z$option$tooltip$formatter)
 expect_null(c$option$title)
 vi_update(p,theme="paper")
 expect_identical(p$chart$option$textStyle$fontFamily,"Georgia, serif")
 expect_identical(p$chart$controls$theme,c$controls$theme)
 expect_error(vi_process_scene(f,x="missing",y="py"),"mapped node column")
})
test_that("supplied node frames reuse the scene and no historical frame data is retained", {
 n<-data.frame(t=c(1,2),id="a",x=c(1,1+2^-52),y=c(-0,2))
 f<-vi_prepare_frames(n,"t","id")
 c<-vi_process_scene(f,index=2,transition=FALSE)
 expect_identical(scene_series(c,"vi-scene-nodes")$data[[1]]$value[[1]],1+2^-52)
 expect_identical(c$metadata$nodes$frame$index,1L)
 expect_null(c$metadata$mapping);expect_null(c$scene$frames)
})

test_that("saved scenes read back without changing identity, native callbacks or metadata", {
 c<-vi_process_scene(scene_fixture(),x="px",y="py",transition=FALSE,
   native=list(tooltip=list(formatter=htmlwidgets::JS("function(p){return p.name;}"))))
 path<-tempfile(fileext=".rds");on.exit(unlink(path));saveRDS(c,path);r<-readRDS(path)
 expect_identical(r,c);expect_s3_class(r$option$tooltip$formatter,"JS_EVAL")
 expect_s3_class(vi_render(r),"htmlwidget")
})

test_that("direct supplied replacement and metadata refresh use the scene bridge", {
 f<-scene_fixture();s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(...)NULL
 p<-vi_proxy("scene",s,vi_process_scene(f,x="px",y="py",transition=FALSE))
 vi_update(p,data=vi_relationship_frame(f,2))
 expect_identical(p$chart$metadata$nodes$frame$index,1L)
 vi_update(p,metadata=list(source=list(id="replacement")))
 expect_identical(p$chart$metadata$source$id,"replacement")
 vi_update_frame(p,f,1)
 expect_null(p$chart$metadata$source)
 z<-vi_customize(p$chart,tooltip_formatter=NULL)
 p$chart<-z;vi_update_frame(p,f,2)
 expect_null(p$chart$option$tooltip$formatter)
})

test_that("selected supplied frames retain caller ownership at the presentation boundary", {
 f<-vi_relationship_frame(scene_fixture(),1)
 c<-vi_process_scene(f,x="px",y="py",transition=FALSE)
 data.table::set(f$process$groups,1L,"id","caller-change")
 expect_identical(c$metadata$process$groups$id[1],"root")
})

test_that("native scene component overrides do not retain stale supplied metadata", {
 c<-vi_process_scene(scene_fixture(),x="px",y="py",transition=FALSE)
 expect_null(vi_customize(c,native=list(series=list(list(type="scatter",data=list(c(1,2))))))$metadata)
 n<-vi_process_scene(scene_fixture(),x="px",y="py",transition=FALSE,native=list(series=vi_replace(list(list(type="scatter",data=list(c(1,2)))))))
 expect_null(n$metadata)
 expect_identical(vi_customize(c,title="Presentation")$metadata,c$metadata)
})

test_that("prepared topology without coordinates uses owned placement, nested groups and semantic edges", {
 f<-scene_fixture();data.table::set(f$nodes$prepared$data,j="px",value=NULL);data.table::set(f$nodes$prepared$data,j="py",value=NULL)
 data.table::set(f$links$prepared$data,j="kind",value="supplied relation");f$process$relationship_type<-vi_ref("kind","links")
 c<-vi_process_scene(f,transition=FALSE)
 nodes<-scene_series(c,"vi-scene-nodes")$data
 expect_length(nodes,2);expect_true(all(vapply(nodes,function(n)all(is.finite(unlist(n$value[1:4]))),logical(1))))
 edge<-scene_series(c,"vi-scene-edges")
 expect_true(edge$itemPayload$arrow);expect_identical(edge$data[[1]]$value[[7]],"supplied relation")
 expect_true(edge$data[[1]]$value[[6]]>0)
 expect_identical(c$metadata$identities$nodes$id,c("a","b"))
 expect_length(scene_series(c,"vi-scene-groups")$data,2)
})
