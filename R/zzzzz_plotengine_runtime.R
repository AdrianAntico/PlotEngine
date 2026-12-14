.pe_host_dimensions <- function(values) {
 out<-setNames(list(),character())
 for(key in c('width','height'))if(key%in%names(values)&&!identical(values[[key]],.pe_missing)) {
  value<-values[[key]]
  if(is.null(value))value<-if(key=='width')'100%' else 460
  if(is.numeric(value)&&length(value)==1L&&!is.na(value)&&is.finite(value)&&value>0)out[key]<-list(value)
  else {
   if(!is.character(value)||length(value)!=1L||is.na(value)||!nzchar(trimws(value))||grepl('[;{}<>\\x00-\\x1f]',value,perl=TRUE))stop('Update.',key,' requires a positive size or supported CSS length',call.=FALSE)
   htmltools::validateCssUnit(value);out[key]<-list(value)
  }
 }
 out
}
.pe_component_replacement <- function(patch,requested=.pe_missing) {
 schema<-.vi_cfg_record("nodes", "EChartsOption")$keys
 components<-setdiff(union(names(Filter(function(sp)isTRUE(sp$component_array),schema)),'timeline'),c('media','options'))
 if(identical(requested,.pe_missing)||is.null(requested))requested<-character()
 if(is.list(requested))requested<-unlist(requested,use.names=FALSE)
 if(!is.character(requested)||anyNA(requested)||any(!requested%in%components))stop('replaceMerge requires canonical native component names',call.=FALSE)
 keys<-unique(requested)
 for(k in intersect(names(patch),components))if(is.null(patch[[k]])||is.list(patch[[k]])&&!length(patch[[k]])) {
  patch[k]<-list(list());keys<-union(keys,k)
 }
 for(k in keys)if(!k%in%names(patch))patch[k]<-list(list())
 list(patch=patch,keys=keys)
}
.pe_replacement_intent <- function(base,patch,keys) {
 for(k in keys) {
  incoming<-.vi_config_components(patch[[k]]);prior<-.vi_config_components(base[[k]])
  patch[k]<-list(lapply(incoming,function(item) {
   hits<-if(!is.null(item$id))which(vapply(prior,function(v)identical(v$id,item$id),logical(1))) else integer()
   if(length(hits)==1L).vi_presentation_merge(prior[[hits]],item) else item
  }))
 }
 patch
}
.pe_typed_merge <- function(base,patch,replace_merge=character(),intent=FALSE) {
 # A scalar title edit cannot change component shape, scientific mappings or
 # callback authority. Do not resolve an entire admitted option to replace one
 # literal. Multiple/identified titles and all other native shapes use the full
 # component resolver below.
 if(!length(replace_merge)&&identical(names(patch),"title")&&
    is.list(patch$title)&&identical(names(patch$title),"text")&&
    is.list(base$title)&&!is.null(names(base$title))&&
    (is.null(patch$title$text)||(is.character(patch$title$text)&&length(patch$title$text)==1L&&!is.na(patch$title$text)&&!inherits(patch$title$text,"JS_EVAL")))) {
  base$title["text"]<-list(patch$title$text)
  return(base)
 }
 markers<-names(Filter(function(v)inherits(v,'vi_replace'),base))
 for(k in markers)base[k]<-list(.vi_basis_materialize(base[[k]]))
 expanded<-.pe_replacement_intent(base,patch,replace_merge)
 for(k in replace_merge)expanded[k]<-list(vi_replace(expanded[[k]]))
 collections<-intersect(names(patch),c('media','options'))
 for(k in collections)expanded[k]<-list(vi_replace(patch[[k]]))
 schema<-.vi_cfg_record("nodes", "EChartsOption")$keys
 skip<-c('series','dataset','xAxis','yAxis','radiusAxis','angleAxis','singleAxis','parallelAxis','xAxis3D','yAxis3D','zAxis3D','options','media')
 for(key in setdiff(intersect(names(patch),names(schema)),c(skip,replace_merge))) {
  if(!isTRUE(schema[[key]]$component_array)||is.null(patch[[key]])||!length(patch[[key]]))next
  if(identical(key,'dataZoom')) {
   zooms<-.vi_config_components(base$dataZoom)
   generated_id<-function(z)is.list(z)&&is.character(z$id)&&length(z$id)==1L&&(startsWith(z$id,'vi-nav-')||(isTRUE(base$grid$viCategoryAuto)&&startsWith(z$id,'vi-category-')))
   generated<-length(zooms)>0L&&all(vapply(zooms,generated_id,logical(1)))
   incoming<-.vi_config_components(patch$dataZoom)
   existing_ids<-vapply(zooms,function(z)if(is.character(z$id)&&length(z$id)==1L)z$id else '',character(1))
   addresses<-length(incoming)>0L&&all(vapply(incoming,function(z)is.list(z)&&is.character(z$id)&&length(z$id)==1L&&z$id%in%existing_ids,logical(1)))
   if(isTRUE(generated)&&!isTRUE(addresses)) {
    expanded$dataZoom<-patch$dataZoom
    if(isTRUE(base$grid$viCategoryAuto)) {
     if(is.null(expanded$grid))expanded$grid<-list()
     expanded$grid$viCategoryAuto<-FALSE
    }
    next
   }
  }
  old<-.vi_config_components(base[[key]]);incoming<-.vi_config_components(patch[[key]])
  had_ids<-any(vapply(old,function(x)!is.null(x$id),logical(1)))
  for(i in seq_along(incoming)) {
   part<-incoming[[i]];at<-integer()
   identity<-if(!is.null(part$id))'id' else if(!is.null(part$name))'name' else NULL
   if(!is.null(identity))at<-which(vapply(old,function(x)identical(x[[identity]],part[[identity]]),logical(1)))
   if(length(at)>1L)stop('Ambiguous native component identity: ',part[[identity]],call.=FALSE)
   if(!length(at))at<-if(identical(identity,'id')&&had_ids)length(old)+1L else i
   while(length(old)<at)old[[length(old)+1L]]<-list()
   old[[at]]<-.vi_presentation_merge(old[[at]],part)
  }
  as_array<-(is.list(base[[key]])&&length(base[[key]])>0L&&is.null(names(base[[key]])))||is.null(names(patch[[key]]))||length(old)>1L
  expanded[key]<-list(if(as_array)unname(old) else old[[1L]])
 }
 out<-.vi_presentation_merge(base,expanded)
 if(intent) {
  for(k in setdiff(markers,names(patch)))out[k]<-list(vi_replace(.vi_basis_materialize(base[[k]])))
  for(k in union(replace_merge,collections))out[k]<-list(vi_replace(.vi_basis_materialize(out[[k]])))
 }
 out
}

# Typed presentation patches use the existing retained configuration and option cache.
.pe_forest_native_media <- function(option,native) {
 if(!is.list(native)||'media'%in%names(native)||!'grid'%in%names(native))return(option)
 series<-.vi_config_components(option$series)
 if(!any(vapply(series,function(s)s$id%in%c('supplied-effect-estimates','supplied-vectors'),logical(1))))return(option)
 grid<-.vi_basis_materialize(native$grid)
 if(!is.list(grid)||is.null(names(grid)))return(option)
 option$media<-lapply(option$media,function(m) {
  if(is.list(m$option))m$option$grid<-.vi_object_merge(if(is.list(m$option$grid))m$option$grid else list(),grid)
  m
 })
 option
}

