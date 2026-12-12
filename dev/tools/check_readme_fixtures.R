# Verify original R table literals without evaluating any retired interface.
args <- commandArgs(trailingOnly=TRUE)
root <- if(length(args))normalizePath(args[[1]],winslash="/",mustWork=TRUE)else normalizePath(getwd(),winslash="/",mustWork=TRUE)
coverage <- jsonlite::read_json(file.path(root,"inst/examples/plotengine/readme/COVERAGE.json"),simplifyVector=FALSE)
count <- 0L
for(item in coverage$examples) {
 if(item$language != "r")next
 tables <- list()
 for(node in parse(file=file.path(root,item$source),keep.source=FALSE,encoding="UTF-8")) {
  if(is.call(node)&&identical(node[[1]],as.name("<-"))&&is.symbol(node[[2]])&&is.call(node[[3]])&&identical(node[[3]][[1]],as.name("data.table")))tables[[as.character(node[[2]])]]<-node[[3]]
 }
 for(name in names(item$prepared_table_ast_sha256)) {
  stopifnot(identical(digest::digest(tables[[name]],algo="sha256"),item$prepared_table_ast_sha256[[name]]))
  count <- count+1L
 }
}
cat("Original R prepared table ASTs preserved:",count,"\n")
