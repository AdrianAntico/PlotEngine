# Vectorized configuration and incremental updates 11.0

The existing `series(target=...)` now configures multiple exact identities with scalar broadcast, complete positional values or selective named values. Nested properties resolve independently. Later updates retain omitted settings. No renderer, analytical calculation, registry or compatibility alias was introduced.

## Tested identities

- Predecessor main: `d8b4a0997c25f39b30a87da735d6fda7e9a5bc7c`.
- Final runtime commit: `054c7bb0f8849faaf57352bf08e6084ac0be4db3`, tree `4b70cddca58a3263e968c6c52df8a86ed69d1919`.
- Immutable installed-suite source: `97d2032c0f48c947927ecc08e7632d2e343d8d10`, tree `8e3a75c1f54ed9ef0fd123bc5ba8548352c897d7`. It adds only the opening README link to that runtime. Subsequent delivery changes are this report and the audit-helper correction; runtime bytes remain identical.
- Earlier browser captures use `bb9245fc60b55358505de8b7851a9b38bb4586b8`; final runtime only adds resolved Python annotations and scalar fastpaths. Final 24-series live and 200-replacement browser measurements use the final runtime. Native assets are unchanged.

## Public workflows

[Six complete matching R/Python workflows](../../docs/VECTORIZED-CONFIGURATION.md) and [twelve executable files](../../inst/examples/plotengine/vectorized/) cover single-series customization, scalar broadcast, complete positional assignments, named selective assignments, successive updates, and save/reopen. The main README links the feature directly from its opening. Every example constructs and prints its own observations.

```python
chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width=[4, 2, 3],
            type={"Costs": "dashed"},
            opacity=0.8,
        ),
    ),
)
```

```r
chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = c(4, 2, 3),
      type = c(Costs = "dashed"),
      opacity = 0.8
    )
  )
)
```

Native array/tuple/object semantics are preserved. `symbolSize=[8,12]` is one native two-dimensional size. Explicit `perTarget(values=[[8,12],[9,13]])` distinguishes two target sizes. Omission inherits; Python `type={"Costs": None}` and R `type=perTarget(values=list(Costs=NULL))` clear only Costs. Invalid cardinality, unknown or duplicate resolved identities, mixed property names and incompatible native contexts refuse before live admission. Positional assignments bind to exact ids/names before retention; group reordering does not move styles to another identity.

The [machine-readable results](RESULTS.json) include actual installed signatures/formals for `series`, `lineStyle` and `perTarget`. The unchanged native-name audit covers 235 shared constructors, 1,211 nested plus 1,989 operation parameter/constructor pairs, and 3,123 native typed fields with zero naming errors. This is signature coverage, not exhaustive native runtime execution. All singleton/repeated components without a multi-target selector retain their native interface.

## Installed qualification

| Check | Actual result |
| --- | --- |
| Complete installed Python suite | 926 passed, 1 optional pandas skip, 0 failures/errors; 485.98 s pytest wall time |
| Complete installed R suite | 785 tests; 9,774 passing assertions, 13 optional ecosystem skips; 0 failures/errors/warnings |
| Executable README examples | All six Python and six R programs pass; Python console output explicitly UTF-8 on Windows |
| Source / wheel / installed bytes | 53 canonical Python/package asset files exact; 79 R runtime body/formal bindings; 235 exported R/Python constructor signatures checked |
| Prior visuals and native engine | 1,576 binary gallery images and 15 packaged/native JS files preserved; existing 33-family/32-theme galleries retained |

Python 3.12 / Polars 1.44.2; Windows R 4.5.2 / data.table. Python uses an isolated no-system-site venv with offline runtime dependencies and pip check passing. R uses an isolated copied 52-package, 3,885-file dependency set. This is Windows qualification, not cross-platform acceptance.

## Actual Chrome and scientific evidence

