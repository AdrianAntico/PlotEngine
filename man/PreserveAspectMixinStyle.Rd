\name{PreserveAspectMixinStyle}
\alias{PreserveAspectMixinStyle}
\title{PreserveAspectMixinStyle native ECharts configuration}
\description{Typed configuration for PreserveAspectMixin. Omission inherits existing values; explicit NULL clears a value.}
\usage{PreserveAspectMixinStyle(`preserveAspect` = .pe_missing, `preserveAspectAlign` = .pe_missing, `preserveAspectVerticalAlign` = .pe_missing)}
\arguments{
\item{preserveAspect}{Native preserveAspect. Schema types: \code{boolean,string}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{preserveAspectAlign}{Native preserveAspectAlign. Schema types: \code{string}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{preserveAspectVerticalAlign}{Native preserveAspectVerticalAlign. Schema types: \code{string}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
