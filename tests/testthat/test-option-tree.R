test_that("published option snapshots keep nested cells independent", {
  source <- list(series=list(list(type="scatter", data=list(c(1, 2), c(3, 4)))),
                 title=list(text="Test", subtext=NULL))
  copied <- .vi_resolution_copy(source)
  expect_identical(copied, data.table::copy(source))
  data.table::setattr(copied$series[[1]]$data[[1]], "tag", "local")
  expect_null(attr(source$series[[1]]$data[[1]], "tag"))
  nested <- list(private=data.table::data.table(value=1:2))
  restored <- .vi_resolution_copy(nested)
  restored$private[, added := 3L]
  expect_identical(names(nested$private), "value")
})

test_that("special or unsupported option leaves retain their own admission rules", {
  for (leaf in list(factor("x"), matrix(1:4, 2), quote(x+1), as.raw(1))) {
    tree <- list(series=list(list(marker=leaf)))
    expect_type(.vi_cfg_hostile(tree), "character")
  }
  expect_false(.vi_plain_option(list(env=new.env())))
  expect_null(.vi_cfg_hostile(list(labels=c("first", "last"), title=list(show=TRUE))))
})
