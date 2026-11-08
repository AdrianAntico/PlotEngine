\encoding{UTF-8}
\name{AxisParams}
\alias{AxisParams}
\title{AxisParams typed configuration}
\description{AxisParams is one container of named axis roles. Each child parameter matches its constructor.}
\usage{AxisParams(`XAxisParams` = .pe_missing, `YAxisParams` = .pe_missing, `AngleAxisParams` = .pe_missing, `RadiusAxisParams` = .pe_missing, `SingleAxisParams` = .pe_missing, `ParallelAxisParams` = .pe_missing, `XAxis3DParams` = .pe_missing, `YAxis3DParams` = .pe_missing, `ZAxis3DParams` = .pe_missing)}
\arguments{
\item{XAxisParams}{One XAxisParams value, or ComponentsParams of XAxisParams when several x axes are required.}
\item{YAxisParams}{One YAxisParams value, or ComponentsParams of YAxisParams.}
\item{AngleAxisParams}{One AngleAxisParams value, or ComponentsParams of AngleAxisParams.}
\item{RadiusAxisParams}{One RadiusAxisParams value, or ComponentsParams of RadiusAxisParams.}
\item{SingleAxisParams}{One SingleAxisParams value, or ComponentsParams of SingleAxisParams.}
\item{ParallelAxisParams}{One ParallelAxisParams value, or ComponentsParams of ParallelAxisParams.}
\item{XAxis3DParams}{One XAxis3DParams value, or ComponentsParams of XAxis3DParams.}
\item{YAxis3DParams}{One YAxis3DParams value, or ComponentsParams of YAxis3DParams.}
\item{ZAxis3DParams}{One ZAxis3DParams value, or ComponentsParams of ZAxis3DParams.}
}
\details{index belongs to the role constructor and is not a native ECharts property. Empty ComponentsParams() of a role retires that role. Chart-level AxisParams is not a ComponentsParams collection.}
\value{An immutable typed configuration value.}
\examples{
AxisParams(
  XAxisParams = XAxisParams(name = "Month"),
  YAxisParams = YAxisParams(name = "Takings")
)
}
\seealso{\code{Update}, \code{Lines}}
