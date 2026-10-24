units011 <- function(columns,unit) lapply(columns,function(n)list(ref=vi_ref(n),unit=unit))
bars011 <- function() vi_prepare_data(data.table::data.table(x=c("A","B"),a=c(6,-3),b=c(-2,4)),list(units=units011(c("a","b"),"USD"),source=list(id="supplied"),currentness="unknown"))
interval011 <- function() vi_prepare_data(data.table::data.table(x=c(1,2,3,4),estimate=c(3,4,5,6),lower=c(-2,NA,0,2),upper=c(1,NA,2,3)),list(units=units011(c("estimate","lower","upper"),"USD"),uncertainty=list(list(id="prediction",target=vi_ref("estimate"),lower=vi_ref("lower"),upper=vi_ref("upper"),kind="prediction",level=.8)),source=list(id="supplied"),currentness="stale"))
testthat::test_that("grouped and signed stacked bars retain values without preparation", {
 p <- bars011();before <- serialize(p,NULL)
 grouped <- vi_bars(p,"x",c("a","b"));stacked <- vi_bars(p,"x",c("a","b"),stack=TRUE)
 g <- vi_plot_option(grouped);s <- vi_plot_option(stacked)
 testthat::expect_null(g$series[[1]]$stack)
 testthat::expect_identical(s$series[[1]]$stackStrategy,"samesign")
 testthat::expect_identical(s$series[[2]]$stack,"vi-signed-stack")
 testthat::expect_identical(vi_widget(stacked)$x$option$dataset$source$a,c(6,-3))
 testthat::expect_identical(serialize(p,NULL),before)
 stacked$prepared$data$a[1] <- NA_real_
 testthat::expect_true(is.na(vi_widget(stacked)$x$option$dataset$source$a[[1]]))
 testthat::expect_identical(vi_widget(stacked)$x$option$dataset$source$a[[2]],-3)
 duplicate <- p;duplicate$data$x <- c("A","A")
 testthat::expect_error(vi_bars(duplicate,"x",c("a","b")),class="vi_chart_error")
 unknown <- vi_prepare_data(p$data)
 testthat::expect_s3_class(vi_bars(unknown,"x","a",stack=TRUE),"vi_visualization") # Unit compatibility belongs upstream.
 stacked$specification$stack <- "percent"
 testthat::expect_error(vi_plot_option(stacked),class="vi_chart_error")
})
testthat::test_that("supplied distributions retain unequal bins and scientific shape", {
 d <- data.table::data.table(lower=c(0,1,4),upper=c(1,4,10),count=c(2,5,3),closure=c("[)","[)","[]"))
 p <- vi_prepare_distribution(d,"histogram",metadata=list(units=units011(c("lower","upper"),"mg")))
 chart <- vi_distribution(p,"histogram");o <- vi_plot_option(chart)
 testthat::expect_identical(o$series[[1]]$data,list(list(0,1,2,"[)"),list(1,4,5,"[)"),list(4,10,3,"[]")))
 testthat::expect_identical(o$series[[1]]$encode$x,list(0L,1L))
 testthat::expect_identical(chart$prepared$data,d)
 testthat::expect_s3_class(o$series[[1]]$renderItem,"JS_EVAL")
 chart$prepared$data$lower[2] <- .5
 testthat::expect_identical(vi_plot_option(chart)$series[[1]]$data[[2]][[1]],.5)
 density <- vi_prepare_distribution(data.table::data.table(x=c(0,1,2),y=c(.1,.4,.1)),"density",metadata=list(method="owner supplied"))
 curve <- vi_distribution(density,"density")
 testthat::expect_identical(curve$prepared$metadata$method,"owner supplied")
 testthat::expect_identical(vi_plot_option(curve)$series[[1]]$type,"line")
 qq <- vi_prepare_distribution(data.table::data.table(position=c(.25,.75),theoretical=c(-1,1),observed=c(-2,3)),"qq",metadata=list(reference="supplied quantiles"))
 testthat::expect_identical(vi_plot_option(vi_distribution(qq,"qq"))$series[[1]]$type,"scatter")
 testthat::expect_error(vi_distribution(density,"qq"),class="vi_chart_error")
})
testthat::test_that("supplied uncertainty preserves endpoints, gaps and noncontained estimates", {
 p <- interval011();before <- serialize(p,NULL)
 chart <- vi_uncertainty(p,"x","estimate","prediction",connect=TRUE)
 o <- vi_plot_option(chart)
 testthat::expect_identical(o$series[[1]]$data[[1]],list(1,2,-2,1,NA_real_,NA_real_,3,4))
 testthat::expect_identical(o$series[[2]]$data[[1]],list(1,-2,1,3))
 testthat::expect_identical(o$series[[1]]$encode$y,list(2L,3L,4L,5L))
 testthat::expect_match(o$title$subtext,"prediction interval; level 0.8",fixed=TRUE)
 testthat::expect_match(o$title$subtext,"currentness: stale",fixed=TRUE)
 testthat::expect_identical(serialize(p,NULL),before)
 testthat::expect_equal(length(vi_plot_option(vi_uncertainty(p,"x","estimate","prediction"))$series),2L)
 bad <- chart;bad$prepared$data$x <- c(1,1,3,4)
 testthat::expect_identical(vi_plot_option(bad)$series[[1]]$data[[1]][1:2],list(1,1))
 bad <- chart;bad$specification$interval <- "absent"
 testthat::expect_error(vi_widget(bad),class="vi_chart_error")
 bad <- chart;bad$prepared$metadata$uncertainty[[1]]$target$column <- "x"
 testthat::expect_error(vi_widget(bad),class="vi_chart_error")
 bad <- chart;bad$prepared$metadata$refusal <- list(code="UPSTREAM")
 testthat::expect_error(vi_widget(bad),class="vi_data_error")
 grouped <- p;grouped$data$cohort <- c("a","a","b","b")
 testthat::expect_error(vi_uncertainty(grouped,"x","estimate","prediction",group="cohort"),class="vi_chart_error")
 roundtrip <- unserialize(serialize(chart,NULL))
 testthat::expect_identical(roundtrip$prepared$metadata,p$metadata)
})
testthat::test_that("diagnostics do not fit quantities and mutable domain checks rerun", {
 p <- vi_prepare_data(data.table::data.table(fpr=c(0,.2,1),tpr=c(0,.8,1)),list(source=list(id="model-output")))
 roc <- vi_diagnostic(p,"fpr","tpr",kind="roc")
 testthat::expect_identical(roc$prepared$data,p$data)
 testthat::expect_match(vi_plot_option(roc)$title$subtext,"no fitting",fixed=TRUE)
 roc$prepared$data$tpr[2] <- 1.2
 testthat::expect_identical(vi_widget(roc)$x$option$dataset$source$tpr[[2]],1.2) # Supplied statistics are not rechecked.
})
testthat::test_that("layouts retain independent children and fail atomically on revalidation", {
 p <- bars011();a <- vi_bars(p,"x",c("a","b"));b <- vi_bars(p,"x",c("a","b"),stack=TRUE)
 layout <- vi_layout(list(a,b),ncol=2,height=360)
 testthat::expect_identical(layout$plots[[1]]$prepared$metadata,a$prepared$metadata)
 layout$plots[[1]]$prepared$data$a[1] <- 100
 testthat::expect_identical(a$prepared$data$a,c(6,-3))
 html <- as.character(vi_layout_widget(layout))
 testthat::expect_match(html,"data-vi-board",fixed=TRUE)
 testthat::expect_match(html,"container-type:inline-size",fixed=TRUE)
 file <- tempfile(fileext=".html");vi_save(layout,file)
 testthat::expect_true(file.exists(file))
 layout$plots[[2]]$prepared$metadata$refusal <- list(code="NO")
 testthat::expect_error(vi_layout_widget(layout),class="vi_data_error")
 testthat::expect_error(vi_save(layout,tempfile(fileext=".html")),class="vi_data_error")
})

