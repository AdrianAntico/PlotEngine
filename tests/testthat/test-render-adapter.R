test_that("the public renderer materializes retained charts through the existing widget compiler", {
 d<-data.table::data.table(x=1:2,y=c(1+2^-52,-1/Inf),id=c("A","B"))
 c<-vi_selection(vi_scatter(d,"x","y",label_by="id"),"id");before<-serialize(c,NULL)
 a<-vi_render(c,width=640,height=410,elementId="retained-render");b<-vi_widget(c,width=640,height=410,elementId="retained-render")
 expect_identical(a$x,b$x);expect_identical(a$jsHooks,b$jsHooks);expect_identical(a$elementId,"retained-render")
 expect_identical(a$width,640);expect_identical(a$height,410);expect_length(a$x$option$series,1)
 expect_identical(serialize(c,NULL),before)
 expect_error(vi_render(c,payload=list()),"already owns its supplied data")
})
