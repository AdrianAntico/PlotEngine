test_that("installed discovery exposes supplied capabilities and public call names", {
 c<-vi_capability_catalog();ids<-vapply(c$capabilities,`[[`,"","id")
 old<-vapply(vi_capability_catalog("0.1.0")$capabilities,`[[`,"","id")
 expect_true(all(old%in%ids));expect_identical(anyDuplicated(ids),0L)
 expect_true("analytical.ternary"%in%vapply(vi_capabilities(search="vi_ternary"),`[[`,"","id"))
 expect_true("compose.facets"%in%vapply(vi_capabilities(search="independent charts"),`[[`,"","id"))
 expect_true("analytical.joint_geometry"%in%vapply(vi_capabilities(search="marginal ordinates"),`[[`,"","id"))
 for(r in c$capabilities)if(length(r$api$candidate_exports))expect_true(all(vapply(r$api$candidate_exports,exists,logical(1),envir=asNamespace("VisualizationIntelligence"),inherits=FALSE)))
})

test_that("each language discovers its own world callable", {
 c<-vi_capability_catalog()
 for(r in c$capabilities) {
  api<-r$discovery$public_api
  if(!is.null(api$r)&&length(api$r))expect_true(all(vapply(api$r,exists,logical(1),envir=asNamespace("VisualizationIntelligence"),inherits=FALSE)))
 }
 tl<-Filter(function(r)identical(r$id,"compose.timeline"),c$capabilities)[[1]]
 expect_false("World"%in%unlist(tl$api$candidate_exports,use.names=FALSE))
 expect_true("vi_world"%in%unlist(tl$api$candidate_exports,use.names=FALSE))
 expect_true("vi_world"%in%unlist(tl$discovery$public_api$r,use.names=FALSE))
 expect_true("World"%in%unlist(tl$discovery$public_api$python,use.names=FALSE))
 found<-vi_discover("world board of supplied charts",limit=3L)
 hit<-Filter(function(r)identical(r$id,"compose.timeline"),found)
 expect_length(hit,1L)
 expect_true("vi_world"%in%unlist(hit[[1]]$public_api$r,use.names=FALSE))
 expect_false("World"%in%unlist(hit[[1]]$public_api$r,use.names=FALSE))
})