- R/Python selected, linked ordinary charts: mixed vector assignment and successive updates produce identical complete native series options. Invalid lengths do not advance the target revision. Explicit clearing and later restoration genuinely finish. Companion revision and native data remain unchanged.
- Desktop 1,420, phone 390, tablet 768 and 1,100 px live readbacks preserve the two engines, selected B root and supplied binary64 values, including negative zero and the adjacent representable value above one.
- R and Python acknowledged snapshots save, open and export. Fresh browser mounts at 520, 390 and 1,100 px wait for a **new** native finished event on every chart, current canvas width and render_finished state. Selection and widths 4/2/3 persist.
- Grouped source reorder follows identities and preserves style/value ownership. Mixed layers, stacked bars, nested labels/emphasis and incompatible-property refusals are installed tests. Actual static grouped, supplied Forest interval and native 3D scatter exports render in Chrome at 390/1,100 px. Two 3D series retain exact supplied XYZ bits and distinct sizes/opacities. Python Forest has one native interval role; it is not presented as a two-role vectorization witness.
- Final matched live experiment: two initially identical 24-series views retain their engines and every supplied value; final complete native series options are equal. Vector dispatch 0.1728 s / acknowledged native completion 1.1862 s; 24 successive dispatches 1.1382 s / final acknowledged completion 2.1554 s. Native events coalesce: these timings do not claim 24 individually painted intermediate states.

![Installed Python vector assignment and linked view](python-vector-1420.png)

![Fresh reopened installed R chart at 390 px, selected B and retained widths](settled-final-r-live-reopened-390.png)

## Bounded performance measurements

Five ordered samples, 24 series and three rows; vector and successive final native options are exact.

| Operation | Python median | R median |
| --- | --- | --- |
| Construction | 0.2195 s | 0.010 s (coarse R elapsed timer) |
| One vectorized retained update | 0.0238 s | 0.120 s |
| 24 successive retained updates | 0.4179 s | 1.520 s |

Python tracemalloc peak allocations: 127,368 bytes vector versus 189,568 successive. Rprofmem total allocation: 3,562,080 bytes vector versus 33,712,728 successive. These are different language-specific allocation measures, not comparable process RSS or GPU-memory claims.

The unchanged original 200-full-replacement driver reaches final native finished in **8.0433 s**, R construction/dispatch 7.4576 s. Prior recorded final-native result was 7.9445 s: this ordered sample is 0.0988 s (1.24%) higher, not proof of a causal regression. An earlier pre-fastpath candidate took 8.7846 s; bypassing vector analysis for ordinary scalar fields is the bounded measured correction. The five-second aspiration remains unmet. Final supplied rows and the existing chart engine are exact. One final native event was observed; the queue coalesces intermediate replacements.

Post-workload Chrome snapshot: 18,128,036 JS heap-used bytes, 97,140,736 heap-total bytes, 85 DOM nodes. A single snapshot does not establish a memory plateau or process RSS.

Reproduce retained/allocation samples with an **external** output directory:

```text
python validation/vectorized-configuration-11/benchmark_configuration.py /absolute/external/evidence
Rscript validation/vectorized-configuration-11/benchmark_configuration.R /absolute/external/evidence
```

Use the maintained [R 200-replacement driver](../../tools/benchmark_plotengine_replacements.R) with an external output prefix and its maintained [browser observer](../../tools/benchmark_plotengine_browser.js). Complete installed suites use `python -m pytest python/tests` and `testthat::test_local(source, load_package="installed")`; install the exact wheel/archive first. Checksums and measured samples are in RESULTS.json.

## Consequential boundaries

- Native hidden HTML tooltip transforms can still cause horizontal page overflow after hover/resize even when visible content fits. Existing richText opt-in is not claimed formatter-equivalent.
- The explicit 3D camera fixture clips axes at phone width. Exact geometry and genuine rendering are verified; general 3D responsive layout is not.
- Native theme changes can retain previously authored/native effects; these tests establish preservation and actual style updates, not complete theme visual equivalence.
- Capture is the last acknowledged retained recipe plus observed roots, not atomic camera, zoom, native edits, active tab or focus.
- Thirteen optional older external analytical examples fail with retired vi_* calls when that unrelated ecosystem is installed; identical errors reproduce on the preserved predecessor. No external package or obsolete alias was changed. Isolated declared-dependency suites skip them.
- Python duplicate dictionary keys are already collapsed by Python before validation; they cannot be recovered. R duplicate/mixed names and duplicate resolved selectors refuse.
- The 32-theme/33-family galleries are preserved, not newly requalified as 1,576 independent visual tests. The mapping inventory was not expanded.

[Preserved first attempts and corrections](FIRST-FAILURES.md). Full raw logs, immutable packages, profiles and browser readbacks remain in the external source-specific evidence directory. No independent Product-Ready certification or readiness score is assigned.
