\name{data_only_option}
\alias{data_only_option}
\title{Native options for supplied intervals and diagnostic coordinates}
\usage{
data_only_option(data, kind = "interval", label = NULL, estimate = NULL,
  lower = NULL, upper = NULL, x = NULL, y = NULL,
  reference = NULL, title = NULL)
}
\arguments{
\item{data}{A data.frame or data.table containing already supplied values.}
\item{kind}{One of interval, residuals, calibration, or roc.}
\item{label,estimate,lower,upper}{Column names for an interval. Estimates may be NA; this omits the point while retaining a complete interval.}
\item{x,y}{Column names for diagnostic coordinates.}
\item{reference}{Optional finite supplied interval reference; no reference is estimated.}
\item{title}{Optional title text.}
}
\value{A native ECharts option list, for use with \code{vi_chart()} or \code{vi_render()}. No formatter or custom renderItem is generated.}
\description{Represents supplied results without fitting, sorting endpoints, or inferring their statistical meaning.}
\details{Complete interval pairs remain in supplied order. An absent endpoint omits the whole segment; a missing estimate omits only its point. Rendered endpoints, estimates, and references participate in the axis domain. NaN and infinity refuse explicitly. Calibration and ROC coordinates must be in [0,1]. The existing Forest API remains the custom-painter alternative.}
\examples{
d <- data.frame(label = c("Estimate", "Bounds only"), estimate = c(2, NA),
                lower = c(1, -20), upper = c(3, 20))
option <- data_only_option(d, label = "label", estimate = "estimate",
                           lower = "lower", upper = "upper")
chart <- vi_chart(option)
}
