source('bootstrap.R')
for(p in c('mathematical-initial','mathematical-final','geometry-initial','geometry-final','inquiry-recovered','inquiry-final')) {files<-list.files(p,recursive=TRUE,full.names=TRUE);h<-file.path(p,'index.html');cat(p,'files=',length(files),'html_bytes=',file.info(h)$size,'\n');stopifnot(file.exists(h),file.info(h)$size>0);cat(substr(readLines(h,warn=FALSE)[1],1,120),'\n')}
print(readRDS('geometry-exact-state.rds')$data)
cat(readLines('input-equality.json'),sep='\n');cat(readLines('inquiry-equality.json'),sep='\n')
