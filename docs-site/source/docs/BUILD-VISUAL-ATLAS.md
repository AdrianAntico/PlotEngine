# Reproduce the comprehensive README

The maintained generator is `dev/tools/build_readme_m6.py`. It restores the structure and teaching progression of PlotEngine `bb42b5f25b908d25706591798ade181985b570a1`. The previous compact thumbnail README is retired. `dev/tools/assemble_plotengine_readme.py` redirects to this generator and cannot rebuild the discarded design.

## Authoring and correspondence

- `inst/examples/plotengine/readme/CONTENT.json` preserves the original family/example model and section progression.
- Independent `.py` and `.R` programs in that directory contain their complete prepared inputs and installed public calls. Edit those programs, not generated Markdown fences.
- `COVERAGE.json` maps all 266 original examples to their replacements and explicitly identifies changed or unsupported interfaces.
- `MANIFEST.json` binds each exact executed program to its full-sized native image, both with SHA-256 hashes. Images are never swapped between unrelated programs.
- `REFERENCE.json` pins the original README and generator hashes. Original scientific fixture literals are retained in `FIXTURES.py` / `FIXTURES.R`; those files are data references, not shared runtime state required by examples.

## Installed execution

Build/install the chosen immutable PlotEngine source into isolated libraries. Use an installed Python interpreter without source-path injection and select the R package/dependencies explicitly. Keep generated HTML, logs and temporary browser scripts outside source repositories.

```text
python dev/tools/execute_readme_m6.py --output ABSOLUTE_EVIDENCE --python INSTALLED_PYTHON --rscript RSCRIPT --rlib OWN_R_LIBRARY;DEPENDENCIES
python dev/tools/prepare_readme_browser.py --evidence ABSOLUTE_EVIDENCE --url http://127.0.0.1:PORT
```

Serve that evidence directory on loopback. Open a dedicated Chrome Playwright CLI session, then run each generated `CAPTURE-NN.js` using `playwright-cli -s=SESSION run-code --filename ABSOLUTE_SCRIPT`. Preserve outputs. Every batch waits for actual PlotEngine/native completion, verifies the canvas dimensions, retains chart ids and binary64-native values through capture resizing, and saves a full-sized PNG. It does not manufacture a paint event or acknowledgment.

The capture height follows actual charts and controls. Scientific geometry comes from the installed public chart, not handmade demonstration HTML. Visually inspect representative ordinary, grouped, scientific, hierarchical, dynamic and themed outputs. The evidence contains all native batches; an event alone is not visual acceptance.

Use `python dev/tools/finalize_readme_m6.py --evidence ABSOLUTE_EVIDENCE` after all batches pass. It validates exact source/execution/capture correspondence, writes the portable manifest, and emits README/GALLERY/THEMES. Then run:

```text
python dev/tools/build_readme_m6.py --check
python dev/tools/check_plotengine_docs.py
python dev/tools/test_plotengine_docs.py
python dev/tools/test_readme_restoration.py
Rscript dev/tools/check_readme_fixtures.R ABSOLUTE_SOURCE_ROOT
```

Regeneration from the unchanged verified manifest is deterministic and needs no new renderer or repeated product regression campaign. A changed source or image requires fresh source-specific verification; missing/failed cases refuse. Theme inheritance and vectorized targeting are ordinary independent programs in the same manifest.

## Rendered review

Use a local GitHub-compatible Markdown renderer supporting tables, details, fenced code and ordinary images. Review original and migrated pages with the same CSS at desktop and phone widths. Inspect opening gallery, Start here, foundational examples, long scientific sections, themes and lifecycle. Full-size images remain responsive; code may scroll inside its own block. Category preview tables link directly to unchanged full-size images; there are no empty gallery cells.

Authenticated GitHub DOM rendering is a separate check. Local preview success does not claim it. No private Markdown is sent to a remote rendering API as part of this workflow.

The historical atlases and source-specific runtime qualification remain intact. This documentation workflow does not modify numerical engines, APIs, themes or the existing installed regressions.

## README navigation and progressive disclosure

The maintained generator emits one product guide. The reading order is the product,
the real-world visual gallery, quick start, core concepts, chart types, display
types, customization, themes, interaction, advanced composition, the API index,
and R/Python parity with known limitations. Family examples, host programs, and
theme collections stay in collapsed disclosures. The maximum nesting is three:
family/example/language or collection/theme/language. Family links land on visible
descriptions; theme and example anchors can reveal collapsed ancestors in
supporting browsers. Browser Find provides another route.

Presentation-only changes use `python dev/tools/build_readme_m6.py`; do not rerun
package execution or screenshot capture when the programs and assets are unchanged.
The [presentation baseline](../tools/readme-presentation-baseline.json) binds all
348 existing fenced blocks and 391 image references independently of ordering and
surrounding disclosure markup. Restoration tests also retain the 266 mappings,
344 programs, 326 unique images, 33 chart families and 32 themes. Run the generator
check and both documentation test scripts above after changing presentation.

## Editable architecture and readable programs

`python dev/tools/build_architecture_hero.py` regenerates the editable
`docs/architecture/plotengine.svg`. Open that SVG in a browser at 1680 x 1080,
wait for fonts, and capture the SVG element to
`man/figures/plotengine-architecture.png`. The diagram describes architecture;
it is not a chart-rendering acceptance image.

`dev/tools/format_readme_examples.py` formats the 344 manifest-listed programs.
Python verifies exact AST equality. R verifies parsed-language equality after
removing redundant PlotEngine qualification and folding split literal strings.
`FORMATTING.json` preserves original and formatted hashes. R examples attach the
package and call exported constructors directly; configuration stays multiline.
The source-format proof and the original prepared-table literal checks are both
required. Formatting does not authorize changing examples or their data.

The current brochure adds the architecture hero and linked native thumbnails to
the visible family/category/theme indexes. Every full-size native image and
independent R/Python program remains available. The historical presentation
hashes remain recorded in the presentation baseline alongside the new formatted
code and hero inventory. See [automatic axis reading space](AXIS-LAYOUT.md) for
the bounded generated/native geometry contract.
