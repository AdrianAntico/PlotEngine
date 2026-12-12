# Build-time helper; jsonlite is not a new package runtime dependency.
args <- commandArgs(FALSE)
file <- sub("^--file=", "", args[grepl("^--file=", args)])
root <- normalizePath(file.path(dirname(file), "..", ".."), mustWork = TRUE)
version <- commandArgs(TRUE)
if (!length(version)) version <- "0.3.0"
if (length(version)!=1L || !version%in%c("0.1.0","0.1.1","0.2.0","0.3.0")) stop("Choose one maintained catalog version.")
json <- file.path(root,"inst/catalog",paste0("visualization-capabilities-",version,".json"))
if (any(readBin(json, "raw", n = file.info(json)$size) == as.raw(13)))
  stop("Catalog JSON must use LF line endings before cache generation; package builds normalize source text.")
catalog <- jsonlite::fromJSON(json, simplifyVector = FALSE)
stopifnot(identical(catalog$catalog_version,version), identical(catalog$schema_version,"1.0.0"))
catalog$generated_cache <- list(source_file = basename(json), source_md5 = unname(tools::md5sum(json)),
 rule = "Derived reader cache; JSON remains source artifact.")
saveRDS(catalog, sub("json$", "rds", json), version = 3L)
cat("Catalog JSON/cache synchronized.\n")
