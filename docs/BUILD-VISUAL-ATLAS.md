# Reproduce the installed visual atlas

The source programs contain their complete illustrative data and import only the
installed public PlotEngine package. The build does not execute predecessor APIs.
Prepared fixture literals are maintained in `tools/build_readme_m6.py`; the current
API generator writes independent R/Python files under `inst/examples/plotengine/atlas`.

1. Build/install the desired immutable Git source into isolated R and Python
   libraries. Select the R library with `R_LIBS_USER`; use the installed Python
   interpreter, with no source-path injection.
2. Run `python tools/build_plotengine_atlas.py` and
   `python tools/build_plotengine_readme.py` to regenerate complete example sources
   and the supporting ten-workflow guide.
3. Execute the family programs:

   ```text
   INSTALLED_PYTHON tools/execute_plotengine_atlas.py --output EVIDENCE/atlas-current/python
   Rscript tools/execute_plotengine_atlas.R EVIDENCE/atlas-current/R inst/examples/plotengine/atlas
   ```

   Repeat with `--themes` in Python and the final `themes` argument in R, writing
   `EVIDENCE/themes-current/python` and `EVIDENCE/themes-current/R`.
   Each executor verifies editable save/reopen and records the exact source hash,
   installed package location/version and exported native artifact.
4. Serve only the owned evidence artifacts on a loopback HTTP server. Open a
   dedicated installed Chrome session with the Playwright CLI. Prepare each of
   the four language/group batches with `tools/prepare_plotengine_atlas_browser.py`
   (`--root`, `--exports`, `--output`, `--url`, `--session`; add `--themes` for themes).
   Use `tools/capture_plotengine_atlas.py --batches DIRECTORY --session SESSION`
   to run the native CLI. No unsigned PowerShell script or policy override is needed.
5. The browser waits for actual native events after desktop, phone and tablet
   resizes in a tall native viewport (so an outer export iframe cannot crop lower panels), verifies stable chart instances and horizontal containment, and captures
   the real chart bounds. Review the images; an event alone is not visual acceptance.
6. Run `python tools/assemble_plotengine_readme.py --evidence EVIDENCE --runtime SHA`.
   It refuses failed cases, missing images and stale example hashes. It copies only
   current installed renders into the maintained gallery and records source/image
   SHA-256 correspondence in `BUILD-MANIFEST.json`.

The README stays a compact visual index. `GALLERY.md` contains minimal and customized
R/Python renders plus complete source. `THEMES.md` compares every maintained theme
on the same supplied data and dimensions. Exhaustive typed properties remain in
`API.md` and installed help.

Browser events, archive equality and screenshots establish different boundaries.
These checks do not certify every GL property/union arm, arbitrary authored layouts,
all fonts/platforms, or atomic capture of transient camera/zoom/focus state.


## Lifecycle and artifact locations

Execute `atlas/lifecycle/world` and `atlas/lifecycle/inheritance` through the same
installed executors (add `--lifecycle`). Prepare their browser batches with
`--lifecycle`: World has one initial export; inheritance has before/after exports.
The physical supplied-state and linked-selection driver is
`tools/plotengine_world_browser.js`. Substitute `CASES` with language, exported
loopback URL and source SHA-256, and `OUT` with an owned evidence directory.
It checks fresh native completion, exact encoded values and stable selected
identities after reversible controls and responsive resizing. Preserve its raw
results and frames. A GIF may illustrate those verified frames; its display dwell
is not a performance measurement.

For custom evidence folder names, pass `--artifacts locations.json` to the
assembler. Keys are `atlas-python`, `atlas-R`, `themes-python`, `themes-R`,
`lifecycle-python`, `lifecycle-R`; each contains evidence-relative `exports` and
`captures` paths. Optional `motion` entries keyed by language contain `image` and
`source_sha256`. Capture folders contain CASES.json, RESULT-*.txt and screens/.
The assembler refuses a stale source, failed execution, missing capture or invalid
image signature. Motion must be reviewed against its physical-interaction record.

Run the maintained ten workflow sources separately. Python workflow 08 starts an
interactive server and is syntax-checked by the unattended runner; R workflow 08
constructs the Shiny application. Actual live-browser checks are a separate
acceptance boundary, not implied by constructing an app.


## Regenerate presentation without rerunning the charts

With the development-only Pillow dependency available, run:

```text
python tools/assemble_plotengine_readme.py --documents-only
python tools/check_plotengine_docs.py
python tools/test_plotengine_docs.py
```

This mode checks the existing image/example hashes, preserves the original capture manifest and produces proportionally fitted, uniformly padded 640x400 PNG thumbnails. Only an exactly uniform outer border can be trimmed; internal plot and scientific-context pixels are retained. Every thumbnail links its unchanged full-resolution capture. No new installed runtime acceptance is inferred from documentation regeneration. GitHub tables, links, disclosures and img width attributes are used; no CSS-dependent layout or cropped object-fit images are required. The integrity gate rejects known mojibake, broken local image/link/anchor references and malformed disclosure tags.
