# Supplied analytical lineage through time

This workflow displays a nested analytical pipeline: source datasets, supplied join and feature stages, alternative model results, comparison, decision, report and audit consumers. Directed relationships and group membership are supplied, not inferred from code. The process scene shares exact scenario/time navigation and component identities with stage-duration and memory displays.

The fixture has two scenarios with irregular times 0, 0.75, 3.5, 8 and an explicitly empty state at 12. Observed and supplied simulated states remain distinct. The candidate replaces Model B with a supplied robust-model result and reverses final row order. No intermediate state, transition probability, statistical estimate or stage measurement is calculated by VI.

Run `Rscript analytical-lineage.R NEW_EXPORT_DIRECTORY` or `Rscript analytical-lineage-app.R 29129` after installing the checkout. The Shiny view includes a component selector and its original supplied records across scenarios/times. All charts use the existing process, frame, evolution and live-update APIs.

Verified on `48e8c08b258a5876753a8af0ee6d22dd7953f8ce`: 16 installed expectations, 16 actual Shiny/browser checks and 5 portable readback checks. `browser-results.json` records exact-source results and original inspection corrections; `candidate.png` shows the rendered scenario with linked component selection. Dense nested-group captions and long category labels can crowd at compact widths. This is a supplied workflow over existing primitives, not new automatic lineage inference or general layout qualification.
