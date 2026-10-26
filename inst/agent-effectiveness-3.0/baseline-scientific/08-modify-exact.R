source('bootstrap.R')
a<-readRDS('initial.rds');s<-a$spec;registry<-a$registry
frames<-vi_prepare_frames(inputs$states,'time','id',scenario='scenario',metadata=list(description='Explicitly simulated states, not observations or interpolations.'))
print(frames$frame_keys)
selected<-vi_frame_index(frames,data.table::data.table(scenario='alternative',time=2));print(selected);print(vi_frame_data(frames,selected)$data)
err<-tryCatch(vi_frame_index(frames,data.table::data.table(scenario='alternative',time=1)),error=function(e)conditionMessage(e));cat('ABSENT TIME REQUEST:',err,'\n');stopifnot(is.character(err))
recovered<-vi_frame_index(frames,data.table::data.table(scenario='alternative',time=2));stopifnot(identical(selected,recovered))
v<-vi_spec_patch(s$children[[1]],args=list(title='Simulated vectors - exact supplied states',color='#b45309'))
p<-vi_spec_patch(s$children[[2]],args=list(title='Simulated positions - select an identity'),style=list(colors='#b45309'))
f<-v$frames;f$index<-recovered
v<-vi_spec_modify(v,frames=f);p<-vi_spec_modify(p,frames=f)
final<-vi_spec_modify(s,children=list(p,v));print(vi_spec_validate(final,data=inputs));w<-vi_spec_render(final,data=inputs,designs=registry);cat('FIRST MODIFICATION SUCCESS\n');receipt<-vi_export(w,'final',title='Simulated states - alternative time 2');cat(receipt$index,'\n')
saveRDS(list(spec=final,registry=registry,inputs=inputs,selected_index=selected,absent_error=err), 'final.rds');writeLines(jsonlite::toJSON(final,auto_unbox=TRUE,pretty=TRUE,null='null'),'final-spec.json');writeLines(vi_design_export(registry),'designs.json')
stopifnot(identical(inputs,original_inputs));cat('INPUTS IDENTICAL:',identical(inputs,original_inputs),'\n')
