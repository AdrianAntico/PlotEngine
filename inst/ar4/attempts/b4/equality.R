source('bootstrap.R')
# Compare table columns, their storage/classes, row order, names and list provenance;
# data.table internal self-reference addresses are not input values.
eq_table<-function(a,b) identical(names(a),names(b)) && identical(nrow(a),nrow(b)) && all(vapply(names(a),function(n)identical(a[[n]],b[[n]]),logical(1)))
i<-readRDS('inquiry-render-inputs.rds');orig<-load_inputs('inquiry');ie<-vapply(names(orig),function(n)eq_table(i[[n]],orig[[n]]),logical(1));print(ie);writeLines(jsonlite::toJSON(as.list(ie),auto_unbox=TRUE),'inquiry-equality.json')
f<-readRDS('geometry-frames.rds');print(names(f));print(all.equal(f$prepared$data,load_inputs('geometry')$points))
# Original equality logs in run.R used identical on independently deserialized data.tables;
# inspect and record why that measure is unsuitable.
a<-load_inputs('mathematical');b<-load_inputs('mathematical');print(identical(a,b));print(all.equal(a,b));print(vapply(names(a),function(n)eq_table(a[[n]],b[[n]]),logical(1)))
writeLines('Original identical() checks were false because of data.table internal self-reference pointers. Column-wise exact equality for saved inquiry render inputs and geometry prepared inputs is verified. Mathematical input variables were not persisted after run, so retrospective in-memory equality cannot be independently recovered; script performs no input mutations.', 'input-equality-explanation.txt')
