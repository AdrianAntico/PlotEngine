# Automatic Cartesian reading space

PlotEngine measures native tick glyphs and axis names after ECharts resolves the
current theme and viewport. A single default Cartesian grid reserves a small
outer margin and separates a middle-position y-axis title from its tick labels.
Additional axes use the measured preceding axis envelope. Vertical colour keys,
navigators and visible line endpoint labels retain their own reading space.
ECharts continues to compute the scales and draw the supplied observations.

This presentation pass uses the existing native lifecycle and genuine `finished`
events. It does not rebuild charts, resend observations, interpolate data, or
create a second persisted layout model. Native axis-label outer bounds reserve
tick space; the measured pass reserves names without counting them twice.

Explicit GridParams geometry, axis-name geometry, and authored responsive axis or
grid layouts remain caller-owned. Equal-unit scientific plots, 3D scenes,
multiple grids, and charts with dedicated graphic instruments retain their
existing family geometry. A tiny panel is not stretched to satisfy a gutter.
Three axes with large numeric ticks can still exhaust a phone-width panel;
use independently composed views or explicitly authored native formatting for
that case. Rich, multiple-title and arbitrary custom layouts remain authored
layouts rather than a promise of universal collision avoidance.

Ordinary Lines and Areas connect supplied observations with straight segments in
both hosts. Explicit native `smooth` still requests curved drawing. Density,
empirical steps, event curves and scientific trajectories retain their own
contracts. A grouped sole measure uses the supplied group name; additional
measures retain a distinguishing measure name. Neither policy changes values.

Missing provenance is retained without a generated unknown/unspecified subtitle.
Supplied source/currentness, recorded preparation and scientific qualifications
remain visible and protected by their existing contracts.
