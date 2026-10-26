source('bootstrap.R')
for(i in c('mathematical','inquiry','supplied 3D positions')){cat('\nROUTE',i,'\n');d<-vi_discover(i,compact=FALSE,executable=TRUE);print(d);saveRDS(d,paste0(gsub(' ','-',i),'-discovery.rds'))}
for(n in c('vi_spec','vi_spec_modify','vi_export','vi_design_register','vi_spec_patch','vi_spec_render','vi_frame','vi_select_frame','vi_prepare_frames')){cat('\nFORMALS',n,'\n');if(exists(n))print(args(get(n)))}
