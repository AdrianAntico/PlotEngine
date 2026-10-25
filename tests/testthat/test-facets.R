test_that("facets keep typed keys, exact values and source isolation on the normal board", {
 d<-data.table::data.table(panel=c(1,1+2^-52,1,1+2^-52),id=c("A","A","B","B"),x=c(0,0,2,2),y=c(1+2^-52,-0,3,8))
 c<-vi_selection(vi_scatter(d,"x","y",labels=FALSE),"id")
 before<-serialize(c,NULL);b<-vi_facet(c,"panel",columns=2,link="faceted")
 expect_s3_class(b,"vi_board");expect_length(b$panels,2)
 expect_identical(b$panels[[1]]$widget$x$option$title$text,"panel=1")
 expect_identical(b$panels[[2]]$widget$x$option$title$text,"panel=1.0000000000000002")
 expect_identical(b$facets$keys$panel,c(1,1+2^-52));expect_false(identical(b$facets$ids[1],b$facets$ids[2]))
 expect_identical(b$panels[[1]]$widget$x$option$dataset$source$y,c(1+2^-52,3))
 expect_identical(b$facets$charts[[1]]$metadata$partition$input_rows,c(1L,3L))
 expect_identical(b$facets$charts[[1]]$controls$group,"faceted")
 expect_identical(serialize(c,NULL),before)
 b$facets$charts[[1]]$metadata$partition$key$panel<-99;expect_identical(serialize(c,NULL),before)
 expect_s3_class(vi_render(b$facets$charts[[2]]),"htmlwidget")
})

test_that("fixed and free scale policies preserve native override and clear intent", {
 d<-data.frame(panel=c("A","A","B","B"),x=c(0,2,10,20),y=c(1,2,20,30))
 c<-vi_line(d,"x","y")
 b<-vi_facet(c,"panel");a<-b$panels[[1]]$widget$x$option;z<-b$panels[[2]]$widget$x$option
 expect_identical(a$xAxis,z$xAxis);expect_identical(a$yAxis,z$yAxis)
 expect_lte(a$xAxis[[1]]$min,0);expect_gte(a$xAxis[[1]]$max,20)
 expect_gte(a$yAxis[[1]]$max,30);expect_identical(a$yAxis[[1]]$min,0)
 free<-vi_facet(c,"panel",scales="free");expect_null(free$panels[[1]]$widget$x$option$yAxis[[1]]$max)
 explicit<-vi_customize(c,y_max=50,native=list(xAxis=list(min=vi_clear()),yAxis=list(min=vi_null())))
 e<-vi_facet(explicit,"panel")$panels[[1]]$widget$x$option
 expect_identical(VisualizationIntelligence:::.vi_config_components(e$yAxis)[[1]]$max,50);expect_null(VisualizationIntelligence:::.vi_config_components(e$xAxis)[[1]]$min)
 expect_true("min"%in%names(VisualizationIntelligence:::.vi_config_components(e$yAxis)[[1]]));expect_null(VisualizationIntelligence:::.vi_config_components(e$yAxis)[[1]]$min)
})

test_that("fixed category axes remap grouped coordinates without moving supplied identities", {
 d<-data.frame(panel=c("A","A","B","B"),x=c("Jan","Feb","Feb","Mar"),g=c("N","N","S","S"),id=letters[1:4],y=c(1,2,3,4))
 c<-vi_selection(vi_bar(d,"x","y",group="g",labels=FALSE),"id")
 b<-vi_facet(c,"panel");o<-b$panels[[2]]$widget$x$option
 expect_identical(unlist(o$xAxis[[1]]$data),c("Jan","Feb","Mar"))
 expect_identical(vapply(o$series[[1]]$data,function(p)p[[1]],0L),c(1L,2L))
 expect_identical(vapply(o$series[[1]]$data,function(p)p[[2]],0),c(3,4))
 expect_match(o$series[[1]]$data[[1]][[3]],"Vc")
})

test_that("shared display ranges include supplied intervals and signed stacks", {
 d<-data.frame(panel=c("A","A","B","B"),x=c(1,2,1,2),y=c(2,4,10,15),lo=c(-4,1,2,8),hi=c(5,6,30,40))
 m<-list(uncertainty=list(list(id="pi",target=vi_ref("y"),lower=vi_ref("lo"),upper=vi_ref("hi"),kind="prediction",level=.8)))
 c<-vi_chart_layers(d,"x",list(vi_layer("y","line")),intervals=list(vi_interval("y","pi",TRUE)),metadata=m)
 y<-vi_facet(c,"panel")$panels[[1]]$widget$x$option$yAxis[[1]]
 expect_lte(y$min,-4);expect_gte(y$max,40)
 stack<-data.frame(panel=c("A","A","B","B"),x="same",g=c("n","s","n","s"),y=c(4,5,-3,-7))
 b<-vi_facet(function(part)vi_bar(part,"x","y",group="g",stack=TRUE),"panel",data=stack)
 y<-b$panels[[1]]$widget$x$option$yAxis[[1]];expect_gte(y$max,9);expect_lte(y$min,-10)
})

test_that("temporal facets reuse the qualified native scalar serializer", {
 d<-data.frame(panel=c("A","A","B","B"),t=as.Date("2026-10-01")+c(0,2,3,10),y=1:4)
 b<-vi_facet(vi_line(d,"t","y"),"panel")
 expect_identical(b$panels[[1]]$widget$x$option$xAxis[[1]]$min,"2026-10-01")
 expect_identical(b$panels[[2]]$widget$x$option$xAxis[[1]]$max,"2026-10-11")
 expect_error(vi_facet(vi_chart(list()),"panel"),"retained Cartesian")
 expect_error(vi_facet(vi_line(d,"t","y"),"missing"),class="vi_data_error")
 expect_error(vi_facet(vi_line(d,"t","y"),"panel",titles="short"),"title")
})


test_that("function facets accept supplied tables without a global preparation or chart", {
 d<-data.frame(panel=c("A","A","B","B"),x="same",g=c("n","s","n","s"),y=c(4,5,-3,-7))
 before<-serialize(d,NULL)
 b<-vi_facet(function(part)vi_bar(part,"x","y",group="g",stack=TRUE),by="panel",data=d,metadata=list(source=list(id="supplied")))
 expect_length(b$panels,2);expect_identical(b$facets$charts[[2]]$metadata$source$id,"supplied")
 expect_identical(serialize(d,NULL),before)
 expect_error(vi_facet(function(part)list(),"panel",data=d),"builder must return")
 native<-vi_facet(function(part)vi_chart(list(series=list(list(type="pie",data=list(list(value=1))))),metadata=part$metadata),"panel",data=d,scales="free")
 expect_identical(native$facets$charts[[1]]$metadata$partition$key,list(panel="A"))
 expect_error(vi_facet(function(part)vi_chart(list()),"panel",data=d),"native builders")
})


test_that("short Date bar facets keep real outward edge padding", {
 d<-data.frame(panel=c("A","A","B","B"),t=as.Date("2026-10-01")+c(0,1,2,3),y=1:4)
 b<-vi_facet(vi_bar(d,"t","y"),"panel")
 x<-b$panels[[1]]$widget$x$option$xAxis[[1]]
 expect_identical(x$min,"2026-09-30");expect_identical(x$max,"2026-10-05")
})
