source('bootstrap.R')
registry<-readRDS('designs.rds');d<-load_inputs('inquiry');original<-copy(d)
save_result<-function(phase,s){saveRDS(s,paste0('inquiry-',phase,'-spec.rds'));writeLines(jsonlite::toJSON(s,auto_unbox=TRUE,pretty=TRUE,null='null'),paste0('inquiry-',phase,'-spec.json'));print(vi_spec_inspect(s,d,registry));o<-vi_spec_render(s,d,designs=registry,render=FALSE);saveRDS(o,paste0('inquiry-',phase,'-retained.rds'));print(vi_export(o,paste0('inquiry-',phase)));s}
s<-attempt('inquiry','recovery',function(){d$scene_edges_display<-copy(d$scene_edges);d$scene_edges_display[is.na(label),label:=relation];saveRDS(d$scene_edges_display,'inquiry-display-edges.rds');s<-readRDS('inquiry-initial-spec.rds');s<-vi_spec_patch(s,args=list(edges=list(data_ref='scene_edges_display')));save_result('recovered',s)})
if(!is.null(s))attempt('inquiry','modification',function(){s<-vi_spec_patch(s,args=list(title='Supplied simpler inquiry: needs, repairs and realizes'),style=list(mode='light',font_size=16));save_result('final',s)})
stopifnot(identical(d[names(original)],original));writeLines('Original inquiry tables unchanged. Display-only missing edge labels replaced with their supplied relation strings.','inquiry-equality.txt')
for(id in c('mathematical','geometry','inquiry')){p<-paste0(id,'-final-retained.rds');if(file.exists(p)){cat('\nRETAINED',id,'\n');str(readRDS(p),max.level=2)}}
cat('\nSUPPLIED INQUIRY\n');print(original$outcomes);print(original$paths);print(original$scene_edges);cat('\nFILES\n');print(list.files(pattern='spec|retained|equality'))
