# Registers knit_print for placement objects when knitr loads.
# Does not replace htmlwidgets:::toJSON.
.onLoad <- function(libname, pkgname) {
  register_knit <- function(...) {
    registerS3method(
      "knit_print",
      "vi_board",
      knit_print.vi_board,
      envir = asNamespace("knitr")
    )
    registerS3method(
      "knit_print",
      "vi_tabs",
      knit_print.vi_tabs,
      envir = asNamespace("knitr")
    )
    registerS3method(
      "knit_print",
      "vi_sections",
      knit_print.vi_sections,
      envir = asNamespace("knitr")
    )
  }
  if (isNamespaceLoaded("knitr")) {
    register_knit()
  }
  setHook(packageEvent("knitr", "onLoad"), register_knit, action = "append")
  invisible()
}
