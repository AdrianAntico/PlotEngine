# Contributing

Use the current [README](README.md) for the public API and executable examples,
[GALLERY](docs-site/source/GALLERY.md) for chart presentation, and [CONTRACT](inst/CONTRACT.md) for
representation and rendering contracts. The current acceptance register is
[inst/ACCEPTANCE_LEDGER_6_0.md](inst/ACCEPTANCE_LEDGER_6_0.md). Ledgers 4.0 and 3.0
keep their own witnesses. Historical qualification records identify their own
tested source; they do not certify later commits. Sprint notes and product-completion
notes under `inst/` are historical records.

## Repository map

| Location | Purpose |
| --- | --- |
| `DESCRIPTION`, `NAMESPACE`, `R/`, `man/`, `tests/` | R package metadata, implementation, help and tests |
| `python/pyproject.toml`, `python/setup.py`, `python/src/`, `python/tests/` | Python packaging, implementation and tests |
| `inst/htmlwidgets/` | Canonical R widget and shared native runtime assets |
| `python/src/plotengine/assets/` | Packaged Python runtime assets and source-bound manifest |
| `inst/config/`, `inst/schema/`, `inst/catalog/` | Configuration resources, schema and versioned capability catalog |
| `inst/designs/` | Theme/design resources |
| [Executable examples](inst/examples/plotengine/), [Python examples](python/examples/) | Current supplied-data demonstrations. README examples have an execution [manifest](inst/examples/plotengine/readme/MANIFEST.json). A script whose opening lines say "Not current" is a historical record, not an active example. |
| [Layout guide](docs-site/source/docs/MILESTONE-3-LAYOUTS.md), [live layout guide](docs-site/source/docs/MILESTONE-3-LIVE-LAYOUTS.md) | Source-specific layout references and reproducible examples; current README takes precedence |
| `man/figures/` | Referenced gallery and documentation images |
| `dev/tools/`, `python/tools/` | Development, resource-generation and qualification tools |

Keep package-critical paths stable. Python's existing build copies the shared
basis tables from `inst/config/basis/1.0.0`; do not remove apparently duplicated
packaged assets without checking that contract. Asset manifests and catalog
checksums require exact bytes. Preserve the existing `.gitattributes` rules.

## Working on a change

Use a dedicated branch and isolated worktree from current main. Preserve concurrent
work; coordinate changes to shared files. Keep changes within the assigned
subsystem. Do not replace another contributor's implementation wholesale.

Use prepared data and public APIs. Preserve supplied values, precision, missingness,
ordering, identities and scientific geometry. Native paint acknowledgments must
represent actual rendering. A static save does not invent later browser state.

## Focused verification

Build and install the affected package into an isolated location. For example,
from the repository root, with the existing dependencies available:

```sh
R CMD build .
R CMD INSTALL --library=/absolute/path/to/test-library PlotEngine_0.3.0.tar.gz
python -m pip wheel --no-deps --no-build-isolation ./python --wheel-dir /absolute/path/to/wheels
python -m pip install --no-deps --target /absolute/path/to/test-site /absolute/path/to/wheels/plotengine-0.3.0-py3-none-any.whl
```

Read package versions from `DESCRIPTION` and `python/pyproject.toml` when naming
build artifacts. Run the focused affected R/testthat or Python/pytest tests against
the installed package. If interaction or rendering changed, verify actual browser
output, targeted updates, scientific values and save/reopen. Do not run an unrelated
qualification campaign for a repository-only change.

Before publishing, run `git diff --check`, inspect the changed paths, and verify
local documentation links and referenced assets. Keep generated archives, installs,
caches, screenshots and machine-specific logs outside the source tree unless they
are deliberately maintained documentation or reproducibility inputs. Do not commit
credentials, private conversations or protected evaluation material.

## Performance is a release criterion

A 10/10 claim requires a passing [PRF workload](examples/decomposition/README.md#performance-qualification-prf)
and the [four-engine scale checks](dev/performance/README.md) in both R and
Python, with release-to-release evidence on the supported configurations. Re-run it when
changing publication, validation, asset transport, browser updates, or any of
the four installed engines. Archive raw receipts outside the checkout. An old
ledger or a green unit suite alone cannot establish current performance.

## Evidence and integration

Keep essential scientific fixtures, expected failures and source-bound qualification
records. The existing `inst/` evidence and `python/evidence/` contain historical
reproducibility material and must not be deleted solely because it is old. New
temporary handoffs and campaign logs belong outside the repository. Git history
preserves obsolete committed coordination documents; do not create an archive
directory merely to hide development clutter.

Fetch and reconcile current main before integration. Use non-force updates,
preserve other contributors' commits and report the exact source/tree tested.
Remote branch or tag deletion requires separate authorization. Repository cleanup
does not authorize runtime changes, licensing changes or a public release.

## API Design 2.0 qualification

A 10/10 rating requires both checks to pass on the same revision. From the
repository root with Python 3.10+ and Rscript on PATH, run the first command
before review and the second after a strict documentation build.

~~~sh
python docs-site/check_api_design.py
python docs-site/check_api_design.py --site docs-site/site
~~~

In R and Python, spell structured settings in PascalCase and show the matching
constructor at the call site. Name its fields. A helper, variable, raw mapping
or different constructor hides the contract. Name breakpoint fields.

Vectorization is a package-wide API Design 2.0 requirement for 10/10 qualification.
Use one typed constructor for a common configuration shape. Supply aligned
columns, broadcast scalars and reject unequal lengths. Preserve native arrays
as one value. Use perTarget(values=...) for a column of arrays or an ambiguous
field. Target edits by identity. Use ordered collections for heterogeneous
components, explicit retirement or native distinctions that cannot be expressed
as columns. Do not wrap one series, loop over identical constructors, or
move those loops into a helper. For each new family test native equivalence,
ordering, bad lengths, updates and save/reopen on both installed hosts.
Run docs-site/check_atlas_programs.py from docs-site against the same installs.
Keep ordinary data arguments separate from configuration.

The checks parse source programs, README and guide examples, R help examples,
rendered code blocks and downloadable programs. They run positive and negative
controls in both languages. Fix the originating example or generator and rebuild.
Record both counts and the revision with qualification evidence. Static checks
cannot validate runtime values or visual output. Keep the installed example
and rendering tests in the qualification run.
