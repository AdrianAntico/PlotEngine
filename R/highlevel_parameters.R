# Codex-owned user settings. No data transformations or native option merging.
.vi_parameter_error <- function(field, message, hint) {
  stop(structure(list(message=paste0(field,": ",message,". ",hint),call=NULL,
    field=field,hint=hint),class=c("vi_parameter_error","error","condition")))
}
.vi_parameter_text <- function(x,field,nullable=TRUE) {
  if(is.null(x)&&nullable)return(invisible(x))
  if(!is.character(x)||!is.null(dim(x))||!is.null(attr(x,"class"))||length(x)!=1L||is.na(x)||!nzchar(x))
    .vi_parameter_error(field,"requires one nonempty string","Use a quoted label or column name")
  invisible(x)
}
.vi_parameter_flag <- function(x,field,nullable=FALSE) {
  if(is.null(x)&&nullable)return(invisible(x))
  if(!is.logical(x)||!is.null(dim(x))||!is.null(attr(x,"class"))||length(x)!=1L||is.na(x))
    .vi_parameter_error(field,"requires TRUE or FALSE","Supply one logical value")
  invisible(x)
}
.vi_parameter_number <- function(x,field,lower=-Inf,upper=Inf,nullable=TRUE,integer=FALSE) {
  if(is.null(x)&&nullable)return(invisible(x))
  if(!is.numeric(x)||!is.null(dim(x))||!is.null(attr(x,"class"))||length(x)!=1L||!is.finite(x)||x<lower||x>upper||(integer&&x!=floor(x)))
    .vi_parameter_error(field,paste0("requires one finite ",if(integer)"integer " else "number ","between ",lower," and ",upper),"Correct this setting and recreate the chart")
  invisible(x)
}
.vi_parameter_choice <- function(x,choices,field,nullable=FALSE) {
  if(is.null(x)&&nullable)return(invisible(x))
  if(!is.character(x)||!is.null(dim(x))||!is.null(attr(x,"class"))||length(x)!=1L||is.na(x)||!x%in%choices)
    .vi_parameter_error(field,"has an unsupported value",paste("Choose",paste(choices,collapse=", ")))
  invisible(x)
}
.vi_parameter_fields <- function(x,allowed,field,complete=FALSE) {
  if(!is.list(x)||is.data.frame(x)||(length(x)&&(is.null(names(x))||anyNA(names(x))||any(!nzchar(names(x)))||anyDuplicated(names(x))))||
     any(!names(x)%in%allowed)||(complete&&!setequal(names(x),allowed)))
    .vi_parameter_error(field,"requires distinct known named settings",paste("Available:",paste(allowed,collapse=", ")))
  invisible(x)
}
.vi_parameter_component <- function(x,constructor,class,field) {
  if(!inherits(x,class)) .vi_parameter_error(field,paste0("requires ",class," settings"),paste0("Use ",class,"()"))
  .vi_parameter_fields(x,names(formals(constructor)),field,complete=TRUE)
  # Reconstruct every nested component. A class tag is not validation of saved fields.
  do.call(constructor,unclass(x))
}
#' Ordinary axis presentation settings
#' @param label Optional axis title; NULL retains its mapped column/unit label.
#' @param rotate Optional tick-label rotation, degrees from -90 to 90.
#' @param grid Optional logical grid-line visibility.
#' @param min,max Optional explicit display bounds. Values are not transformed.
#' @param name_gap Optional nonnegative axis-title spacing in pixels.
#' @return Reusable validated vi_axis settings, consumed by vi_config().
vi_axis <- function(label=NULL,rotate=NULL,grid=NULL,min=NULL,max=NULL,name_gap=NULL) {
  .vi_parameter_text(label,"axis label");.vi_parameter_number(rotate,"axis rotation",-90,90)
  .vi_parameter_flag(grid,"axis grid",TRUE)
  .vi_parameter_number(min,"axis minimum");.vi_parameter_number(max,"axis maximum")
  if(!is.null(min)&&!is.null(max)&&min>=max) .vi_parameter_error("axis bounds","minimum must be smaller than maximum","Change min or max; supplied data remain unchanged")
  .vi_parameter_number(name_gap,"axis title spacing",0)
  structure(list(label=label,rotate=rotate,grid=grid,min=min,max=max,name_gap=name_gap),class="vi_axis")
}
#' Ordinary legend presentation settings
#' @param position auto, top, bottom, left, right or none. auto hides redundant
#'   one-series legends. Native options remain available for deeper configuration.
#' @return Reusable vi_legend settings.
vi_legend <- function(position="auto") {
  if(identical(position,FALSE))position<-"none"
  .vi_parameter_choice(position,c("auto","top","bottom","left","right","none"),"legend position")
  structure(list(position=position),class="vi_legend")
}
#' Ordinary tooltip presentation settings
#' @param show One logical value.
#' @param digits Optional integer 0..12, used only for numeric display.
#' @param trigger auto, axis or item.
#' @return Reusable vi_tooltip settings; values and payload precision are unchanged.
vi_tooltip <- function(show=TRUE,digits=NULL,trigger="auto") {
  .vi_parameter_flag(show,"tooltip show");.vi_parameter_number(digits,"tooltip digits",0,12,integer=TRUE)
  .vi_parameter_choice(trigger,c("auto","axis","item"),"tooltip trigger")
  structure(list(show=show,digits=digits,trigger=trigger),class="vi_tooltip")
}
#' Ordinary series label settings
#' @param show Optional logical; NULL inherits the chart-family default.
#' @param position Optional native ECharts label position string.
#' @param color Optional explicit display color.
#' @param size Optional numeric font size, 8..72.
#' @return Reusable vi_labels settings.
vi_labels <- function(show=NULL,position=NULL,color=NULL,size=NULL) {
  .vi_parameter_flag(show,"labels show",TRUE);.vi_parameter_text(position,"label position")
  .vi_parameter_text(color,"label color");.vi_parameter_number(size,"label size",8,72)
  structure(list(show=show,position=position,color=color,size=size),class="vi_labels")
}
#' Ordinary per-series presentation settings
#' @param color Optional explicit series color.
#' @param width Optional line width, 0..100.
#' @param dash Optional solid, dashed or dotted line pattern.
#' @param symbol Optional native ECharts symbol string.
#' @param symbol_size Optional display size, 0..1000.
#' @param opacity Optional value from 0 to 1.
#' @param labels Optional vi_labels() override for this series.
#' @return Reusable vi_series_style settings, named by rendered series in vi_config().
vi_series_style <- function(color=NULL,width=NULL,dash=NULL,symbol=NULL,
                            symbol_size=NULL,opacity=NULL,labels=NULL) {
  .vi_parameter_text(color,"series color");.vi_parameter_number(width,"series width",0,100)
  .vi_parameter_choice(dash,c("solid","dashed","dotted"),"series dash",TRUE)
  .vi_parameter_text(symbol,"series symbol");.vi_parameter_number(symbol_size,"symbol size",0,1000)
  .vi_parameter_number(opacity,"series opacity",0,1)
  if(!is.null(labels))labels<-.vi_parameter_component(labels,vi_labels,"vi_labels","series labels")
  structure(list(color=color,width=width,dash=dash,symbol=symbol,symbol_size=symbol_size,
    opacity=opacity,labels=labels),class="vi_series_style")
}
.vi_config_theme_validate <- function(theme) {
  if(is.null(theme))return(NULL)
  if(is.character(theme)) {
    .vi_parameter_choice(theme,c("report","midnight","paper","presentation"),"theme")
    return(theme)
  }
  tryCatch({
    if(inherits(theme,"vi_theme_spec")) .vi_theme_check(theme) else if(inherits(theme,"vi_config_theme"))
      theme<-.vi_parameter_component(theme,vi_config_theme,"vi_config_theme","theme") else
      .vi_parameter_error("theme","requires a preset or reusable theme","Use vi_theme(), vi_config_theme(), a preset string, or NULL for renderer defaults")
    # Role patches are checked as axis and series fields. This does not walk
    # the ECharts schema. vi_resolve_config() remains available on demand.
    normalized <- .vi_cfg_as_theme(theme)
    if (length(normalized$option)) .vi_basis_refuse(vi_config_diagnose(normalized$option, allow_unknown = TRUE))
    if (length(normalized$axis)) .vi_basis_refuse(vi_config_diagnose(list(xAxis = list(normalized$axis)), allow_unknown = TRUE))
    if (length(normalized$series)) .vi_basis_refuse(vi_config_diagnose(list(series = list(normalized$series)), allow_unknown = TRUE))
    theme
  },error=function(e) {
    if(inherits(e,"vi_parameter_error"))stop(e)
    .vi_parameter_error("theme",conditionMessage(e),"Correct the reusable theme and recreate the configuration")
  })
}

