# Explicit disambiguation for native arrays/objects; never emitted to ECharts.
ComponentsParams <- function(..., items=.pe_missing) {
 if(identical(items,.pe_missing))items<-unname(list(...))
 else if(length(list(...))||!is.list(items)||is.object(items)||any(nzchar(names(items))))stop('Use either typed arguments or items = an unnamed list of typed values',call.=FALSE)
 if(any(nzchar(names(list(...)))))stop('ComponentsParams entries are ordered, not named; author native id inside each component',call.=FALSE)
 if(!all(vapply(items,function(v)inherits(v,c('pe_configuration','pe_display_breakpoint_params','pe_display_aspect_params')),logical(1))))stop('ComponentsParams accepts typed Params values, not lists',call.=FALSE)
 ids<-unlist(lapply(items,function(v)if(inherits(v,'pe_configuration'))v$id else NULL),use.names=FALSE)
 if(anyDuplicated(ids))stop('ComponentsParams duplicate native id',call.=FALSE)
 structure(list(items=items),class='pe_components_params')
}
NamedComponentsParams <- function(names,ComponentsParams) {
 if(!is.character(names)||anyNA(names)||any(!nzchar(names))||anyDuplicated(names))stop('NamedComponentsParams names must be unique nonempty strings',call.=FALSE)
 if(!inherits(ComponentsParams,'pe_components_params')||length(names)!=length(ComponentsParams$items))stop('NamedComponentsParams names and typed components require equal lengths',call.=FALSE)
 structure(list(names=unname(names),items=ComponentsParams$items),class='pe_named_components_params')
}
.pe_zoom_configuration <- function(InsideZoomParams,SliderZoomParams,components) {
 parts<-list()
 for(name in c('InsideZoomParams','SliderZoomParams')) {
  v<-if(name=='InsideZoomParams')InsideZoomParams else SliderZoomParams
  if(identical(v,.pe_missing)||is.null(v))next
  expected<-if(name=='InsideZoomParams')'insideZoom' else 'sliderZoom'
  if(!inherits(v,'pe_configuration')||!identical(attr(v,'pe_constructor'),expected))stop('DataZoomParams.',name,' requires ',name,call.=FALSE)
  parts<-c(parts,list(v))
 }
 if(!identical(components,.pe_missing)&&!is.null(components)) {
  if(!inherits(components,'pe_components_params')||!all(vapply(components$items,function(v)inherits(v,'pe_configuration')&&attr(v,'pe_constructor')%in%c('insideZoom','sliderZoom'),logical(1))))stop('DataZoomParams.ComponentsParams requires typed InsideZoomParams/SliderZoomParams components',call.=FALSE)
  parts<-c(parts,components$items)
 }
 do.call(ComponentsParams,parts)
 structure(list(`__parts`=parts),class=c('pe_configuration','list'),pe_constructor='dataZoom')
}
perTarget <- function(values) {
 if(inherits(values,'pe_configuration')||!is.list(values)&&!is.atomic(values)||!length(values))stop('perTarget requires nonempty positional or named values',call.=FALSE)
 n<-names(values)
 if(!is.null(n)&&(anyNA(n)||any(!nzchar(n))||anyDuplicated(n)))stop('perTarget names must be nonempty distinct exact targets; no mixed naming',call.=FALSE)
 structure(list(values=values),class='pe_per_target')
}
.pe_target_assignment <- function(value,spec,key) {
 if(inherits(value,'pe_per_target'))return(value)
 if(is.atomic(value)&&length(value)==1L&&is.null(names(value)))return(NULL)
 if(key%in%c('data','source','value','coord','dimensions','encode')||inherits(value,c('pe_configuration','JS_EVAL')))return(NULL)
 shapes<-spec$accepted_shapes
 scalar<-Filter(function(s)identical(s$kind,'number')||identical(s$kind,'integer')||identical(s$kind,'string')||identical(s$kind,'boolean')||identical(s$kind,'date')||identical(s$kind,'function')||identical(s$kind,'host_object')||'literal'%in%names(s),shapes)
 arrays<-Filter(function(s)'array'%in%names(s)||'tuple'%in%names(s),shapes)
 if(!length(scalar))return(NULL)
 named<-!is.null(names(value))
 if(named&&(is.atomic(value)||is.list(value))) {
  if(any(vapply(shapes,function(s)'record'%in%names(s),logical(1))))return(NULL)
  if(length(arrays)&&.pe_shape_matches(unname(as.list(value)),arrays))return(NULL)
 } else if((is.atomic(value)||is.list(value))&&length(value)!=1L&&!length(arrays)){} else return(NULL)
 if(!all(vapply(as.list(value),function(v)is.null(v)||.pe_shape_matches(v,scalar),logical(1))))return(NULL)
 perTarget(value)
}
.pe_has_assignments <- function(value) {
 if(inherits(value,'pe_per_target'))return(TRUE)
 inherits(value,'pe_configuration')&&any(vapply(value,.pe_has_assignments,logical(1)))
}
.pe_resolve_target <- function(config,targets,at) {
 if(!.pe_has_assignments(config))return(config)
 values<-list()
 for(key in names(config)) {
  value<-config[[key]]
  if(inherits(value,'pe_per_target')) {
   source<-value$values
   if(!is.null(names(source))) {
    unknown<-setdiff(names(source),targets)
    if(length(unknown))stop('Unknown selective targets: ',paste(unknown,collapse=', '),call.=FALSE)
    if(!targets[[at]]%in%names(source))next
    value<-source[[targets[[at]]]]
   } else {
    if(length(source)!=length(targets))stop('Positional values require complete target coverage; no recycling',call.=FALSE)
    value<-source[[at]]
   }
  } else if(inherits(value,'pe_configuration'))value<-.pe_resolve_target(value,targets,at)
  if(inherits(value,'pe_configuration')&&!length(value))next
  values[key]<-list(value)
 }
 .pe_configuration(attr(config,'pe_constructor'),values)
}

