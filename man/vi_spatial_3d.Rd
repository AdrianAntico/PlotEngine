\name{vi_spatial_3d}
\alias{vi_points_3d}
\alias{vi_surface_3d}
\alias{vi_path_3d}
\alias{vi_vectors_3d}
\title{Display supplied Cartesian three-dimensional geometry}
\usage{
vi_points_3d(data, x, y, z, color = NULL, size = NULL, id = NULL,
 title = NULL, x_label = x, y_label = y, z_label = z,
 point_size = 10, size_range = c(6, 22), xlim = NULL, ylim = NULL,
 zlim = NULL, native = list(), controls = NULL, metadata = list())
vi_surface_3d(data, x, y, z, color = NULL, title = NULL,
 x_label = x, y_label = y, z_label = z, xlim = NULL, ylim = NULL,
 zlim = NULL, native = list(), controls = NULL, metadata = list())
vi_path_3d(data, x, y, z, path, color = NULL, title = NULL,
 x_label = x, y_label = y, z_label = z, colors = .vi_spatial_palette,
 width = 3, xlim = NULL, ylim = NULL, zlim = NULL,
 native = list(), controls = NULL, metadata = list())
vi_vectors_3d(data, x, y, z, xend, yend, zend, id = NULL,
 title = NULL, x_label = x, y_label = y, z_label = z,
 color = "#1d4e89", width = 2, xlim = NULL, ylim = NULL, zlim = NULL,
 native = list(), controls = NULL, metadata = list())
}
\arguments{
\item{data}{A supplied table or supported scientific data envelope.}
\item{x,y,z}{Names of numeric coordinate columns.}
\item{xend,yend,zend}{Names of supplied vector endpoint columns.}
\item{path}{Column names identifying paths; vertices retain supplied row order.}
\item{color}{For points, surfaces and paths, an optional numeric color column. For vectors, one display color.}
\item{size}{Optional point-size column.}
\item{id}{Optional supplied identity column.}
\item{title}{Optional display title.}
\item{x_label,y_label,z_label}{Axis labels.}
\item{point_size}{Default point size in pixels.}
\item{size_range}{Positive pixel range for a supplied size column; NULL uses the supplied column as pixels.}
\item{xlim,ylim,zlim}{Optional numeric display bounds.}
\item{colors}{Path palette.}
\item{width}{Positive line width.}
\item{native}{Native ECharts option overrides, including JavaScript customization.}
\item{controls}{Existing VI renderer controls.}
\item{metadata}{Supplied metadata retained with the chart.}
}
\value{A native \code{vi_chart}, rendered with \code{vi_render()}.}
\description{Uses the bundled ECharts GL extension for supplied points, rectangular surfaces, ordered paths and vector endpoints. No states, densities, vector fields or statistical estimates are calculated.}
\details{A surface requires a complete rectangular grid with at least two distinct coordinates on each axis. Missing and duplicate cells are refused rather than filled. Surface meshes and path segments are visual connections between supplied vertices, not additional analytical observations. The browser needs WebGL. Native options remain available for camera and presentation customization.}
\examples{
d <- data.frame(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(1, 2, 4, 3))
chart <- vi_surface_3d(d, "x", "y", "z", title = "Supplied surface")
# vi_render(chart)
}
