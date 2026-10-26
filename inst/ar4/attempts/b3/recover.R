source('bootstrap.R')
attempt('network','recovery',function(){
 d<-load_inputs('network');b<-copy(d);s<-readRDS('network-initial-spec.rds')
 ch<-lapply(seq_along(s$children),function(i)vi_spec_patch(s$children[[i]],args=list(title=paste('Supplied network results - view',i)),style=list(mode='light',colors=c('#007C91','#D55E00'),style='scientific',font_size=14)))
 for(i in 2:3)ch[[i]]<-vi_spec_patch(ch[[i]],interactions=list(selection=list(keys='node',scope='entity')))
 player<-vi_spec('vi_bar',data='counts',mapping=list(x='state',y='nodes'),args=list(title='Returned state counts - exact scenario and time',x_label='Returned state',y_label='Supplied node count',y_min=0,y_max=7),frames=list(data_ref='counts',time='time',keys='state',scenario='scenario'),style=list(mode='light',colors='#007C91'))
 s<-vi_spec_modify(s,children=c(ch,list(player)));o<-vi_spec_render(s,d,render=FALSE)
 saveRDS(s,'network-final-spec.rds');jsonlite::write_json(s,'network-final-spec.json',auto_unbox=TRUE,pretty=TRUE);saveRDS(o,'network-final-retained.rds');saveRDS(d,'network-final-data.rds');print(vi_spec_inspect(s,d));print(vi_export(o,'network-final-html'));stopifnot(identical(b,d),identical(d,load_inputs('network')))
 f<-vi_prepare_frames(d$trajectory,'time','node',scenario='scenario');saveRDS(f,'network-identity-frames.rds');print(f$frame_keys);print(f$entity_keys);print(vi_frame_data(f,2)$metadata$frame)
 TRUE
})
for(id in c('forecast','decision','network')){cat('\nCHECK',id,'\n');s<-readRDS(paste0(id,'-final-spec.rds'));o<-readRDS(paste0(id,'-final-retained.rds'));print(class(o));print(file.info(paste0(id,'-final-html/index.html'))$size);print(vi_spec_validate(s,readRDS(paste0(id,'-final-data.rds'))))}
