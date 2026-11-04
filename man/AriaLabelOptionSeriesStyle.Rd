\name{AriaLabelOptionSeriesStyle}
\alias{AriaLabelOptionSeriesStyle}
\title{AriaLabelOptionSeriesStyle native ECharts configuration}
\description{Typed configuration for AriaLabelOption.series. Omission inherits existing values; explicit NULL clears a value.}
\usage{AriaLabelOptionSeriesStyle(`maxCount` = .pe_missing, `multiple` = .pe_missing, `single` = .pe_missing)}
\arguments{
\item{maxCount}{Controls the native max count setting of AriaLabelOption.series. Native path: maxCount. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{multiple}{Controls the native multiple setting of AriaLabelOption.series. Native path: multiple. Native declaration: \{
            prefix?: string;
            withName?: string;
            withoutName?: string;
            separator?: \{
                middle?: string;
                end?: string;
            \};
        \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{single}{Controls the native single setting of AriaLabelOption.series. Native path: single. Native declaration: \{
            prefix?: string;
            withName?: string;
            withoutName?: string;
        \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
