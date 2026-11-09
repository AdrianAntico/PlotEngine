# Archived demonstration. Not current instructions. Current calls are Discover(), exported constructors, Update(), Display(), World(), Save(), Open(), and Export().
# Frozen, actual NetworkIntelligence output snapshot; see its source manifest.
# This example performs no new analytical estimation or upstream package calls.
library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly=TRUE)
if(!length(args))stop('Run Rscript agent-reliability.R NEW_OUTPUT_DIRECTORY')
out <- args[[1L]]
if(dir.exists(out))stop('Choose a new output directory')
path <- system.file('ar4','inputs','network.rds',package='PlotEngine',mustWork=TRUE)
tables <- readRDS(path)
before <- lapply(tables,function(x)lapply(x,identity))

hits <- vi_discover('returned network diffusion summaries',compact=TRUE,
                   executable=TRUE,data_refs=names(tables))
card <- Filter(function(x)x$id=='experience.network',hits)[[1L]]
route <- card$constructors[[1L]]
print(route$bindings) # Exact dataset names, column roles and numeric requirements.
spec <- route$minimal_spec
designs <- vi_design_register(vi_design_registry(),'review',
  settings=list(style='scientific',colors=c('#176B87','#D67D3E')),kind='project')
spec <- vi_spec_modify(spec,design='review')
vi_spec_validate(spec,data=tables,designs=designs)
initial <- vi_spec_render(spec,data=tables,designs=designs,render=FALSE)

# Change existing specs, never recreate the analytical inputs.
children <- spec$children
children[[1L]] <- vi_spec_patch(children[[1L]],args=list(title='Returned state counts: supplied numeric ordinates'))
modified <- vi_spec_modify(spec,children=rev(children))
vi_spec_validate(modified,data=tables,designs=designs)
final <- vi_spec_render(modified,data=tables,designs=designs,render=FALSE)
stopifnot(identical(before,lapply(tables,function(x)lapply(x,identity))))
dir.create(out,recursive=TRUE)
vi_export(initial,file.path(out,'initial'))
vi_export(final,file.path(out,'modified'))
vi_spec_export(modified,file.path(out,'spec.json'))
saveRDS(designs,file.path(out,'designs.rds'))
saveRDS(vi_spec_inspect(modified,data=tables,designs=designs),file.path(out,'inspection.rds'))
print(card$limits)
