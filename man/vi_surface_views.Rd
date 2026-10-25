\name{vi_surface_views}
\alias{vi_surface_views}
\title{Inspect Supplied Regular-Grid Fields and Cross-Sections}
\usage{
vi_surface_views(data, x, y, value, x_values = NULL, y_values = NULL,
 at_x = NULL, at_y = NULL, x_label = x, y_label = y,
 value_label = value, domain = NULL,
 palette = c("#f1f5f9", "#2563eb", "#172554"), metadata = list(), controls = NULL)
}
\arguments{
\item{data}{Supplied table or prepared envelope. One row per supplied grid cell.}
\item{x,y,value}{Distinct numeric coordinate and value columns.}
\item{x_values,y_values}{Ordered equally spaced numeric grid centers. Defaults retain first appearance. Supply the full registry to retain absent cells.}
\item{at_x,at_y}{Supplied centers selecting the vertical and horizontal cross-sections; default first center.}
\item{x_label,y_label,value_label}{Axis and supplied-value labels, including units where appropriate.}
\item{domain}{Two finite display color/value limits. Default supplied finite value range. No values are normalized.}
\item{palette}{Native color palette; diverging colors are useful for signed fields.}
\item{metadata}{Owner metadata for raw tables; prepared metadata is retained.}
\item{controls}{Existing native controls.}
}
\description{A coordinated supplied-field workflow over existing native heatmap and line primitives. It displays selected exact cross-sections without estimating a surface, marginal, conditional distribution, derivative or probability.}
\value{Named list of ordinary vi_chart objects: surface, x_section, y_section. Use vi_board/vi_render or existing public Shiny vi_update_many.}
\details{Grid centers define discrete equally spaced cells, not interpolated contours or filled polygons. Irregular metric grids require a dedicated renderer and are refused. Supplied input order and values are retained in the surface; cross-section order follows the explicit axis registry with original row references in metadata. Absent cells receive null drawing placeholders and NA row references; supplied missing values retain their original row references. Both cause gaps, never invented zeros. Explicit zeros remain values. Duplicate cells are refused rather than aggregated. Native options remain accessible on the returned ordinary charts. This workflow does not claim linked brushing, 3D rendering or automatic inference of statistical meaning.}
\examples{
d <- data.frame(x=c(0,1,0,1),y=c(0,0,1,1),value=c(0,.2,.3,.5))
v <- vi_surface_views(d,"x","y","value",at_x=1,at_y=0)
vi_render(v$surface)
}
