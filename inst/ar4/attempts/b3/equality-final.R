source('bootstrap.R')
for(id in c('forecast','decision','network')) {
 d<-readRDS(paste0(id,'-final-data.rds'));b<-load_inputs(id);cat('\n',id,'\n')
 for(n in names(d)) {
 if(id=='forecast') b[[n]]<-b[[n]][scenario=='quiet']
 cat(n,': ',isTRUE(all.equal(as.data.frame(d[[n]]),as.data.frame(b[[n]]))))
 cat('\n')
 }
}
d<-load_inputs('network');b<-copy(d);cat('copy equality before rendering: ',identical(b,d),'\n');print(all.equal(b,d))
attempt('network','recovery',function(){f<-vi_prepare_frames(d$trajectory,'time','node',scenario='scenario');saveRDS(f,'network-identity-frames.rds');print(f$frame_keys);print(f$entity_keys);print(vi_frame_data(f,2)$metadata$frame);TRUE})