# Session authorization. It is not a field of a saved vi_config or specification.
.vi_trust_state <- new.env(parent = emptyenv())
.vi_trust_state$script <- FALSE

.vi_trust_active <- function() {
  if (exists("bound", envir = .vi_trust_state, inherits = FALSE)) return(.vi_trust_state$bound)
  if ("shiny" %in% loadedNamespaces()) {
    domain <- getExportedValue("shiny", "getDefaultReactiveDomain")()
    if (!is.null(domain)) return(domain)
  }
  NULL
}
.vi_trust_enabled <- function() {
  session <- .vi_trust_active()
  if (!is.null(session)) {
    return(is.environment(session$userData) && isTRUE(session$userData$plotengine_trust))
  }
  isTRUE(.vi_trust_state$script)
}
.vi_trust_set <- function(value, session) {
  .vi_parameter_flag(value, "trust")
  if (missing(session)) session <- .vi_trust_active()
  if (!is.null(session)) {
    if (!is.environment(session)) .vi_parameter_error("session", "requires a session environment", "Pass the application session or omit it")
    if (!is.environment(session$userData)) session$userData <- new.env(parent = emptyenv())
    session$userData$plotengine_trust <- isTRUE(value)
    return(invisible(value))
  }
  .vi_trust_state$script <- isTRUE(value)
  invisible(value)
}
.vi_with_session <- function(session, expr) {
  if (!is.environment(session)) stop("`session` must be an environment.", call. = FALSE)
  had <- exists("bound", envir = .vi_trust_state, inherits = FALSE)
  old <- if (had) .vi_trust_state$bound else NULL
  .vi_trust_state$bound <- session
  on.exit({
    if (had) .vi_trust_state$bound <- old else if (exists("bound", envir = .vi_trust_state, inherits = FALSE)) rm("bound", envir = .vi_trust_state)
  }, add = TRUE)
  base::force(expr)
}

