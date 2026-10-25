\name{vi_parallel}
\alias{vi_parallel}
\title{Inspect Supplied Multivariate Parameter Ensembles}
\usage{
vi_parallel(data, variables, id = NULL, group = NULL, title = NULL,
  labels = variables, palette = NULL, line_width = 1.5, opacity = .45,
  native = list(), controls = NULL, metadata = list())
}
\arguments{
\item{data}{A supplied data.frame/data.table or prepared envelope.}
\item{variables}{At least two distinct plain numeric columns, in desired axis order.}
\item{id}{Optional supplied observation identity column retained in metadata and displayed as item name.}
\item{group}{Optional supplied cohort column. Typed groups retain first occurrence and within-group source order.}
\item{title, labels}{Title and one display label per parameter. Include units where appropriate.}
\item{palette, line_width, opacity}{Native palette in group order and line styling. NULL palette uses the engine theme.}
\item{native, controls}{Existing native option overrides and vi_controls.}
\item{metadata}{Owner metadata for raw data. Prepared data retains its metadata.}
}
\description{Renders supplied multivariate observations on native parallel coordinates. Compose with existing scatter and board APIs to inspect parameter relationships. VI does not infer a posterior, fit a model, normalize values, calculate correlations or estimate densities.}
\value{An ordinary vi_chart with supplied identities, group keys, input-row mappings and owner metadata.}
\details{Axes retain supplied order and native value scales. Each line joins supplied variables for one observation; its slope is a display relationship between separate axes, not an estimated derivative. Native ECharts 6.1.0 drops missing-axis vertices and visually bridges the gap, even with connectNulls=false. Selected missing parameter coordinates therefore produce a technical PARALLEL_MISSING refusal, not a claim of analytical invalidity. Use complete records supplied upstream, or an appropriate view of incomplete observations. Nonfinite coordinates are unsupported; NaN is refused with missing coordinates and infinities are refused by native transport. One owned projected column dataset is shared across native cohort-filter datasets; unused columns are not copied. Internal native row IDs are positional; persistent selection across reordering is not claimed. The installed parameter-ensemble app composes this chart with vi_scatter and public selectors/live replacement, without a second data model. Native axis brushing affects only the parallel chart; it is not advertised as cross-view filtering.}
\examples{
d <- data.frame(draw=c("a","b"),rate=c(.1,.2),capacity=c(100,120),lag=c(2,1))
vi_render(vi_parallel(d,c("rate","capacity","lag"),id="draw"))
}
