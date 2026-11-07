test_that("world is an ordinary editable board with exact supplied values",{
 d<-data.table::data.table(t=rep(c(0,7),each=2),id=rep(c("A","B"),2),x=rep(c(-0,1+2^-52),2),y=as.numeric(1:4))
 a<-vi_scatter(d[1:2],"x","y");b<-vi_bar(d[1:2],"id","y")
 w<-vi_world(d,a,b,time="t",keys="id",interval=250)
 expect_s3_class(w,"vi_board");expect_identical(d$y,as.numeric(1:4))
 path<-tempfile(fileext=".rds");vi_save(w,path);opened<-vi_open(path)
 expect_equal(opened,w,tolerance=0)
 changed<-data.table::copy(d);changed$y[4]<-4.25
 revised<-vi_evolution(opened,changed,index=2L,interval=400)
 expect_s3_class(revised,"vi_board");expect_identical(d$y,as.numeric(1:4))
 expect_error(vi_world(d,time="t",keys="id"),"VI_WORLD")
 expect_error(vi_world(d,vi_chart(list()),time="t",keys="id"),"VI_WORLD")
})

test_that("targeted display edits preserve every untouched widget",{
 d<-data.table::data.table(t=rep(c(0,7),each=2),id=rep(c("A","B"),2),x=as.numeric(1:4),y=as.numeric(1:4))
 w<-vi_world(d,vi_scatter(d[1:2],"x","y"),vi_bar(d[1:2],"id","y"),time="t",keys="id")
 edited<-vi_edit_view(w,1L,title="Only first")
 expect_identical(edited$panels[[2]],w$panels[[2]])
 expect_false(identical(edited$panels[[1]],w$panels[[1]]))
 expect_error(vi_edit_view(w,3L,title="outside"),"VI_LAYOUT: unknown leaf index")
 path<-tempfile(fileext=".rds");vi_save(edited,path);expect_equal(vi_open(path),edited,tolerance=0)
})

test_that("world captions use existing native subtitles with explicit precedence",{
 d<-data.table::data.table(t=c(0,1),id=c("A","A"),x=c(1,2),y=c(2,3))
 w<-vi_world(d,vi_line(vi_prepare_data(d[1],list(source=list(id="literal-owner"))),"x","y"),time="t",keys="id",caption="Fixture only")
 expect_true(startsWith(w$panels[[1]]$widget$x$option$title$subtext,"Fixture only"))
 expect_true(grepl("Source",w$panels[[1]]$widget$x$option$title$subtext,fixed=TRUE))
 context<-vi_plot_option(vi_line(vi_prepare_data(d[1],list(source=list(id="literal-owner"))),"x","y"))$title$subtext
 explicit_text<-paste("Explicit",context,sep="\n")
 explicit<-vi_world(d,vi_line(vi_prepare_data(d[1],list(source=list(id="literal-owner"))),"x","y",native=list(title=list(subtext=explicit_text))),time="t",keys="id",caption="Default")
 expect_identical(explicit$panels[[1]]$widget$x$option$title$subtext,explicit_text)
})

test_that("world panel height propagates to native htmlwidgets sizing policy",{
 d<-data.table::data.table(t=c(0,1),id=c("A","A"),x=c(1,2),y=c(2,3))
 w<-vi_world(d,vi_line(d[1],"x","y"),time="t",keys="id")
 expect_identical(w$panels[[1]]$widget$sizingPolicy$defaultHeight,640)
 custom<-vi_world(d,vi_line(d[1],"x","y"),time="t",keys="id",height=660)
 expect_identical(custom$panels[[1]]$widget$sizingPolicy$defaultHeight,660)
 expect_identical(custom$panels[[1]]$widget$height,"100%")
})

test_that("world height survives saved data replacement and targeted edits",{
 d<-data.table::data.table(t=c(0,1),id=c("A","A"),x=c(1,2),y=c(2,3))
 w<-vi_world(d,vi_line(d[1],"x","y"),time="t",keys="id",height=660)
 path<-tempfile(fileext=".rds");vi_save(w,path)
 changed<-data.table::copy(d);changed$y[2]<-3.25
 rebuilt<-vi_evolution(vi_open(path),changed,interval=400)
 edited<-vi_edit_view(rebuilt,1L,title="Retained height")
 vi_save(edited,path,overwrite=TRUE);restored<-vi_open(path)
 expect_identical(restored$panels[[1]]$widget$sizingPolicy$defaultHeight,660)
 expect_identical(attr(restored$panels[[1]]$widget,"vi_evolution_recipe")$settings$height,660)
 expect_identical(restored$panels[[1]]$widget$height,"100%")
 expect_identical(restored$panels[[1]]$height,"660px")
})
