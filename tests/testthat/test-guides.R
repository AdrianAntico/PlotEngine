guide_fixture<-function(){data.frame(t=c(0,2),id="A",x=c(.1,.2),y=c(1,2),heading=c("First","Then"),text=c("Observe the state.","Reverse to compare."),lo=c(-1,-2),hi=c(1,2))}
guide_option<-function(w)w$x$option
test_that("supplied explanation and viewport rewind without changing scientific values",{
 d<-guide_fixture();w<-vi_evolution(vi_scatter(d,"x","y"),d,time="t",keys="id",guide=list(heading="heading",text="text",xlim=c("lo","hi")))
 expect_match(w$x$option$title$subtext,"First");v<-vi_evolution(w,index=2L)
 expect_match(v$x$option$title$subtext,"Then");expect_equal(v$x$option$xAxis[[1]]$min,-2)
 path<-tempfile(fileext=".rds");vi_save(v,path);o<-vi_open(path)
 expect_match(o$x$option$title$subtext,"Then");expect_match(vi_evolution(o,index=1L)$x$option$title$subtext,"First")
 expect_equal(d,guide_fixture())
})
test_that("replacement data replays guide without accumulating previous explanations",{
 d<-guide_fixture();w<-vi_evolution(vi_scatter(d,"x","y"),d,time="t",keys="id",guide=list(text="text"))
 d$text<-c("Changed first.","Changed later.");v<-vi_evolution(w,frames=d)
 expect_match(v$x$option$title$subtext,"Changed first");expect_false(grepl("Observe",v$x$option$title$subtext,fixed=TRUE))
})
test_that("world guide maps prepared state text and invalid roles refuse",{
 d<-guide_fixture();w<-vi_world(d,vi_scatter(d,"x","y"),time="t",keys="id",guide=list(text="text"))
 expect_match(w$panels[[1]]$widget$x$option$title$subtext,"Observe")
 expect_error(vi_evolution(vi_scatter(d,"x","y"),d,time="t",keys="id",guide=list(text="missing")),"VI_GUIDE")
})

test_that("guided shared-presentation caching equals uncached supplied options",{
 d<-guide_fixture();f<-vi_prepare_frames(d,"t","id");attr(f,"vi_guide")<-list(text="text",xlim=c("lo","hi"))
 chart<-vi_scatter(d,"x","y");build<-VisualizationIntelligence:::.vi_evolution_spec
 args<-list(chart,f,1L,NULL,1000,FALSE,FALSE,TRUE,NULL,"columns")
 a<-do.call(build,c(args,list(reuse=TRUE)));b<-do.call(build,c(args,list(reuse=FALSE)))
 expect_identical(a$frames,b$frames);expect_equal(a$compilation,"shared-presentation")
})
