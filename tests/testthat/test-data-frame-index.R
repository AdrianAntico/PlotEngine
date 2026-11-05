test_that("exact frame lookup coordinates differently ordered supplied registries", {
  d <- data.table::data.table(branch=c("a","b"),t=c(0,2.5),id="x",value=c(4,7))
  reg <- data.table::data.table(branch=c("a","a","b"),t=c(0,1.25,2.5))
  a <- vi_prepare_frames(d,"t","id",scenario="branch",frame_registry=reg)
  b <- vi_prepare_frames(d,"t","id",scenario="branch",frame_registry=reg[c(3,1,2)])
  q <- data.table::data.table(branch=c("b","a","b"),t=c(2.5,1.25,2.5),unused=1:3)
  before <- data.table::copy(q);ab <- data.table::copy(a)
  expect_identical(vi_frame_index(a,q),c(3L,2L,3L))
  expect_identical(vi_frame_index(b,q),c(1L,3L,1L))
  expect_identical(nrow(vi_frame_data(a,vi_frame_index(a,q[2]))$data),0L)
  expect_identical(vi_frame_index(a,q[0]),integer())
  expect_equal(q,before);expect_equal(a,ab)
})

test_that("lookup preserves Date and literal missing keys and refuses coercion", {
  d <- data.frame(t=as.Date(c("2026-01-01",NA)),id="a")
  f <- vi_prepare_frames(d,"t","id")
  expect_identical(vi_frame_index(f,d[2:1,"t",drop=FALSE]),c(2L,1L))
  code <- function(expr)tryCatch(base::force(expr),vi_data_error=function(e)e$code)
  expect_identical(code(vi_frame_index(f,data.frame(t=as.numeric(d$t)))),"FRAME_KEY_TYPE")
  expect_identical(code(vi_frame_index(f,data.frame(t=as.Date("2026-01-02")))),"UNKNOWN_FRAME_KEY")
})

test_that("relationship lookup follows node frame identity without materialization", {
  n <- vi_prepare_frames(data.frame(t=c(1,3),id="a"),"t","id",
                         frame_registry=data.frame(t=c(1,2,3)))
  e <- vi_prepare_frames(data.frame(t=3,id="self",from="a",to="a"),"t","id")
  f <- vi_prepare_relationship_frames(n,e,"from","to")
  expect_identical(vi_frame_index(f,data.frame(t=c(3,2))),c(3L,2L))
  expect_identical(nrow(vi_relationship_frame(f,vi_frame_index(f,data.frame(t=2)))$links$data),0L)
})
