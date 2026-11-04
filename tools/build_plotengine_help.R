# Generate lifecycle help from actual parsed public definitions. Never source the package.
root <- normalizePath(file.path(dirname(commandArgs(FALSE)[grep('^--file=',commandArgs(FALSE))]),'..'),winslash='/',mustWork=FALSE)
args <- commandArgs(trailingOnly=TRUE)
if(length(args))root<-normalizePath(args[[1L]],winslash='/',mustWork=TRUE) else stop('Supply the absolute PlotEngine source root')
namespace<-readLines(file.path(root,'NAMESPACE'),warn=FALSE)
exports<-sub('^export\\((.*)\\)$','\\1',grep('^export\\(',namespace,value=TRUE))
definitions<-list()
for(file in sort(list.files(file.path(root,'R'),pattern='\\.[Rr]$',full.names=TRUE))) {
 for(expr in parse(file=file,keep.source=FALSE)) {
  if(is.call(expr)&&identical(expr[[1L]],as.name('<-'))&&is.symbol(expr[[2L]])&&is.call(expr[[3L]])&&identical(expr[[3L]][[1L]],as.name('function')))
   definitions[[as.character(expr[[2L]])]]<-expr[[3L]][[2L]]
 }
}
managed<-c('Save','Open','Export','PlotOption','Live','State','Output','Render','Display','Panel','JS','Trust','World','Play','Pause','Step','Rewind','Seek','Snapshot','DataOnlyOption')
escape<-function(x){x<-gsub('\\','\\\\',x,fixed=TRUE);x<-gsub('{','\\{',x,fixed=TRUE);x<-gsub('}','\\}',x,fixed=TRUE);gsub('%','\\%',x,fixed=TRUE)}
for(name in managed) {
 fields<-definitions[[name]];if(is.null(fields))stop('Missing actual public definition: ',name)
 fn<-eval(call('function',fields,quote(NULL)))
 usage<-paste(deparse(args(fn),width.cutoff=80),collapse='\n')
 usage<-sub('^function[[:space:]]*',name,usage);usage<-sub('\nNULL$','',usage);usage<-gsub('%','\\%',usage,fixed=TRUE)
 purpose<-switch(name,Update='Update an existing retained or live visualization.',Save='Save an editable chart/composition archive or a portable immutable theme.',Open='Reopen an existing editable archive or portable theme through its validated contract.',Export='Export interactive HTML using the existing local renderer assets.',PlotOption='Inspect a detached native option representation.',Live='Bind an existing R Shiny output and retained chart to the asynchronous update lifecycle.',State='Read actual browser acknowledgement; an R send does not prove native paint.',Output='Create an R Shiny output container.',Render='Render a retained chart through the existing R Shiny widget binding.',Display='Compose independent retained charts with stable identities, responsive placement and nesting.',Panel='Specify one child panel and its existing placement constraints.',JS='Construct explicitly authorized native JavaScript; ordinary strings are never executed.',Trust='Explicit session/script callback permission; never archived or granted by imported data.',World='Bind supplied scientific states and identities to retained chart views.',Snapshot='Capture the existing last-observed acknowledged paused scientific position; not atomic camera/zoom state.',DataOnlyOption='Create the existing callback-free native representation of supplied intervals or diagnostics.',paste('Existing supplied-frame',tolower(name),'operation. No analytical estimates are made.'))
 lines<-c(paste0('\\name{',name,'}'),paste0('\\alias{',name,'}'),paste0('\\title{',purpose,'}'),paste0('\\description{',purpose,'}'),paste0('\\usage{',usage,'}'),'\\arguments{')
 for(field in names(fields))lines<-c(lines,paste0('\\item{',escape(field),'}{',escape(switch(field,data='Supplied observations in a data.table or prepared envelope.',chart='Existing retained chart or host-specific live handle.',path='Existing/new file or export path as appropriate. R editable chart archives use .rds; themes use portable JSON.',views='Ordered list of retained chart templates.',time='Supplied state coordinate column; a parameter is not automatically calendar time.',keys='Supplied persistent identity columns; unrelated scientific relationships are never inferred.',view='Stable panel id or an explicit nested one-based selector path.',theme='Built-in theme name or immutable Theme value.',guide='Existing supplied presentation-column mapping; no calculations.',overwrite='Explicit permission to replace an existing saved file. Export directories retain their existing refusal behavior.',timeout='Existing live deadline where supported; R State remains asynchronous.',code='Caller-authored JavaScript expression requiring explicit Trust permission.',enabled='Logical explicit callback permission in the existing context.',session='Existing Shiny session; isolation and current acknowledgement rules remain authoritative.',height='Existing native panel/host size. Scientific geometry is not distorted to fill space.',width='Existing native host width.',frame='One-based supplied frame position.',index='One-based authored supplied-state index.',delta='Nonzero integer number of supplied states; no interpolation or estimates.',interval='Existing playback cadence in milliseconds.',loop='Explicit existing playback loop choice.',expr='Retained chart expression; evaluated by the existing Shiny binding.', 'Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.')),'}'))
 lines<-c(lines,'}', '\\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}', '\\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.}', '\\seealso{\\code{Lines}, \\code{Update}, \\code{TitleStyle}}')
 writeLines(lines,file.path(root,'man',paste0(name,'.Rd')),useBytes=TRUE)
}
# Only obsolete direct help files are removed; all originals remain in preserved Git history.
man<-normalizePath(file.path(root,'man'),winslash='/',mustWork=TRUE)
for(file in list.files(man,pattern='\\.Rd$',full.names=TRUE)) {
 target<-normalizePath(file,winslash='/',mustWork=TRUE)
 if(!startsWith(target,paste0(man,'/')))stop('Help path escaped the source man directory')
 if(!tools::file_path_sans_ext(basename(target))%in%exports)unlink(target,recursive=FALSE)
}
cat('Actual public lifecycle help generated; obsolete direct help removed within verified source/man only\n')