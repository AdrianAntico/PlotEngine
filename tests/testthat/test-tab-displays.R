test_that("tabs reuse composed boards and report sections without copying data or mutating callers", {
 c<-vi_render(vi_bar(data.frame(x=c("A","B"),y=c(2,4)),"x","y"),elementId="shared-leaf")
 b<-vi_board(list(vi_panel(c,height="300px"),vi_panel(c,height="300px")),columns=2)
 # Board already resolves local duplicates; use a second explicit ID to exercise cross-display copies.
 b$panels[[1]]$widget$elementId<-"cross-display"
 sections<-vi_sections(list(Detail=b$panels[[1]]$widget),height="350px")
 before<-serialize(list(b,sections),NULL)
 t<-vi_tabs(list(Overview=b,Detail=sections),link="entities",link_mode="selection")
 expect_identical(t$height,"auto");expect_s3_class(t$widgets[[1]],"vi_board");expect_s3_class(t$widgets[[2]],"vi_sections")
 leaves<-VisualizationIntelligence:::.vi_display_widgets(t$widgets[[1]])
 leaves<-c(leaves,VisualizationIntelligence:::.vi_display_widgets(t$widgets[[2]]))
 for(w in leaves){expect_identical(w$x$controls$group,"entities");expect_false(w$x$controls$connect)}
 expect_null(leaves[[1]]$elementId);expect_null(leaves[[3]]$elementId)
 expect_identical(serialize(list(b,sections),NULL),before)
 html<-as.character(vi_tabs_html(t));expect_match(html,"vi-board",fixed=TRUE);expect_match(html,"vi-sections",fixed=TRUE);expect_match(html,"height:auto;overflow:auto;",fixed=TRUE)
 fixed<-as.character(vi_tabs_html(vi_tabs(list(b),height="450px")));expect_match(fixed,"height:450px;overflow:auto;",fixed=TRUE)
 expect_error(vi_tabs(list(vi_tabs(list(c)))),"one chart")
 expect_error(vi_tabs(list(b),height="invalid"),"height")
})