.pe_anchor_line_labels <- function(option, patch) {
  original <- option$series
  ss <- .vi_config_components(original)
  incoming <- .vi_config_components(if(is.list(patch)) patch$series else NULL)
  changed <- FALSE
  for(i in seq_along(ss)) {
    s <- ss[[i]]
    if(!identical(s$type, 'line')) next
    label <- s$label
    if(!is.list(label) || !isTRUE(label$show)) next
    inc <- if(i <= length(incoming) && is.list(incoming[[i]])) incoming[[i]] else list()
    explicit_symbol <- 'showSymbol' %in% names(inc)
    explicit_size <- 'symbolSize' %in% names(inc)
    hidden <- explicit_symbol && identical(inc$showSymbol, FALSE)
    if(hidden || (!explicit_symbol && !isTRUE(s$showSymbol))) {
      s$showSymbol <- TRUE
      if(!explicit_size) s$symbolSize <- 0
      if(is.null(label$position)) label$position <- 'top'
      s$label <- label
      ss[[i]] <- s
      changed <- TRUE
    }
  }
  if(isTRUE(changed)) {
    if(is.list(original) && is.null(names(original))) option$series <- ss
    else if(length(ss) == 1L) option$series <- ss[[1L]]
  }
  option
}
.pe_retained_patch <- function(chart,patch,constructing=FALSE,replace_merge=character()) {
 geometry<-c("top","bottom","left","right","width","height","center","radius")
 if(is.list(patch$grid)&&any(c("containLabel","outerBoundsMode","outerBounds","outerBoundsContain","outerBoundsClampWidth","outerBoundsClampHeight")%in%names(patch$grid)))patch$grid$viLayoutOwned<-TRUE
 for(key in intersect(c("xAxis","yAxis"),names(patch))) {
  parts<-.vi_config_components(patch[[key]])
  for(i in seq_along(parts))if(any(c("nameGap","nameRotate","nameLocation","position","offset")%in%names(parts[[i]]))||is.list(parts[[i]]$nameTextStyle)&&any(c("align","verticalAlign","width","height","padding")%in%names(parts[[i]]$nameTextStyle)))parts[[i]]$viLayoutOwned<-TRUE
  patch[[key]]<-if(is.null(names(patch[[key]])))parts else parts[[1L]]
 }
 if(is.list(patch$toolbox)&&any(c(geometry,"orient")%in%names(patch$toolbox)))patch$toolbox$viLayoutOwned<-TRUE
 if(is.list(patch$series)&&length(patch$series)) {
  parts<-.vi_config_components(patch$series)
  for(i in seq_along(parts))if(any(geometry%in%names(parts[[i]])))parts[[i]]$viHeaderAuto<-FALSE
  patch$series<-if(is.null(names(patch$series)))parts else parts[[1L]]
 }
 before<-if(inherits(chart,"vi_visualization"))vi_plot_option(chart) else chart$option
 if("media"%in%names(patch)&&is.list(before$grid)&&any(vapply(patch$media,function(m)is.list(m$option)&&any(c("grid","xAxis","yAxis")%in%names(m$option)),logical(1)))) {
  if(is.null(patch$grid))patch$grid<-list()
  patch$grid$viLayoutOwned<-TRUE
 }
 if(!constructing&&inherits(chart,'vi_visualization')) {
  dims<-.vi_chart_payload_columns(chart,before)
  if(length(dims)) {
   metadata<-before;metadata$dataset<-list(dimensions=as.list(dims))
   .pe_validate_label_dimensions(metadata,patch)
  }
 }
 option<-.pe_anchor_line_labels(.pe_typed_merge(before,patch,replace_merge),patch)
 option<-.pe_release_calendar_fill(option, if(is.list(patch)) patch$calendar else NULL)
 if(isTRUE(option$viEqualUnit))for(dim in c('xAxis','yAxis')) {
  axis<-.vi_config_components(option[[dim]])
  if(!length(axis)||!identical(axis[[1L]]$type,'value'))stop('Vectors equal aspect requires linear value axes; use aspect="auto" for independent scales',call.=FALSE)
 }

 if(inherits(chart,'vi_visualization')) {
  callbacks<-.vi_chart_has_callback(option)||.vi_chart_has_callback(chart$specification$controls)
  dimensions<-.vi_chart_payload_columns(chart,option,rows=callbacks,callbacks=callbacks)
  if(length(dimensions)) {
   metadata<-option;metadata$dataset<-list(dimensions=as.list(dimensions))
   .pe_validate_label_dimensions(metadata,list(series=option$series))
   .pe_validate_visual_dimensions(metadata,patch)
  }
 }
 if(!constructing) {
  a<-.vi_config_components(before$series);b<-.vi_config_components(option$series)
  if(length(a)!=length(b)||any(vapply(seq_along(a),function(i)!identical(a[[i]]$id,b[[i]]$id),logical(1))))stop('UPDATE_IDENTITY: a presentation update cannot replace an existing native component id',call.=FALSE)
 }
 if(constructing) {
  ss<-.vi_config_components(before$series);after<-.vi_config_components(option$series)
  for(i in seq_along(ss))for(k in c('stack','stackStrategy'))if(!is.null(after[[i]][[k]]))ss[[i]][k]<-list(after[[i]][[k]])
  before$series<-ss
  # Grouped series are rebuilt from the specification. A construction-time stack
  # id has to be on that series or the canonical admission check treats it as a
  # replaced mapping. This does not enable the signed-stack shortcut.
  if(inherits(chart,'vi_visualization')&&identical(chart$specification$kind,'grouped')&&length(after)) {
   stacks<-lapply(after,function(s)s[['stack']]);strategies<-lapply(after,function(s)s[['stackStrategy']])
   if(any(!vapply(stacks,is.null,logical(1)))||any(!vapply(strategies,is.null,logical(1)))) {
    chart$specification$authored_stack<-stacks
    chart$specification$authored_stack_strategy<-strategies
   }
  }
  if(inherits(chart,'vi_visualization')&&length(chart$specification$composition$series)) {
   for(i in seq_along(chart$specification$composition$series)) {
    component<-chart$specification$composition$series[[i]]
    if(length(after)>=i&&!is.null(after[[i]]$stackStrategy))component$stackStrategy<-after[[i]]$stackStrategy
    chart$specification$composition$series[[i]]<-component
    if(length(after)>=i&&!identical(component$stack,after[[i]]$stack)) {
     component['stack']<-list(after[[i]]$stack)
     chart$specification$composition$series[[i]]<-component
    }
   }
  }
 }
 .vi_config_mapping_check(before,option,visual_mapping="visualMap"%in%names(patch),replace_merge=replace_merge,allow_scale=.pe_explicit_axis_type(patch))
 check_nested<-function(p) {
  branches<-c(if(is.list(p$baseOption))list(p$baseOption) else list(),p$options,lapply(p$media,function(m)m$option))
  for(branch in branches)if(is.list(branch)) {
   .vi_config_mapping_check(before,.vi_presentation_merge(before,branch),visual_mapping="visualMap"%in%names(branch))
   check_nested(branch)
  }
 }
 check_nested(patch)
 if("media"%in%names(patch)) {
  parts<-.vi_config_components(option$series)
  for(i in seq_along(parts))parts[[i]]$viHeaderAuto<-FALSE
  option$series<-parts
 }
 if(inherits(chart,'vi_chart')) {
  chart$presentation_native<-.pe_typed_merge(chart$presentation_native,patch,replace_merge,intent=TRUE)
  if('grid'%in%names(patch))option<-.pe_forest_native_media(option,chart$presentation_native)
  chart$option<-.vi_forest_title_media(option,chart$presentation_native)
  return(chart)
 }
 chart$specification$configuration$native<-.pe_typed_merge(chart$specification$configuration$native,patch,intent=TRUE)
 chart$specification$design_base_native<-.pe_typed_merge(chart$specification$design_base_native,patch,intent=TRUE)
 for(k in replace_merge) {
  chart$specification$configuration$native[k]<-list(vi_replace(option[[k]]))
  chart$specification$design_base_native[k]<-list(vi_replace(option[[k]]))
 }
 chart$resolution<-NULL
 # Multiple native root instances must resolve through the canonical compiler
 # immediately, as they do after archive reopening. Cached generated placement
 # is not a second persistence authority.
 schema<-.vi_cfg_record("nodes", "EChartsOption")$keys
 roots<-setdiff(names(Filter(function(sp)isTRUE(sp$component_array),schema)),c('series','dataset','xAxis','yAxis','radiusAxis','angleAxis','singleAxis','parallelAxis','xAxis3D','yAxis3D','zAxis3D','media','options'))
 multiple<-any(vapply(roots,function(key)length(.vi_config_components(chart$specification$configuration$native[[key]]))>1L,logical(1)))
 changed_shape<-any(vapply(intersect(names(patch),roots),function(key)length(.vi_config_components(before[[key]]))!=length(.vi_config_components(option[[key]])),logical(1)))
 # Typed native layout intent uses the same retained design refresh as the
 # existing customization path. A cached generated media branch must not win
 # over a later explicit title measure or grid constraint.
 title_node<-patch$title
 title_layout<-is.list(title_node)&&any(c('top','bottom','left','right','width','height','overflow','padding','itemGap')%in%names(title_node))
 style_layout<-is.list(title_node$textStyle)&&any(c('width','height','overflow','fontSize','fontFamily','fontWeight','lineHeight')%in%names(title_node$textStyle))
 legend_layout<-is.list(patch$legend)&&any(c('top','bottom','left','right','orient')%in%names(patch$legend))
 if((title_layout||style_layout||legend_layout||'grid'%in%names(patch))&&!is.null(chart$specification$design_recipe))return(.vi_design_refresh(chart))
 option<-.vi_root_header_media(option,chart$specification$design_base_native)
 if(multiple||changed_shape||length(replace_merge)).vi_resolution_store(chart) else .vi_resolution_store(chart,option=option)
}
.pe_layer <- function(family,values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 y<-values$y;dimensions<-switch(family,CandlestickLayer=4L,BoxplotLayer=5L,1L)
 if(!is.character(y)||length(y)!=dimensions||anyNA(y)||any(!nzchar(y))||anyDuplicated(y))stop('Layer y requires ',dimensions,' distinct supplied column(s) in native order',call.=FALSE)
 axis<-values$axis;if(is.null(axis))axis<-0L
 if(!is.numeric(axis)||length(axis)!=1L||!is.finite(axis)||axis<0||axis!=as.integer(axis))stop('Layer axis is a native zero-based integer',call.=FALSE)
 rec<-.vi_cfg_header()$public_api$charts[[family]];option<-list()
 for(k in setdiff(names(values),c('y','axis','id','name'))) {
  key<-rec$components[[k]];if(is.null(key))key<-k
  option[key]<-list(.pe_native(values[[k]]))
 }
 bad<-names(option)[!vapply(names(option),function(k).pe_supports_native_property(rec$native,k,option[[k]]),logical(1))]
 if(length(bad))stop(family,' properties not applicable: ',paste(bad,collapse=', '),call.=FALSE)
 structure(list(family=family,y=y,axis=as.integer(axis),id=values$id,name=values$name,option=option),class='pe_layer')
}
.pe_series_property_names <- function(type) {
 if (.vi_cfg_image_current()) return(names(.pe_series_properties[[type]]))
 names(.vi_cfg_record("nodes", .vi_cfg_header()$series_types[[type]])$keys)
}

.pe_supports_native_property <- function(type,key,value) {
 if (.vi_cfg_image_current()) {
  fields <- .pe_series_properties[[type]]
  index <- unname(fields[key])
  if (!length(index) || is.na(index)) return(FALSE)
  if (is.null(value) || index==0L) return(TRUE)
  slot <- paste0("series-shape/",index)
  shape <- .vi_cfg_env[[slot]]
  if (is.null(shape)) {
   shape <- unserialize(memDecompress(.pe_series_shapes[[index]],"gzip"))
   .vi_cfg_env[[slot]] <- shape
  }
  return(.pe_shape_matches(value, shape, missing=key %in% c("data","coord")))
 }
 spec<-.vi_cfg_record("nodes", .vi_cfg_header()$series_types[[type]])$keys[[key]]
 !is.null(spec)&&(is.null(value)||!length(spec$accepted_shapes)||.pe_shape_matches(value,spec$accepted_shapes,missing=key%in%c('data','coord')))
}
.pe_validate_visual_dimensions <- function(option,patch) {
 datasets<-.vi_config_components(option$dataset);ss<-.vi_config_components(option$series)
 for(mapping in .vi_config_components(patch$visualMap)) {
  dimension<-mapping$dimension
  if(is.null(dimension))next
  if(!is.numeric(dimension)||length(dimension)!=1L||!is.finite(dimension)||dimension<0||dimension!=floor(dimension))stop('VISUAL_DIMENSION: dimension requires a nonnegative native integer',call.=FALSE)
  target<-mapping$seriesIndex
  indices<-if(is.null(target)||identical(target,'all'))seq_along(ss) else unlist(target,use.names=FALSE)+1L
  for(index in indices) {
   if(!is.numeric(index)||index<1L||index>length(ss))next
   item<-ss[[index]];if(!is.null(item$data)||!is.null(item$nodes))next
   at<-if(is.null(item$datasetIndex))1L else item$datasetIndex+1L
   if(!is.null(item$datasetId))at<-which(vapply(datasets,function(d)identical(d$id,item$datasetId),logical(1)))
   dims<-if(length(at)==1L&&at>0L&&at<=length(datasets))datasets[[at]]$dimensions else NULL
   if(length(dims)&&dimension>=length(dims))stop('VISUAL_DIMENSION: unencoded dimension; construct with VisualMapParams or use explicit Update(replacement=...)',call.=FALSE)
  }
 }
 for(branch in c(if(is.list(patch$baseOption))list(patch$baseOption) else list(),patch$options,lapply(patch$media,function(m)m$option)))if(is.list(branch)).pe_validate_visual_dimensions(option,branch)
 invisible(NULL)
}

