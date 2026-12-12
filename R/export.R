# Portable rendering delegates to the existing widget and composition lifecycle.
#' Export a chart or coordinated display with local assets and an integrity inventory
#' @param x Retained chart, VI widget, board, tabs or sections.
#' @param path New export directory; missing parents are created and existing paths are never overwritten.
#' @param title Browser document title.
#' @return Invisible receipt with index and SHA-256 manifest paths.
#' @details Supplied data and callbacks are embedded in HTML. Export only material
#'   the recipient may receive. No R source, RDS, answer keys or live server state
#'   is copied. Saved evolution widgets start at their authored frame. Export is
#'   not authentication or a sandbox; use the consumer's access controls.
vi_export <- function(x,path,title="PlotEngine display") {
 .vi_parameter_text(path,"path",FALSE);.vi_parameter_text(title,"title",FALSE)
 if(!requireNamespace("digest",quietly=TRUE))stop("VI_EXPORT: install the suggested digest package for SHA-256 receipts",call.=FALSE)
 if(file.exists(path)||dir.exists(path))stop("VI_EXPORT: choose a new output directory",call.=FALSE)
 content<-if(inherits(x,"vi_chart_layout"))vi_layout_widget(x) else if(inherits(x,"vi_board"))vi_board_html(x) else if(inherits(x,"vi_tabs"))vi_tabs_html(x) else if(inherits(x,"vi_sections"))vi_sections_html(x) else if(inherits(x,"htmlwidget")&&inherits(x,"plotengine"))x else if(inherits(x,c("vi_visualization","vi_chart")))vi_widget(x) else stop("VI_EXPORT: requires a VI chart, widget or composition",call.=FALSE)
 parent<-dirname(path);if(!dir.exists(parent)&&!dir.create(parent,recursive=TRUE,showWarnings=FALSE))stop("VI_EXPORT: cannot create output parent: ",parent,call.=FALSE)
 # Stage beside destination; failure never leaves a half-written final bundle.
 staging<-tempfile("vi-export-",tmpdir=parent);dir.create(staging)
 on.exit(if(dir.exists(staging)&&identical(normalizePath(dirname(staging)),normalizePath(parent))&&startsWith(basename(staging),"vi-export-"))unlink(staging,recursive=TRUE),add=TRUE)
 index<-file.path(staging,"index.html")
 if(inherits(content,"htmlwidget"))htmlwidgets::saveWidget(content,index,selfcontained=FALSE,libdir="assets",title=title) else htmltools::save_html(htmltools::tagList(htmltools::tags$head(htmltools::tags$title(title)),content),index,libdir="assets")
 notices<-file.path(staging,"notices");dir.create(notices)
 license<-system.file("LICENSE",package="PlotEngine")
 if(!nzchar(license))stop("VI_EXPORT: installed package license unavailable",call.=FALSE)
 if(!file.copy(license,file.path(notices,"PlotEngine-LICENSE")))stop("VI_EXPORT: license copy failed",call.=FALSE)
 # htmlwidgets' JavaScript is copied as a runtime dependency; retain its
 # upstream copyright metadata and the exact installed R MIT license text.
 hw_license<-system.file("LICENSE",package="htmlwidgets")
 mit_license<-file.path(R.home("share"),"licenses","MIT")
 if(!nzchar(hw_license)||!file.exists(mit_license))stop("VI_EXPORT: htmlwidgets copyright/license text unavailable",call.=FALSE)
 if(!file.copy(hw_license,file.path(notices,"htmlwidgets-LICENSE"))||!file.copy(mit_license,file.path(notices,"MIT-license-text")))stop("VI_EXPORT: htmlwidgets license copy failed",call.=FALSE)
 writeLines(c("PlotEngine package license: Apache-2.0.", "Bundled Apache ECharts LICENSE and NOTICE remain with local assets.","Other local dependencies retain their own notices in assets. This export grants no additional rights.","Supplied data and JavaScript callbacks are embedded. Host access controls belong to the consumer.","HTML is an authored snapshot, not a capture of subsequent live browser state.","Do not change third-party terms or claim exclusive rights over published open-source code."),file.path(staging,"README.txt"),useBytes=TRUE)
 if(!file.copy(system.file("COPYRIGHTS",package="PlotEngine"),file.path(notices,"THIRD_PARTY_NOTICES"))) stop("VI_EXPORT: third-party notices copy failed",call.=FALSE)
 files<-sort(list.files(staging,recursive=TRUE,all.files=TRUE,no..=TRUE));files<-files[!dir.exists(file.path(staging,files))]
 records<-lapply(files,function(f)list(path=gsub("\\","/",f,fixed=TRUE),sha256=digest::digest(file=file.path(staging,f),algo="sha256",serialize=FALSE),bytes=unname(file.info(file.path(staging,f))$size)))
 receipt<-list(contract="plotengine.export",version="1.0.0",package_version=as.character(utils::packageVersion("PlotEngine")),echarts_version="6.1.0",index="index.html",state="authored snapshot",checksum="SHA-256 integrity inventory, not a signature",files=records)
 jsonlite::write_json(receipt,file.path(staging,"manifest.json"),auto_unbox=TRUE,pretty=TRUE)
 if(file.exists(path)||!file.rename(staging,path))stop("VI_EXPORT: could not publish to the new directory",call.=FALSE)
 invisible(list(index=normalizePath(file.path(path,"index.html"),winslash="/"),manifest=normalizePath(file.path(path,"manifest.json"),winslash="/"),receipt=receipt))
}
