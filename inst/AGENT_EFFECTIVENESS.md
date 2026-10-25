# Agent effectiveness 3.0

Start with `vi_discover()` for a short structured guide, then ask for an explicit supplied analytical intent with `compact=TRUE, executable=TRUE`. No column-name guessing or scientific estimation occurs.

```r
library(VisualizationIntelligence)
vi_discover()
card <- vi_discover("compare actual planned amounts", compact=TRUE,
  executable=TRUE, input_kind="table", limit=1)[[1]]
route <- card$constructors[[1]]
route$argument_names
spec <- route$minimal_spec
spec$data <- "quarters"
spec$mapping <- list(x="quarter",y="actual")
d <- data.table::data.table(quarter=c("Q1","Q2"),actual=c(42,53),planned=c(45,50))
chart <- vi_spec_render(spec,list(quarters=d),render=FALSE)
changed <- vi_spec_patch(spec,args=list(title="Supplied quarterly amounts"))
vi_spec_render(changed,list(quarters=d))
```

`argument_names` comes from the installed public function signature. It is not another maintained API registry. Column roles go in `mapping`; named settings go in `args`; `layers`, `native`, `interactions`, `frames` and composition `children` are shared-spec fields. `vi_spec_patch` merges named objects; `vi_spec_modify` replaces complete fields, including explicit removal with `list()`.

For `supplied state vectors and positions`, the compact card includes exact frame/scenario binding and `vi_frame_index` guidance. Only supplied tuples are selected; no nearest-state or interpolation inference occurs. Interaction guidance appears only for declared supported interactions.

For `ranking package returns`, the card names `vi_experience_tables`, its required point/best/expected/pairs/copula returns, output references and limits. The inputs remain supplied returns; VI does not construct independence intervals or new rankings.

The implementation is informed by three fresh minimal-context agent attempts on baseline `10b762b6fd49fd21b33473746c7f237ba3e15687`. Original scripts, errors, trace counts and independently checked renders are retained separately. Fresh successor attempts use the same frozen tasks. This is a small development sample, not a general agent-effectiveness study. Smaller JSON alone is not evidence of reduced effort; hidden model tokens and cognitive effort are not measured.