.pe_validate_label_dimensions <- function(option,patch) {
 datasets<-.vi_config_components(option$dataset);ss<-.vi_config_components(option$series)
 changes<-.vi_config_components(patch$series)
 for(i in seq_len(min(length(ss),length(changes)))) {
  original<-ss[[i]];index<-if(is.null(original$datasetIndex))1L else as.integer(original$datasetIndex)+1L
  ds<-if(index>0L&&index<=length(datasets))datasets[[index]]else NULL
  if(!is.null(original$datasetId)) {
   hit<-which(vapply(datasets,function(d)identical(d$id,original$datasetId),logical(1)))
   ds<-if(length(hit)==1L)datasets[[hit]]else NULL
  }
  dims<-original$dimensions;if(is.null(dims))dims<-ds$dimensions
  if(!length(dims))next
  dims<-vapply(dims,function(d)if(is.list(d))as.character(d$name)else as.character(d),character(1))
  visit<-function(value) {
   if(!is.list(value))return(invisible(NULL))
   for(key in names(value)) {
    item<-value[[key]]
    if(identical(key,'formatter')&&is.character(item)&&length(item)==1L) {
     refs<-regmatches(item,gregexpr('\\{@([^}]+)\\}',item,perl=TRUE))[[1L]]
     for(token in refs) {
      ref<-substr(token,3L,nchar(token)-1L)
      positional<-grepl('^\\[[0-9]+\\]$',ref)&&as.integer(substr(ref,2L,nchar(ref)-1L))<length(dims)
      if(!ref%in%dims&&!positional)stop(paste('Label formatter references an unencoded dimension:',ref),call.=FALSE)
     }
    }else if(key%in%c('label','endLabel','emphasis','blur','select'))visit(item)
   }
  }
  visit(changes[[i]])
 }
 invisible(NULL)
}