#' Reusable ordinary chart configuration
#'
#' All settings have discoverable named arguments. NULL component fields inherit
#' family/theme defaults. Configuration updates replace named top-level settings;
#' they do not mutate earlier objects. Native fields are an advanced escape hatch,
#' subject to the existing chart-family mapping and metadata protection.
#' `trust` authorizes executable JavaScript for the active session. Omit it to
#' leave that session unchanged. Saved configuration keeps the visual fields.
#' @param title TRUE for a generated descriptive title, FALSE or NULL to hide it,
#'   or one explicit string. Required source/currentness context remains visible.
#' @param theme A preset string (report, midnight, paper or presentation),
#'   reusable vi_theme()/vi_config_theme() object, or NULL for renderer defaults.
#' @param palette Optional nonempty character vector of display colors.
#' @param font_size Optional numeric font size, 8..72; NULL inherits the theme.
#' @param background,foreground Optional explicit colors.
#' @param x_axis,y_axis,secondary_axis vi_axis() settings.
#' @param legend vi_legend() settings.
#' @param tooltip vi_tooltip() settings.
#' @param labels vi_labels() settings.
#' @param zoom NULL adapts. TRUE or "x" requests horizontal navigation, "y" vertical,
#'   "both" or c("x","y") both, FALSE or "none" removes it.
#' @param series Named list of vi_series_style() settings. Unknown rendered series
#'   names refuse when applied to a chart rather than silently losing styling.
#' @param native,native_series Advanced named native root/series presentation fields.
#' @param trust Optional TRUE or FALSE. TRUE permits executable JavaScript callbacks
#'   and custom executable renderers in this session, including imported
#'   specifications. FALSE refuses them. Use TRUE only when the developer trusts
#'   the code source. A JSON field named trust does not authorize execution.
#' @param session Optional application session. Trust is stored on that session
#'   and stays there. Inside Shiny, an omitted session uses the active request.
#'   A script with no session uses one script value. One session does not change another.
#' @return A vi_config object. Saved nested fields are revalidated when consumed.
#'   Trust is a session authorization and is not one of the saved fields.
vi_config <- function(title=TRUE,theme="report",palette=NULL,font_size=NULL,
                      background=NULL,foreground=NULL,x_axis=vi_axis(),y_axis=vi_axis(),
                      secondary_axis=vi_axis(),legend=vi_legend(),tooltip=vi_tooltip(),
                      labels=vi_labels(),zoom=NULL,series=list(),native=list(),native_series=list(),
                      trust,session=NULL) {
  if(is.logical(title)) .vi_parameter_flag(title,"title") else .vi_parameter_text(title,"title")
  theme<-.vi_config_theme_validate(theme)
  if(!is.null(palette)&&(!is.character(palette)||!is.null(dim(palette))||!is.null(names(palette))||!is.null(attr(palette,"class"))||!length(palette)||anyNA(palette)||any(!nzchar(palette))))
    .vi_parameter_error("palette","requires explicit display colors","Use c('#1763b1','#d87913')")
  .vi_parameter_number(font_size,"font_size",8,72)
  .vi_parameter_text(background,"background");.vi_parameter_text(foreground,"foreground")
  x_axis<-.vi_parameter_component(x_axis,vi_axis,"vi_axis","x_axis")
  y_axis<-.vi_parameter_component(y_axis,vi_axis,"vi_axis","y_axis")
  secondary_axis<-.vi_parameter_component(secondary_axis,vi_axis,"vi_axis","secondary_axis")
  legend<-.vi_parameter_component(legend,vi_legend,"vi_legend","legend")
  tooltip<-.vi_parameter_component(tooltip,vi_tooltip,"vi_tooltip","tooltip")
  labels<-.vi_parameter_component(labels,vi_labels,"vi_labels","labels")
  .vi_zoom_setting(zoom)
  .vi_parameter_fields(series,names(series),"series")
  series<-lapply(series,function(s).vi_parameter_component(s,vi_series_style,"vi_series_style","series style"))
  .vi_parameter_fields(native,names(native),"native")
  .vi_parameter_fields(native_series,names(native_series),"native_series")
  if (!missing(trust)) {
    if (!missing(session)) .vi_trust_set(trust, session) else .vi_trust_set(trust)
  }
  structure(list(title=title,theme=theme,palette=palette,font_size=font_size,
    background=background,foreground=foreground,x_axis=x_axis,y_axis=y_axis,
    secondary_axis=secondary_axis,legend=legend,tooltip=tooltip,labels=labels,
    zoom=zoom,series=series,native=native,native_series=native_series),class="vi_config")
}
.vi_config_validate <- function(config) {
  if (!inherits(config, "vi_config")) .vi_parameter_error("config", "requires vi_config settings", "Use vi_config()")
  .vi_parameter_fields(config, setdiff(names(formals(vi_config)), c("trust", "session")), "config", complete = TRUE)
  # Reconstruct visual fields only. Omitted trust leaves the session unchanged.
  do.call(vi_config, unclass(config))
}
#' Derive configuration without modifying the original
#' @param config A vi_config() object.
#' @param ... Distinct named top-level replacements. Nested settings are complete
#'   typed components, for example x_axis=vi_axis(label='Week',grid=FALSE).
#' @return A freshly validated vi_config object; explicit NULL remains explicit.
vi_config_update <- function(config,...) {
  config<-.vi_config_validate(config);changes<-list(...)
  .vi_parameter_fields(changes,names(formals(vi_config)),"configuration update")
  if ("trust" %in% names(changes)) {
    if ("session" %in% names(changes)) .vi_trust_set(changes$trust, changes$session) else .vi_trust_set(changes$trust)
  } else if ("session" %in% names(changes)) {
    .vi_parameter_error("session", "requires trust when a session is supplied", "Pass trust = TRUE or trust = FALSE")
  }
  changes$trust<-NULL;changes$session<-NULL
  for(n in names(changes))config[n]<-changes[n]
  .vi_config_validate(config)
}
# Match rendered target names before application. Helpers and uncertainty-band
# support series do not become implicit style targets.
.vi_config_targets <- function(config,targets,validated=FALSE) {
  if (!validated) config<-.vi_config_validate(config)
  unknown<-setdiff(names(config$series),targets)
  if(length(unknown)) .vi_parameter_error("series style",paste("unknown target",paste(unknown,collapse=", ")),
    paste("Available rendered targets:",if(length(targets))paste(targets,collapse=", ") else "none"))
  config
}


