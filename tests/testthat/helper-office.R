pe_test_file_uri <- function(path) {
  normalized <- normalizePath(path, winslash = "/", mustWork = TRUE)
  prefix <- if (startsWith(normalized, "/")) "file://" else "file:///"
  paste0(prefix, utils::URLencode(normalized))
}

pe_test_office <- function() {
  if (.Platform$OS.type == "windows") Sys.which("soffice.com") else Sys.which("soffice")
}
