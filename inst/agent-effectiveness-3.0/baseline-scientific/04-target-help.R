source('bootstrap.R')
for(q in c('vector field','state vectors','phase space','scatter')) {cat('\nQUERY ',q,'\n'); d<-vi_discover(q,limit=2,compact=TRUE); print(d); cat(jsonlite::toJSON(d,pretty=TRUE,auto_unbox=TRUE), '\n')}
for(n in c('vi_vector','vi_phase_space','vi_scatter','vi_board','vi_spec_patch','vi_spec_inspect','vi_frames','vi_frame')) {cat('\n',n,'\n');if(exists(n)) print(args(get(n)));h<-help(n,package='VisualizationIntelligence');if(length(h))cat(tools::Rd2txt(utils:::.getHelpFile(h)))}
