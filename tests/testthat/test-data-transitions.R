test_that("compact correspondence preserves order, absence and source values", {
  d <- data.table::data.table(t=c(0,0,2.5,2.5),id=c("b","a","c","b"),
    value=c(1+2^-52,NA,Inf,-0),kind=c("observed","observed","simulated","simulated"))
  f <- vi_prepare_frames(d,"t","id",state_kind="kind",frame_registry=data.frame(t=c(0,1,2.5)))
  before <- data.table::copy(f)
  z <- vi_frame_transition(f,1,3)
  expect_identical(z$entities$entity_index,c(0L,1L,2L))
  expect_identical(z$entities$from_row,c(1L,2L,NA_integer_))
  expect_identical(z$entities$to_row,c(4L,NA_integer_,3L))
  expect_identical(z$state_kind,"kind")
  expect_identical(vi_frame_transition(f,2,3)$entities$to_row,c(3L,4L))
  expect_equal(nrow(vi_frame_transition(f,2,2)$entities),0)
  expect_identical(vi_frame_transition(f,1,1)$entities$from_row,c(1L,2L))
  z$from_key[,t:=99];z$entities[,entity_index:=99L]
  expect_equal(f,before);expect_identical(f$prepared$data$value,d$value)
  expect_error(vi_frame_transition(f,0,1),class="vi_data_error")
})
test_that("relationship correspondence exposes supplied rewiring and absent edges", {
  n <- vi_prepare_frames(data.frame(t=rep(c(1,3),each=2),id=rep(c("a","b"),2)),"t","id",
                         frame_registry=data.frame(t=c(1,2,3)))
  l <- vi_prepare_frames(data.frame(t=c(1,3,3),id=c("e","e","new"),
                                    s=c("a","b","a"),d=c("b","a","a")),"t","id")
  f <- vi_prepare_relationship_frames(n,l,"s","d");before <- data.table::copy(f)
  z <- vi_relationship_transition(f,1,3)$relationships
  expect_identical(z$entity_index,c(0L,1L))
  expect_identical(z$from_source_entity_index,c(0L,NA_integer_))
  expect_identical(z$to_source_entity_index,c(1L,0L))
  expect_identical(z$to_target_entity_index,c(0L,0L))
  expect_true(all(is.na(vi_relationship_transition(f,3,2)$relationships$to_row)))
  expect_equal(f,before)
})

test_that("process correspondence preserves supplied membership changes", {
  n <- vi_prepare_frames(data.frame(t=c(1,1,2,2),id=c("a","b","a","c"),
    team=c("inner",NA,"outer","inner")),"t","id")
  l <- vi_prepare_frames(data.frame(t=c(1,2),id="edge",s="a",d=c("b","c")),"t","id")
  x <- vi_process_structure(vi_prepare_relationship_frames(n,l,"s","d"),group="team",
    groups=data.frame(id=c("outer","inner"),parent=c(NA,"outer")))
  before <- data.table::copy(x)
  z <- vi_relationship_transition(x,1,2)
  expect_identical(z$nodes$entities$from_group_index,c(1L,NA_integer_,NA_integer_))
  expect_identical(z$nodes$entities$to_group_index,c(0L,NA_integer_,1L))
  expect_identical(z$nodes$entities$from_row,c(1L,2L,NA_integer_))
  expect_identical(z$nodes$entities$to_row,c(3L,NA_integer_,4L))
  z$nodes$entities[,from_group_index:=999L]
  expect_equal(x,before)
  expect_identical(x$process$parent_index,c(NA_integer_,0L))
})
