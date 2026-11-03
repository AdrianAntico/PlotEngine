# Keep only already-admitted callbacks across a second in-process wire boundary.
# Widget publication removes private R authorization attributes. This sparse
# inventory contains no observations and never authorizes a changed script.
.vi_message_callbacks <- function(x) {
 out<-list()
 visit<-function(value,path=list()) {
  if(inherits(value,"JS_EVAL")) {
   if(isTRUE(attr(value,"vi_library"))||isTRUE(attr(value,"vi_authorized")))out[[length(out)+1L]]<<-list(path=path,handler=value)
  } else if(is.list(value)&&!is.data.frame(value)&&!inherits(value,"POSIXlt"))for(i in seq_along(value)) {
   key<-if(length(names(value))&&!is.na(names(value)[i])&&nzchar(names(value)[i]))names(value)[i] else i
   visit(value[[i]],c(path,list(key)))
  }
 }
 visit(x);out
}
.vi_message_widget <- function(widget,chart) {
 callbacks<-attr(widget,"vi_message_callbacks")
 if(is.null(callbacks)&&inherits(chart,"vi_chart"))callbacks<-.vi_message_callbacks(list(option=chart$option,controls=vi_controls_for_widget(chart$controls)))
 restore<-function(value,path,handler) {
  if(!length(path)) {
   if(inherits(value,"JS_EVAL")&&identical(as.character(value),as.character(handler))) {
    for(n in c("vi_library","vi_authorized"))attr(value,n)<-attr(handler,n)
   }
   return(value)
  }
  key<-path[[1L]]
  if(!is.list(value)||(is.character(key)&&!key%in%names(value))||(is.numeric(key)&&key>length(value)))return(value)
  value[[key]]<-restore(value[[key]],path[-1L],handler);value
 }
 value<-widget$x
 for(callback in callbacks)value<-restore(value,callback$path,callback$handler)
 value
}
.vi_chart_message <- function(chart,reset,preserve,transport,widget=NULL,option=NULL) {
  if(inherits(chart,"vi_visualization")) {
    metadata<-chart$prepared$metadata;known<-TRUE
    if(is.null(widget))return(list(widget=.vi_chart_message_payload(chart,option,transport),metadata=metadata,metadata_known=known,reset=reset,preserve=preserve))
    w<-widget
  } else {
    w<-if(!is.null(widget))widget else if(inherits(chart,"htmlwidget"))chart else vi_render(chart)
    if(!inherits(w,"visualizationintelligence"))stop("VI_UPDATE: requires a VI chart/widget",call.=FALSE)
    metadata<-chart$metadata;known<-!is.null(metadata)
  }
  list(widget=.vi_message_widget(w,chart),metadata=metadata,metadata_known=known,reset=reset,preserve=preserve)
}
# Public consumer transport; renderer/data-owner mechanisms stay unchanged.
# Reuse guarded Cartesian presentation. Unchanged character category labels
# are presentation state; numerical observations never enter this key. The full chart
# message, current metadata, column serializer and ACK lifecycle remain unchanged.
# This key contains schema/presentation facts and required category labels only.
.vi_update_presentation_key <- function(chart) {
  if(!inherits(chart,"vi_visualization"))return(NULL)
  s<-chart$specification;d<-chart$prepared$data
  if(!identical(s$kind,"cartesian")||!is.null(s$group)||!is.null(s$diagnostic)||!is.null(s$distribution)||!is.null(s$required_shape))return(NULL)
  if(length(s$composition$intervals)||any(vapply(s$composition[setdiff(names(s$composition),c("series","intervals"))],length,integer(1))>0L))return(NULL)
  if(!is.null(s$aesthetics$color_by)||!is.null(s$aesthetics$size_by))return(NULL)
  columns<-unique(c(s$x,s$y));if(!length(columns)||!all(columns%in%names(d)))return(NULL)
  numeric_columns<-columns
  category<-identical(s$x_type,"category")
  if(category) {
    x<-d[[s$x]]
    if(!is.character(x)||!is.null(attr(x,"class"))||!is.null(dim(x)))return(NULL)
    numeric_columns<-s$y
  } else if(!identical(s$x_type,"value"))return(NULL)
  if(!all(vapply(numeric_columns,function(n)is.numeric(d[[n]])&&is.null(attr(d[[n]],"class"))&&is.null(dim(d[[n]])),logical(1))))return(NULL)
  # Existing range-aware display policy still runs on each new supplied table.
  # A scale/precision/unit change recompiles; no observations enter the key.
  reading<-.vi_chart_reading(chart);if(!category)reading$categories<-NULL
  list(specification=s,metadata=chart$prepared$metadata,reading=reading,rows=nrow(d),names=names(d),
       columns=lapply(columns,function(n)list(type=typeof(d[[n]]),attributes=attributes(d[[n]]))))
}
.vi_update_presentation <- function(proxy,chart) {
  key<-.vi_update_presentation_key(chart)
  if(is.null(key)){proxy$presentation<-NULL;return(NULL)}
  cached<-proxy$presentation
  # Automatic theme intensity is derived from the current supplied values.
  # Its domain is absent from the schema/presentation key; never reuse that
  # old domain. Keep ordinary data-independent cache hits and column transport.
  if(!is.null(cached)&&identical(cached$key,key)&&is.null(chart$specification$theme_value))return(cached$option)
  option<-vi_plot_option(chart);series<-.vi_config_components(option$series)
  if(!is.null(option$dataset)||!length(series)||!all(vapply(series,function(s)is.null(s$data)&&!is.null(s$encode),logical(1)))) {
    proxy$presentation<-NULL;return(option)
  }
  proxy$presentation<-list(key=key,option=option);option
}
.vi_proxy_check <- function(proxy) {
  if(!inherits(proxy,"vi_proxy")||!is.environment(proxy)||!is.function(proxy$session$sendCustomMessage))
    stop("VI_PROXY: use vi_proxy() with a live Shiny session",call.=FALSE)
  invisible(proxy)
}
#' Target an existing live chart in a Shiny consumer
#' @param output_id Output id, local to the supplied Shiny session/module.
#' @param session Shiny session; NULL uses the current reactive domain.
#' @param frames Optional supplied frames matching an evolution widget, or a raw table with named roles, for lazy R-template synchronization.
#' @param time,keys,scenario,frame_registry,metadata Raw-table frame roles and metadata passed to the existing vi_prepare_frames helper. Omit for existing containers.
#' @param chart Optional retained chart template, authored mapped player, or a deterministic frame builder when frames is supplied.
#' @return A proxy environment. Sending a command queues work; vi_state() reports actual browser acknowledgement.
#' @export
vi_proxy <- function(output_id,session=NULL,chart=NULL,frames=NULL,time=NULL,keys=NULL,scenario=NULL,frame_registry=NULL,metadata=list()) {
  frames<-.vi_evolution_frames(frames,time,keys,scenario,frame_registry,metadata,names(match.call()))
  .vi_parameter_text(output_id,"output_id",FALSE)
  if(is.null(session)) {
    if(!requireNamespace("shiny",quietly=TRUE))stop("VI_PROXY: supply a Shiny session",call.=FALSE)
    session<-shiny::getDefaultReactiveDomain()
  }
  if(is.null(session)||!is.function(session$sendCustomMessage))stop("VI_PROXY: a Shiny session is required",call.=FALSE)
  player<-NULL
  if(inherits(chart,"visualizationintelligence")) {
    player<-chart;retained<-attr(player,"vi_evolution_recipe")
    if(is.null(retained$chart)||length(.vi_evolution_hook(player))!=1L)
      stop("VI_PROXY: a supplied-frame widget requires its retained mapped recipe",call.=FALSE)
    chart<-retained$chart
  }
  recipe<-chart
  if(is.function(chart)){if(is.null(frames))stop("VI_PROXY: frame builders require supplied frames",call.=FALSE);chart<-.vi_frame_chart(chart,frames,1L)}
  if(!is.null(chart)&&!inherits(chart,c("vi_visualization","vi_chart")))stop("VI_PROXY: chart must be a retained VI chart",call.=FALSE)
  out<-new.env(parent=emptyenv());out$id<-if(is.function(session$ns))session$ns(output_id) else output_id
  out$session<-session;out$chart<-chart;out$sequence<-0L;out$input_id<-paste0(output_id,"_vi_state")
  out$ack<-NULL;out$ack_sequence<-0L
  out$applied_chart<-chart;out$applied_chart_id<-NULL;out$applied_sequence<-0L;out$pending_chart<-chart;out$pending_sequence<-0L
  out$token<-paste0(output_id,"-",basename(tempfile("vi-proxy-")))
  if(!is.null(frames)){.vi_frame_source(frames);if(is.null(chart))stop("VI_PROXY: frames require a chart template",call.=FALSE);out$frame_source<-frames;out$frame_template<-recipe;out$frame_keys<-.vi_frame_keys(frames)}
  if(!is.null(player)) {
    out$frame_widget<-player
    hook<-.vi_evolution_hook(player);spec<-.vi_wire_read(player$jsHooks$render[[hook]]$data$wire)$spec
    out$frame_collection<-spec$id
    if(is.null(out$frame_keys))out$frame_keys<-unlist(spec$keys,use.names=FALSE)
    out$frame_uniform_shape<-isTRUE(attr(player$jsHooks$render[[hook]],"vi_uniform_shape"))
    out$frame_settings<-attr(player,"vi_evolution_recipe")$settings[c("labels","interval","loop","autoplay","show_controls","playback_group","transport","navigation","frame_order")]
  }
  class(out)<-"vi_proxy"
  if(requireNamespace("shiny",quietly=TRUE)&&inherits(session,c("ShinySession","session_proxy")))
    shiny::observeEvent(session$input[[out$input_id]],{
      value<-session$input[[out$input_id]]
      if(!is.null(value)).vi_accept_ack(out,.vi_parse_ack(value))
    },ignoreInit=FALSE,domain=session,priority=1000)
  out
}
.vi_record_template <- function(proxy) {
  proxy$pending_sequence<-proxy$sequence;proxy$pending_chart<-proxy$chart
  invisible(proxy)
}
.vi_parse_ack <- function(value) {
  invalid<-list(status="invalid_ack",stage="not_applied",error="VI_STATE: invalid browser acknowledgement")
  if(!is.character(value)||length(value)!=1L||is.na(value)||!startsWith(trimws(value),"{"))return(invalid)
  tryCatch(jsonlite::fromJSON(value,simplifyVector=FALSE),error=function(e)invalid)
}
.vi_accept_ack <- function(proxy,ack) {
  prior<-proxy$ack
  if(!is.null(prior)&&identical(ack$chart_id,prior$chart_id)&&is.numeric(ack$revision)&&length(ack$revision)==1L&&is.numeric(prior$revision)&&length(prior$revision)==1L&&ack$revision<prior$revision)return(invisible(proxy))
  request<-ack$request
  if(is.null(request)||!identical(request$token,proxy$token)) {
    .vi_playback_receipt(proxy,ack);proxy$ack<-ack
    if(isTRUE(ack$status%in%c("disposed","unmounted"))) {
      proxy$applied_chart<-NULL;proxy$applied_chart_id<-NULL
      return(invisible(proxy)) # Retain the authored recipe for a supported retry.
    }
    if(!is.null(proxy$applied_chart_id)&&!is.null(ack$chart_id)&&!identical(proxy$applied_chart_id,ack$chart_id)) {
      proxy$applied_chart<-NULL;proxy$applied_chart_id<-NULL
      if(proxy$pending_sequence<=proxy$applied_sequence)proxy$chart<-NULL
    }
    if(identical(ack$metadata_status,"uncertain")||identical(ack$metadata_status,"unknown")) {
      proxy$applied_chart<-NULL
      if(proxy$pending_sequence<=proxy$applied_sequence)proxy$chart<-NULL
    }
    return(invisible(proxy))
  }
  sequence<-request$sequence
  if(!is.numeric(sequence)||length(sequence)!=1L||is.na(sequence)||!is.finite(sequence)||sequence<1||sequence!=floor(sequence)||sequence>proxy$sequence)return(invisible(proxy))
  if(sequence<max(proxy$applied_sequence,proxy$ack_sequence)) {
    # A newer refusal can precede an older queued request that subsequently
    # applies. A higher browser revision is real state, not a stale R template.
    if(identical(ack$status,"applied")&&!is.null(prior)&&identical(ack$chart_id,prior$chart_id)&&is.numeric(ack$revision)&&is.numeric(prior$revision)&&length(ack$revision)==1L&&length(prior$revision)==1L&&ack$revision>prior$revision) {
      proxy$ack<-ack;proxy$applied_chart<-NULL;proxy$applied_sequence<-max(sequence,proxy$applied_sequence)
      if(proxy$pending_sequence<=proxy$ack_sequence)proxy$chart<-NULL
    }
    return(invisible(proxy))
  }
  # Queue feedback is not a model acknowledgement. Advancing ack_sequence here
  # would discard an older model that applies while a newer request waits.
  if(identical(ack$status,"queued")) {
    if(sequence>max(proxy$applied_sequence,proxy$ack_sequence))proxy$ack<-ack
    return(invisible(proxy))
  }
  .vi_playback_receipt(proxy,ack);proxy$ack<-ack;proxy$ack_sequence<-sequence
  if(identical(ack$status,"applied")) {
    if(sequence==proxy$pending_sequence) {
      proxy$applied_chart<-proxy$pending_chart;proxy$applied_chart_id<-ack$chart_id;proxy$applied_sequence<-sequence
    } else if(sequence>proxy$applied_sequence) {
      # Bound retained memory to latest queued and applied templates. If an
      # intermediate request applied while newer requests were queued, its R
      # template is deliberately unknown rather than reconstructed from data.
      proxy$applied_chart<-NULL;proxy$applied_sequence<-sequence
    }
  } else if(identical(ack$status,"failed")) {
    proxy$applied_chart<-NULL;proxy$applied_sequence<-max(sequence,proxy$applied_sequence)
    if(sequence>=proxy$pending_sequence)proxy$chart<-NULL
  } else if(identical(ack$status,"refused")&&sequence>=proxy$pending_sequence)proxy$chart<-proxy$applied_chart
  invisible(proxy)
}
.vi_live_wire <- local({
  # Derived JSON fragments only: never receipts, scientific state or admission.
  # Bound both keys and retained size; reuse requires exact published R values.
  cache <- new.env(parent=emptyenv())
  keys <- character(); bytes <- 0
  blocked <- c("data", "dataset", "source", "metadata", "spec", "frames", "tables", "registerSeries")
  plain <- function(v) is.list(v) && !is.object(v) &&
    !length(attributes(v)[setdiff(names(attributes(v)), "names")])
  literal <- function(v) {
    if(plain(v))return(all(vapply(v,literal,logical(1))))
    is.null(v)||(!is.object(v)&&is.atomic(v)&&is.null(attributes(v)))
  }
  presentation <- function(v) {
    if (!plain(v)) return(!is.list(v) && !is.function(v))
    n <- names(v)
    if (length(n) && any(n %in% c(blocked, "series"))) return(FALSE)
    all(vapply(v, presentation, logical(1)))
  }
  fragments <- function(v, path="x", depth=0L) {
    if (!plain(v) || depth >= 12L) return(v)
    eligible <- grepl("^x/widget/(option/|controls/)", path) &&
      !grepl("/series(/[0-9]+)?$", path)
    hit <- cache[[path]]
    if (eligible && !is.null(hit) && identical(hit$value, v))
      return(structure(hit$json, class="json"))
    if (eligible && (identical(path,"x/widget/controls/registerTheme") || presentation(v))) {
      # The wrapper preserves ordinary FIELD scalar/array semantics. The same
      # htmlwidgets/jsonlite serializer supplies every byte, including escaping.
      wrapper <- list(v=v); attr(wrapper,"TOJSON_ARGS") <- vi_json_args()
      text <- as.character(htmlwidgets:::toJSON(list(x=wrapper)))
      fragment <- substr(text, 11L, nchar(text)-2L) # {"x":{"v": ... }}
      size <- nchar(fragment,type="bytes") + as.numeric(object.size(v))
      if (size <= 131072) {
        if (!is.null(hit)) { bytes <<- bytes-hit$size; rm(list=path,envir=cache); keys <<- setdiff(keys,path) }
        while(length(keys) && (length(keys)>=64L || bytes+size>524288)) {
          old <- keys[[1L]]; bytes <<- bytes-cache[[old]]$size
          rm(list=old,envir=cache); keys <<- keys[-1L]
        }
        pure_theme<-identical(path,"x/widget/controls/registerTheme") && literal(v)
        # The exact-value guard needs an owned snapshot even if the caller uses
        # by-reference attribute mutation. Objects/environments never qualify.
        cache[[path]] <- list(value=if(pure_theme)data.table::copy(v) else v,json=fragment,size=size,
          literal_theme=pure_theme)
        keys <<- c(keys,path); bytes <<- bytes+size
      }
      return(structure(fragment,class="json"))
    }
    out <- v
    for (i in seq_along(v)) {
      name <- if(length(names(v))) names(v)[[i]] else as.character(i)
      if (name %in% blocked) next
      out[i] <- list(fragments(v[[i]],paste0(path,"/",name),depth+1L))
    }
    out
  }
  function(x) {
    # Callbacks and changed values always pass ordinary admission. Published
    # fragments cannot confer authorization on a later changed caller script.
    publish <- function(value) {
      if(inherits(value,"JS_EVAL"))return(.vi_publish_javascript(.vi_authorize_handler(value)))
      if(is.list(value)&&!is.data.frame(value)&&!inherits(value,"POSIXlt")) {
        out<-lapply(value,publish);mostattributes(out)<-attributes(value);return(out)
      }
      vi_reject_nonfinite(value);value
    }
    # An exact previously published, script-free registration is already a
    # validated JSON literal. Reuse its existing bounded fragment, not admission
    # for callbacks or observations. Changed values/classes/attributes miss.
    theme <- cache[["x/widget/controls/registerTheme"]]
    if(is.list(x$widget)&&is.list(x$widget$controls)&&!is.null(theme)&&
       isTRUE(theme$literal_theme)&&identical(x$widget$controls$registerTheme,theme$value))
      x$widget$controls$registerTheme <- structure(theme$json,class="json")
    x <- publish(x)
    evals <- htmlwidgets::JSEvals(x)
    x <- fragments(x)
    attr(x,"TOJSON_ARGS") <- vi_json_args()
    as.character(htmlwidgets:::toJSON(list(x=x,evals=evals)))
  }
})
.vi_send <- function(proxy,op,...) {
  .vi_proxy_check(proxy)
  request<-proxy$sequence+1L
  wire<-.vi_live_wire(c(list(contract="visualizationintelligence.update",version="1.0.0",id=proxy$id,
    token=proxy$token,request=request,op=op),list(...)))
  proxy$session$sendCustomMessage("vi-live-1.0",wire)
  proxy$sequence<-request
  if(op%in%c("patch","append","events"))proxy$frame_widget<-NULL
  .vi_record_template(proxy)
}
#' Read the latest actual browser acknowledgement
#' @param proxy A vi_proxy.
#' @return NULL before browser acknowledgement, otherwise revision/status/metadata readback. In Shiny this input is reactive. An R send alone is not a successful live update.
#' @export
vi_state <- function(proxy) {
  .vi_proxy_check(proxy);value<-proxy$session$input[[proxy$input_id]]
  if(is.null(value))return(NULL)
  ack<-.vi_parse_ack(value)
  .vi_accept_ack(proxy,ack);proxy$ack
}
#' Request current browser option and metadata readback
#' @param proxy A vi_proxy.
#' @return Proxy invisibly. Observe vi_state(); functions in readback are text descriptors, never executable replacements.
#' @export
vi_readback <- function(proxy) .vi_send(proxy,"readback")

