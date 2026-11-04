\name{DimensionDefinitionStyle}
\alias{DimensionDefinitionStyle}
\title{DimensionDefinitionStyle native ECharts configuration}
\description{Typed configuration for DimensionDefinition. Omission inherits existing values; explicit NULL clears a value.}
\usage{DimensionDefinitionStyle(`displayName` = .pe_missing, `name` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{displayName}{Controls the native display name setting of DimensionDefinition. Native path: displayName. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of DimensionDefinition. Native path: name. Native declaration: DimensionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of DimensionDefinition. Native path: type. Native declaration: DataStoreDimensionType. Literal alternatives: \{"string": ["float", "int", "ordinal", "number", "time"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
