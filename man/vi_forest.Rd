\name{vi_forest}
\alias{vi_forest}
\title{Display supplied horizontal effects and intervals}
\usage{vi_forest(data, label, estimate, lower, upper, id = NULL,
 kind = "supplied interval", level = NULL, reference = NULL,
 title = "Supplied effect intervals", x_label = estimate,
 color = "#2563eb", point_size = 9, line_width = 2, xlim = NULL,
 metadata = list(), native = list(), controls = NULL)}
\arguments{
\item{data}{A supplied table or existing prepared-data object.}
\item{label,estimate,lower,upper}{Column names for display labels and supplied numerical coordinates.}
\item{id}{Optional unique supplied row identity column. Labels may repeat.}
\item{kind,level}{Supplied interval description and optional level; no confidence meaning is inferred.}
\item{reference}{Optional explicitly supplied finite reference coordinate. Default NULL draws no reference.}
\item{title,x_label}{Display text.}
\item{color,point_size,line_width}{Ordinary native display settings.}
\item{xlim}{Optional horizontal limits; otherwise supplied coordinates determine the display range.}
\item{metadata}{Upstream metadata for raw input. Prepared input retains existing metadata.}
\item{native,controls}{Existing native option overrides and VI controls.}
}
\description{Supplied identities, when mapped, are shown in point and interval tooltips to distinguish repeated display labels. Draws horizontal supplied endpoints and estimates in original row order through native Cartesian lines and scatter. No pooled estimate, ranking, significance classification, interval estimation or transformation is computed.}
\details{Complete finite endpoint pairs are drawn. Both missing endpoints mean no interval glyph, not zero uncertainty. An ordinary missing estimate retains its row and any supplied interval. One-sided, infinite and NaN coordinates explicitly refuse because this adapter has no open-ended glyph. Labels map to distinct display row positions even when their text repeats. Row identities and supplied metadata are retained; automatic linked entity selection and reordered persistent selection are not asserted by this adapter.}
\value{An ordinary vi_chart using the existing rendering, export and live-update lifecycle.}