testthat::test_that("review grouping and mutable stack-axis findings refuse", {
 p <- bars011();v <- vi_bars(p,"x",c("a","b"),stack=TRUE);v$specification$y_axis <- c(0L,1L)
 testthat::expect_error(vi_plot_option(v),class="vi_chart_error")
 grouped <- vi_prepare_distribution(data.table::data.table(x=c(0,1,0,1),y=c(.1,.3,.2,.4),g=c("a","a","b","b")),"density",metadata=list(roles=list(group=vi_ref("g"))))
 testthat::expect_error(vi_distribution(grouped,"density"),class="vi_chart_error")
 single <- vi_prepare_distribution(data.table::data.table(x=c(0,1),y=c(.1,.3),g=c("a","a")),"density",metadata=list(roles=list(group=vi_ref("g"))))
 good <- vi_distribution(single,"density");good$prepared$data$g[2] <- "b"
 testthat::expect_error(vi_widget(good),class="vi_chart_error")
})

testthat::test_that("versioned discovery and reusable palettes remain explicit", {
 testthat::expect_identical(vi_capability_catalog("0.1.1")$catalog_version,"0.1.1")
 testthat::expect_identical(vi_capability_catalog("0.1.0")$catalog_version,"0.1.0")
 c <- vi_capability_catalog("0.1.1")
 testthat::expect_length(c$capabilities,146L)
 testthat::expect_true(all(vapply(c$autoplots_crosswalk,function(r)!is.null(r$migration_disposition),logical(1))))
 testthat::expect_identical(length(vi_palette("okabe_ito")),8L)
 testthat::expect_identical(vi_palette("default",2),c("#2563eb","#d97706"))
 testthat::expect_error(vi_palette("okabe_ito",9),class="vi_chart_error")
})

