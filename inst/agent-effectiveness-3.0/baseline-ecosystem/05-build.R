source('bootstrap.R')
hit<-vi_discover('ranking uncertainty stability')[[1]]
tables<-vi_experience_tables('experience.ranking',inputs$ranking)
registry<-vi_design_register(vi_design_registry(),'research',settings=list(mode='light',style='scientific',colors=c('#185c74','#d88030'),font_size=14),kind='project')
initial<-vi_spec_modify(hit$constructors[[1]]$minimal_spec,design='research')
print(vi_spec_validate(initial,tables))
initial_display<-vi_spec_render(initial,tables,designs=registry,render=FALSE)
cat('FIRST CONSTRUCTION SUCCESS\n')
vi_export(initial_display,'initial',title='Supplied ranking returns - initial')
children<-initial$children
changed_args<-children[[1]]$args
changed_args$title<-'Point score and P(best)'
changed_args$legend<-'top'
children[[1]]<-vi_spec_modify(children[[1]],args=changed_args)
stopifnot(identical(children[[1]]$mapping,initial$children[[1]]$mapping))
cat('FIRST MODIFICATION SUCCESS; MAPPING RETAINED\n')
# Preserve all five views, with uncertainty adjacent to probability comparisons.
final<-vi_spec_modify(initial,children=children[c(1,2,4,5,3)],args=list(columns=2))
print(vi_spec_validate(final,tables)); print(vi_spec_inspect(final))
final_display<-vi_spec_render(final,tables,designs=registry,render=FALSE)
vi_export(final_display,'final',title='Supplied ranking returns - revised')
writeLines(jsonlite::toJSON(initial,auto_unbox=TRUE,null='null',digits=17,pretty=TRUE),'initial-spec.json')
writeLines(jsonlite::toJSON(final,auto_unbox=TRUE,null='null',digits=17,pretty=TRUE),'final-spec.json')
writeLines(vi_design_export(registry),'designs.json')
saveRDS(list(initial=initial,final=final,tables=tables,registry=registry),'specs-and-data.rds')
stopifnot(identical(inputs,original_inputs))
cat('INPUTS IDENTICAL:',identical(inputs,original_inputs),'\n')
cat('FINAL EXPORTS:',file.exists('initial/index.html'),file.exists('final/index.html'),'\n')
