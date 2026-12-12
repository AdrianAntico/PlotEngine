# Visual Acceptance & Responsive Excellence 2.0

Task-owned implementation and acceptance evidence. Product README, gallery generator, screenshots, constructors, scientific mappings and Display architecture are unchanged by this campaign. The isolated candidate incorporates main `991bf4739d43c5d5205809d4fcb9cc279a64e9d0`, including the preceding native relationship/categorical Parallel/Chord work and Grok's documentation update.

## Implemented

- R named themes now paint each admitted Cartesian axis independently. The previous singleton y-axis theme replaced a two-axis array and correctly triggered the scientific guard. Secondary positions, names, ranges, formatters, identities and series assignments remain authoritative. Existing singleton axis representation remains compatible.
- Dense Parallel uses native vertical presentation at <=420 pixels when at least eight dimensions are present. Full names wrap at word boundaries in a left label column. Tablet and desktop retain horizontal axes; explicit desktop media restores orientation after resize. Numeric display ticks use compact notation; categorical strings are no longer suppressed by numeric tick thinning. No axes, rows or values are removed, normalized or re-encoded. Root native presentation overrides propagate to generated media; authored media wins.
- R responsive titles use theme-aware font metrics and scale to 20px on phones / 24px on smaller panels unless authored typography overrides them. Dual-axis legends reserve a separate footer rather than colliding with source captions. Python dual-axis charts reserve right-axis title room inside independent panels, preserving native margins.
- R Ternary corner labels follow the active theme and remain visible beyond the series clipping boundary. Python Ternary no longer displays projected Cartesian y coordinates as default point labels. Supplied components remain in tooltips; explicit point-label customization wins. Coordinates, geometry and supplied labels are unchanged.
- The existing 32 themes are retained. No renderer, chart type, palette-count expansion, scientific estimate or layout engine was added.

## Verification and matrix scope

Final focused installed verification: 55 Python tests and 716 R assertions. See `results/tests.json` for exact executed counts. Tests cover all 32 R themes with line/bar/area secondary layers, exact retained values, native formatters/ranges/colors, theme cycling, archives, orientation and explicit presentation overrides.

`results/matrix.csv` has 30 representative family names x 32 themes x two hosts. It deliberately distinguishes carried evidence from the previous `69bb7f7` campaign from this campaign's new execution. It is not a claim that 1,920 cases were all rerun or visually inspected now. New scientific constructor/theme checks cover Ternary, Vectors, SurfaceViews and Chord: 256 combinations, of which the 32 R SurfaceViews customization/export cases fail at a callback-trust dependency. Anchor-theme browser checks use Nocturne, Journal and Blueprint at 1200/768/390. Pixel inspection is selective and recorded separately from mounting/smoke checks.

Additional current checks: 18 mixed-axis browser cases; native Parallel resize at 1200/768/390/320/1200 and mouse brushing in both hosts; 24 Group+Display grid/tab/section/asymmetric nested cases after save/reopen; native zoom, legend, restore and PNG export actions. Tab clicks were exercised. No horizontal page overflow occurred in those cases. A deliberately narrow nested panel can still have little usable plot area; no layout architecture was changed to hide that constraint.

Live R/Shiny and Python hosts retain supplied values and right-axis assignments through theme change, customization and archive reopening. Theme changes remount in both hosts. R semantic line-width customization and subsequent reopen retain the post-theme instance. Python's combined theme/customization/reopen update remounts. Do not claim universal interaction-state retention across remounts. Four prior-campaign Parallel archives per host were opened and recolored with unchanged datasets.

## Actual AutoPlots comparison

Maintained reference: `AdrianAntico/AutoPlots` at `fd94ec27898eaadb01b1351044cb1fab1591bae3`.

- `R/PlotFunctions_NEW.R`, `Parallel` at line 23490: native defaults, 50,000-row sample ceiling, theme and presentation arguments.
- `R/revised_echarts4r_functions.R`, `e_parallel_full` at line 2629: supplied line style/emphasis forwarding to echarts4r.
- `R/theme_helpers.R`: common and family theme contributions.

The same prepared `dev/tools/visual_acceptance/parallel-data.json` supplies 640 observations and ten selected dimensions to ungrouped VI and AutoPlots. Both use a 650px chart height and identical 1200/768/390 viewports. AutoPlots dark/royal/chatgpt outputs retain their native defaults, including string-formatted Parallel coordinates. VI comparison readbacks match every selected supplied numeric value exactly. Grouped VI examples are additional evidence, not passed off as a like-for-like AutoPlots grouping comparison.

Observed mobile improvement: VI displays full dimension names in a dedicated left column, compact large/small tick labels, and a clear header. AutoPlots truncates dimension names and crowds long tick strings. The report also shows the unfavorable R rendering limit below. These observations do not establish universal visual superiority.

## Remaining dependencies and limits

1. **Codex / native Parallel functionality:** the ungrouped R fixture retains ten axes and all 640x10 values but later polyline segments are absent in actual output. Grouped R and Python render all segments. The same symptom is visible in installed AutoPlots. Reproduce with `Parallel(d,names(d)[1:10],height=650)`. Do not solve this by deleting dimensions or changing scientific values.
2. **Codex / callback-trust and composition protocol:** `vi_customize(SurfaceViews(...), theme='journal')` followed by export refuses with `VI_CALLBACK: executable JavaScript requires vi_config(trust = TRUE)`. The minimal interface need is preservation of library-owned callback provenance through board theme customization, without granting arbitrary caller JavaScript trust. No trust bypass is included.
3. **Codex / incremental native updates:** raw `vi_update(proxy,native=list(series=...))` after a themed dual-axis remount can be refused by the admitted-mapping guard. The public semantic `line_width` path succeeds. The refusal leaves the chart intact. Native update identity reconciliation remains outside this styling change.
4. Previously recorded World frame-style rejection and intermittent GL sweep errors are carried baseline findings, not re-certified or concealed by this campaign. Scientific geometry/protocol ownership remains Codex's.
5. Native Parallel still becomes dense with substantially more dimensions or very long unbroken labels in a short panel. The tested phone policy covers ten dimensions at 390 and 320 pixels; no universal readability guarantee is made. Numeric tick thinning affects labels only; full values remain in supplied data/tooltips.

## Reproduce and integrate

Install the R repository into an isolated library and `./python` into an isolated Python environment. From the repository root run:

```text
python dev/tools/visual_acceptance_v2/fixtures.py
Rscript dev/tools/visual_acceptance_v2/fixtures.R <R-library>
python dev/tools/visual_acceptance_v2/scientific.py
Rscript dev/tools/visual_acceptance_v2/scientific.R <R-library>
python dev/tools/visual_acceptance_v2/composition.py
Rscript dev/tools/visual_acceptance_v2/composition.R <R-library>
Rscript dev/tools/visual_acceptance_v2/autoplots.R <installed-AutoPlots-library>
Rscript dev/tools/visual_acceptance_v2/tests.R <R-library>
```

Serve `.qualification/v2/browser` at loopback port 8876. Browser scripts in this directory are Playwright `async page => ...` functions. Run the scientific script with targeted families when checking a changed subset; preserve earlier failures. `live.R` uses port 8891. `live.py` writes its local URL and accepts a task-local `command.json` revision to trigger the update. Live URLs are deliberately excluded from committed evidence.

Integration is a non-force current-head-aware update to private main. Exact published commit/tree/parent and original-pixel evidence hashes are recorded in the delivered self-contained report. Grok should regenerate product screenshots from that installed source; this campaign does not edit or replace Grok's product gallery. No external message to Grok is claimed.
