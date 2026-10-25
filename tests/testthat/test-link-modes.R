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
test_that("facets retain the selected link mode in initial and public live child charts", {
 d<-data.frame(panel=c("first","second"),id=c("A","A"),x=1:2,y=c(2,4))
 f<-vi_facet(function(part)vi_selection(vi_scatter(part,"x","y"),"id"),"panel",data=d,link="same-id",link_mode="selection")
 for(i in 1:2){expect_false(f$panels[[i]]$widget$x$controls$connect);expect_false(f$facets$charts[[i]]$controls$connect);expect_identical(f$facets$charts[[i]]$controls$group,"same-id")}
})
