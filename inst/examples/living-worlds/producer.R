# Optional upstream producer, not a VI optimizer. Requires DecisionIntelligence.
library(DecisionIntelligence);library(data.table)
out<-commandArgs(TRUE)[1];dir.create(out,recursive=TRUE,showWarnings=FALSE)
fixture<-aq_opt_fixture_direct()
units<-lapply(fixture$units,function(u)aq_opt_unit(u$meta$id,aq_opt_mapping_direct(u$payload,"spend"),control_min=.5,control_max=7.5))
caps<-c(tight=14,reference=18,wide=20)
returned<-lapply(names(caps),function(scenario) {
 spec<-aq_opt_spec(units,start_boundary="high_resource",traversal="remove_resource",step=list(kind="control_delta",value=.5),resource_lower=4,resource_upper=unname(caps[[scenario]]),coupling="separable",node_id="portfolio")
 result<-aq_opt_build_frontier(spec);stopifnot(isTRUE(result$ok))
 list(scenario=scenario,resource_cap=unname(caps[[scenario]]),states=as.list(result$states),units=as.list(result$unit_state),uncertainty=result$uncertainty)
})
saveRDS(returned,file.path(out,"returned-frontiers.rds"))
payload<-list(branches=returned,producer=list(package="DecisionIntelligence",version=as.character(packageVersion("DecisionIntelligence")),source=Sys.getenv("DECISIONINTELLIGENCE_SOURCE_SHA",unset="UNKNOWN")),scope="Maintained deterministic direct fixture under three explicit resource caps. Traversal step is not time; constraints are demonstration assumptions. No scientific uncertainty or real-world authority supplied.")
json<-jsonlite::toJSON(payload,digits=17,auto_unbox=TRUE,na="null",null="null")
check<-jsonlite::fromJSON(json,simplifyVector=FALSE)
walk<-function(a,b){if(is.numeric(a))stopifnot(isTRUE(all.equal(as.numeric(a),as.numeric(unlist(b)),tolerance=0)));if(is.list(a))for(n in seq_along(a))walk(a[[n]],b[[n]])}
walk(payload,check);writeLines(json,file.path(out,"frontiers.json"),useBytes=TRUE)