.pe_axis_entries <- function(config) {
 direct<-c('xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis')
 ctor<-attr(config,'pe_constructor')
 if(ctor%in%direct) {
  index<-config$index;if(is.null(index))index<-0L
  if(!is.numeric(index)||length(index)!=1L||is.na(index)||index<0||index!=as.integer(index))stop(ctor,' index is a zero-based nonnegative integer',call.=FALSE)
  return(list(list(role=ctor,index=as.integer(index),item=config)))
 }
 if(!identical(ctor,'axis'))stop('axis requires AxisParams(...)',call.=FALSE)
 found<-list()
 for(key in names(config)) {
  value<-config[[key]];items<-if(inherits(value,'pe_configuration'))list(value) else value
  for(item in items) {
   if(!inherits(item,'pe_configuration'))stop(key,' requires a typed axis constructor',call.=FALSE)
   index<-item$index;if(is.null(index))index<-0L
   if(!is.numeric(index)||length(index)!=1L||is.na(index)||!is.finite(index)||index<0||index!=as.integer(index))stop(key,' index is a zero-based nonnegative integer',call.=FALSE)
   found[[length(found)+1L]]<-list(role=key,index=as.integer(index),item=item)
  }
 }
 found
}
.pe_apply_axis_roles <- function(option,root,config) {
 entries<-.pe_axis_entries(config)
 roles<-unique(vapply(entries,function(entry)entry$role,character(1)))
 for(key in roles) {
  if(key%in%names(root))stop(key,' is configured by both AxisParams and a direct axis constructor',call.=FALSE)
  if(!key%in%names(option)&&!key%in%names(root))stop(key,' is not an axis on this chart',call.=FALSE)
  pairs<-Filter(function(entry)identical(entry$role,key),entries)
  original<-.vi_config_components(option[[key]])
  natives<-lapply(pairs,function(entry).pe_native(entry$item))
  supplied<-lapply(natives,function(native)native$id)
  has<-vapply(supplied,function(item)!is.null(item),logical(1))
  if(any(has)&&any(!has))stop(key,' ids must identify every targeted axis, or none of them',call.=FALSE)
  resolved<-list()
  for(i in seq_along(pairs)) {
   index<-pairs[[i]]$index;native<-natives[[i]];supplied_id<-supplied[[i]]
   if(!is.null(supplied_id)) {
    hits<-which(vapply(original,function(axis)is.list(axis)&&identical(axis$id,supplied_id),logical(1)))
    if(length(hits)>1L)stop(key,' id ',supplied_id,' matches more than one axis',call.=FALSE)
    if(length(hits)==1L)index<-hits[[1L]]-1L else {
     slot<-if(index<length(original))original[[index+1L]] else NULL
     existing<-if(is.list(slot))slot$id else NULL
     if(!is.null(existing)&&!grepl('^pe-[A-Za-z0-9]+-[0-9]+$',as.character(existing)))stop(key,' id ',supplied_id,' does not match an existing axis',call.=FALSE)
    }
   }
   if(index>length(original))stop(key,' index ',index,' skips an axis',call.=FALSE)
   if(index==length(original)) {
    if(is.null(native$type)) {
     sibling<-if(length(original)&&is.list(original[[1L]]))original[[1L]] else list()
     native$type<-if(is.null(sibling$type))'value' else sibling$type
    }
    original[[length(original)+1L]]<-list(type=native$type)
   }
   resolved[[length(resolved)+1L]]<-list(index=index,native=native)
  }
  indexes<-vapply(resolved,function(entry)entry$index,integer(1))
  if(length(unique(indexes))!=length(indexes))stop('duplicate ',key,' target',call.=FALSE)
  parts<-rep(list(setNames(list(),character())),length(original))
  for(entry in resolved)parts[[entry$index+1L]]<-entry$native
  single<-option[[key]]
  root[[key]]<-if(length(original)==1L&&.vi_cfg_is_object(single))parts[[1L]] else parts
 }
 root
}
.pe_patch <- function(option,values,components) {
 root<-common<-list();axes<-targeted<-list();ss<-.vi_config_components(option$series)
 if('aspect'%in%names(values)&&!identical(values$aspect,.pe_missing)) {
  if(!any(vapply(ss,function(s)identical(s$id,'supplied-vectors'),logical(1))))stop('aspect is supported by planar Vectors only',call.=FALSE)
  if(!is.character(values$aspect)||length(values$aspect)!=1L||!values$aspect%in%c('equal','auto'))stop('Vectors.aspect requires equal or auto',call.=FALSE)
  root$viEqualUnit<-identical(values$aspect,'equal')
 }

 provided<-names(values)[!vapply(values,identical,logical(1),.pe_missing)]
 for(k in setdiff(provided,c('data','x','y','y_axis','group','display','keys','selection_group','layers','theme','width','height','chart','view','timeout','replacement','replaceMerge','.pe_applicable_types','session','columns','widths','breakpoints','min_column','row_height','aspects','aspect'))) {
  v<-values[[k]]
  if(identical(k,'axis')) {
   if(is.null(v))stop('AxisParams.axis requires the axis types to configure',call.=FALSE)
   if(!inherits(v,'pe_configuration')||!identical(attr(v,'pe_constructor'),'axis'))stop('AxisParams requires AxisParams(...)',call.=FALSE)
   axes[[length(axes)+1L]]<-v
  } else if(k%in%c('xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis')) {
   if(!inherits(v,'pe_configuration')||!identical(attr(v,'pe_constructor'),k))stop(k,' requires its matching axis constructor',call.=FALSE)
   axes[[length(axes)+1L]]<-v
  } else if(identical(k,'series')) {
   if(is.null(v))stop('series needs a typed target',call.=FALSE)
   items<-if(inherits(v,'pe_configuration'))list(v) else v
   if(!is.list(items)||!all(vapply(items,inherits,logical(1),'pe_configuration')))stop(k,' needs typed configuration objects',call.=FALSE)
   targeted<-c(targeted,items)
  } else if(k%in%names(.vi_cfg_header()$public_api$root_components)) {
   native<-.vi_cfg_header()$public_api$root_components[[k]];spec<-.vi_cfg_record("nodes", "EChartsOption")$keys[[native]]
   roots<-.vi_cfg_header()$public_api$root_components;aliases<-names(roots)[vapply(roots,identical,logical(1),native)]
   if(k=='dataZoom')aliases<-c(aliases,'insideZoom','sliderZoom')
   if(native%in%names(root))stop('Multiple configurations target ',native,'; use one ordered typed component collection',call.=FALSE)
   if(is.null(v))root[native]<-list(NULL) else if(inherits(v,'pe_configuration')) {
    if(!attr(v,'pe_constructor')%in%aliases)stop(k,' requires a typed native ',native,' component',call.=FALSE)
    value<-.pe_native(v)
    if(identical(names(spec$value_domains),'array'))value<-list(value)
    if(length(spec$accepted_shapes)&&!.pe_shape_matches(value,spec$accepted_shapes))stop(k,' properties not applicable to native ',native,call.=FALSE)
    root[native]<-list(value)
   } else {
    multiple<-isTRUE(spec$array)||isTRUE(spec$component_array)
    if(!multiple||!is.list(v)||!all(vapply(v,function(c)inherits(c,'pe_configuration')&&attr(c,'pe_constructor')%in%aliases,logical(1))))stop(k,' requires ',k,'(...) or a supported ordered typed collection',call.=FALSE)
    value<-unname(lapply(v,.pe_native))
    if(length(spec$accepted_shapes)&&!.pe_shape_matches(value,spec$accepted_shapes))stop(k,' collection properties not applicable to native ',native,call.=FALSE)
    root[native]<-list(value)
   }
  } else if(k%in%names(components)) {
   if(!is.null(v)&&(!inherits(v,'pe_configuration')||!identical(attr(v,'pe_constructor'),k)))stop(k,' requires ',k,'(...)',call.=FALSE)
   common[components[[k]]]<-list(.pe_native(v))
  }
  else if(k%in%names(.vi_cfg_record("nodes", "EChartsOption")$keys)) {
   validated<-.pe_configuration('option',stats::setNames(list(v),k))
   root[k]<-list(.pe_native(validated[[k]]))
  }
  else common[k]<-list(.pe_native(v))
 }
 applicable<-values$.pe_applicable_types
 if(is.null(applicable))applicable<-vapply(ss,function(s)s$type,character(1))
 entries<-lapply(ss,function(s)list(type=s$type));changed<-logical(length(ss))
 if (length(common)) {
  types <- unique(c(applicable,vapply(ss,function(s)s$type,character(1))))
  fields <- setNames(lapply(types,.pe_series_property_names),types)
  allowed <- unique(unlist(fields[applicable],use.names=FALSE))
  bad <- setdiff(names(common),allowed)
  if(length(bad))stop('Configuration properties not applicable to existing series: ',paste(bad,collapse=', '),call.=FALSE)
  selected <- setNames(lapply(types,function(type) {
   keys <- intersect(names(common),fields[[type]])
   keys[vapply(keys,function(key).pe_supports_native_property(type,key,common[[key]]),logical(1))]
  }),types)
  incompatible <- setdiff(names(common),unlist(selected[applicable],use.names=FALSE))
  if(length(incompatible))stop('Nested configuration not applicable to existing series: ',paste(incompatible,collapse=', '),call.=FALSE)
  for(i in seq_along(ss)) {
   patch <- common[selected[[ss[[i]]$type]]]
   if(length(patch)){entries[[i]]<-.vi_object_merge(entries[[i]],patch);changed[[i]]<-TRUE}
  }
 }
 for(config in targeted) {
  if(!identical(attr(config,'pe_constructor'),'series'))stop('Use SeriesParams(...)',call.=FALSE)
  targets<-config$target
  if(length(targets)<=1L&&.pe_has_assignments(config))stop('Per-target values require an explicit multiple series target',call.=FALSE)
  indices<-if(is.null(targets))seq_along(ss) else integer()
  if(is.null(targets))targets<-lapply(ss,function(s)if(!is.null(s$id))s$id else s$name) else for(target in targets) {
   hits<-which(vapply(ss,function(x)identical(x$id,target),logical(1)))
   if(!length(hits))hits<-which(vapply(ss,function(x)identical(x$name,target),logical(1)))
   if(length(hits)!=1L)stop('series target is absent or ambiguous; use an exact id',call.=FALSE)
   if(hits[[1L]]%in%indices)stop('Duplicate resolved series target identity',call.=FALSE)
   indices<-c(indices,hits[[1L]])
  }
  for(at in seq_along(indices)) {
   i<-indices[[at]];patch<-.pe_native(.pe_resolve_target(config,targets,at));n<-.vi_cfg_header()$series_types[[ss[[i]]$type]];bad<-setdiff(names(patch),names(.vi_cfg_record("nodes", n)$keys))
   if(length(bad))stop('series properties not applicable: ',paste(bad,collapse=', '),call.=FALSE)
   incompatible<-names(patch)[!vapply(names(patch),function(key).pe_supports_native_property(ss[[i]]$type,key,patch[[key]]),logical(1))]
   if(length(incompatible))stop('series nested properties not applicable: ',paste(incompatible,collapse=', '),call.=FALSE)
   entries[[i]]<-.vi_object_merge(entries[[i]],patch);changed[[i]]<-TRUE
  }
 }
 if(any(changed)) {
  for(i in which(changed)) {
   if(!is.null(ss[[i]]$id))entries[[i]]$id<-ss[[i]]$id
   else if(!'name'%in%names(entries[[i]])&&!is.null(ss[[i]]$name)&&sum(vapply(ss,function(x)identical(x$name,ss[[i]]$name),logical(1)))==1L)entries[[i]]$name<-ss[[i]]$name
  }
  # Positional placeholders remain when a native component has no authored id.
  root$series<-entries
 }
 claimed<-character()
 for(config in axes) {
  keys<-unique(vapply(.pe_axis_entries(config),function(entry)entry$role,character(1)))
  overlap<-intersect(keys,claimed)
  if(length(overlap))stop(paste(overlap,collapse=', '),' is configured by both AxisParams and a direct axis constructor',call.=FALSE)
  claimed<-union(claimed,keys)
  root<-.pe_apply_axis_roles(option,root,config)
 }
 # A local subtitle composes with retained scientific/source context. The
 # existing mapping guard still refuses hiding, clearing or moving that context.
 if(is.list(root$title)&&!is.null(root$title$subtext)&&is.character(root$title$subtext)&&length(root$title$subtext)==1L) {
  prior<-.vi_config_components(option$title)
  if(length(prior)==1L) {
   required<-prior[[1L]]$subtext
   if(is.character(required)&&length(required)==1L&&nzchar(required)&&!grepl(required,root$title$subtext,fixed=TRUE))root$title$subtext<-paste(root$title$subtext,required,sep="\n")
  }
 }
 .pe_validate_label_dimensions(option,root)
 root
}
.pe_construction_key <- function(family,values) {
 # Reuse the existing bounded presentation cache, not an observation cache.
 # The exact typed arguments remain in the key; only rows and title text vary.
 if(isTRUE(.vi_cfg_env$force_resolve)||!is.data.frame(values$data)||
    inherits(values$data,"vi_prepared_data")||!is.null(values$group)||
    !is.null(values$display)||length(values$layers)||!is.null(values$keys))return(NULL)
 intent<-values[setdiff(names(values),"data")]
 if(!is.null(intent$title)) {
  if(!inherits(intent$title,"pe_configuration"))return(NULL)
  text<-intent$title$text
  if(!is.null(text)&&(!is.character(text)||length(text)!=1L||is.na(text)||inherits(text,"JS_EVAL")))return(NULL)
  intent$title<-unclass(intent$title)
  intent$title$text<-NULL
 }
 list(plotengine_construction=family,intent=intent)
}
.pe_construction_template <- function(prior, values) {
 before <- .vi_update_presentation_key(prior)
 if (is.null(before)) return(NULL)
 option <- vi_plot_option(prior)
 series<-.vi_config_components(option$series)
 if(!is.null(option$dataset)||!length(series)||
    !all(vapply(series,function(s)is.null(s$data)&&!is.null(s$encode),logical(1))))return(NULL)
 # An empty line may have been styled without a continuous channel. When its
 # first finite observation arrives, let the design owner choose the channel.
 if(is.null(prior$specification$theme_value) && length(series)==1L &&
    identical(series[[1L]]$type,"line")) {
  y <- series[[1L]]$encode$y
  if(is.character(y) && length(y)==1L && is.numeric(prior$prepared$data[[y]]) &&
     !any(is.finite(prior$prepared$data[[y]]))) return(NULL)
 }
 if(!is.null(prior$specification$theme_value)) {
  # Only the owner's generated continuous channel can be rebound. Authored
  # maps and their bounds must continue through normal option resolution.
  if(!is.character(values$theme)||length(values$theme)!=1L||
     !is.null(values$VisualMapParams)||!is.null(values$visualMap))return(NULL)
  source<-list(series=option$series)
  generated<-.vi_theme_value_option(prior,source)$visualMap
  if(is.null(generated)||!identical(generated,option$visualMap))return(NULL)
 }
 # Freeze the validated option once. Reference objects (including nested
 # data.table self-references) retain the existing copy semantics.
 bytes <- tryCatch(serialize(option, NULL, xdr = FALSE, refhook = function(x) {
  stop('reference in chart option', call. = FALSE)
 }), error = function(e) NULL)
 list(presentation = before, bytes = bytes, option = if (is.null(bytes)) option)
}
.pe_construction_recall <- function(key, values) {
 slot <- .vi_design_cache_find(key)
 if (is.null(slot)) return(NULL)
 if (!"template" %in% names(slot)) {
  # Derive this only on the first repeat. Keep its lifetime and invalidation
  # tied to the existing bounded design slot.
  slot["template"] <- list(.pe_construction_template(slot$chart, values))
  .vi_cfg_env$design_slots[[1L]] <- slot
  .vi_cfg_env$design_slot <- slot
 }
 template <- slot$template
 if (is.null(template)) return(NULL)
 candidate <- slot$chart
 candidate$prepared <- .vi_chart_input(values$data, candidate$specification$x, candidate$specification$y)
 if (!identical(template$presentation, .vi_update_presentation_key(candidate))) return(NULL)
 option <- if (is.null(template$bytes)) .vi_resolution_copy(template$option) else unserialize(template$bytes)
 if (!is.null(candidate$specification$theme_value)) {
  current <- .vi_theme_value_option(candidate, list(series = option$series))$visualMap
  if (is.null(current)) return(NULL)
  option$visualMap <- current
 }
 if(inherits(values$title,"pe_configuration")&&"text"%in%names(values$title)) {
  # The exact cache key admitted every other configuration field already. A
  # literal title cannot change mappings, component identity or geometry.
  patch<-list(title=.pe_native(values$title)["text"])
  if (!identical(option$title["text"], patch$title) ||
      !identical(candidate$specification$configuration$native$title["text"], patch$title) ||
      !identical(candidate$specification$design_base_native$title["text"], patch$title)) {
   option<-.pe_typed_merge(option,patch)
   candidate$specification$configuration$native<-.pe_typed_merge(candidate$specification$configuration$native,patch,intent=TRUE)
   candidate$specification$design_base_native<-.pe_typed_merge(candidate$specification$design_base_native,patch,intent=TRUE)
   option<-.vi_root_header_media(option,candidate$specification$design_base_native)
  }
 }
 # The retained template is already isolated. Return the new observation set
 # directly, without copying it back into the same presentation slot.
 .vi_resolution_store(candidate,option=option)
}
.pe_construct <- function(family,values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 if('stacked'%in%names(values)) {
  stacked<-values$stacked;values$stacked<-NULL
  if(!is.null(stacked)) {
   if(!is.logical(stacked)||length(stacked)!=1L||is.na(stacked))stop('stacked requires true or false',call.=FALSE)
   if('stack'%in%names(values)&&!is.null(values$stack))stop('stacked and stack configure the same series stack',call.=FALSE)
   if(isTRUE(stacked))values$stack<-'supplied'
  }
 }
 data<-values$data;x<-values$x;y<-values$y
 if(inherits(data,c('vi_chart','vi_visualization','htmlwidget')))stop(family,' creates a new chart; use Update for existing charts',call.=FALSE)
 if(!is.character(x)||length(x)!=1L||!is.character(y)||!length(y)||anyDuplicated(y))stop('x/y require distinct supplied column names',call.=FALSE)
 # Only diagnose first-call tables here. Internal widget templates can be empty.
 if (is.data.frame(data)) {
  missing_names <- setdiff(c(x, y, values$group), names(data))
  if (length(missing_names))
   stop("mapping: ", paste(missing_names, collapse = ", "), " missing from the supplied table. Check spelling and case against names(data). Available columns: ",
        paste(utils::head(names(data), 12L), collapse = ", "), call. = FALSE)
  if (!nrow(data)) stop("No rows to plot. Check the data filter.", call. = FALSE)
  for (name in y) {
   v <- data[[name]]
   if (is.atomic(v) && is.null(dim(v)) && is.na(v[1L]) && all(is.na(v))) {
    msg <- paste0("Mapped y column '", name, "' has no observed values. Supply numeric observations.")
    if (!is.numeric(v)) stop(msg, call. = FALSE)
    # Numeric placeholders retain their schema for subsequent data updates.
    warning(msg, call. = FALSE)
   }
  }
 }
 axes<-values$y_axis;if(length(axes)==1L)axes<-rep(axes,length(y))
 if(length(axes)!=length(y)||anyNA(axes)||any(axes<0)||any(axes!=as.integer(axes)))stop('y_axis needs native zero-based integer indexes',call.=FALSE)
 layers<-values$layers;if(is.null(layers))layers<-list()
 if(!is.list(layers)||!all(vapply(layers,inherits,logical(1),'pe_layer')))stop('layers require typed layer constructors',call.=FALSE)
 recall_key<-.pe_construction_key(family,values)
 recalled<-.pe_construction_recall(recall_key,values)
 if(!is.null(recalled))return(.vi_public_chart(recalled))
 encoded<-lapply(layers,function(l){type<-switch(l$family,LineLayer='line',BarLayer='bar',AreaLayer='area',ScatterLayer='scatter',EffectScatterLayer='effectScatter',CandlestickLayer='candlestick',BoxplotLayer='boxplot');opt<-l$option;if(!is.null(l$id))opt$id<-l$id;vi_series(l$y[[1L]],type=type,axis=l$axis,name=if(is.null(l$name)&&length(l$y)>1L)paste(l$y,collapse=' / ') else l$name,options=opt,native_y=if(length(l$y)>1L)l$y else NULL)})
 fn<-switch(family,Lines=vi_line,Bars=vi_bar,Areas=vi_area,Points=vi_scatter)
 args<-list(data=data,x=x,y=y,y_axis=as.integer(axes),layers=encoded)
 # The grouped engine owns its common axis; a redundant zero must not
 # become a conflicting explicit axis argument on the single-display route.
 if(!is.null(values$group)&&length(y)==1L&&all(axes==0L))args$y_axis<-NULL
 if(!is.null(values$group))args$group<-values$group
 if(!is.null(values$selection_group))args$controls<-vi_controls(group=values$selection_group,connect=FALSE)
 if(!is.null(values$display)&&!identical(.vi_display_spec(values$display)$mode,'single')) {
  args$display<-values$display;args$theme<-values$theme
  builder<-.pe_family_engines[[family]]
  attr(builder,'plotengine_group_builder')<-function(subset,label) {
   child<-values;child$data<-subset;child$group<-NULL;child$display<-NULL
   .pe_construct(family,child)
  }
  return(do.call(builder,args))
 } else {
  type<-switch(family,Lines='line',Bars='bar',Areas='area',Points='scatter')
  controls<-args$controls
  if(!is.null(values$group)) {
   chart<-vi_create(data,x,y[[1L]],type=type,group=values$group,y_axis=as.integer(axes[[1L]]),controls=controls,stack=values$stack)
   additional<-if(length(y)>1L)lapply(seq.int(2L,length(y)),function(i)vi_series(y[[i]],type=type,axis=as.integer(axes[[i]]))) else list()
   components<-c(additional,encoded)
   if(length(components)){chart$specification$layers<-components;chart$resolution<-NULL;chart<-.vi_resolution_store(chart)}
  } else {
   base<-lapply(seq_along(y),function(i)vi_series(y[[i]],type=type,axis=as.integer(axes[[i]])))
   chart<-vi_create(data,x,components=c(base,encoded),controls=controls)
  }
 }
 chart<-vi_design_apply(chart,values$theme)
 if(!is.null(values$keys))chart<-vi_selection(chart,keys=values$keys)
 patch<-.pe_patch(PlotOption(chart),values,.vi_cfg_header()$public_api$charts[[family]]$components)
 if(length(patch))chart<-.pe_retained_patch(chart,patch,constructing=TRUE)
 chart$display$width<-values$width;chart$display$height<-values$height
 if(!is.null(recall_key))chart<-.vi_design_cache_put(recall_key,chart)
 .vi_public_chart(chart)
}
.pe_update_components <- local({
 # The admitted configuration schema is immutable for this loaded namespace.
 # Cache only its component definitions, never observations or chart options.
 components <- NULL
 function() {
  if(is.null(components)) {
   resolved <- list()
   for(rec in .vi_cfg_header()$public_api$charts)resolved <- modifyList(resolved,rec$components)
   components <<- resolved
  }
  components
 }
})
.pe_single_layout_theme <- function(chart, values, components) {
 # For a retained single-axis Cartesian chart the final layout refresh discards
 # its intermediate theme resolution and reapplies the theme to the edited base.
 # Compile that final state directly for the fixed scalar geometry case.
 if (!inherits(chart,"vi_visualization") || !identical(chart$specification$kind,"cartesian") ||
     is.null(chart$specification$design_recipe) || !is.null(chart$specification$orientation) ||
     !inherits(values$grid,"pe_configuration") || !isTRUE(values$grid$containLabel) ||
     !inherits(values$theme,"vi_theme_ref")) return(NULL)
 supplied <- names(values)[!vapply(values,identical,logical(1),.pe_missing)]
 if (length(setdiff(supplied,c("chart","theme","view","timeout","session","grid","yAxis")))) return(NULL)
 if ((!is.null(values$grid$outerBoundsMode) && !identical(values$grid$outerBoundsMode,"same")) ||
     (!is.null(values$grid$outerBoundsContain) && !identical(values$grid$outerBoundsContain,"all"))) return(NULL)
 if (!is.null(chart$frames) || !is.null(chart$evolution) || !is.null(values$view) ||
     length(chart$specification$composition$intervals) ||
     length(setdiff(names(chart$specification$design_base_native),"series"))) return(NULL)
 geometry <- c("left","right","top","bottom")
 if (length(setdiff(names(values$grid),c(geometry,"containLabel","outerBoundsMode","outerBoundsContain"))) ||
     !all(vapply(values$grid[intersect(geometry,names(values$grid))],function(x)
       is.numeric(x) && length(x)==1L && is.finite(x) && x>=0, logical(1)))) return(NULL)
 if ("yAxis" %in% supplied && (!identical(names(values$yAxis),"nameGap") ||
     !is.numeric(values$yAxis$nameGap) || length(values$yAxis$nameGap)!=1L ||
     !is.finite(values$yAxis$nameGap) || values$yAxis$nameGap < 0)) return(NULL)
 option <- PlotOption(chart)
 if (length(.vi_config_components(option$grid))!=1L ||
     length(.vi_config_components(option$yAxis))!=1L || length(.vi_config_components(option$series))!=1L) return(NULL)
 patch <- .pe_patch(option,values,components)
 patch$grid$viLayoutOwned <- TRUE
 if (!is.null(patch$yAxis)) patch$yAxis$viLayoutOwned <- TRUE
 base <- chart$specification$design_base_native
 if (is.null(base)) base <- chart$specification$configuration$native
 chart$specification$configuration$native <- .pe_typed_merge(base,patch,intent=TRUE)
 chart$specification$design_base_native <- NULL
 chart$specification$design_recipe <- NULL
 vi_design_apply(chart,values$theme)
}

