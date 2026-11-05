\name{multiple}
\alias{multiple}
\title{multiple native ECharts configuration}
\description{Typed configuration for PlotEngineField\_multiple. Omission inherits existing values; explicit NULL clears a value.}
\usage{multiple(`prefix` = .pe_missing, `separator` = .pe_missing, `withName` = .pe_missing, `withoutName` = .pe_missing)}
\arguments{
\item{prefix}{Controls the native prefix setting of PlotEngineField_multiple. Native path: prefix. Native declaration: string. Applicable native nodes: AriaLabelOption.series.multiple. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{separator}{Controls the native separator setting of PlotEngineField_multiple. Native path: separator. Native declaration: \{
                middle?: string;
                end?: string;
            \}. Applicable native nodes: AriaLabelOption.series.multiple. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{withName}{Controls the native with name setting of PlotEngineField_multiple. Native path: withName. Native declaration: string. Applicable native nodes: AriaLabelOption.series.multiple. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{withoutName}{Controls the native without name setting of PlotEngineField_multiple. Native path: withoutName. Native declaration: string. Applicable native nodes: AriaLabelOption.series.multiple. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
