\name{vi_ternary}
\alias{vi_ternary}
\title{Display supplied three-component compositions}
\usage{
vi_ternary(data, a, b, c, id = NULL, labels = c(a, b, c),
  title = "Supplied compositions", color = "#2563eb", point_size = 11,
  grid = TRUE, metadata = list(), native = list(), controls = NULL)
}
\arguments{
\item{data}{Supplied table or existing prepared-data object.}
\item{a,b,c}{Component column names in vertex order: left, right, top.}
\item{id}{Optional supplied identity column; typed values retained in metadata.}
\item{labels}{Three display names in a,b,c order.}
\item{title}{Chart title.}
\item{color}{Point color.}
\item{point_size}{Positive point size in pixels.}
\item{grid}{Show quarter-fraction display guide lines.}
\item{metadata}{Supplied source metadata for raw tables; prepared objects retain theirs.}
\item{native}{Named native ECharts option overrides.}
\item{controls}{Existing VI controls.}
}
\description{Draws already prepared fractional barycentric coordinates through native scatter and straight-line series. Original component values are native tooltip dimensions.}
\details{The caller supplies fractions with a+b+c=1. The visual projection is x=b+c/2 and y=sqrt(3)*c/2. VI does not check closure, normalize, clamp, estimate probabilities or fit mixtures. Finite coordinates are required for faithful placement. Outside-simplex supplied values are not classified as analytically invalid. Display aspect ratio can change with the container; barycentric positions remain the declared affine mapping. No analytical interpolation is implied.}
\value{An ordinary \code{vi_chart}.}