.pe_update <- function(chart,values) {
 if(inherits(chart,"pe_reader_panel"))stop("Edit this panel in its own engine and rebuild Display",call.=FALSE)
 sizes<-.pe_host_dimensions(values)
 placement<-values[intersect(names(values),c('columns','widths','breakpoints','min_column','row_height','aspects'))]
 placement<-placement[!vapply(placement,identical,logical(1),.pe_missing)]
 layout_target<-chart
 if(!is.null(values$view)&&inherits(layout_target,'vi_board'))for(part in as.list(values$view)) {
  at<-if(is.character(part))match(part,layout_target$layout_options$ids) else part
  if(is.character(part)&&(length(at)!=1L||is.na(at))) {
   labels<-layout_target$partition_labels
   hits<-if(is.character(labels))which(labels==part) else integer()
   if(length(hits)==1L)at<-hits
  }
  if(length(at)!=1L||is.na(at)||at<1||at>length(layout_target$panels))stop('Unknown layout view',call.=FALSE)
  layout_target<-layout_target$panels[[at]]$widget
  if(!inherits(layout_target,'vi_board'))break
 }
 if(inherits(layout_target,'vi_board')&&'gap'%in%names(values)&&!identical(values$gap,.pe_missing))placement['gap']<-list(values$gap)
 if('layout'%in%names(values)&&!identical(values$layout,.pe_missing)&&!(is.character(values$layout)&&length(values$layout)==1L&&values$layout%in%c('force','circular','none')))placement['layout']<-list(values$layout)
 if(length(placement)&&!inherits(chart,c('vi_board','vi_tabs','vi_sections','vi_chart_layout')))stop('Layout placement requires an existing composition',call.=FALSE)
 if(length(placement)&&inherits(chart,'vi_board')) {
  if(!is.null(values$session)) {
   authored<-names(values)[!vapply(values,identical,logical(1),.pe_missing)]
   other<-setdiff(authored,c('chart','view','timeout','session',names(placement)))
   if(length(other))stop('Update live layout and leaf presentation are separate acknowledged operations; target leaf configuration in the next Update',call.=FALSE)
  }
  chart<-do.call(vi_relayout,c(list(display=chart,view=values$view,session=values$session),placement))
  values<-values[setdiff(names(values),names(placement))]
  if(!is.null(values$session))return(chart)
 } else if(length(placement))stop('Layout placement belongs to a board; nest a board inside tabs or sections',call.=FALSE)
 if(inherits(chart,c('vi_board','vi_tabs','vi_sections','vi_chart_layout'))) {
  if(is.null(values$view)) {
   if(is.null(values$.pe_applicable_types)) {
    types<-function(option)if(!is.null(option$series))vapply(.vi_config_components(option$series),function(s)s$type,character(1)) else unlist(lapply(option,types),use.names=FALSE)
    values$.pe_applicable_types<-types(PlotOption(chart))
   }
   count<-if(inherits(chart,'vi_board'))length(chart$panels) else if(inherits(chart,'vi_tabs'))length(chart$widgets) else if(inherits(chart,'vi_sections'))length(chart$boards) else length(chart$plots)
   for(i in seq_len(count))chart<-vi_edit_view(chart,list(i),.transform=function(node)if(inherits(node,"pe_reader_panel"))node else .pe_update(node,values))
   return(chart)
  }
  selector<-values$view;values$view<-NULL
  return(vi_edit_view(chart,selector,.transform=function(node).pe_update(node,values)))
 }
 if(inherits(chart,'plotengine')) {
  widget<-.vi_widget_transform(chart,function(node).pe_update(node,values))
  if(!is.null(chart$x$size))widget$x$size<-chart$x$size
  for(k in names(sizes)){widget[k]<-list(sizes[[k]]);widget$x$size[k]<-list(sizes[[k]])}
  return(widget)
 }
 if(inherits(chart,'vi_proxy')) {
  if(is.null(chart$chart))stop('Update requires acknowledged retained live context',call.=FALSE)
  .vi_proxy_check(chart);.vi_frame_proxy_sync(chart)
  structural<-any(vapply(values[intersect(names(values),c('data','replacement'))],function(x)!identical(x,.pe_missing),logical(1)))
  if(structural) {
   edited<-.pe_update(chart$chart,modifyList(values,list(view=NULL)))
   result<-vi_update(chart,chart=edited);chart$retained_capture_sequence<-chart$sequence;return(result)
  }
  # ECharts OptionManager ignores empty media/timeline-option collections.
  # Keep an explicit full replacement distinct from a lightweight style patch.
  for(key in c('media','options'))if(key%in%names(values)&&!identical(values[[key]],.pe_missing)&&!length(values[[key]]))
   stop('UPDATE_OPTION_COLLECTION: clearing native collections requires explicit Update(replacement=...)',call.=FALSE)
  components<-.pe_update_components()
  transform<-function(node) {
   before<-PlotOption(node)
   if(inherits(node,'vi_visualization')) {
    dims<-.vi_chart_payload_columns(node,before)
    if(length(dims))before$dataset<-list(dimensions=as.list(dims))
   }
   .pe_validate_visual_dimensions(before,.pe_patch(before,values,components))
   edited<-.pe_update(node,values)
   if(inherits(edited,'vi_visualization'))edited$specification$controls<-node$specification$controls else edited$controls<-node$controls
   edited
  }
  if(!is.null(chart$frame_source)||!is.null(chart$frame_widget)) {
   if(!isTRUE(chart$frame_uniform_shape)||is.null(chart$frame_collection)||!is.null(chart$frame_pending_sequence)||!is.null(chart$frame_style_pending_sequence))stop('UPDATE_FRAME_CONTEXT: await a uniform acknowledged collection before a sparse frame style update',call.=FALSE)
   return(.vi_proxy_restyle(chart,transform_override=transform,host_size=sizes))
  }
  patch<-.pe_patch(PlotOption(chart$chart),values,components)
  edited<-transform(chart$chart)
  # Derived responsive presentation belongs to the same style patch, without
  # resending supplied observations or replacing the retained native instance.
  if(any(c('grid','title')%in%names(patch))&&!'media'%in%names(patch)&&!identical(PlotOption(chart$chart)$media,PlotOption(edited)$media))patch$media<-PlotOption(edited)$media
  if('theme'%in%names(values)&&!identical(values$theme,.pe_missing))patch<-.pe_theme_presentation(PlotOption(chart$chart),PlotOption(edited))
  metadata<-if(inherits(edited,'vi_visualization'))edited$prepared$metadata else edited$metadata
  plan<-.pe_component_replacement(patch,values$replaceMerge)
  for(key in plan$keys)plan$patch[key]<-list(PlotOption(edited)[[key]])
  if(!length(plan$patch))plan$patch<-setNames(list(),character())
  .vi_send(chart,'patch',option=plan$patch,settings=list(replaceMerge=as.list(plan$keys)),size=sizes,metadata=metadata,metadata_known=!is.null(metadata))
  chart$chart<-edited;.vi_record_template(chart);chart$retained_capture_sequence<-chart$sequence
  return(invisible(chart))
 }
 if(!is.null(values$replacement)&&!identical(values$replacement,.pe_missing)) {
  if(!inherits(values$replacement,c('vi_visualization','vi_chart')))stop('Update.replacement requires a newly constructed retained chart',call.=FALSE)
  chart<-values$replacement
  authored<-names(values)[!vapply(values,identical,logical(1),.pe_missing)]
  # A freshly constructed replacement already has admitted configuration.
  # Full live transport, callback admission and native completion still run in
  # vi_update above; avoid resolving an identical retained recipe a second time.
  if(!length(setdiff(authored,c('chart','replacement','view','timeout','session','.pe_applicable_types'))))return(chart)
 }
 components<-.pe_update_components()
 if('data'%in%names(values)&&!identical(values$data,.pe_missing)) {
  if(is.null(values$data))stop('Update.data requires explicitly supplied observations',call.=FALSE)
  if(!inherits(chart,'vi_visualization'))stop('Update.data requires a retained supplied-data chart; use replacement for expert native charts',call.=FALSE)
  if(!is.null(chart$frames)||!is.null(chart$evolution))stop('Replace an explicit supplied-state collection through replacement, preserving its authored position',call.=FALSE)
  metadata<-chart$prepared$metadata
  chart$prepared<-.vi_chart_snapshot(values$data,metadata)
  chart<-.vi_design_refresh(chart)
 }
 if('theme'%in%names(values)&&!identical(values$theme,.pe_missing)) {
  if(is.null(values$theme))stop('Choose an explicit theme value or built-in name',call.=FALSE)
  compiled <- .pe_single_layout_theme(chart,values,components)
  if (!is.null(compiled)) return(compiled)
  chart<-vi_design_apply(chart,values$theme)
 }
 for(k in names(sizes))chart$display[k]<-list(sizes[[k]])
 if(length(sizes))chart$display$fixed_size<-union(chart$display$fixed_size,names(sizes))
 patch<-.pe_patch(PlotOption(chart),values,components)
 plan<-.pe_component_replacement(patch,values$replaceMerge)
 if(length(plan$patch)).pe_retained_patch(chart,plan$patch,replace_merge=plan$keys) else chart
}
CaptureSize <- function(chart, capture) vi_capture_size(chart, capture)
Save <- function(chart,path,overwrite=FALSE)vi_save(chart,path,overwrite=overwrite)
Open <- function(path) {
 con<-file(path,'rb');header<-readBin(con,'raw',n=512L);close(con)
 if(length(header)&&as.integer(header[[1L]])==123L&&grepl('"contract"[[:space:]]*:[[:space:]]*"plotengine.designs"',rawToChar(header)))return(.vi_theme_value(path))
 vi_open(path)
}
Export <- function(chart, path, overwrite=FALSE, format="html", PptxFrameParams=NULL, SlideExportParams=NULL) {
 if(is.null(format)) format <- "html"
 if(!is.character(format) || length(format)!=1L || is.na(format) || !format %in% c("html","pptx"))
  stop("SLIDES_UNSUPPORTED: Export.format is html or pptx", call.=FALSE)
 if(identical(format,"html")) {
  if(!is.null(PptxFrameParams) || !is.null(SlideExportParams))
   stop("SLIDES_UNSUPPORTED: slide parameters belong to format pptx", call.=FALSE)
  if(isTRUE(overwrite)) stop("VI_EXPORT: HTML export does not replace an existing directory; choose a new path", call.=FALSE)
  return(vi_export(chart, path))
 }
 .pe_slides_export(chart, path, overwrite=overwrite, PptxFrameParams=PptxFrameParams, SlideExportParams=SlideExportParams)
}
PlotOption <- function(chart) {
 if(inherits(chart,"pe_reader_panel"))return(NULL)
 if(inherits(chart,"vi_visualization"))return(vi_plot_option(chart))
 if(inherits(chart,'vi_board'))return(lapply(chart$panels,function(p)PlotOption(if(!is.null(p$chart))p$chart else p$widget)))
 if(inherits(chart,'vi_tabs'))return(lapply(chart$widgets,PlotOption))
 if(inherits(chart,'vi_sections'))return(lapply(chart$boards,PlotOption))
 if(inherits(chart,'vi_chart_layout'))return(lapply(chart$plots,PlotOption))
 if(inherits(chart,'plotengine'))return(.vi_resolution_copy(chart$x$option))
 if(inherits(chart,'vi_chart'))return(.vi_resolution_copy(chart$option))
 stop('PlotOption requires a retained chart, widget or composition',call.=FALSE)
}
Live <- function(id,session,chart=NULL) {
 proxy<-vi_proxy(id,session,chart);proxy$retained_capture_sequence<-proxy$sequence;proxy
}
State <- function(chart)vi_state(chart)
Output <- function(id,width='100%',height='400px')plotengineOutput(id,width=width,height=height)
Render <- function(expr,env=parent.frame(),quoted=FALSE) {
 if(!quoted)expr<-substitute(expr)
 expr<-substitute(PlotEngine:::.pe_render_widget(value),list(value=expr))
 renderPlotEngine(expr,env=env,quoted=TRUE)
}
.pe_render_widget <- function(chart)if(inherits(chart,'htmlwidget'))chart else vi_render(chart)
JS <- function(code)vi_as_handler(htmlwidgets::JS(code))
Trust <- function(enabled=TRUE,session=NULL) {
 if(missing(session))session<-.vi_trust_active()
 old<-if(is.null(session))isTRUE(.vi_trust_state$script) else is.environment(session$userData)&&isTRUE(session$userData$plotengine_trust)
 .vi_trust_set(enabled,session);invisible(old)
}

