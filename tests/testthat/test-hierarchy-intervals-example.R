test_that("separate supplied hierarchy and interval exports retain meaning and identity", {
 source(system.file("examples","hierarchy-intervals","workflow.R",package="VisualizationIntelligence"),local=TRUE)
 original<-hierarchy_fixture("points");before<-data.table::copy(original)
 v<-hierarchy_interval_views();o<-vi_plot_option(v$hierarchy);root<-o$series[[1]]$data[[1]]
 expect_identical(root$id,"portfolio");expect_identical(root$value,100L)
 expect_identical(root$children[[1]]$value,60L)
 expect_identical(root$children[[1]]$children[[1]]$id,"ops:delivery")
 expect_identical(root$children[[2]]$children[[1]]$id,"research:delivery")
 expect_identical(root$children[[1]]$children[[1]]$name,root$children[[2]]$children[[1]]$name)
 expect_true(v$hierarchy$prepared$metadata$hierarchy$additive)
 expect_match(o$aria$label$description,"Area represents point values only",fixed=TRUE)
 f<-v$intervals$option
 expect_length(f$series[[1]]$data,6L);expect_length(f$series[[2]]$data,3L)
 expect_true(is.na(f$series[[2]]$data[[3]]$viLower));expect_identical(f$series[[2]]$data[[3]]$viEstimate,25L)
 expect_identical(v$intervals$metadata$effect_intervals$identities,c("operations","ops:delivery","ops:support"))
 w<-hierarchy_interval_views("Alternative","Research");q<-w$intervals$option
 expect_identical(vapply(q$series[[2]]$data,function(z)z$viEstimate,integer(1)),c(50L,30L,20L))
 expect_identical(q$series[[2]]$data[[1]]$viLower,36L);expect_identical(q$series[[2]]$data[[1]]$viUpper,71L)
 expect_identical(w$intervals$metadata$effect_intervals$level,.9)
 expect_identical(w$intervals$metadata$branch,"Research")
 expect_equal(original,before)
})