testthat::test_that("specialized mutable mappings keep their declared shape", {
 d <- vi_prepare_distribution(data.table::data.table(x=c(0,1),y=c(.1,.2)),"density")
 p <- vi_distribution(d,"density");p$specification$type <- "bar"
 testthat::expect_error(vi_widget(p),class="vi_chart_error")
 p <- vi_uncertainty(interval011(),"x","estimate","prediction");p$specification$x_type <- "category"
 testthat::expect_error(vi_plot_option(p),class="vi_chart_error")
 testthat::expect_error(vi_plot(bars011(),c("x","a"),"b"),class="vi_chart_error")
})

testthat::test_that("a mapped constant group cannot bypass declared uncertainty grouping", {
 p <- interval011();p$data$declared <- c("A","A","B","B");p$data$constant <- rep("all",4)
 p$metadata$roles <- list(group=vi_ref("declared"))
 testthat::expect_error(vi_uncertainty(p,"x","estimate","prediction",group="constant",connect=TRUE),class="vi_chart_error")
 p$metadata$roles <- NULL;p$metadata$groups <- list(owner_declared="opaque")
 testthat::expect_error(vi_uncertainty(p,"x","estimate","prediction",group="constant",connect=TRUE),class="vi_chart_error")
 p$metadata$groups <- NULL;p$data$declared <- rep("A",4);p$metadata$roles <- list(group=vi_ref("declared"))
 chart <- vi_uncertainty(p,"x","estimate","prediction",group="constant",connect=TRUE)
 chart$prepared$data$declared[4] <- "B"
 testthat::expect_error(vi_widget(chart),class="vi_chart_error")
})

testthat::test_that("histogram shared boundaries honor supplied endpoint closure", {
 d <- data.frame(lower=c(0,1),upper=c(1,2),count=c(2,3),closure=c("[]","[]"))
 p <- vi_prepare_distribution(d,"histogram")
 testthat::expect_identical(vi_plot_option(vi_distribution(p,"histogram"))$series[[1]]$data[[1]][[4]],"[]")
 d$closure <- c("[)","[]")
 testthat::expect_s3_class(vi_distribution(vi_prepare_distribution(d,"histogram"),"histogram"),"vi_visualization")
})