.pe_display_engine <- Display
Display <- function(charts,columns=NULL,layout=NULL,widths=NULL,breakpoints=NULL,ids=NULL,gap=18,min_column=280,row_height=220,aspects=NULL,theme=NULL,height="auto",kind=c("board","tabs","sections"),titles=NULL,link_by=NULL,link_aggregate=NULL,link_selection="single",link_marks=NULL) {
 breakpoints<-.pe_layout_collection_value(breakpoints,'breakpoints');aspects<-.pe_layout_collection_value(aspects,'aspects')
 kind<-match.arg(kind)
 if(!is.null(.pe_panel_owner(charts)))charts<-list(charts)
 if(!is.list(charts)||inherits(charts,c('vi_visualization','vi_chart','htmlwidget','vi_board','vi_tabs','vi_sections')))charts<-list(charts)
 if(!is.data.frame(charts)) charts<-lapply(charts,.pe_panel_capture)
 if(!is.null(link_marks)||!is.null(link_by)||!is.null(link_aggregate)||!identical(link_selection,"single"))
   charts<-.pe_link_panels(charts,link_by,link_aggregate,link_selection,link_marks)
 if(kind!='board') {
  if(!is.null(layout)||!is.null(widths)||length(breakpoints)||length(aspects))stop('Grid placement belongs to a board; nest Display(kind=board) inside tabs/sections',call.=FALSE)
  if(!is.null(theme))charts<-lapply(charts,function(chart)vi_design_apply(chart,theme))
  if(is.null(titles))titles<-if(!is.null(ids))ids else names(charts)
  if(kind=='tabs')return(vi_tabs(charts,titles=titles,height=if(is.numeric(height))paste0(height,'px') else height))
  section_height<-if(identical(height,'auto'))'400px' else if(is.numeric(height))paste0(height,'px') else height
  if(any(vapply(charts,inherits,logical(1),"pe_reader_panel")))columns<-1L
  return(vi_sections(charts,titles=titles,columns=columns,height=section_height,gap=if(is.numeric(gap))paste0(gap,'px') else gap))
 }
 if(!is.null(titles)) {
  if(is.list(titles))titles<-unlist(titles,use.names=FALSE)
  if(!is.character(titles)||length(titles)!=length(charts)||anyNA(titles)||any(!nzchar(titles)))stop('Display titles require one nonempty label per chart',call.=FALSE)
  titles<-unname(titles)
 }
 # Panel ids stay ids. Board titles are the same external headers a grouped grid uses.
 board<-do.call(.pe_display_engine,c(charts,list(columns=columns,layout=layout,widths=widths,breakpoints=breakpoints,ids=ids,gap=gap,min_column=min_column,row_height=row_height,aspects=aspects,theme=theme,height=height)))
 if(!is.null(titles))board$partition_labels<-titles
 board
}
Panel <- function(chart,row=NULL,col=NULL,rowspan=1L,colspan=1L,height='auto')vi_panel(chart,row=row,col=col,rowspan=rowspan,colspan=colspan,height=height)

