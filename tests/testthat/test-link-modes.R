# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
link_charts<-function(){d<-data.frame(id=c("A","B"),x=1:2,y=c(2,4));list(vi_selection(vi_scatter(d,"x","y"),"id"),vi_selection(vi_scatter(d[2:1,],"x","y"),"id"))}
test_that("named composition link modes share one identity-only control path", {
 charts<-link_charts();before<-serialize(charts,NULL)
 b<-vi_board(charts,link="observations",link_mode="selection")
 t<-vi_tabs(charts,link="observations",link_mode="selection")
 s<-vi_sections(list(charts),link="observations",link_mode="selection")
 for(w in c(lapply(b$panels,`[[`,"widget"),t$widgets,lapply(s$boards[[1]]$panels,`[[`,"widget"))){expect_identical(w$x$controls$group,"observations");expect_false(w$x$controls$connect)}
 expect_true(vi_board(charts,link="observations")$panels[[1]]$widget$x$controls$connect)
 expect_identical(serialize(charts,NULL),before)
 expect_error(vi_tabs(charts,link_mode="wrong"),"arg")
})
test_that("a display of independent selections keeps selection linking off native connect", {
 d<-data.frame(panel=c("first","second"),id=c("A","A"),x=1:2,y=c(2,4))
 charts<-list(vi_selection(vi_scatter(d[d$panel=="first",],"x","y"),"id"),vi_selection(vi_scatter(d[d$panel=="second",],"x","y"),"id"))
 f<-.pe_display_engine(charts,link="same-id",link_mode="selection")
 for(i in 1:2){
  expect_false(f$panels[[i]]$widget$x$controls$connect)
  expect_identical(f$panels[[i]]$widget$x$controls$group,"same-id")
  expect_identical(f$panels[[i]]$chart$prepared$data$y,if(i==1)2 else 4)
 }
})
