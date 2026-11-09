# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Public linked views on supplied display fixtures; no fitted relationship.
library(PlotEngine)
args <- commandArgs(trailingOnly=TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
data <- data.table::fread(file.path(here, 'signals.csv'))
line <- vi_selection(
    Lines(
        data=data,
        x='step',
        y='alpha',
        theme='nocturne',
        TitleParams=TitleParams(text='Select a supplied observation')
    ),
    keys='step'
)
relationship <- vi_selection(
    Points(
        data=data,
        x='beta',
        y='alpha',
        theme='nocturne',
        TitleParams=TitleParams(text='Same identity, another supplied view')
    ),
    keys='step'
)
line <- vi_customize(
    line,
    series='alpha',
    line_width=4
)
experience <- Display(
    line,
    relationship,
    columns=2,
    height=460,
    link='supplied-step',
    link_mode='selection'
)
path <- file.path(out, 'linked.rds')
vi_save(experience, path)
restored <- vi_open(path)
vi_save(restored, file.path(out, 'linked.html'))
stopifnot(identical(lapply(line$prepared$data,serialize,NULL),lapply(data,serialize,NULL)))
cat('Linked retained create/save/reopen/named edit; source columns exact. Browser selection is separate.\n')
