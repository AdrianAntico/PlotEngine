# Write one owner record without re-encoding its numeric values.
ExportApplication <- function(chart, path, template, overwrite = FALSE) {
  slot <- "<!--plotengine-->"
  if (!is.character(template) || length(template) != 1L || is.na(template) ||
      sum(gregexpr(slot, template, fixed=TRUE)[[1L]] > 0) != 1L)
    stop("Place exactly one <!--plotengine--> in your HTML body.", call.=FALSE)
  if (!is.logical(overwrite) || length(overwrite)!=1L || is.na(overwrite))
    stop("Set overwrite to TRUE or FALSE.", call.=FALSE)
  if (file.exists(path) && !overwrite) stop("File exists. Choose a new path or set overwrite=TRUE.", call.=FALSE)
  record <- Mount(chart)
  if (!grepl('data-pe-reader="TableEngine" data-pe-link=', record$markup, fixed=TRUE))
    stop("Supply a connected Display with a TableEngine table and link_by.", call.=FALSE)
  assets <- Assets()
  read <- function(p) paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
  scripts <- vapply(assets$scripts, function(n)
    paste0("<script>", gsub("</script", "<\\/script", read(assets$sources[[n]]), fixed=TRUE), "</script>"), "")
  owners <- c("TableEngine","DiagramEngine","TextEngine")
  owners <- c("PlotEngine",owners[vapply(owners,function(name)
    grepl(paste0('data-pe-reader="',name,'"'), record$markup, fixed=TRUE),logical(1))])
  notices <- unlist(lapply(owners, function(name) {
    files <- list.files(system.file(package=name), "^(LICENSE|NOTICE|COPYRIGHTS|THIRD_PARTY_NOTICES)([.]txt)?$", full.names=TRUE)
    if (name=="DiagramEngine") files <- c(files,system.file("assets/THIRD-PARTY-NOTICES.txt",package=name,mustWork=TRUE))
    if (!length(files)) stop("Missing license metadata for ", name)
    vapply(files,function(f) paste0('<template data-pe-license="',name,'">',
      htmltools::htmlEscape(read(f)), '</template>'), "")
  }))
  payload <- paste0('<div data-pe-application data-vi-resize="off"></div>', paste(scripts,collapse=""),
    '<script type="application/json">', gsub("<","\\u003c",record$json,fixed=TRUE),
    '</script><script>{const data=document.currentScript.previousElementSibling;',
    'window.plotApplication=PlotEngine.application.mount(document.querySelector("[data-pe-application]"),',
    'JSON.parse(data.textContent));data.remove();}</script>',paste(notices,collapse=""))
  dir.create(dirname(path),recursive=TRUE,showWarnings=FALSE)
  writeLines(enc2utf8(sub(slot,payload,template,fixed=TRUE)),path,useBytes=TRUE)
  invisible(path)
}
