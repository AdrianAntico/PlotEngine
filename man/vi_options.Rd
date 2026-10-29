\name{vi_options}
\alias{vi_options}
\title{Construct native ECharts options from discoverable paths}
\usage{vi_options(...)}
\arguments{\item{...}{Unique named native paths, such as tooltip.confine or backtick-quoted series[0].lineStyle.width. Component indices are zero based.}}
\description{Object and indexed representations of one node cannot be mixed in one patch. Normalized overlapping paths refuse with \code{VI_OPTIONS} before assembly. Returns an ordinary native option list using the existing configuration path parser. No additional resolver or scientific validation is introduced. Use vi_config_keys and vi_config_schema to discover available native fields. Overlapping paths and unsafe keys refuse.}
\value{A native ECharts option list for native arguments.}
\examples{
vi_options(tooltip.confine=TRUE, `series[0].lineStyle.width`=4)
vi_config_keys("tooltip")
}