.pe_missing <- new.env(parent=emptyenv())
.pe_authority <- function() .vi_cfg_schema()
.pe_nested_compatible <- function(value,spec,element=FALSE) {
 if(!inherits(value,'pe_configuration'))return(TRUE)
 refs<-c(if(element)unlist(spec$array_refs) else unlist(spec$refs),spec$node)
 candidates<-Filter(function(n)length(n$keys)>0L,lapply(unique(refs),function(ref) .vi_cfg_record("nodes",ref)))
 if(!length(candidates))return(TRUE) # Native opaque/undeclared unions remain audit items.
 actual<-names(value);rec<-.vi_cfg_record("parameters", attr(value,'pe_constructor'));actual<-setdiff(actual,unlist(rec$targets));actual<-vapply(actual,function(k){m<-rec$mappings[[k]];if(is.null(m))k else strsplit(m,'.',fixed=TRUE)[[1L]][[1L]]},'')
 any(vapply(candidates,function(n)isTRUE(n$open)||!is.null(n$native_index_signature)||all(actual%in%names(n$keys)),logical(1)))
}
.pe_portable_native_value <- function(value,depth=0L) {
 if(depth>40L)return(FALSE)
 if(is.null(value))return(TRUE)
 if(inherits(value,'JS_EVAL'))return(TRUE)
 if(is.environment(value)||is.function(value))return(FALSE)
 if(inherits(value,'pe_configuration'))return(.pe_portable_native_value(.pe_native(value),depth+1L))
 if(inherits(value,c('Date','POSIXt')))return(all(!is.na(value)))
 if(is.atomic(value)&&is.numeric(value))return(all(is.finite(value)|(is.na(value)&!is.nan(value))))
 if(is.atomic(value)&&is.character(value)||is.logical(value))return(TRUE)
 if(is.list(value))return(all(vapply(value,.pe_portable_native_value,logical(1),depth=depth+1L)))
 FALSE
}
.pe_shape_matches <- function(value,shapes,missing=FALSE,depth=0L,allow_unknown=FALSE) {
 if(depth>40L)return(FALSE)
 matches<-function(shape) {
  if(!is.null(shape$unresolved))return(TRUE)
  if(isTRUE(shape$never))return(FALSE)
  if(!is.null(shape$intersection))return(all(vapply(shape$intersection,function(g).pe_shape_matches(value,g,missing,depth+1L,allow_unknown),logical(1))))
  if(identical(shape$kind,'native_value'))return(.pe_portable_native_value(value))
  if(is.null(value))return(missing||identical(shape$kind,'null'))
  if(missing&&is.atomic(value)&&length(value)==1L&&is.na(value)&&!is.nan(value))return(TRUE)
  if('literal'%in%names(shape)) {
   literal<-shape$literal
   if(is.numeric(literal))return(is.numeric(value)&&length(value)==1L&&!is.na(value)&&value==literal)
   return(identical(value,literal))
  }
  kind<-shape$kind
  if(identical(kind,'host_object'))return(inherits(value,'JS_EVAL'))
  if(identical(kind,'integer'))return(is.numeric(value)&&length(value)==1L&&!is.na(value)&&is.finite(value)&&value==floor(value)&&(is.null(shape$minimum)||value>=shape$minimum))
  if(identical(kind,'date'))return(inherits(value,c('Date','POSIXt'))&&length(value)==1L&&!is.na(value))
  if(identical(kind,'number'))return(is.numeric(value)&&length(value)==1L&&!is.na(value)&&is.finite(value))
  if(identical(kind,'boolean'))return(is.logical(value)&&length(value)==1L&&!is.na(value))
  if(identical(kind,'string'))return(is.character(value)&&length(value)==1L&&!is.na(value)&&!inherits(value,'JS_EVAL'))
  if(identical(kind,'function'))return(inherits(value,'JS_EVAL'))
  array<-is.list(value)&&!inherits(value,'pe_configuration')&&is.null(names(value))||is.atomic(value)&&length(value)!=1L
  if('record'%in%names(shape)&&inherits(value,'pe_configuration'))value<-.pe_native(value)
  if('record'%in%names(shape))return(is.list(value)&&!is.null(names(value))&&(is.null(shape$keys)||all(names(value)%in%unlist(shape$keys)))&&all(vapply(value,.pe_shape_matches,logical(1),shapes=shape$record,missing=missing,depth=depth+1L,allow_unknown=allow_unknown)))
  if('array'%in%names(shape)) {
   if(!array)return(FALSE)
   # Atomic vectors use one vectorized type/finite check, not an R call per
   # observation. Supplied values themselves are never converted or rewritten.
   if(is.atomic(value)&&!inherits(value,'JS_EVAL')) {
    kinds<-vapply(shape$array,function(e)if(is.null(e$kind))'' else e$kind,'')
    kind<-if(inherits(value,c('Date','POSIXt')))'date' else if(is.numeric(value))'number' else if(is.character(value))'string' else if(is.logical(value))'boolean' else ''
    if(nzchar(kind)&&kind%in%kinds) {
     ok<-if(kind=='number')is.finite(value) else !is.na(value)
     if(missing||'null'%in%kinds)ok<-ok|(is.na(value)&!is.nan(value))
     if(all(ok))return(TRUE)
    }
   }
   return(all(vapply(as.list(value),.pe_shape_matches,logical(1),shapes=shape$array,missing=missing,depth=depth+1L,allow_unknown=allow_unknown)))
  }
  if('tuple'%in%names(shape)) {
   if(!array)return(FALSE)
   fields<-shape$tuple
   minimum<-sum(vapply(fields,function(f)!isTRUE(f$optional)&&!isTRUE(f$rest),logical(1)))
   if(length(value)<minimum||length(value)>length(fields)&&!any(vapply(fields,function(f)isTRUE(f$rest),logical(1))))return(FALSE)
   for(i in seq_along(fields)) {
    field<-fields[[i]]
    if(isTRUE(field$rest))return(.pe_shape_matches(if(i>length(value))list() else as.list(value)[seq.int(i,length(value))],field$shapes,missing,depth+1L,allow_unknown))
    if(i>length(value))return(isTRUE(field$optional))
    if(!.pe_shape_matches(value[[i]],field$shapes,missing,depth+1L,allow_unknown))return(FALSE)
   }
   return(TRUE)
  }
  if(!is.null(shape$node)) {
   node<-.vi_cfg_record("nodes", shape$node);actual<-if(inherits(value,'pe_configuration')).pe_native(value) else value
   if(!is.list(actual)||is.null(names(actual)))return(FALSE)
   if(!allow_unknown&&!isTRUE(node$open)&&is.null(node$native_index_signature)&&length(setdiff(names(actual),names(node$keys))))return(FALSE)
   for(key in names(actual)) {
    expected<-node$keys[[key]];nested<-expected$accepted_shapes
    if(!is.null(actual[[key]])&&length(nested)&&!.pe_shape_matches(actual[[key]],nested,missing||key%in%c('data','source','coord'),depth+1L,allow_unknown))return(FALSE)
   }
   return(TRUE)
  }
  FALSE
 }
 any(vapply(shapes,matches,logical(1)))
}
.pe_intersection_shapes <- function(shapes) {
 out<-shapes
 for(shape in shapes)for(group in shape$intersection)out<-c(out,.pe_intersection_shapes(group))
 out
}
.pe_axis_role_name <- function(native) paste0(toupper(substring(native,1L,1L)),substring(native,2L),'Params')
.pe_axis_tokens <- function(value) {
 if(!is.character(value)||!length(value)||anyNA(value))stop('AxisParams.axis requires axis types such as "y" or c("y", "y", "x")',call.=FALSE)
 targets<-.vi_cfg_header()$axis_targets
 bad<-value[!value%in%names(targets)]
 if(length(bad)||any(!nzchar(value)))stop('AxisParams.axis type must be one of ',paste(names(targets),collapse=', '),'; received ',deparse(bad[[1L]]),call.=FALSE)
 unname(unlist(targets[value],use.names=FALSE))
}
.pe_axis_missing <- function(value) {
 if(is.null(value))return(TRUE)
 if(is.numeric(value)&&length(value)==1L&&(is.na(value)||is.nan(value)||is.infinite(value)))return(TRUE)
 is.character(value)&&length(value)==1L&&is.na(value)
}
.pe_axis_vector <- function(value) {
 if(is.null(value)||inherits(value,c('pe_configuration','JS_EVAL','pe_per_target','pe_components_params')))return(FALSE)
 if(is.list(value))return(is.null(names(value))||!any(nzchar(names(value))))
 is.atomic(value)&&length(value)>1L&&is.null(names(value))
}
.pe_axis_author_kind <- function(value) {
 if(inherits(value,'JS_EVAL'))return('js')
 if(inherits(value,c('pe_configuration','pe_components_params')))return('params')
 if(.pe_axis_vector(value)&&length(value)) {
  items<-as.list(value)
  if(all(vapply(items,inherits,logical(1),'JS_EVAL')))return('js')
  if(all(vapply(items,inherits,logical(1),'pe_configuration')))return('params')
 }
 'ordinary'
}
.pe_axis_public_name <- function(native,key,value=NULL,supplied=FALSE) {
 fields<-.vi_cfg_record("constructors", native);matches<-list()
 for(label in names(fields))if(identical(fields[[label]]$native,key))matches[[label]]<-fields[[label]]
 if(!length(matches))return(key)
 want<-if(isTRUE(supplied)).pe_axis_author_kind(value) else 'ordinary'
 if(identical(want,'params')) {
  items<-if(inherits(value,'pe_components_params'))value$items else if(.pe_axis_vector(value))as.list(value) else list(value)
  ctors<-unique(vapply(items,function(item)if(inherits(item,'pe_configuration'))attr(item,'pe_constructor') else '',character(1)))
  for(label in names(matches))if(identical(matches[[label]]$kind,'params')&&matches[[label]]$constructor%in%ctors)return(label)
 }
 for(label in names(matches))if(identical(matches[[label]]$kind,want))return(label)
 names(matches)[[1L]]
}
.pe_axis_accepts <- function(role,props) {
 child<-tryCatch(do.call(get(.pe_axis_role_name(role),mode='function'),props),error=function(e)e)
 !inherits(child,'error')&&!.pe_has_assignments(child)
}
.pe_axis_children <- function(roles,indexes,assigned,check_broadcast=FALSE) {
 n<-length(roles)
 grouped<-list()
 for(i in seq_len(n)) {
  role<-roles[[i]];props<-assigned[[i]];public<-list(index=indexes[[i]])
  for(key in names(props)) {
    field <- .pe_axis_public_name(role,key,props[[key]],TRUE)
    if (check_broadcast && field %in% names(public)) return(NULL)
    public[field] <- list(props[[key]])
  }
  child<-do.call(get(.pe_axis_role_name(role),mode='function'),public)
  if (check_broadcast && .pe_has_assignments(child)) return(NULL)
  slot<-grouped[[role]]
  if(is.null(slot))grouped[[role]]<-child
  else if(inherits(slot,'pe_configuration'))grouped[[role]]<-list(slot,child)
  else grouped[[role]][[length(slot)+1L]]<-child
 }
 structure(grouped,class=c('pe_configuration','list'),pe_constructor='axis')
}
.pe_expand_axis <- function(values) {
 if(!'axis'%in%names(values))stop('AxisParams.axis requires the axis types to configure, for example axis=c("y", "y", "x")',call.=FALSE)
 roles<-.pe_axis_tokens(values$axis);n<-length(roles)
 if('index'%in%names(values)) {
  explicit<-values$index
  scalar<-n==1L&&is.numeric(explicit)&&length(explicit)==1L&&!is.na(explicit)&&is.finite(explicit)&&explicit>=0&&explicit==as.integer(explicit)
  vector<-.pe_axis_vector(explicit)&&length(explicit)==n&&is.numeric(explicit)&&!anyNA(explicit)&&all(is.finite(explicit))&&all(explicit>=0)&&all(explicit==as.integer(explicit))
  if(!scalar&&!vector)stop('AxisParams.index requires one zero-based integer per axis target',call.=FALSE)
  indexes<-as.integer(explicit)
 } else {
  counts<-list();indexes<-integer(n)
  for(i in seq_len(n)){role<-roles[[i]];indexes[[i]]<-if(is.null(counts[[role]]))0L else counts[[role]];counts[[role]]<-indexes[[i]]+1L}
 }
 seen<-paste(roles,indexes,sep='\r');dup<-anyDuplicated(seen)
 if(dup)stop('duplicate ',roles[[dup]],' index ',indexes[[dup]],call.=FALSE)
 supplied<-values[setdiff(names(values),c('axis','index'))]
 if('id'%in%names(supplied)) {
  idv<-supplied$id;ids<-if(.pe_axis_vector(idv))as.list(idv) else rep(list(idv),n)
  ok<-length(ids)==n&&all(vapply(ids,function(item)is.character(item)&&length(item)==1L&&!is.na(item)&&nzchar(item),logical(1)))
  if(!ok)stop('AxisParams.id requires one nonempty id per axis when any id is supplied',call.=FALSE)
  if(length(unique(unlist(ids)))!=length(ids))stop('AxisParams.id values must be unique',call.=FALSE)
 }
 # A scalar or typed child has a single broadcast interpretation. Validate
 # the complete child once per axis. On refusal use the property diagnostics
 # below, which also own all positional and native-array ambiguities.
 simple <- length(supplied) && all(vapply(supplied,function(v)
   !.pe_axis_vector(v) && !.pe_has_assignments(v) && (is.null(v) || !.pe_axis_missing(v)),logical(1)))
 if (simple) {
   children <- tryCatch(.pe_axis_children(roles,indexes,rep(list(supplied),n),check_broadcast=TRUE),error=function(e) NULL)
   if (!is.null(children)) return(children)
 }
 assigned<-rep(list(setNames(list(),character())),n)
 for(key in names(supplied)) {
  value<-supplied[[key]];public<-.pe_axis_public_name(roles[[1L]],key,value,TRUE)
  if(inherits(value,'pe_per_target')) {
   items<-value$values
   if(!is.null(names(items))&&any(nzchar(names(items))))stop('AxisParams.',public,' perTarget values are positional, one complete value per axis target',call.=FALSE)
   elements<-as.list(items)
   if(length(elements)!=n||any(vapply(elements,.pe_axis_missing,logical(1))))stop('AxisParams.',public,' perTarget requires one value per axis target, with no missing values',call.=FALSE)
   for(i in seq_len(n)) {
    props<-list(index=indexes[[i]]);props[.pe_axis_public_name(roles[[i]],key,elements[[i]],TRUE)]<-list(elements[[i]])
    if(!.pe_axis_accepts(roles[[i]],props))stop('AxisParams.',public,' is not valid for every targeted axis',call.=FALSE)
    assigned[[i]][key]<-list(elements[[i]])
   }
   next
  }
  if(.pe_axis_vector(value)) {
   if(any(vapply(as.list(value),.pe_axis_missing,logical(1))))stop('AxisParams.',public,' contains a missing value. Omission leaves a property unchanged.',call.=FALSE)
  } else if(is.null(value)) {
   for(i in seq_len(n))assigned[[i]][key]<-list(NULL);next
  } else if(.pe_axis_missing(value))stop('AxisParams.',public,' is missing. Omission leaves a property unchanged.',call.=FALSE)
  per_axis<-FALSE;broadcast<-FALSE
  if(.pe_axis_vector(value)) {
   elements<-as.list(value)
   if(length(elements)==n)per_axis<-all(vapply(seq_len(n),function(i){props<-list(index=indexes[[i]]);props[.pe_axis_public_name(roles[[i]],key,elements[[i]],TRUE)]<-list(elements[[i]]);.pe_axis_accepts(roles[[i]],props)},logical(1)))
   broadcast<-all(vapply(seq_len(n),function(i){props<-list(index=indexes[[i]]);props[.pe_axis_public_name(roles[[i]],key,value,TRUE)]<-list(value);.pe_axis_accepts(roles[[i]],props)},logical(1)))
   if(per_axis&&broadcast)stop('AxisParams.',public,' is ambiguous between one native array and one value per axis. Pass one array to broadcast it, or perTarget(values=...) with one value per axis.',call.=FALSE)
   if(!per_axis&&!broadcast)stop('AxisParams.',public,' does not match ',n,' axis targets, and it is not one native value for every targeted axis',call.=FALSE)
  } else {
   broadcast<-all(vapply(seq_len(n),function(i){props<-list(index=indexes[[i]]);props[.pe_axis_public_name(roles[[i]],key,value,TRUE)]<-list(value);.pe_axis_accepts(roles[[i]],props)},logical(1)))
   if(!broadcast)stop('AxisParams.',public,' is not valid for every targeted axis',call.=FALSE)
  }
  if(per_axis){elements<-as.list(value);for(i in seq_len(n))assigned[[i]][key]<-list(elements[[i]])}
  else for(i in seq_len(n))assigned[[i]][key]<-list(value)
 }
 .pe_axis_children(roles,indexes,assigned)
}
# The allowable native kinds are properties of the installed declaration.
# Retain the declaration as well as the result because concrete series types
# can give the same public property different definitions.
.pe_allowed_kinds <- local({
 cache <- new.env(hash=TRUE,parent=emptyenv())
 function(name, k, spec) {
   key <- paste(name,k,sep="/")
   previous <- cache[[key]]
   if (!is.null(previous) && identical(previous$spec,spec)) return(previous$kinds)
   kinds<-unlist(spec$kinds)
   for(shape in .pe_intersection_shapes(spec$accepted_shapes)){if(!is.null(shape$kind)&&shape$kind%in%c('number','string','boolean','function','date'))kinds<-union(kinds,shape$kind);if(identical(shape$kind,'host_object'))kinds<-union(kinds,'function');if(identical(shape$kind,'native_value'))kinds<-union(kinds,c('number','string','boolean','object','array','date','function'));if('literal'%in%names(shape))kinds<-union(kinds,if(is.logical(shape$literal))'boolean' else if(is.character(shape$literal))'string' else 'number');if('array'%in%names(shape)||'tuple'%in%names(shape))kinds<-union(kinds,'array');if('node'%in%names(shape)||'record'%in%names(shape))kinds<-union(kinds,'object')}
   for(ref in unlist(spec$refs)) {
    n<-.vi_cfg_record("nodes", ref);kinds<-union(kinds,unlist(n$primitives))
    if(length(n$keys))kinds<-union(kinds,'object')
    if(isTRUE(n$array)||isTRUE(n$nested))kinds<-union(kinds,'array')
   }
   if(isTRUE(spec$array)||isTRUE(spec$nested))kinds<-union(kinds,'array')
   if(!is.null(spec$node))kinds<-union(kinds,'object')
   cache[[key]] <- list(spec=spec,kinds=kinds)
   kinds
 }
})
.pe_configuration <- function(name,values) {
 if(inherits(values,'pe_collection_config'))return(values)
 rec <- .vi_cfg_record("parameters", name);out<-list()
 if(name=='axis')return(.pe_expand_axis(values))
 if(name=='series'&&!identical(values$type,.pe_missing)&&!is.null(values$type)) {
  kind<-values$type
  node<-if(is.character(kind)&&length(kind)==1L).vi_cfg_header()$series_types[[kind]] else NULL
  if(is.null(node))stop('series type is not an installed native series',call.=FALSE)
  native<-.vi_cfg_record("nodes", node)$keys
  provided<-names(values)[!vapply(values,identical,logical(1),.pe_missing)]
  bad<-setdiff(provided,c(names(native),unlist(rec$targets)))
  if(length(bad))stop('series type ',kind,' properties not applicable: ',paste(bad,collapse=', '),call.=FALSE)
  rec$properties<-native
 }
 for(k in names(values)) {
  v<-values[[k]];if(identical(v,.pe_missing))next
  if(k%in%unlist(rec$targets)) {
   if(k=='target'&&name=='series') {
    if(!is.character(v)||!length(v)||anyNA(v)||any(!nzchar(v))||anyDuplicated(v))stop('series targets must be nonempty distinct exact identities',call.=FALSE)
   } else if(k%in%c('target','axis')&&(!is.character(v)||length(v)!=1L||is.na(v)||!nzchar(v)))stop(name,'.',k,' requires one target',call.=FALSE)
   if(k=='index'&&(!is.numeric(v)||length(v)!=1L||!is.finite(v)||v<0||v!=as.integer(v)))stop('axis.index is a zero-based integer',call.=FALSE)
  } else if(k%in%names(rec$components)) {
   if(!is.null(v)&&(!inherits(v,'pe_configuration')||!identical(attr(v,'pe_constructor'),k)))stop(name,'.',k,' requires a typed ',k,' value',call.=FALSE)
  } else {
   spec<-rec$properties[[k]];if(is.null(spec))stop('Unknown ',name,' property ',k,call.=FALSE)
   kinds <- .pe_allowed_kinds(name,k,spec)
   if(!is.null(v)) {
    assignment<-.pe_target_assignment(v,spec,k)
    if(!is.null(assignment))v<-assignment
    if(!is.null(assignment)) {
     for(candidate in as.list(v$values)).pe_configuration(name,stats::setNames(list(candidate),k))
     out[k]<-list(v);next
    }
    if(inherits(v,'pe_configuration')&&.pe_has_assignments(v)) {
     if(!.pe_nested_compatible(v,spec))stop(name,'.',k,' requires a structurally compatible native configuration',call.=FALSE)
     out[k]<-list(v);next
    }
    shapes<-spec$accepted_shapes
    record_only<-length(shapes)>0L&&all(vapply(shapes,function(x)'record'%in%names(x),logical(1)))
    if(record_only&&is.list(v)&&!length(v))names(v)<-character()
    array_only<-length(shapes)>0L&&all(vapply(shapes,function(x)'array'%in%names(x)||'tuple'%in%names(x),logical(1)))
    if(array_only&&is.atomic(v)&&!inherits(v,'JS_EVAL')&&(length(v)==1L||!k%in%c('data','source')))v<-as.list(v)
    elements<-if(inherits(v,'pe_configuration'))list(v) else if(is.list(v))v else list(v)
    nested_spec<-spec
    if(!is.null(spec$object_values_ref)&&is.list(v)&&!inherits(v,'pe_configuration')&&!is.null(names(v)))nested_spec$refs<-list(spec$object_values_ref)
    element<-is.list(v)&&!inherits(v,'pe_configuration')&&is.null(names(v))
    if(any(!vapply(elements,.pe_nested_compatible,logical(1),spec=nested_spec,element=element)))stop(name,'.',k,' requires a structurally compatible native configuration',call.=FALSE)
    actual<-if(inherits(v,c('Date','POSIXt')))'date' else if(inherits(v,'pe_configuration'))'object' else if(is.function(v)||inherits(v,'JS_EVAL'))'function' else if(is.logical(v)&&length(v)==1L)'boolean' else if(is.numeric(v)&&length(v)==1L)'number' else if(is.character(v)&&length(v)==1L)'string' else if(is.list(v)||is.atomic(v))'array' else 'other'
    if(is.list(v)&&!inherits(v,'pe_configuration')&&!is.null(names(v))) {
     if(!any(vapply(spec$accepted_shapes,function(s)'record'%in%names(s)||identical(s$kind,'native_value')&&k%in%c('data','source','value'),logical(1)))&&!all(vapply(v,inherits,logical(1),'pe_configuration')))stop(name,'.',k,' requires typed nested constructors',call.=FALSE)
     actual<-'object'
    }
    if(length(spec$value_domains)&&!isTRUE(spec$any)&&!actual%in%names(spec$value_domains))stop(name,'.',k,' native declared types: ',paste(names(spec$value_domains),collapse=', '),call.=FALSE)
    if(actual=='array'&&is.list(v)&&!k%in%c('data','source','encode','dimensions')&&any(vapply(v,function(x)is.list(x)&&!inherits(x,'pe_configuration')&&!is.null(names(x)),logical(1))))stop(name,'.',k,' requires typed nested constructors',call.=FALSE)
    if(!isTRUE(spec$any)&&length(kinds)&&!actual%in%kinds)stop(name,'.',k,' expects ',paste(kinds,collapse=', '),call.=FALSE)
    domain<-spec$value_domains[[actual]]
    if(!is.null(domain)&&!v%in%unlist(domain,use.names=FALSE))stop(name,'.',k,' native accepted values: ',paste(unlist(domain),collapse=', '),call.=FALSE)
    if(length(shapes)&&!.pe_shape_matches(v,shapes,missing=k%in%c('data','source','coord','value')))stop(name,'.',k,' violates native union/array/tuple element types',call.=FALSE)
    if(actual=='number'&&!is.finite(v)&&!(k%in%c('data','source','coord','value')&&is.na(v)&&!is.nan(v)))stop(name,'.',k,' must be finite',call.=FALSE)
    if(k=='opacity'&&actual=='number'&&(v<0||v>1))stop(name,'.opacity must be in [0,1]',call.=FALSE)
   }
  }
  out[k]<-list(v)
 }
 result<-structure(out,class=c('pe_configuration','list'),pe_constructor=name)

 result
}
.pe_native <- function(value) {
 if(inherits(value,'pe_collection_config'))return(lapply(.pe_public_lower_typed(value),.pe_native))
 if(inherits(value,'pe_per_target'))stop('Per-target values require an explicit multiple series target',call.=FALSE)
 if(inherits(value,'Date'))return(as.character(value))
 if(inherits(value,'POSIXt'))return(as.numeric(value)*1000)
 if(inherits(value,'pe_configuration')&&identical(attr(value,'pe_constructor'),'dataZoom'))return(lapply(value$`__parts`,.pe_native))
 if(inherits(value,'pe_configuration')) {
  rec<-.vi_cfg_record("parameters", attr(value,'pe_constructor'));out<-stats::setNames(list(),character())
  for(k in names(value)) {
   if(k%in%unlist(rec$targets))next
   path<-rec$mappings[[k]];if(is.null(path))path<-rec$components[[k]];if(is.null(path))path<-k
   parts<-strsplit(path,'.',fixed=TRUE)[[1L]];v<-.pe_native(value[[k]])
   if(length(parts)==1L)out[parts[[1L]]]<-list(v) else {
    if(is.null(out[[parts[[1L]]]]))out[[parts[[1L]]]]<-list()
    if(!parts[[2L]]%in%names(out[[parts[[1L]]]]))out[[parts[[1L]]]][parts[[2L]]]<-list(v)
   }
  }
  if(attr(value,'pe_constructor')%in%c('insideZoom','sliderZoom'))out$type<-if(attr(value,'pe_constructor')=='insideZoom')'inside' else 'slider'
  return(out)
 }
 if(is.list(value))return(lapply(value,.pe_native))
 value
}

# Private handles preserve existing supplied-family construction, not its old public interface.
.pe_family_engines <- mget(c("Heatmap","Candles","Pie","Sankey","Tree","Treemap","Sunburst","Parallel","Funnel","Gauge","Histogram","Boxes","Diagnostics","Distribution","Calendar","Radar","Forest","Vectors","Ternary","Surface3D","Bar3D"),inherits=TRUE)

.pe_family_engines$Points3D<-vi_points_3d
.pe_family_engines$Path3D<-vi_path_3d
.pe_family_engines$Vectors3D<-vi_vectors_3d

.pe_family_engines<-c(.pe_family_engines,mget(c("Network","Scene","Chord","Transitions","SurfaceViews"),inherits=TRUE))

.pe_family_engines<-c(.pe_family_engines,mget(c("Lines","Bars","Areas","Points"),inherits=TRUE))

.pe_transition_graph <- TransitionGraph
