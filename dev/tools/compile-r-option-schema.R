# Run with Rscript from the repository root after regenerating the JSON or basis CSVs.
path <- "inst/schema/echarts-option-6.1.0.json"
schema <- jsonlite::fromJSON(path, simplifyVector = FALSE)
.pe_compiled_schema_md5 <- unname(tools::md5sum(path))
# Keep each declaration independently readable. Ordinary constructors typically
# touch two or three out of more than a thousand native declaration nodes.
pack <- function(table) lapply(table, function(row) memCompress(serialize(row, NULL, version = 2), "gzip"))
.pe_schema_records <- list(nodes = pack(schema$nodes),
                           parameters = pack(schema$public_api$constructors),
                           constructors = pack(schema$public_api$interface$constructors),
                           operations = pack(schema$public_api$interface$operations))
# Theme construction asks the same property question across all series kinds.
# Store a compact property index and pack each distinct nested shape once.
shape_ids <- new.env(hash=TRUE, parent=emptyenv())
shapes <- list()
.pe_series_properties <- lapply(schema$series_types, function(node) {
  vapply(schema$nodes[[node]]$keys, function(property) {
    value <- property$accepted_shapes
    if (!length(value)) return(0L)
    key <- digest::digest(value,algo="sha256")
    index <- shape_ids[[key]]
    if (!is.null(index)) {
      stopifnot(identical(shapes[[index]],value))
      return(index)
    }
    index <- length(shapes)+1L
    shapes[[index]] <<- value
    shape_ids[[key]] <- index
    index
  }, integer(1))
})
.pe_series_shapes <- pack(shapes)
.pe_schema_header <- schema
.pe_schema_header$nodes <- list()
.pe_schema_header$public_api$constructors <- list()
.pe_schema_header$public_api$interface$constructors <- list()
.pe_schema_header$public_api$interface$operations <- list()
library(data.table)
source("R/config_basis.R", local = TRUE)
.pe_compiled_basis <- .vi_basis_build(file.path("inst/config/basis", .vi_basis_version))
.pe_validation_basis <- .vi_validation_basis(.pe_compiled_basis)
source("R/highlevel_options.R", local = TRUE)
source("R/highlevel_parameters.R", local = TRUE)
C_pe_portable_design <- getFromNamespace("C_pe_portable_design", "PlotEngine")
source("R/design_registry.R", local = TRUE)
.pe_curated_content <- readLines("inst/designs/curated.json", warn = FALSE, encoding = "UTF-8")
.pe_curated_registry <- vi_design_import(text = paste(.pe_curated_content, collapse = "\n"))
save(.pe_series_properties, .pe_series_shapes, .pe_curated_content, .pe_curated_registry, .pe_validation_basis, .pe_compiled_basis, .pe_schema_header, .pe_schema_records, .pe_compiled_schema_md5,
     file = "R/sysdata.rda", version = 2, compress = "gzip")