#' Attach metadata/readback support to a native widget
#' @param widget A VI htmlwidget (native vi_render result).
#' @param metadata Optional upstream metadata; NULL records unknown metadata.
#' @return Widget with an onRender registration hook; no duplicate dataset is retained.
#' @export
vi_live <- function(widget,metadata=NULL) {
  if(!inherits(widget,"htmlwidget")||!inherits(widget,"visualizationintelligence"))stop("VI_LIVE: requires a VI widget",call.=FALSE)
  hook<-"function(el,x,data){VisualizationIntelligence.attach(el,x.controls,data);}"
  # Replace our own registration, preserving all caller hooks. Every native,
  # retained, composed and Shiny widget has exactly one live attachment.
  if(length(widget$jsHooks$render))widget$jsHooks$render<-Filter(function(h)!identical(h$code,hook),widget$jsHooks$render)
  htmlwidgets::onRender(widget,hook,data=metadata)
}
.vi_update_chart <- function(proxy,chart,reset,preserve,transport,option=NULL) {
  .vi_proxy_check(proxy)
  .vi_parameter_flag(reset,"reset");.vi_parameter_flag(preserve,"preserve")
  message<-.vi_chart_message(chart,reset,preserve,transport,option=option)
  do.call(.vi_send,c(list(proxy=proxy,op="chart"),message))
  proxy$frame_widget<-NULL # A new chart cannot silently authenticate an old preloaded recipe.
  # This is the queued R template, not a claim of browser application.
  proxy$chart<-if(inherits(chart,c("vi_visualization","vi_chart")))chart else NULL
  .vi_record_template(proxy)
}
#' Update an existing chart through the public Shiny bridge
#'
#' Complete charts reset the ECharts model in place, avoiding stale series,
#' callbacks or layers. Compatible percentage zoom and surviving legend names
#' are restored unless reset=TRUE or preserve=FALSE. Initialization-only engine
#' changes refuse explicitly. Upstream owns values/statistical correctness.
#' @param proxy A vi_proxy.
#' @param chart Optional complete retained chart, native chart or VI widget.
#' @param data Optional replacement raw table or supplied prepared/frame envelope.
#' @param metadata Optional full upstream metadata replacement. Raw replacement data defaults to unspecified metadata, not stale prior scientific claims.
#' @param reset TRUE clears interactive state while retaining the instance.
#' @param preserve Preserve compatible zoom and legend state by default.
#' @param transport auto, columns or legacy callback-compatible rows.
#' @param title,theme,palette,labels,legend,zoom Common display overrides.
#' @param x_label,y_label,secondary_label Axis titles.
#' @param tooltip_digits Optional display precision; scientific values stay unchanged.
#' @param tooltip_formatter Optional explicit JavaScript tooltip function.
#' @param x_rotate Optional x tick-label rotation.
#' @param x_min,x_max,y_min,y_max Explicit display bounds.
#' @param font_size,background,foreground Base typography and display colors.
#' @param color_by,size_by,label_by,tooltip_fields Supplied column mappings; explicit NULL removes a mapping.
#' @param color_limits,size_limits,size_range,color_scale Native display scale settings.
#' @param description Caller-authored accessible chart description; NULL restores native generation.
#' @param native Advanced native option override, including JavaScript callbacks.
#' @return Proxy invisibly after enqueue. vi_state() reports actual browser success/failure.
#' @export
#' @param padding Display margins in pixels: one value or top, right, bottom, left.
#' @param font_family Display font family.
#' @param on_click,on_hover JavaScript event handlers; explicit NULL removes the named handler.
#' @param x_formatter,y_formatter,z_formatter Axis label template or JavaScript; NULL clears it.
#' @param z_label,z_min,z_max 3D vertical axis display title and bounds.
#' @param label_overlap Hide overlapping native labels where supported.
#' @param label_width Maximum mark label width in pixels; supplied labels stay intact.
vi_update <- function(proxy,chart=NULL,data=NULL,metadata=NULL,reset=FALSE,preserve=TRUE,
 transport="auto",title=NULL,theme=NULL,palette=NULL,labels=NULL,legend=NULL,zoom=NULL,
 x_label=NULL,y_label=NULL,secondary_label=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,
 x_rotate=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,font_size=NULL,background=NULL,foreground=NULL,
 color_by=NULL,size_by=NULL,label_by=NULL,tooltip_fields=NULL,color_limits=NULL,
 size_limits=NULL,size_range=NULL,color_scale=NULL,native=NULL,description=NULL,padding=NULL,font_family=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,z_formatter=NULL,z_label=NULL,z_min=NULL,z_max=NULL,label_overlap=NULL,label_width=NULL,symbol_size=NULL,show_symbol=NULL,line_width=NULL,series=NULL,line_type=NULL) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy);provided<-names(match.call())
  completed<-FALSE
  on.exit(if(!completed)proxy$presentation<-NULL,add=TRUE)
  if(!any(c("chart","data","metadata")%in%provided)&&!is.null(proxy$frame_source)) {
    fields<-intersect(provided,setdiff(names(formals(vi_customize)),"chart"))
    if(length(fields))return(.vi_proxy_restyle(proxy,mget(fields,envir=environment(),inherits=FALSE)))
  }
  if(is.null(chart))chart<-proxy$chart
  if(is.null(chart))stop("VI_UPDATE: supply chart or a proxy chart template",call.=FALSE)
  if(!is.null(data)&&inherits(chart,"vi_process_scene")) {
    old<-chart$controls
    chart<-.vi_process_scene_build(data,1L,chart$scene)
    chart$controls<-old;chart$scene$initialization_controls<-old
    if("metadata"%in%provided){.vi_hl_named(metadata,"metadata");chart$metadata<-data.table::copy(metadata)}
  } else if(!is.null(data)) {
    if(!inherits(chart,"vi_visualization"))stop("VI_UPDATE: direct data requires a retained chart template",call.=FALSE)
    chart$prepared<-.vi_chart_snapshot(data,if(is.null(metadata))list() else metadata)
    chart<-.vi_design_refresh(chart)
  } else if("metadata"%in%provided&&inherits(chart,"vi_process_scene")) {
    .vi_hl_named(metadata,"metadata");chart$metadata<-data.table::copy(metadata)
  } else if("metadata"%in%provided) {
    if(!inherits(chart,"vi_visualization"))stop("VI_UPDATE: metadata replacement requires a retained chart",call.=FALSE)
    chart$prepared$metadata<-data.table::copy(if(is.null(metadata))list() else metadata)
    .vi_chart_structure(chart$prepared)
  }
  fields<-intersect(provided,setdiff(names(formals(vi_customize)),"chart"))
  if(length(fields))chart<-do.call(vi_customize,c(list(chart=chart),mget(fields,envir=environment(),inherits=FALSE)))
  option<-if("data"%in%provided&&is.null(data)==FALSE&&!length(fields)) .vi_update_presentation(proxy,chart) else {proxy$presentation<-NULL;NULL}
  result<-.vi_update_chart(proxy,chart,reset,preserve,transport,option=option)
  completed<-TRUE
  invisible(result)
}
#' Apply an advanced native option patch to a live chart
#' @param proxy A vi_proxy.
#' @param option Native ECharts option patch. Full native callbacks remain available.
#' @param replace_merge Native component names to replace (for example series).
#' @param metadata Optional replacement scientific metadata. Data-changing patches without it invalidate metadata readback.
#' @return Proxy invisibly; observe vi_state().
#' @export
vi_patch <- function(proxy,option,replace_merge=NULL,metadata=NULL) {
  .vi_hl_named(option,"option");vi_as_option(option)
  if(!is.null(replace_merge)&&(!is.character(replace_merge)||anyNA(replace_merge)))stop("VI_PATCH: replace_merge requires component names",call.=FALSE)
  .vi_send(proxy,"patch",option=option,settings=list(replaceMerge=as.list(replace_merge)),metadata=metadata,metadata_known=!is.null(metadata))
}
#' Replace the chart's registered event handlers
#' @param proxy A vi_proxy.
#' @param on One vi_on() or list of handlers; list() removes VI renderer handlers. External handlers are preserved.
#' @param selection Optional coherent supplied-identity selection handler; emitted after selection/restoration.
#' @param click,mouseover,mouseout,zoom,legend Convenient JavaScript handlers for ordinary events; no nested list is required. Each call replaces the VI event set.
#' @return Proxy invisibly; vi_state() reports the applied handler count.
#' @export
vi_events <- function(proxy,on=list(),click=NULL,mouseover=NULL,mouseout=NULL,zoom=NULL,legend=NULL,selection=NULL) {
  controls<-vi_controls(on=on)
  named<-list(click=click,mouseover=mouseover,mouseout=mouseout,datazoom=zoom,legendselectchanged=legend,viselectionchanged=selection)
  for(n in names(named))if(!is.null(named[[n]]))controls$on<-c(controls$on,list(vi_on(n,named[[n]])))
  .vi_send(proxy,"events",on=controls$on)
  if(!is.null(proxy$chart)) {
    if(inherits(proxy$chart,"vi_chart")) {
      old<-vi_as_controls(proxy$chart$controls);old$on<-controls$on;proxy$chart$controls<-old
    } else {
      old<-vi_as_controls(proxy$chart$specification$controls);old$on<-controls$on
      proxy$chart$specification$controls<-old
    }
  }
  .vi_record_template(proxy)
}
#' Dispatch a native ECharts action on the existing chart
#' @param proxy A vi_proxy.
#' @param type Native action name, such as dataZoom or legendToggleSelect.
#' @param ... Named native action parameters.
#' @return Proxy invisibly; observe vi_state().
#' @export
vi_action <- function(proxy,type,...) {
  .vi_parameter_text(type,"type",FALSE);args<-list(...);.vi_hl_named(args,"action parameters")
  if("type"%in%names(args))stop("VI_ACTION: type must be supplied once",call.=FALSE)
  .vi_send(proxy,"action",action=c(list(type=type),args))
}
#' Append supported inline scatter/lines data without reinitialization
#' @param proxy A vi_proxy.
#' @param data Native point arrays or a numeric matrix. Dataset-backed series refuse; use vi_update(data=...) instead.
#' @param series Zero-based native series index.
#' @param metadata Optional replacement metadata; omitted metadata becomes unknown after data append.
#' @return Proxy invisibly; actual append acknowledgement is available through vi_state().
#' @export
vi_append <- function(proxy,data,series=0L,metadata=NULL) {
  .vi_parameter_number(series,"series",0,integer=TRUE)
  if(is.matrix(data))data<-lapply(seq_len(nrow(data)),function(i)vi_array(data[i,]))
  if(!is.list(data))stop("VI_APPEND: use native point arrays or a matrix",call.=FALSE)
  .vi_send(proxy,"append",params=list(seriesIndex=as.integer(series),data=unname(data)),metadata=metadata,metadata_known=!is.null(metadata))
}
# Keep the original native axis domain when a survivor remains on a right axis.
.vi_live_recompose <- function(template,layers,intervals=template$specification$composition$intervals) {
  s<-template$specification;layers<-.vi_create_components(layers)
  out<-template;out$prepared<-.vi_chart_snapshot(template$prepared)
  out$specification$composition<-list(series=unname(layers),intervals=unname(intervals))
  out$specification$y<-vapply(layers,`[[`,"","y")
  out$specification$type<-vapply(layers,function(p)if(p$type=="area")"line" else p$type,"")
  out$specification$y_axis<-vapply(layers,`[[`,0L,"axis")
  out$specification$retained_axis_count<-max(c(s$retained_axis_count-1L,s$y_axis,out$specification$y_axis))+1L
  notes<-lapply(s$notes,function(p){if(is.null(p$series)&&length(s$y)==1L)p$series<-s$y;p})
  out$specification$notes<-Filter(function(p)p$series%in%out$specification$y,notes)
  .vi_design_refresh(out)
}
#' Add a supplied variable as a live series
#' @param proxy A vi_proxy with a retained Cartesian chart template.
#' @param y Variable already present in the supplied table.
#' @param type bar, line, area or scatter.
#' @param axis left/right for ordinary value axes, or a native zero-based index.
#' @param name Optional display/series name.
#' @param stack Optional stack name.
#' @param options Native series styling.
#' @return Proxy invisibly; series identity is stable by name.
#' @export
vi_add_series <- function(proxy,y,type="line",axis=0L,name=NULL,stack=NULL,options=list()) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy);c<-proxy$chart
  if(is.null(c$specification$composition$series))stop("VI_ADD_SERIES: requires a retained layered Cartesian template",call.=FALSE)
  layers<-c(c$specification$composition$series,list(vi_series(y,type,axis,name,stack,options)))
  chart<-.vi_live_recompose(c,layers)
  vi_update(proxy,chart)
}
#' Remove named live series, including all series
#' @param proxy A vi_proxy with a retained Cartesian template.
#' @param series Character display names (defaults are mapped variable names).
#' @return Proxy invisibly. Removing all clears the queued R template; supply a complete chart to resume.
#' @export
vi_remove_series <- function(proxy,series) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy);c<-proxy$chart;layers<-c$specification$composition$series
  if(is.null(layers)||!is.character(series)||!length(series)||anyNA(series))stop("VI_REMOVE_SERIES: select existing series names",call.=FALSE)
  names<-vapply(layers,`[[`,"","name")
  if(length(setdiff(series,names)))stop("VI_REMOVE_SERIES: unknown series name",call.=FALSE)
  keep<-!names%in%series
  if(!any(keep)) {
    w<-vi_widget(c);w$x$option$series<-list();w$x$option$dataset<-NULL
    .vi_send(proxy,"chart",widget=w$x,metadata=c$prepared$metadata,metadata_known=TRUE,reset=FALSE,preserve=TRUE)
    proxy$chart<-NULL;return(.vi_record_template(proxy))
  }
  chart<-.vi_live_recompose(c,layers[keep],Filter(function(i)i$y%in%vapply(layers[keep],`[[`,"","y"),c$specification$composition$intervals))
  vi_update(proxy,chart)
}
#' Display a supplied frame in the existing chart
#' @param proxy A vi_proxy with a retained chart template.
#' @param frames Supplied node or relationship frame container. Process scenes
#'   retain their position mappings, native overrides and registered callbacks.
#' @param index One-based supplied frame selection.
#' @return Proxy invisibly. No prediction or interpolation occurs.
#' @export
vi_update_frame <- function(proxy,frames,index) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy)
  vi_update(proxy,chart=.vi_proxy_frame_chart(proxy,frames,index))
}

