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
source("R/design_registry.R", local = TRUE)
.pe_curated_content <- readLines("inst/designs/curated.json", warn = FALSE, encoding = "UTF-8")
.pe_curated_registry <- vi_design_import(text = paste(.pe_curated_content, collapse = "\n"))
save(.pe_curated_content, .pe_curated_registry, .pe_validation_basis, .pe_compiled_basis, .pe_schema_header, .pe_schema_records, .pe_compiled_schema_md5,
     file = "R/sysdata.rda", version = 2, compress = "gzip")
