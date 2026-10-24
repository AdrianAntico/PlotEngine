test_that("self, feedback, empty and selectable groups share the scene renderer", {
 n<-data.frame(id=c("a","b"),x=c(0,30),y=c(0,0),group=c("child","root"))
 e<-data.frame(id=c("self","back"),source=c("a","b"),target=c("a","a"),route="feedback",label=c("Retry","Return"))
 c<-vi_scene(n,e,groups=list(list(id="root"),list(id="child",parent="root")),transition=FALSE)
 edge<-Filter(function(s)s$id=="vi-scene-edges",c$option$series)[[1]]
 expect_identical(vapply(edge$data,function(d)d$value[[6]],0),c(3,4));expect_true(all(vapply(edge$data,function(d)length(d$value)==11L,logical(1))))
 expect_true(all(is.finite(c(c$option$xAxis$min,c$option$xAxis$max,c$option$yAxis$min,c$option$yAxis$max))))
 group<-Filter(function(s)s$id=="vi-scene-groups",c$option$series)[[1]]
 expect_false(isTRUE(group$silent));expect_identical(group$selectedMode,"multiple");expect_identical(group$data[[2]]$viGroup,"group:root")
 z<-vi_scene(data.frame(id=character(),x=numeric(),y=numeric()),transition=FALSE)
 expect_length(z$option$series[[1]]$data,0);expect_true(is.finite(z$option$xAxis$min));expect_s3_class(vi_render(z),"htmlwidget")
 expect_error(vi_scene(n,e[1,,drop=FALSE],selection="bogus"),"arg")
})
test_that("selection keys are typed, unambiguous and independent of row order", {
 key<-VisualizationIntelligence:::.vi_entity_keys
 a<-data.frame(id=c("same","other"));expect_identical(key(a,"id","node"),rev(key(a[2:1,,drop=FALSE],"id","node")))
 expect_false(identical(key(data.frame(id=1L),"id","node"),key(data.frame(id=1),"id","node")))
 expect_false(identical(key(data.frame(a="a:b",b="c"),c("a","b"),"node"),key(data.frame(a="a",b="b:c"),c("a","b"),"node")))
 expect_length(key(a[0,,drop=FALSE],"id","node"),0)
 c<-vi_selection(vi_bar(data.frame(id=c("b","a"),x=1:2,v=c(2,4)),"x","v"),"id")
 w<-vi_widget(c);expect_length(w$x$option$dataset$source[[w$x$option$series[[1]]$viKeyDimension]],2);expect_identical(w$x$option$series[[1]]$selectedMode,"multiple")
 expect_true(is.list(w$x$option$dataset$source));expect_identical(w$x$option$dataset$source$v,c(2,4))
})
test_that("selection and coordinated updates use one public wire and preflight all R charts", {
 s<-new.env();s$input<-list();s$ns<-identity;s$messages<-list();s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message
 c<-vi_selection(vi_line(data.frame(id=c("a","b"),x=1:2,v=c(2,4)),"x","v"),"id")
 a<-vi_proxy("a",s,c);b<-vi_proxy("b",s,c)
 vi_select(a,"b",replace=TRUE);m<-jsonlite::fromJSON(tail(s$messages,1)[[1]],simplifyVector=FALSE);expect_identical(m$x$op,"selection");expect_length(m$x$keys,1)
 expect_error(vi_select(a,"missing"),"unknown supplied")
 before<-length(s$messages)
 bad<-c;bad$specification$x<-"absent"
 expect_error(vi_update_many(list(a,b),charts=list(c,bad)));expect_length(s$messages,before)
 vi_update_many(list(a,b),charts=list(vi_customize(c,title="First"),vi_customize(c,title="Second")))
 expect_length(s$messages,before+1L);m<-jsonlite::fromJSON(tail(s$messages,1)[[1]],simplifyVector=FALSE)
 expect_identical(m$x$op,"batch");expect_length(m$x$updates,2);expect_identical(vapply(m$x$updates,`[[`,"","id"),c("a","b"))
 expect_identical(a$chart$specification$configuration$title,"First")
 expect_error(vi_update_many(list(a,a)),"unique outputs")
})

test_that("all widgets attach once and injected identity dimensions isolate caller tables", {
 d<-data.table::data.table(id=c("a","b"),x=1:2,v=c(1+2^-52,-0));before<-serialize(d,NULL)
 c<-vi_selection(vi_line(d,"x","v"),"id");w<-vi_widget(c)
 expect_identical(serialize(d,NULL),before);expect_false(".vi_selection_key"%in%names(c$prepared$data))
 expect_identical(w$x$option$dataset$source$v,d$v)
 native<-vi_render(vi_scene(list()));expect_length(native$jsHooks$render,1)
 native<-vi_live(native,list(source="explicit"));expect_length(native$jsHooks$render,1)
 native<-htmlwidgets::onRender(native,"function(){window.custom=true;}")
 native<-vi_live(native,list(source="replacement"));expect_length(native$jsHooks$render,2)
 expect_identical(native$jsHooks$render[[2]]$data$source,"replacement")
 empty<-vi_process_scene(d[0]);expect_s3_class(empty,"vi_process_scene");expect_null(empty$metadata)
 expect_length(empty$option$series[[1]]$data,0)
})

test_that("selection callback is named and uses the existing event lifecycle", {
 s<-new.env();s$ns<-identity;s$input<-list();s$wire<-NULL;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("chart",s,vi_selection(vi_line(data.frame(id="a",x=1,v=2),"x","v"),"id"))
 vi_events(p,selection="function(p){window.selected=p.selection;}")
 m<-jsonlite::fromJSON(s$wire,simplifyVector=FALSE)
 expect_identical(m$x$on[[1]]$event,"viselectionchanged");expect_length(m$evals,1)
})
