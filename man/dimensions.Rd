\name{dimensions}
\alias{dimensions}
\title{dimensions native ECharts configuration}
\description{Typed configuration for PlotEngineField\_dimensions. Omission inherits existing values; explicit NULL clears a value.}
\usage{dimensions(`displayName` = .pe_missing, `name` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{displayName}{Controls the native display name setting of PlotEngineField_dimensions. Native path: displayName. Native declaration: string. Applicable native nodes: DimensionDefinition, DimensionDefinitionLoose. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_dimensions. Native path: name. Native declaration: DimensionName. Applicable native nodes: DimensionDefinition, DimensionDefinitionLoose. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of PlotEngineField_dimensions. Native path: type. Native declaration: DataStoreDimensionType. Literal alternatives: \{"string": ["float", "int", "ordinal", "number", "time"]\}. Other declared type alternatives remain available. Applicable native nodes: DimensionDefinition, DimensionDefinitionLoose. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
