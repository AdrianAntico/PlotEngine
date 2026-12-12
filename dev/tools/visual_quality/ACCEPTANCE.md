# Visual acceptance continuation

Base: `1e3d50cd544bd358f5c9c6a2143e752d0ce12fa8`, including the independent
group-display API. This change does not edit the README, gallery generator,
panel composition, controls, scientific geometry, or playback implementation.

## Reusable corrections

- Typed calendar dates retain their original coordinates/domain and source
  values, while ticks show compact day/month and an explicit year. UTC date
  components avoid browser-timezone shifts. Native formatters still win.
- Date-axis title spacing accommodates two-line readings. Short Python bar
  comparisons retain every category label; explicit label intervals still win.
- Cartesian and histogram interior margins make room for axis names. R's
  themed Cartesian header leaves room below the existing title/control band.
- Narrow R 3D axes use native names that follow camera rotation, with 12px
  ticks. Desktop generated X names have more separation from ticks; the
  existing camera, coordinates, projection and surface remain unchanged.
- Supplied-coordinate network labels at the right edge point inward. R uses
  ECharts label layout without modifying admitted node records. Python retains
  generated-label provenance so later native label positions can override it.
- Theme cleanup no longer drops the existing toolbar position. Python spec
  reconstruction keeps a named theme's registry identity, preserving native
  family defaults such as the Y-value line ramp on save/reopen.

## Source benchmark

AutoPlots main was verified at `fd94ec27898eaadb01b1351044cb1fab1591bae3`.
The complete source trace and hashes remain in `autoplots-contract.json`:

- [PlotFunctions_NEW.R](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/PlotFunctions_NEW.R)
- [theme_helpers.R](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/theme_helpers.R)
- [revised_echarts4r_functions.R](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/revised_echarts4r_functions.R)
- [Actual gallery](https://github.com/AdrianAntico/AutoPlots/tree/fd94ec27898eaadb01b1351044cb1fab1591bae3/inst)

Default/default comparisons use identical observations for Lines, Bars, Areas,
Points and Pie. Additional Area comparisons use light royal/journal and dark
expressive chatgpt/aurora treatments. These are corresponding treatments, not
claims that the registries have identical theme names or semantics. No chart
options are supplied to improve the comparison pictures. Data preparation is
explicit in the executable fixtures; no scientific estimates are generated.

## Reproduce

Install this source into isolated libraries first. With the installed Python
package on the interpreter path:

```text
python dev/tools/visual_quality/excellence-render.py OUT/views/python
python dev/tools/visual_quality/acceptance-families.py OUT/views/python
Rscript dev/tools/visual_quality/excellence-render.R R_LIBRARY OUT/views/r vi
Rscript dev/tools/visual_quality/acceptance-families.R R_LIBRARY OUT/views/r
Rscript dev/tools/visual_quality/excellence-render.R AUTOPLOTS_LIBRARY OUT/views/autoplots autoplots
python -m http.server 8876 --bind 127.0.0.1 --directory OUT
```

Run the `acceptance-capture-final.js`, `acceptance-contexts.js`,
`excellence-themes.js` and `excellence-interactions.js` functions through the
installed Playwright CLI. Create their `output/playwright` directories first.
The first two capture 14 family fixtures and existing independent composition
contexts at 1200px and 390px. The theme fixture covers all 32 existing themes
using the same Lines/Bars/Pie observations. Screenshots are acceptance evidence,
not a replacement product gallery.

`excellence-live.R` and `excellence-live.py` are installed-host continuation
examples. The R example exposes theme, line-width and save/reopen buttons.
The Python example accepts a revision file documented in its header and reports
both model-applied and render-finished receipts. Registered theme switches
remount the native instance through the existing recovery path while preserving
supported state. A screenshot alone does not establish interaction success.

## Verification and limits

Focused installed Python acceptance: 58 tests passed across calendar/presentation,
Milestone 4 themes, group display, theme transitions and native-theme continuity.
The four installed R files `test-calendar-presentation.R`,
`test-visual-excellence.R`, `test-adaptive-presentation.R`, and
`test-theme-transitions.R` passed. An outdated source-token check was updated
to the existing authored-rectangle restoration function. Geometry, native
override, data and persistence assertions were retained or added.

The separate R group-display file passes its behavioral assertions except an
em-dash title identity assertion under the C locale. Switching this Windows
installation to UTF-8 exposes an embedded-NUL loading error instead. The grouping
implementation is unchanged here; this environment/encoding issue is handed to
its owner, not hidden by changing its expected title. No repository-wide
benchmark campaign or unconfigured CI run is claimed.

R Date axes remain temporal; Python retains its existing categorical Date
domain. Formatting does not silently equate their spacing semantics. All 32
theme definitions are preserved; this is not an exhaustive every-theme by
every-family by every-device certification. Native 3D axis occlusion can depend
on camera angle. Dense native toolbars still wrap in narrow panels; control
inventory and placement belong to the controls/composition owner. Unsupported
interactions have not been simulated.

Grok should regenerate the product gallery from the integrated source after
coordinated verification. The separate Library review contains original browser
pixels, exact integration identities, concrete comparisons and remaining limits.
No external message to Grok is implied by this handoff.
