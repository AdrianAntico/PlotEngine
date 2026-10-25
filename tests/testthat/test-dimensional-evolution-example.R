test_that("ordinary frame builders keep native 2D and 3D options on one player contract", {
 e<-new.env(parent=globalenv());sys.source(system.file("examples/dimensional-evolution.R",package="VisualizationIntelligence"),envir=e)
 expect_s3_class(e$w,"visualizationintelligence")
 spec<-jsonlite::fromJSON(e$w$jsHooks$render[[2]]$data$wire,simplifyVector=FALSE)$x$spec
 spec$frames[[1]]$widget<-e$w$x
 expect_identical(vapply(spec$frames,function(f)f$widget$option$series[[1]]$type,""),c("scatter","scatter3D","scatter"))
 expect_identical(spec$frames[[2]]$widget$option$series[[1]]$data[[1]][[3]],1+2^-52)
 expect_length(spec$keys,3);expect_identical(spec$frames[[2]]$metadata$geometry$type,"supplied_points")
 expect_identical(e$f$prepared$data$z,c(1+2^-52,-1/Inf,3,4,1+2^-52,-1/Inf,3,4,1+2^-52,-1/Inf,3,4))
})
