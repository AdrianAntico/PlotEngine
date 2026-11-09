# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed VI; compose existing reproducible source-bound examples.
library(PlotEngine)
args<-commandArgs(TRUE);out<-args[[1]];if(dir.exists(out))stop("Use a fresh output directory");dir.create(out,recursive=TRUE)
here<-dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[[1]]),winslash="/"));source<-file.path(dirname(here),"spectacular-worlds")
rscript<-file.path(R.home("bin"),"Rscript.exe")
status<-system2(rscript,c("--vanilla",shQuote(file.path(source,"guided.R")),shQuote(source),shQuote(file.path(out,"guided")),shQuote(file.path(here,"decision-frontiers.json"))))
stopifnot(status==0)
status<-system2(rscript,c("--vanilla",shQuote(file.path(source,"callouts.R")),shQuote(source),shQuote(file.path(out,"callouts"))))
stopifnot(status==0)
guided<-vi_open(file.path(out,"guided","experience.rds"));phase<-vi_open(file.path(out,"callouts","callouts.rds"))
world<-vi_tabs(list(phase,guided$widgets[[2]],guided$widgets[[3]]),titles=c("Fourier motion","Probability evolution","Decision branches"),height="1400px")
vi_save(world,file.path(out,"worlds.rds"));vi_save(world,file.path(out,"worlds.html"))
reopened<-vi_open(file.path(out,"worlds.rds"));edited<-vi_edit_view(reopened,list(1L,1L),title="An editable supplied coefficient")
vi_save(edited,file.path(out,"edited.rds"));vi_save(edited,file.path(out,"edited.html"))
jsonlite::write_json(list(save_reopen_edit=TRUE,scope="Shift/location/traversal NOT calendar time; assumed mass NOT confidence; decision uncertainty UNAVAILABLE"),file.path(out,"RECEIPT.json"),auto_unbox=TRUE)
