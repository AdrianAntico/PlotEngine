library(testthat)
library(data.table)
library(VisualizationIntelligence)
test_that("reviewed adversarial names and owner metadata cannot silently disappear",{
 d <- data.table(A=c(1,2),B=c(3,4))
 expect_identical(names(vi_pivot_longer(d,character(),c("A","B"),names_to=".vi_row")),c(".vi_row","value"))
 expect_identical(names(vi_pivot_longer(d,character(),c("A","B"),values_to=".vi_row")),c("measure",".vi_row"))
 n <- data.table(id=c("A","B"));l <- data.table(source="A",target="B")
 expect_error(vi_prepare_network(n,l,list(shape="hierarchy")),class="vi_data_error")
 custom <- structure("a",class="unsupported_owner_type")
 expect_error(vi_data_payload(vi_prepare_data(data.table(x=custom))),class="vi_data_error")
 empty <- data.table(id=integer(),measure=character(),value=double())
 expect_identical(vi_pivot_wider(empty,"id")$id,integer())
})

test_that("mutable shape invariants are revalidated at consumption",{
 h <- vi_prepare_distribution(data.table(lower=0,upper=1,count=1,closure="[)"),"histogram")
 h$data$lower <- 3;expect_error(vi_validate_data(h),class="vi_data_error")
 t <- vi_prepare_hierarchy(data.table(id=c("A","B"),parent=c(NA_character_,"A"),value=c(2,1)),"A",FALSE)
 t$data$parent <- c("B","A");expect_error(vi_validate_data(t),class="vi_data_error");expect_error(vi_data_payload(t),class="vi_data_error")
})

test_that("source identity mismatches and malformed envelopes refuse",{
 d <- data.table(v=2,lo=1,hi=3)
 u <- list(id="I",target=vi_ref("v"),lower=vi_ref("lo"),upper=vi_ref("hi"),kind="confidence",source_ref="foreign")
 expect_error(vi_prepare_data(d,list(source=list(id="owner"),uncertainty=list(u))),class="vi_data_error")
 expect_error(vi_validate_data(structure(1,class="vi_prepared_data")),class="vi_data_error")
})

 test_that("Pareto mutation and stale ordering refuse at consumption", {
   make <- function() vi_prepare_pareto(data.table(id=c("A","B","C"),score=c(6,-3,1)),"score",2,"absolute")
   p <- make(); expect_identical(p$data$share,c(.6,.3))
   p$data$share[1] <- 99; expect_error(vi_validate_data(p),class="vi_data_error")
   p <- make(); p$data$score[1] <- 7; expect_error(vi_data_payload(p),class="vi_data_error")
   p <- make(); p$metadata$pareto$denominator <- 11; expect_error(vi_validate_data(p),class="vi_data_error")
   p <- make(); expect_error(vi_order_rows(p,"score"),class="vi_data_error")
 })
