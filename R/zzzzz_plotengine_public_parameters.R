.pe_supplied_values <- function(frame, call, defaults=character()) {
 # Retain the frame order used by as.list(environment()), including explicit
 # NULLs and real defaults. Unused .pe_missing promises need no evaluation.
 present <- c(names(call)[-1L], defaults)
 keys <- ls(frame, sorted=FALSE)
 mget(keys[keys %in% present], envir=frame, inherits=FALSE)
}
# Public authoring names normalize into the existing native/compiler contract.
.pe_public_contains <- function(value,classes) {
 if(inherits(value,classes))return(TRUE)
 if(inherits(value,'pe_per_target'))return(.pe_public_contains(value$values,classes))
 is.list(value)&&any(vapply(value,.pe_public_contains,logical(1),classes))
}
.pe_public_typed <- function(value,name,field) {
 if(is.null(value))return(TRUE)
 if(inherits(value,'pe_collection_config')){
  if(!identical(attr(value,'pe_constructor'),name))return(FALSE)
  if(inherits(value$group,'pe_named_components_params'))return(isTRUE(field$record))
  return(isTRUE(field$array)||identical(field$collection,'ComponentsParams'))
 }
 if(inherits(value,'pe_configuration'))return(identical(attr(value,'pe_constructor'),name))
 if(inherits(value,'pe_per_target'))return(all(vapply(value$values,.pe_public_typed,logical(1),name,field)))
 FALSE
}
.pe_expand_marks <- function(config) {
 # Native arrays are data. Only positional assignments determine the count.
 sizes <- function(node) {
  if(inherits(node,"pe_per_target")) {
   if(!is.null(names(node$values)))stop("Repeated marks require positional columns, not named targets",call.=FALSE)
   return(length(node$values))
  }
  if(inherits(node,"pe_configuration"))return(unlist(lapply(node,sizes),use.names=FALSE))
  NULL
 }
 counts <- unique(sizes(config))
 if(!length(counts))return(config)
 if(length(counts)!=1L)stop("Repeated mark columns must have equal lengths",call.=FALSE)
 indices <- seq_len(counts)
 ComponentsParams(items=lapply(indices,function(i).pe_resolve_target(config,indices,i)))$items
}
.pe_public_lower_typed <- function(value) {
 if(inherits(value,'pe_collection_config'))value<-value$group
 if(inherits(value,'pe_per_target'))return(perTarget(lapply(value$values,.pe_public_lower_typed)))
 if(inherits(value,'pe_named_components_params'))return(stats::setNames(value$items,value$names))
 if(inherits(value,'pe_components_params'))return(value$items)
 if(inherits(value,'pe_configuration')&&identical(attr(value,'pe_constructor'),'dataZoom'))return(value$`__parts`)
 value
}
.pe_public_js <- function(value) {
 if(is.null(value)||inherits(value,'JS_EVAL'))return(TRUE)
 if(inherits(value,'pe_per_target'))return(all(vapply(value$values,.pe_public_js,logical(1))))
 is.list(value)&&all(vapply(value,.pe_public_js,logical(1)))
}
.pe_public_values <- function(operation,values) {
 parts<-strsplit(operation,':',fixed=TRUE)[[1L]];kind<-parts[[1L]];name<-parts[[2L]]
 fields<-.vi_cfg_record(if(kind=="config") "constructors" else "operations", name)
 if(kind=='config')for(key in intersect(names(values),c('ComponentsParams','NamedComponentsParams'))){
  group<-values[[key]]
  if(identical(group,.pe_missing))next
  cls<-if(key=='ComponentsParams')'pe_components_params' else 'pe_named_components_params'
  if(is.null(fields[[key]])||!inherits(group,cls))stop(key,' requires ',key,'(...)',call.=FALSE)
  if(length(values)!=1L)stop('Supply ',key,' alone, without individual settings',call.=FALSE)
  valid<-vapply(group$items,function(x)inherits(x,'pe_configuration')&&!inherits(x,'pe_collection_config')&&identical(attr(x,'pe_constructor'),name),logical(1))
  if(!all(valid))stop(key,' requires matching individual ',toupper(substr(name,1,1)),substring(name,2),'Params values',call.=FALSE)
  return(structure(list(group=group),class=c('pe_collection_config','pe_configuration'),pe_constructor=name))
 }
 out<-list();assigned<-list();presentation<-list();shortcut<-.pe_missing
 for(key in names(values)) {
  value<-values[[key]];if(identical(value,.pe_missing))next
  field<-fields[[key]];if(is.null(field))stop('Unknown public ',name,' argument ',key,call.=FALSE)
  native<-field$native;mode<-field$kind
  if(mode=='display'){out[native]<-list(.pe_display_value(value));next}
  if(mode=='guide'){out[native]<-list(.pe_guide_value(value));next}
  if(mode=='model'){if(native%in%c('breakpoints','aspects'))value<-.pe_layout_collection_value(value,native);out[native]<-list(value);next}
  if(mode=='title') {
   if(!is.null(value)&&(!is.character(value)||length(value)!=1L||inherits(value,'JS_EVAL')))stop('title requires a string; use TitleParams',call.=FALSE)
   shortcut<-value;next
  }
  if(identical(kind,'config')&&identical(name,'axis')&&identical(mode,'params')&&is.list(value)&&!inherits(value,c('pe_configuration','pe_components_params','pe_per_target','pe_named_components_params'))&&(is.null(names(value))||!any(nzchar(names(value))))) {
   ctor<-field$constructor
   if(!length(value)||!all(vapply(value,function(item)inherits(item,'pe_configuration')&&!inherits(item,'pe_collection_config')&&identical(attr(item,'pe_constructor'),ctor),logical(1))))stop(key,' requires one ',key,' value per axis',call.=FALSE)
   out[native]<-list(value);assigned[[native]]<-key;next
  }
  if(mode=='params'&&!.pe_public_typed(value,field$constructor,field))stop(key,' requires matching ',key,' values with its declared cardinality',call.=FALSE)
  if(mode=='params'&&name!='axis'){
   value<-.pe_public_lower_typed(value)
   if(isTRUE(field$array)&&inherits(value,'pe_configuration')){
    # Keep explicit series targets with the chart's identity resolver.
    if(field$constructor%in%c('graphic','links','edges','colorStops','visualMap')||
       (field$constructor=='data'&&name%in%c('markLine','markPoint','markArea'))||
       (field$constructor=='series'&&name=='NativeChart'&&is.null(value[['target']])))value<-.pe_expand_marks(value)
    if(field$constructor=='data'&&name%in%c('markLine','markPoint','markArea')&&inherits(value,'pe_configuration'))value<-list(value)
   }
  }
  if(mode=='js'&&!.pe_public_js(value))stop(key,' requires JS(...); callback trust is still required',call.=FALSE)
  if(mode=='ordinary'&&is.list(value)&&!inherits(value,'pe_per_target')&&!is.null(names(value))&&any(vapply(fields,function(f)identical(f$kind,'params')&&identical(f$native,native),logical(1)))&&!native%in%c('data','source','value','dimensions','encode')){
   ctor<-.vi_cfg_record("parameters", name)
   props<-if(is.null(ctor))NULL else ctor$properties
   spec<-if(is.null(props))NULL else props[[native]]
   shapes<-if(is.null(spec))NULL else spec$accepted_shapes
   # A declared record (magicType title keys, icon maps) is ordinary data.
   # A named list with no record shape is a configuration object and stays refused.
   if(!is.list(shapes)||!length(shapes)||!any(vapply(shapes,function(s)is.list(s)&&'record'%in%names(s),logical(1))))stop(key,' configuration objects require its named Params constructor',call.=FALSE)
  }
  if(mode=='ordinary'&&.pe_public_contains(value,c('pe_configuration','JS_EVAL')))stop(key,' is an ordinary value; use its Params or JS argument',call.=FALSE)
  if(native%in%names(assigned))stop(assigned[[native]],' and ',key,' are mutually exclusive',call.=FALSE)
  assigned[[native]]<-key
  if(isTRUE(field$role_collision))presentation[native]<-list(value) else out[native]<-list(value)
 }
 if(!identical(shortcut,.pe_missing)) {
  if(!'title'%in%names(out))out['title']<-list(if(is.null(shortcut))NULL else .pe_configuration('title',list(text=shortcut)))
  else if(is.null(shortcut)||is.null(out$title)) {
   if(!is.null(shortcut)||!is.null(out$title))stop('title clear conflicts with TitleParams',call.=FALSE)
  } else {
   existing<-out$title
   if(!inherits(existing,'pe_configuration'))stop('title shortcut cannot compose with a TitleParams collection',call.=FALSE)
   fields<-unclass(existing);attributes(fields)<-list(names=names(fields))
   if('text'%in%names(fields)&&!identical(fields$text,shortcut))stop('title conflicts with TitleParams.text',call.=FALSE)
   fields$text<-shortcut;out$title<-.pe_configuration('title',fields)
  }
 }
 if(length(presentation))out$`_params_presentation`<-presentation
 out
}
