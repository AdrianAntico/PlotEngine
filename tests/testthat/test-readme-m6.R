test_that("current README R programs are independent and match the generated page", {
 root<-normalizePath(testthat::test_path("../.."),winslash="/",mustWork=TRUE)
 if(!file.exists(file.path(root,"README.md")))skip("Source-tree documentation gate; run maintained generator checks on the source checkout")
 manifest<-jsonlite::read_json(file.path(root,"inst/examples/plotengine/MANIFEST.json"),simplifyVector=FALSE)
 readme<-paste(readLines(file.path(root,"docs-site/docs/handbook.md"),warn=FALSE,encoding="UTF-8"),collapse="\n")
 workflows<-paste(readLines(file.path(root,"docs-site/source/docs/PUBLIC-API-WORKFLOWS.md"),warn=FALSE,encoding="UTF-8"),collapse="\n")
 rows<-Filter(function(r)r$language=="r",manifest)
 expect_setequal(vapply(Filter(function(r)!is.null(r$workflow),rows),function(r)as.integer(r$workflow),0L),1:10)
 expect_setequal(vapply(Filter(function(r)!is.null(r$gallery),rows),`[[`,"","gallery"),c("areas","bars","heatmap","forest","ternary","surface3d","composition"))
 original<-getwd();on.exit(setwd(original),add=TRUE);executed<-0L;parsed<-0L
 for(i in seq_along(rows)) {
  row<-rows[[i]];path<-file.path(root,"inst/examples/plotengine",row$path)
  code<-paste(readLines(path,warn=FALSE,encoding="UTF-8"),collapse="\n")
  if(!is.null(row$workflow))expect_true(grepl(code,readme,fixed=TRUE)||grepl(code,workflows,fixed=TRUE),info=row$path) else expect_match(row$verification,"^historical image;")
  script<-parse(text=code)
  if(!is.null(row$artifact))expect_true(file.exists(file.path(root,row$artifact)),info=row$artifact)
  if(isTRUE(row$interactive)){parsed<-parsed+1L;next}
  work<-tempfile("plotengine-readme-");dir.create(work);setwd(work)
  eval(script,envir=new.env(parent=globalenv()));executed<-executed+1L
 }
 expect_identical(executed,16L);expect_identical(parsed,1L)
 atlas<-jsonlite::read_json(file.path(root,"inst/examples/plotengine/atlas/BUILD-MANIFEST.json"),simplifyVector=FALSE)
 expect_equal(atlas$families,33);expect_equal(atlas$themes,32);expect_length(atlas$images,202)
 # Preserve historical image bytes; their original API source hashes remain
 # provenance, not assertions about the newly migrated program syntax.
 exact<-vapply(atlas$images,function(image)identical(digest::digest(file=file.path(root,image$image),algo="sha256"),image$sha256),logical(1))
 expect_true(all(exact),info=paste(vapply(atlas$images[!exact],`[[`,"","image"),collapse=", "))
 current<-jsonlite::read_json(file.path(root,"inst/examples/plotengine/readme/MANIFEST.json"),simplifyVector=FALSE)
 expect_length(current$examples,344L)
 expect_equal(sum(vapply(current$examples,function(r)!is.null(r$artifact),logical(1))),326L)
 for(record in current$examples) {
  expect_identical(digest::digest(file=file.path(root,record$source),algo="sha256"),record$source_sha256)
  expect_equal(record$installed_returncode,0L)
  if(!is.null(record$artifact)) {
   expect_identical(digest::digest(file=file.path(root,record$artifact),algo="sha256"),record$artifact_sha256)
   expect_true(record$scientific_bits_unchanged)
  }
 }
})