# Compare protected high-level mappings around the owner option resolver. This
# checks admission only: it does not merge, resolve defaults or transform values.
.vi_config_components <- function(x) {
  if(is.null(x))return(list())
  if(is.list(x)&&length(x)&&!is.null(names(x))&&all(nzchar(names(x))))return(list(x))
  if(is.list(x)&&!is.data.frame(x))return(x)
  .vi_parameter_error("native options","invalid component container",
    "Keep the admitted chart structure or construct an explicit NativeChart with typed configuration")
}
.vi_config_projection <- function(option) {
  take<-function(x,keys){out<-lapply(keys,function(k)x[[k]]);names(out)<-keys;out}
  series_fields<-unique(c(.vi_structural_series_fields(),"renderItem","layout","min","max","sort"))
  axis_fields<-c("type","id","data","gridIndex","gridId","polarIndex","polarId")
  out<-list(dataset=option$dataset,
    series=lapply(.vi_config_components(option$series),take,keys=series_fields))
  for(n in c("xAxis","yAxis","angleAxis","radiusAxis","singleAxis","parallelAxis"))
    out[[n]]<-lapply(.vi_config_components(option[[n]]),take,keys=axis_fields)
  out$visualMap<-lapply(.vi_config_components(option$visualMap),take,
    keys=c("type","dimension","seriesIndex","min","max","pieces","categories"))
  out
}
.pe_explicit_axis_type <- function(patch) {
 if(!is.list(patch))return(FALSE)
 nodes<-list(patch)
 media<-patch$media
 if(is.list(media))for(item in media)if(is.list(item)&&is.list(item$option))nodes<-c(nodes,list(item$option))
 for(node in nodes)for(key in c("xAxis","yAxis")) {
  axes<-node[[key]]
  if(!is.list(axes))next
  items<-if(!is.null(names(axes)))list(axes) else axes
  if(any(vapply(items,function(ax)is.list(ax)&&!is.null(ax$type),logical(1))))return(TRUE)
 }
 FALSE
}
.vi_config_mapping_check <- function(before,after,visual_domains=FALSE,visual_mapping=FALSE,replace_merge=character(),allow_scale=FALSE) {
  a<-.vi_config_projection(before);b<-.vi_config_projection(after)
  # Conditional color/size on already supplied Cartesian dimensions is native
  # presentation. The public compiler validates dimension metadata separately;
  # dataset, encode, identity and geometry remain protected below.
  cartesian<-function(o) {
    ss<-.vi_config_components(o$series)
    length(ss)>0L&&all(vapply(ss,function(s)s$type%in%c('line','bar','scatter','effectScatter')&&is.null(s$renderItem),logical(1)))
  }
  if(visual_mapping&&cartesian(before)&&cartesian(after)){a$visualMap<-NULL;b$visualMap<-NULL}
  # A numeric Cartesian scale is presentation. Switching value/log changes
  # neither the supplied observations nor their admitted native axis binding.
  # Custom analytical painters retain their fixed scale contract.
  ordinary<-all(vapply(.vi_config_components(before$series),function(s)!identical(s$type,"custom")&&is.null(s$renderItem),logical(1)))
  if(ordinary)for(key in c("xAxis","yAxis"))if(length(a[[key]])==length(b[[key]]))for(i in seq_along(a[[key]])) {
    left<-a[[key]][[i]];right<-b[[key]][[i]]
    if(is.null(left$data)&&is.null(right$data)&&left$type%in%c("value","log")&&right$type%in%c("value","log"))b[[key]][[i]]$type<-left$type
    # An explicit XAxisParams/YAxisParams type chooses category or time.
    # Supplied axis data and every other protected field stay compared.
    if(isTRUE(allow_scale)&&identical(left$data,right$data)&&left$type%in%c("time","category")&&right$type%in%c("time","category"))b[[key]][[i]]$type<-left$type
  }
  if(visual_domains)for(n in c("a","b")){p<-get(n);p$visualMap<-lapply(p$visualMap,function(m){m$min<-NULL;m$max<-NULL;m});assign(n,p)}
  # An explicit replaceMerge of one axis role is authored retirement or
  # replacement, not a silent geometry edit. Dataset and series stay protected.
  axis_roles<-c("xAxis","yAxis","angleAxis","radiusAxis","singleAxis","parallelAxis","xAxis3D","yAxis3D","zAxis3D")
  for(key in intersect(replace_merge,axis_roles)){a[[key]]<-NULL;b[[key]]<-NULL}
  # A typed axis call may add a slot or replace an engine id. Supplied axis
  # data, scale binding, and the original slot order remain protected.
  for(key in axis_roles) {
    left<-a[[key]];right<-b[[key]]
    if(length(right)<length(left))next
    protected<-c("type","data","gridIndex","gridId","polarIndex","polarId")
    aligned<-TRUE
    for(i in seq_along(left))for(field in protected)if(!identical(left[[i]][[field]],right[[i]][[field]]))aligned<-FALSE
    if(length(right)>length(left)&&any(vapply(right[seq.int(length(left)+1L,length(right))],function(axis)!is.null(axis$data),logical(1))))aligned<-FALSE
    if(!aligned)next
    if(!length(left)){a[[key]]<-NULL;b[[key]]<-NULL;next}
    normalized<-right[seq_along(left)]
    for(i in seq_along(normalized))normalized[[i]]["id"]<-list(left[[i]]$id)
    b[[key]]<-normalized
  }
  if(!identical(a,b))
    .vi_parameter_error("native options","cannot replace admitted data, roles, axes or analytical geometry",
      "Use explicit constructor/composition/domain arguments or Update(replacement=...)")
  # Required source/currentness and analytical qualifications may have a local
  # subtitle prepended, but cannot be silently replaced by ordinary styling.
  for(original_title in .vi_config_components(before$title)) {
  required<-original_title[["subtext"]]
  if(!is.null(required)&&nzchar(required)) {
    titles<-.vi_config_components(after$title)
    # Required analytical context is not an optional decorative subtitle. Native
    # root options remain available, but cannot move its title off the canvas or
    # make its text transparent. These checks cover ordinary ECharts options;
    # arbitrary JavaScript/CSS is outside this high-level presentation guarantee.
    visible<-function(t) {
      style<-t$subtextStyle
      transparent<-function(color) {
        if(!is.character(color)||length(color)!=1L)return(FALSE)
        color<-tolower(gsub("[[:space:]]","",color))
        identical(color,"transparent")||grepl("^#[0-9a-f]{3}0$|^#[0-9a-f]{6}00$",color)||
          grepl("^(rgba|hsla)\\(.*,(0|0?[.]0+|0%)\\)$",color)
      }
      if(identical(t$show,FALSE)||transparent(style$color)||
         (!is.null(style$opacity)&&style$opacity<=0)||
         (!is.null(style$fontSize)&&style$fontSize<8)||
         (!is.null(style$lineHeight)&&style$lineHeight<=0))return(FALSE)
      # Pixel positioning cannot be proved visible at arbitrary widget sizes.
      # Keep the required-context title's admitted layout. Add an independent
      # native title component for freely positioned decorative text instead.
      for(key in c("top","bottom","left","right")) {
        position<-t[[key]]
        if(!is.null(position)&&!identical(position,original_title[[key]])&&
           !(is.numeric(position)&&position>=0&&position<=24)&&
           !(is.character(position)&&position%in%c("left","top","center","auto")))return(FALSE)
      }
      TRUE
    }
    retained<-vapply(titles,function(t)is.character(t[["subtext"]])&&length(t[["subtext"]])==1L&&
      !is.na(t[["subtext"]])&&grepl(required,t[["subtext"]],fixed=TRUE)&&visible(t),logical(1))
    if(!any(retained)) .vi_parameter_error("source context","cannot hide the retained source/currentness or analytical qualification",
      "Customize the title or prepend a subtitle while retaining its required context")
  }
  }
  invisible(after)
}