.pe_construct_family <- function(family,values) {
 presentation<-values$`_params_presentation`;values$`_params_presentation`<-NULL
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 data<-values$data
 if(inherits(data,c('vi_visualization','htmlwidget')))stop('Construct from supplied observations; use Update for retained charts',call.=FALSE)
 engine<-.pe_family_engines[[family]]
 if(is.null(engine))stop('Family migration is not yet implemented: ',family,call.=FALSE)
 roles<-names(.vi_cfg_header()$public_api$family_roles[[family]])
 args<-values[intersect(names(values),roles)]
 args<-Filter(Negate(is.null),args)
 remap<-switch(family,Candles=c(open='Open',close='Close',low='Low',high='High'),Boxes=c(q1='q1',q3='q3'),NULL)
 if(length(remap))for(k in intersect(names(args),names(remap)))names(args)[names(args)==k]<-remap[[k]]
 accepted<-names(formals(engine))
 if(!is.null(values$display)&&!identical(values$display,'single')&&!"display"%in%accepted)stop(family,' does not support constructor DisplayParams partitioning; compose charts with Display',call.=FALSE)
 # These GL engines use width for a line stroke. The public width is the host
 # dimension; .vi_public_finish applies it below. Typed lineStyle owns ink.
 host_fields<-c('group','display','theme','width','height')
 if(family%in%c('Path3D','Vectors3D'))host_fields<-setdiff(host_fields,'width')
 for(k in intersect(host_fields,accepted))if(!is.null(values[[k]]))args[k]<-list(values[[k]])
 if(family%in%c('Treemap','Sunburst','Network','Scene','Chord'))args$nodes<-data else if(family=='Transitions')args$states<-data else args$data<-data
 if(family=='Scene'&&!is.null(values$layout))args$layout<-values$layout
 if(family=='Network') {
  # Supply canonical table roles to the existing network admission, retaining
  # original columns and refusing conflicting canonical columns.
  copy_roles<-function(table,mapping) {
   .vi_columns(table,unname(mapping));out<-data.table::copy(table)
   for(k in names(mapping))if(!identical(k,mapping[[k]])) {
    if(k%in%names(out)&&!identical(out[[k]],out[[mapping[[k]]]]))stop('Conflicting canonical supplied role: ',k,call.=FALSE)
    data.table::set(out,j=k,value=out[[mapping[[k]]]])
   }
   out
  }
  args$nodes<-copy_roles(.vi_raw_read(data),c(id=values$id))
  relationships<-if(is.null(values$relationships))data.table::as.data.table(stats::setNames(list(character(),character()),c(values$source,values$target))) else .vi_raw_read(values$relationships)
  args$relationships<-copy_roles(relationships,c(source=values$source,target=values$target))
  args$weight<-values$value;args$id<-NULL;args$source<-NULL;args$target<-NULL;args$value<-NULL
  if(!is.null(values$layout))args$layout<-values$layout
 }
 if(family=='Transitions') {
  mode<-if(is.null(values$display))'single' else .vi_display_spec(values$display)$mode
  if(identical(mode,'single')) {
   if(!is.null(values$holding)||!is.null(values$populations))stop('Supplied holding/population views require a board display',call.=FALSE)
   engine<-.pe_transition_graph
   args<-args[intersect(names(args),names(formals(engine)))]
   if(!is.null(values$layout))args$layout<-values$layout
   args$design<-values$theme
  } else {
   if(!is.null(values$x)||!is.null(values$y)||!is.null(values$layout)||!is.null(values$relationship_id))stop('Graph coordinates/layout/relationship identity require display=single',call.=FALSE)
   # Existing board preparation owns these canonical mathematical roles.
   # Copy columns; do not aggregate, normalize or alter supplied observations.
   nodes<-.vi_raw_read(data);edges<-.vi_raw_read(values$transitions)
   copy_roles<-function(table,mapping) {
    .vi_columns(table,unname(mapping));out<-data.table::copy(table)
    for(k in names(mapping))if(!identical(k,mapping[[k]])) {
     if(k%in%names(out)&&!identical(out[[k]],out[[mapping[[k]]]]))stop('Conflicting canonical supplied role: ',k,call.=FALSE)
     data.table::set(out,j=k,value=out[[mapping[[k]]]])
    }
    out
   }
   nodes<-copy_roles(nodes,c(id=values$id,label=values$label))
   edges<-copy_roles(edges,c(from=values$source,to=values$target,value=if(is.null(values$value))'value' else values$value))
   args<-args[intersect(names(args),names(formals(engine)))];args$states<-nodes;args$transitions<-edges;args$display<-'grid'
  }
 }
 chart<-do.call(engine,args)
 if(family=='Transitions'&&is.list(values$display)&&(!identical(values$display$type,'grid')||length(values$display)>1L)) {
  spec<-.vi_display_spec(values$display);views<-lapply(chart$panels,function(p)p$chart)
  extra<-spec$extra;label<-extra$label;extra$label<-NULL
  if(is.null(extra$ids))extra$ids<-chart$layout_options$ids
  if(is.null(extra$columns))extra$columns<-chart$columns
  chart<-do.call(Display,c(list(charts=views,kind=if(spec$mode=='grid')'board' else spec$mode),extra))
  if(!is.null(label))chart$label<-label
 }
 if(family%in%c('Points3D','Path3D','Vectors3D','Chord'))chart<-.vi_public_finish(chart,design=values$theme,width=values$width,height=values$height)
 if(!is.null(values$keys))chart<-vi_selection(chart,keys=values$keys)
 remaining<-values[setdiff(names(values),c(roles,'data','cell_contrast'))]
 if(length(presentation))remaining[names(presentation)]<-presentation
 # Scene consumes layout as supplied display placement, not a custom-series property.
 if(family=='Scene')remaining$layout<-NULL
 if(inherits(chart,c('vi_board','vi_tabs','vi_sections'))) {
  return(.pe_update(chart,remaining))
 }
 patch<-.pe_patch(PlotOption(chart),remaining,.vi_cfg_header()$public_api$charts[[family]]$components)
 if(length(patch))chart<-.pe_retained_patch(chart,patch,constructing=TRUE)
 chart
}

