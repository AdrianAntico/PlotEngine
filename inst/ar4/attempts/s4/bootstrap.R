options(warn=1)
.libPaths(c('C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/agent-reliability-4.0/library-successor', 'C:/Users/Bizon/AppData/Local/R/win-library/4.5'))
library(VisualizationIntelligence)
library(data.table)
load_inputs <- function(id) readRDS(file.path('C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/agent-reliability-4.0/inputs-successor',paste0(id,'.rds')))
record <- function(x) cat(jsonlite::toJSON(x,auto_unbox=TRUE,null='null'), '\n',file='attempts.jsonl',append=TRUE)
attempt <- function(task,stage,fn) {
 if(!stage %in% c('construction','modification','recovery')) stop('Use a declared attempt stage')
 started<-proc.time()[['elapsed']]
 record(list(event='begin',task=task,stage=stage))
 tryCatch({value<-fn();record(list(event='end',task=task,stage=stage,status='returned',seconds=proc.time()[['elapsed']]-started));value},error=function(e){record(list(event='end',task=task,stage=stage,status='error',error=conditionMessage(e),seconds=proc.time()[['elapsed']]-started));message(conditionMessage(e));NULL})
}
.record_api <- function(name) cat(jsonlite::toJSON(list(api=name),auto_unbox=TRUE),'\n',file='calls.jsonl',append=TRUE)
for(.n in c('vi_discover','vi_spec','vi_spec_validate','vi_spec_render','vi_spec_modify','vi_spec_patch','vi_spec_inspect','vi_export','vi_design_register','vi_design_registry','vi_design','vi_design_apply','vi_customize','vi_evolution','vi_board','vi_selection','vi_prepare_frames','vi_save','vi_open')) {
 if(exists(.n,as.environment('package:VisualizationIntelligence'),inherits=FALSE)) trace(.n,tracer=substitute(.GlobalEnv$.record_api(N),list(N=.n)),print=FALSE,where=as.environment('package:VisualizationIntelligence'))
}
