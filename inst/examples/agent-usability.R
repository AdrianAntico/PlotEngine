# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rscript <installed-package>/examples/agent-usability.R NEW_OUTPUT_DIRECTORY
library(PlotEngine)
source(system.file("examples","agent-usability","workflow.R",package="PlotEngine"))
inputs<-agent_fixture();inputs$initial<-inputs$states[scenario=="baseline"&time==0]
before<-data.table::copy(inputs);recipes<-agent_specs()
charts<-lapply(recipes$specs,vi_spec_render,data=inputs,render=FALSE)
inspection<-lapply(recipes$specs,vi_spec_inspect)
stopifnot(identical(inputs,before))
args<-commandArgs(trailingOnly=TRUE)
if(length(args)) {
 out<-args[1];if(dir.exists(out))stop("Choose a new output directory");dir.create(out,recursive=TRUE)
 for(n in names(charts))vi_export(charts[[n]],file.path(out,n),title=paste("Agent",n))
 jsonlite::write_json(list(cards=recipes$cards,metrics=agent_metrics(),inspection=inspection),file.path(out,"agent-results.json"),pretty=TRUE,auto_unbox=TRUE,null="null",digits=17)
 jsonlite::write_json(recipes$specs,file.path(out,"specifications.json"),pretty=TRUE,auto_unbox=TRUE,null="null",digits=17)
 saveRDS(list(specs=recipes$specs,inputs=inputs),file.path(out,"readback.rds"))
}
invisible(charts)