World <- function(data,views,time,keys,scenario=NULL,columns=2L,interval=1000,loop=FALSE,autoplay=FALSE,show_controls=TRUE,index=1L,frame_order='time',playback_group=NULL,selection_group=NULL,linked_selection=TRUE,height=640,metadata=list(),caption=NULL,GuideParams=NULL) {
 if(!is.list(views))views<-list(views)
 do.call(vi_world,c(list(data=data),views,list(time=time,keys=keys,scenario=scenario,columns=columns,interval=interval,loop=loop,autoplay=autoplay,show_controls=show_controls,index=index,frame_order=frame_order,playback_group=playback_group,selection_group=selection_group,linked_selection=linked_selection,height=height,metadata=metadata,caption=caption,guide=.pe_guide_value(GuideParams))))
}
Play <- function(handle,interval=NULL,loop=NULL)vi_play(handle,interval=interval,loop=loop)
Pause <- function(handle)vi_pause(handle)
Step <- function(handle,delta=1L)vi_step(handle,delta)
Rewind <- function(handle)vi_rewind(handle)
Seek <- function(handle,frame=NULL,time=NULL,scenario=NULL)vi_seek(handle,index=frame,time=time,scenario=scenario)
Snapshot <- function(handle,columns=2L,linked_selection=TRUE)vi_snapshot(handle,columns=columns,linked_selection=linked_selection)

.pe_plain_theme_fields <- function(x) {
 if (identical(class(x),c("pe_configuration","list"))) {
  if (length(setdiff(names(attributes(x)),c("names","class","pe_constructor")))) return(FALSE)
  if (!is.character(attr(x,"pe_constructor",exact=TRUE))) return(FALSE)
 } else if (is.object(x) || length(setdiff(names(attributes(x)),"names"))) return(FALSE)
 if (is.list(x)) return(all(vapply(x,.pe_plain_theme_fields,logical(1))))
 is.null(x) || typeof(x) %in% c("logical","integer","double","character")
}

.pe_theme_patch <- function(values) {
 cache <- .vi_cfg_env$publication_cache
 key <- NULL
 if (!is.null(cache) && utils::object.size(values)<=65536 && .pe_plain_theme_fields(values)) {
  key <- serialize(values,NULL,version=3L)
  previous <- cache$theme_patch
  if (!is.null(previous) && identical(key,previous$key)) return(unserialize(previous$value))
 }
 components <- .pe_update_components()
 kinds<-names(.vi_cfg_header()$series_types)
 option<-list(series=lapply(kinds,function(k)list(type=k,id=k,name=k)),xAxis=list(type='value'),yAxis=list(type='value'))
 patch<-.pe_patch(option,values,components)
 for(entry in patch$series) {
  kind<-entry$id;if(is.null(kind))next
  entry$id<-NULL;entry$type<-NULL
  if(length(intersect(names(entry),c('data','encode','datasetIndex','datasetId','nodes','links','dimensions'))))stop('Theme cannot supply scientific roles or observations',call.=FALSE)
  patch[kind]<-list(entry)
 }
 patch$series<-NULL
 if (!is.null(key)) cache$theme_patch <- list(key=key,value=serialize(patch,NULL,version=3L))
 patch
}

.pe_theme <- function(values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 name<-values$name;extends<-values$extends;values$name<-NULL;values$extends<-NULL
 semantic_names<-c("colors","fill","background","foreground","grid_color","grid_type")
 semantic<-values[intersect(names(values),semantic_names)]
 values[semantic_names]<-NULL
 token_names<-intersect(names(semantic),c("background","foreground","grid_color","grid_type"))
 fill_settings<-if(is.null(semantic$fill))list() else list(fill=semantic$fill)
 if(!length(values)){
  tokens<-if(length(token_names)).vi_theme_tokens(semantic[token_names]) else list()
  return(.vi_theme_value(name,extends=extends,colors=semantic$colors,settings=fill_settings,native=tokens))
 }
 patch <- .pe_theme_patch(values)
 if(length(token_names))patch<-.vi_object_merge(patch,.vi_theme_tokens(semantic[token_names]))
 parent<-if(!is.null(extends))extends else if(name%in%names(vi_designs()$entries))name else 'nocturne'
 .vi_theme_value(name,extends=parent,colors=semantic$colors,settings=fill_settings,native=patch)
}

DataOnlyOption <- function(data,kind="interval",label=NULL,estimate=NULL,lower=NULL,upper=NULL,x=NULL,y=NULL,reference=NULL,title=NULL)data_only_option(data,kind=kind,label=label,estimate=estimate,lower=lower,upper=upper,x=x,y=y,reference=reference,title=title)

# Expert native construction uses the same typed authority and existing admission/render lifecycle.
.pe_native_chart <- function(values) {
 values<-values[!vapply(values,identical,logical(1),.pe_missing)]
 supplied<-values$series
 if(inherits(supplied,'pe_configuration'))supplied<-list(supplied)
 if(!is.list(supplied)||!length(supplied)||!all(vapply(supplied,inherits,logical(1),'pe_configuration')))stop('NativeChart.series requires typed native series constructors',call.=FALSE)
 authority<-.pe_authority()
 ss<-lapply(supplied,function(config) {
  node<-authority$public_api$constructors[[attr(config,'pe_constructor')]]$node
  kinds<-if(identical(attr(config,'pe_constructor'),'series'))names(authority$series_types) else character()
  option<-.pe_native(config)
  if(is.null(option$type)&&length(kinds)==1L)option$type<-kinds[[1L]]
  if(is.null(option$type)||!option$type%in%kinds)stop('Use a typed constructor for an installed native series',call.=FALSE)
  option
 })
 option<-list(series=ss)
 if(!is.null(values$axis)) {
  if(!inherits(values$axis,'pe_configuration')||!identical(attr(values$axis,'pe_constructor'),'axis'))stop('NativeChart.AxisParams requires AxisParams(...)',call.=FALSE)
  for(key in names(values$axis)) {
   value<-values$axis[[key]]
   items<-if(inherits(value,'pe_configuration'))list(value) else value
   for(item in items) {
    if(!inherits(item,'pe_configuration'))next
    i<-if(is.null(item$index))1L else as.integer(item$index)+1L
    if(is.null(option[[key]]))option[[key]]<-list()
    while(length(option[[key]])<i)option[[key]][[length(option[[key]])+1L]]<-list(type='value')
   }
  }
 }
 for(key in c('xAxis','yAxis','angleAxis','radiusAxis','singleAxis','parallelAxis')) {
  config<-values[[key]]
  if(inherits(config,'pe_configuration')&&identical(attr(config,'pe_constructor'),key)) {
   i<-if(is.null(config$index))1L else as.integer(config$index)+1L
   if(is.null(option[[key]]))option[[key]]<-list()
   while(length(option[[key]])<i)option[[key]][[length(option[[key]])+1L]]<-list(type='value')
  }
 }
 configs<-values[setdiff(names(values),c('series','metadata','renderer','dataset'))]
 components<-list();for(rec in authority$public_api$charts)components<-modifyList(components,rec$components)
 if(!is.null(values$dataset))option$dataset<-.pe_native(values$dataset)
 option<-.vi_presentation_merge(option,.pe_patch(option,configs,components))
 if(!is.null(option$xAxis)&&!is.null(option$yAxis)&&is.null(option$grid))option$grid<-list(top=100,bottom=70,left=64,right=32,containLabel=TRUE)
 chart<-vi_chart(option,metadata=values$metadata)
 chart$display<-list(width=values$width,height=values$height,renderer=values$renderer)
 chart$presentation_native<-option
 vi_design_apply(chart,values$theme)
}

# Reuse the existing mapping contract; omit every supplied table and scientific series field.
.pe_theme_presentation <- function(before,after) {
 # Native scientific painters may carry generated ink inside each row. Compare
 # every observation/identity/coordinate after removing only native row styles;
 # keep the ordinary guard unchanged for all other update paths.
 style_keys<-lapply(c(itemStyle="itemStyle",lineStyle="lineStyle"),function(name) names(.vi_cfg_record("parameters",name)$properties))
 scientific_rows<-function(option) {
  ss<-.vi_config_components(option$series)
  for(i in seq_along(ss))if(is.list(ss[[i]]$data)&&!is.data.frame(ss[[i]]$data))
   ss[[i]]$data<-lapply(ss[[i]]$data,function(row) {
    if(is.list(row)&&!is.null(names(row)))for(key in intersect(names(row),names(style_keys))) {
     style<-row[[key]]
     if(is.list(style)&&!is.data.frame(style)&&(!length(style)||
        (!is.null(names(style))&&all(nzchar(names(style)))&&all(names(style)%in%style_keys[[key]]))))row[key]<-NULL
    }
    row
   })
  option$series<-ss;option
 }
 .vi_config_mapping_check(scientific_rows(before),scientific_rows(after))
 patch<-after;patch$dataset<-NULL
 old_series<-.vi_config_components(before$series)
 ss<-.vi_config_components(patch$series)
 for(i in seq_along(ss)) {
  rows<-ss[[i]]$data
  changed_rows<-!identical(old_series[[i]]$data,rows)
  ss[[i]][setdiff(.vi_structural_series_fields(),'type')]<-NULL
  # ECharts requires native row packets to recolor per-observation ink. This is
  # explicit derived presentation transport, never a replaced supplied table.
  if(changed_rows)ss[[i]]$data<-rows
 }
 patch$series<-ss
 for(key in .vi_cfg_chr(.vi_cfg_header()$axis_components))if(!is.null(patch[[key]])) {
  aa<-.vi_config_components(patch[[key]])
  for(i in seq_along(aa))aa[[i]]$data<-NULL
  patch[[key]]<-aa
 }
 patch
}
