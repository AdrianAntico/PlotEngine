test_that("native plain style merge preserves key order, inputs and fallbacks", {
  native <- function(base, patch, component=c("series","xAxis"))
    .Call(C_pe_merge_options, base, patch, component)
  base <- list(first=1L, title=list(text="Title", style=list(color="red")), untouched=NULL)
  patch <- list(new=FALSE, title=list(style=list(color="blue", size=15L)), first=c(2,3))
  expected <- list(first=c(2,3),title=list(text="Title",style=list(color="blue",size=15L)),
                   untouched=NULL,new=FALSE)
  original <- serialize(base,NULL)
  result <- native(base,patch)
  expect_identical(result,expected)
  result$title$style$color <- "green"
  expect_identical(serialize(base,NULL),original)
  expect_identical(patch$title$style$color,"blue")
  for (special in list(list(xAxis=list(name="Axis")),list(series=list(list(value=1))),
                       list(x=NULL),list(x=structure(1,class="extension")),
                       list(x=list()),list(x=as.Date("2020-01-01")),
                       setNames(list(1,2),c("x","x"))))
    expect_null(native(base,special))
  expect_null(native(structure(list(first=1L),class="custom"),patch))
})

test_that("overlapping and appended style properties match the recursive R resolver", {
  merge <- .vi_basis_merge
  # The reference uses the same semantics with the shortcut disabled at every depth.
  reference_env <- new.env(parent=environment(merge))
  b <- body(merge)
  fast <- which(vapply(as.list(b),function(expr)
    any(grepl("C_pe_merge_options",deparse(expr),fixed=TRUE)),FALSE))
  expect_length(fast,1L)
  b[[fast]] <- NULL
  body(merge) <- b
  environment(merge) <- reference_env
  reference_env$.vi_basis_merge <- merge
  set.seed(248)
  for (i in 1:40) {
    keys <- sample(letters[1:12],7)
    base <- setNames(lapply(keys,function(k) list(size=runif(1),line=list(width=1L))),keys)
    patch <- setNames(lapply(keys,function(k) list(line=list(width=3L,color=k),opacity=.4)),sample(letters[1:12],7))
    arguments <- list(base=base,patch=patch,components=c("xAxis","series"),seeds=list(),
                      own=NULL,record=FALSE,respect=FALSE,state=NULL)
    expect_identical(do.call(.vi_basis_merge,arguments),do.call(merge,arguments))
  }
})
