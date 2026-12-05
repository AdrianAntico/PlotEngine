# Run with Rscript from the PlotEngine repository root after regenerating the JSON.
path <- "inst/schema/echarts-option-6.1.0.json"
.pe_compiled_schema <- jsonlite::fromJSON(path, simplifyVector = FALSE)
.pe_compiled_schema_md5 <- unname(tools::md5sum(path))
# Build the lookup tables once from the same CSV files used by the verifier.
library(data.table)
source("R/config_basis.R", local = TRUE)
.pe_compiled_basis <- .vi_basis_build(file.path("inst/config/basis", .vi_basis_version))
save(.pe_compiled_basis, .pe_compiled_schema, .pe_compiled_schema_md5, file = "R/sysdata.rda",
     version = 2, compress = "gzip")
