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
 expect_error(vi_edit_view(w,3L,title="outside"),"VI_VIEW")
 path<-tempfile(fileext=".rds");vi_save(edited,path);expect_equal(vi_open(path),edited,tolerance=0)
})
