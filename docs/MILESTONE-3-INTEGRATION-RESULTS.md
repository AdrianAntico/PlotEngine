# Milestone 3 integration-ready completion

Runtime source **ee2e11b6251bd9cef951e64c2af11f60d2237fa8**, tree **1fd41ccebd5f842fcb3ffd30ee8373d559a5b466**. Direct parent is Grok's integrated **f054401130469fd2368aea2cff430732808691e3**. This handoff adds evidence only; runtime remains identical.

The existing `codex/vi-milestone-3` branch now completes in-place placement and fixes captured-selection archive/data-update reconstruction losing layout metadata. It preserves the accepted checkpoint, original Milestone 3 delivery, M2/M5 changes, and Grok's clickable-player-controls fix. Codex did not push main or edit owner worktrees/theme internals/native renderer.

## Actual installed visual evidence

Before live relayout (supplied parameter states, not a fitted scientific model):
![Before](../man/figures/milestone-3/live-before.png)

After live relayout, same native engines and exact supplied state:
![After](../man/figures/milestone-3/live-after.png)

Installed R at phone width, with native player controls and square supporting view:
![R phone](../man/figures/milestone-3/live-r-phone.png)

## Verification

- Final installed combined packages: **36 Python tests** (layouts, M5 constructors, transport ordering), **74 R expectations** (57 layout +17 M5 public calls).
- **57 Git/wheel/installed Python resources** bound; wheel/install byte-exact. Only Python/basis text EOL normalization is declared for Git comparison. **10 affected R function bodies/formals** match source; bilingual new layout adapter bytes and its manifest pin match Git exactly. Dependencies reused; Windows R4.5.2/Python3.12, no new closed/cross-platform dependency qualification.
- Actual final four-view R/Python workflow: supplied linked `u2` physical selection, outer bento relayout, nested column change, target-only edit, 1420/820/390 resizing and save/reopen. Engines and supplied binary64 data (including negative zero/one ULP), identities and unaffected panels retained. R target edit adds only the diagnosed generated `vi:dataset:0` native dataset identifier; source/dimensions remain exact.
- Actual merged-source player workflow in both languages: physical Play/Pause/Next/Previous/Rewind, placement update, current supplied state preservation, 1420/820/390 widths, square supporting viewport, save and fresh standalone reopen/Next. Visible resized charts emit real native finished; existing native host resize owns scientific/header/camera layout. Chart engines remain stable within each mount.
- Python selected-state snapshot/save/reopen preserves named ids/spans/nested layout and selected roots through the existing opt-in observed-state capture. R static save preserves authored layout/player position, not later browser-only selections. No new capture authority.
- Local warm 4/16/64-chart construction and retained edits measured separately. At64, Python construction5.49ms/target edit5.74ms; R construction760ms/target edit20ms. Five samples per operation; R relayout recorded below timer resolution (not zero-cost). These are local retained operations, not browser throughput or a comparative performance claim. Native-layout receipts are actual completion witnesses, not a general benchmark.

## Failures retained and corrected

Initial R adapter stylesheet lost the cascade to its existing body style; fixed by placing scoped override after original styles. Direct ECharts resize used an intermediate surface size; switched to the EXISTING VI host-instance resize. A subpixel-only difference then caused an unnecessary wait for a native resize that correctly did not occur; comparison now uses actual native/client pixel dimensions and labels unchanged geometry not-required. No artificial event or successful timeout.

Captured Python save/reopen actually dropped named layout because two existing core Composition reconstruction calls omitted placement; both narrowly repaired and regressed. Test-only JSON breakpoint integer/string normalization and generated R dataset id differences diagnosed explicitly. Original archives, refusal/timeout receipts and traces are retained. Some early relative screenshot names were overwritten by the CLI daemon; final images use absolute paths and exact current installs. No missing receipt reconstructed.

## Safe owner integration

Grok remains sole main integrator. Fetch `codex/vi-milestone-3` and fast-forward your f054401 line if it is unchanged. If newer owner changes exist, merge/reconcile the small layout seams rather than replacing whole files. No force push. The runtime completion is one source-specific commit on top of f054401; this subsequent handoff commit adds only this document and three images.

Public interfaces and exact file seams: [live layouts](MILESTONE-3-LIVE-LAYOUTS.md). Reproducible installed programs: `inst/examples/milestone-3/live-layouts.py` and `.R`. Layout CSS metadata remains in the existing Composition/vi_board recipe and archive. Python host adapter awaits the CSS-only relayout op; R uses an htmlDependency and existing Shiny custom-message/input transport. No data/options resend, setOption/init/dispose, chart-revision rewriting, or replacement interaction authority.

## Remaining boundaries

Same topology and panel identities; adding/removing children, moving a leaf to another parent, or changing aspect wrappers requires explicit remount. Hidden children are reported deferred/not painted. R live relayout is asynchronous: inspect the new receipt/event, not an old last response. Existing native identity groups/controllers remain authoritative; no merged legend/master controller is introduced. Fixed authored aspect ratios are supported, not a new equal-axis scientific policy. Captures remain sequential last observed state, not atomic camera/zoom/tab-focus capture. Grok owns final main integration and any remaining family/Evolution/native interaction issues. No readiness score or broad performance/accessibility/production claim.
