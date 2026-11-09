# Human and agent experience

Archived 1.0 record. The recipes that used to follow this heading called unexported constructors and a specification compiler. Those names are not exported. Current charts and themes are the repository README and THEMES.md. The current acceptance register is ACCEPTANCE_LEDGER_6_0.md.

```r
library(PlotEngine)
Discover()
card <- Discover("Bars")
chart <- Bars(quarters, x = "quarter", y = c("actual", "planned"), TitleParams = TitleParams(text = "Actual and planned"))
board <- Display(list(main = chart), columns = 1L)
board <- Update(board, TitleParams = TitleParams(text = "Supplied"))
Save(board, "analysis.rds")
Open("analysis.rds")
Export(chart, "portable-display")
```

`Discover` reads exported families, operations, and themes. It does not infer scientific meaning from columns. `Update` edits a retained chart or display. `Save` and `Open` keep an editable R archive. `Export` writes HTML. Typed `*Params` author one presentation property each.

[Capability Intelligence](CAPABILITY_INTELLIGENCE.md) and [Agent usability](AGENT_USABILITY.md) are the current discovery notes. The 1.0 specification, design-registry, and session-trust recipes are not the exported API.
