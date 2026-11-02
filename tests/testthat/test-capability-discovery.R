test_that("installed discovery exposes supplied capabilities and public call names", {
 c<-vi_capability_catalog();ids<-vapply(c$capabilities,`[[`,"","id")
 old<-vapply(vi_capability_catalog("0.1.0")$capabilities,`[[`,"","id")
 expect_true(all(old%in%ids));expect_identical(anyDuplicated(ids),0L)
 expect_true("analytical.ternary"%in%vapply(vi_capabilities(search="vi_ternary"),`[[`,"","id"))
 expect_true("compose.facets"%in%vapply(vi_capabilities(search="independent charts"),`[[`,"","id"))
 expect_true("analytical.joint_geometry"%in%vapply(vi_capabilities(search="marginal ordinates"),`[[`,"","id"))
 for(r in c$capabilities)if(length(r$api$candidate_exports))expect_true(all(vapply(r$api$candidate_exports,exists,logical(1),envir=asNamespace("VisualizationIntelligence"),inherits=FALSE)))
})
