.libPaths(c("C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VI-human-experience-2.0/qualification-10b762b6fd49/VisualizationIntelligence.Rcheck","C:/Users/Bizon/AppData/Local/R/win-library/4.5"))
library(VisualizationIntelligence)
source("../fixtures.R")
original_inputs <- data.table::copy(inputs)
.record <- function(name){cat(jsonlite::toJSON(list(api=name),auto_unbox=TRUE),"\n",file="calls.jsonl",append=TRUE)}
for(.n in c("vi_discover","vi_spec","vi_spec_validate","vi_spec_render","vi_spec_modify","vi_spec_patch","vi_spec_inspect","vi_export","vi_design_register","vi_design_registry","vi_design","vi_design_apply","vi_experience_tables","vi_customize","vi_evolution","vi_board","vi_selection")){
 if(exists(.n,as.environment("package:VisualizationIntelligence"),inherits=FALSE))trace(.n,tracer=substitute(.GlobalEnv$.record(N),list(N=.n)),print=FALSE,where=as.environment("package:VisualizationIntelligence"))
}
