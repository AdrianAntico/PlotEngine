\name{transform}
\alias{transform}
\title{transform native ECharts configuration}
\description{Typed configuration for PlotEngineField\_transform. Omission inherits existing values; explicit NULL clears a value.}
\usage{transform(`config` = .pe_missing, `print` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{config}{Controls the native config setting of PlotEngineField_transform. Native path: config. Native declaration: DataTransformConfig. Applicable native nodes: DataTransformOption, PipedDataTransformOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{print}{Controls the native print setting of PlotEngineField_transform. Native path: print. Native declaration: boolean. Applicable native nodes: DataTransformOption, PipedDataTransformOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of PlotEngineField_transform. Native path: type. Native declaration: DataTransformType. Applicable native nodes: DataTransformOption, PipedDataTransformOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
