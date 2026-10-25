test_that("repeated identities are explicit and readable names remain independent", {
 d<-data.frame(id=c("A","A","B"),label=c("First A","Second A","B"),x=1:3,y=c(1+2^-52,-0,3))
 c<-vi_scatter(d,"x","y",label_by="label")
 expect_error(vi_widget(vi_selection(c,"id")),"uniquely")
 w<-vi_widget(vi_selection(c,"id",scope="entity"))
 key<-w$x$option$series[[1]]$viKeyDimension
 expect_identical(w$x$option$dataset$source[[key]][[1]],w$x$option$dataset$source[[key]][[2]])
 expect_identical(w$x$option$series[[1]]$encode$itemName,"label")
 expect_identical(w$x$option$dataset$source$y,c(1+2^-52,-0,3))
 expect_false(key%in%names(c$prepared$data))
 expect_error(vi_selection(c,"id",scope="guess"),"arg")
})

test_that("grouped marks use exact source-row identities and absences have no identity", {
 d<-data.frame(id=c("A","A","B"),x=c("one","two","one"),g=c("N","N","S"),y=c(2,4,3))
 before<-serialize(d,NULL)
 w<-vi_widget(vi_selection(vi_bar(d,"x","y",group="g",stack=TRUE),"id",scope="entity"))
 s<-w$x$option$series
 expect_identical(s[[1]]$viKeyDimension,2L);expect_identical(s[[1]]$data[[1]][[3]],s[[1]]$data[[2]][[3]])
 expect_identical(s[[2]]$data[[2]][[2]],NA_real_);expect_identical(s[[2]]$data[[2]][[3]],NA_character_)
 expect_identical(s[[1]]$encode$tooltip,list(1L));expect_null(w$x$option$dataset)
 expect_identical(serialize(d,NULL),before)
})

test_that("mixed interval compositions attach identities only to primary-table marks", {
 d<-data.frame(id=c("A","B"),x=1:2,y=c(2,4),lo=c(1,3),hi=c(3,5))
 m<-list(uncertainty=list(list(id="pi",target=vi_ref("y"),lower=vi_ref("lo"),upper=vi_ref("hi"),kind="prediction",level=.8)))
 c<-vi_chart_layers(d,"x",list(vi_layer("y","line")),intervals=list(vi_interval("y","pi",TRUE)),metadata=m)
 w<-vi_widget(vi_selection(c,"id"))
 expect_identical(w$x$option$series[[1]]$selectedMode,"multiple")
 expect_null(w$x$option$series[[2]]$viKeyDimension)
 expect_identical(w$x$option$series[[3]]$encode$tooltip,list(1L,2L,3L))
})

test_that("empty grouped frames and registered absent identities stay representable", {
 d<-data.frame(t=c(0,2),id=c("A","B"),x=c("one","two"),g=c("N","S"),y=c(2,3))
 f<-vi_prepare_frames(d,"t","id",frame_registry=data.frame(t=0:2+0))
 c<-vi_selection(vi_bar(vi_frame_data(f,2),"x","y",group="g"),"id",scope="entity")
 w<-vi_widget(c);expect_length(w$x$option$series[[1]]$data,0);expect_null(w$x$option$series[[1]]$name)
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("chart",s,c,frames=f);vi_select(p,"B",replace=TRUE)
 expect_identical(jsonlite::fromJSON(s$wire)$x$op,"selection")
 expect_error(vi_select(p,"unknown"),"unknown")
 expect_identical(c$prepared$metadata$frame$index,1L)
})
