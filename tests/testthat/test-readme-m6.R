test_that("current README R programs are independent and match the generated page", {
 root<-normalizePath(testthat::test_path("../.."),winslash="/",mustWork=TRUE)
 manifest<-jsonlite::read_json(file.path(root,"inst/examples/plotengine/MANIFEST.json"),simplifyVector=FALSE)
 readme<-paste(readLines(file.path(root,"README.md"),warn=FALSE,encoding="UTF-8"),collapse="\n")
 rows<-Filter(function(r)r$language=="r",manifest)
 expect_setequal(vapply(Filter(function(r)!is.null(r$workflow),rows),function(r)as.integer(r$workflow),0L),1:10)
 expect_setequal(vapply(Filter(function(r)!is.null(r$gallery),rows),`[[`,"","gallery"),c("areas","bars","heatmap","forest","ternary","surface3d","composition"))
 original<-getwd();on.exit(setwd(original),add=TRUE);executed<-0L;parsed<-0L
 for(i in seq_along(rows)) {
  row<-rows[[i]];path<-file.path(root,"inst/examples/plotengine",row$path)
  code<-paste(readLines(path,warn=FALSE,encoding="UTF-8"),collapse="\n")
  expect_true(grepl(code,readme,fixed=TRUE),info=row$path)
  script<-parse(text=code)
  if(!is.null(row$artifact))expect_true(file.exists(file.path(root,row$artifact)),info=row$artifact)
  if(isTRUE(row$interactive)){parsed<-parsed+1L;next}
  work<-tempfile("plotengine-readme-");dir.create(work);setwd(work)
  eval(script,envir=new.env(parent=globalenv()));executed<-executed+1L
 }
 expect_identical(executed,16L);expect_identical(parsed,1L)
})