#' Update coordinated outputs in one preflighted browser batch
#'
#' All R charts and browser targets are checked before mutation. Model changes
#' run in one event-loop turn and acknowledgements carry a common batch id.
#' An engine failure after mutation is explicitly partial, not rollback atomicity.
#' @param proxies Nonempty list of vi_proxy values on the same Shiny session.
#' @param charts Optional complete chart list, one per proxy.
#' @param frames Optional shared supplied frames, or one frame container per proxy.
#' @param index One-based frame selection, recycled or one per proxy.
#' @param preserve Preserve compatible state and supplied selections.
#' @param reset Explicitly clear interactive state.
#' @param transport auto, columns or rows.
#' @return Proxies invisibly; each vi_state includes the common batch status.
#' @export
vi_update_many <- function(proxies,charts=NULL,frames=NULL,index=1L,preserve=TRUE,reset=FALSE,transport="auto") {
  if(!is.list(proxies)||!length(proxies))stop("VI_UPDATE_MANY: nonempty proxy list required",call.=FALSE)
  lapply(proxies,.vi_proxy_check);lapply(proxies,.vi_frame_proxy_sync);.vi_parameter_flag(preserve,"preserve");.vi_parameter_flag(reset,"reset")
  ids<-vapply(proxies,`[[`,"","id")
  if(anyDuplicated(ids)||any(!vapply(proxies,function(p)identical(p$session,proxies[[1]]$session),logical(1))))stop("VI_UPDATE_MANY: unique outputs on one session required",call.=FALSE)
  if(!is.null(charts)&&!is.null(frames))stop("VI_UPDATE_MANY: choose charts or frames",call.=FALSE)
  if(!is.null(frames)) {
    containers<-if(inherits(frames,c("vi_relationship_frames","vi_supplied_frames")))rep(list(frames),length(proxies)) else frames
    if(length(containers)!=length(proxies)||!length(index)||!length(index)%in%c(1L,length(proxies)))stop("VI_UPDATE_MANY: one frame container/index per output required",call.=FALSE)
    index<-rep(index,length.out=length(proxies))
    charts<-lapply(seq_along(proxies),function(i){p<-proxies[[i]]
      .vi_proxy_frame_chart(p,containers[[i]],index[i])
    })
  }
  if(is.null(charts))charts<-lapply(proxies,`[[`,"chart")
  if(!is.list(charts)||length(charts)!=length(proxies)||any(vapply(charts,is.null,logical(1))))stop("VI_UPDATE_MANY: one chart per output required",call.=FALSE)
  batch<-basename(tempfile("vi-batch-"))
  messages<-lapply(seq_along(proxies),function(i)c(list(id=proxies[[i]]$id,token=proxies[[i]]$token,request=proxies[[i]]$sequence+1L,op="chart"),.vi_chart_message(charts[[i]],reset,preserve,transport)))
  # Serialization and chart construction complete before any send or template change.
  wire<-.vi_live_wire(list(contract="visualizationintelligence.update",version="1.0.0",id=ids[1],op="batch",batch_id=batch,updates=messages))
  proxies[[1]]$session$sendCustomMessage("vi-live-1.0",wire)
  for(i in seq_along(proxies)){p<-proxies[[i]];p$sequence<-p$sequence+1L;p$chart<-charts[[i]];.vi_record_template(p)}
  invisible(proxies)
}

#' Check whether the latest requested model or collection has browser acknowledgement
#' @param proxy A vi_proxy. In Shiny this reads the reactive vi_state() receipt.
#' @return FALSE while queued/refused/failed, TRUE after actual model/binding acknowledgement.
#' @details This does not claim animation completion or analytical correctness.
#' @export
vi_ready <- function(proxy) {
 .vi_proxy_check(proxy);s<-vi_state(proxy)
 if(is.null(s)||!isTRUE(s$status%in%c("mounted","applied"))||is.null(s$chart_id)||isTRUE(s$recovery_required))return(FALSE)
 if(!is.null(proxy$frame_pending_sequence))return(FALSE)
 if(proxy$sequence==0L)return(TRUE)
 if(!is.null(proxy$frame_binding_sequence)&&identical(proxy$pending_sequence,proxy$frame_binding_sequence))
  return(!is.null(s$playback$id)&&identical(s$playback$id,proxy$frame_collection))
 if(is.null(proxy$applied_chart_id)||!identical(s$chart_id,proxy$applied_chart_id))return(FALSE)
 proxy$applied_sequence>=proxy$pending_sequence
}
