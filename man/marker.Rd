\name{marker}
\alias{marker}
\title{marker native ECharts configuration}
\description{Typed configuration for PlotEngineField\_marker. Omission inherits existing values; explicit NULL clears a value.}
\usage{marker(`content` = .pe_missing, `renderMode` = .pe_missing, `style` = .pe_missing)}
\arguments{
\item{content}{Controls the native content setting of PlotEngineField_marker. Native path: content. Native declaration: string. Applicable native nodes: RichTextTooltipMarker, TooltipMarker. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{renderMode}{Controls the native render mode setting of PlotEngineField_marker. Native path: renderMode. Native declaration: TooltipRenderMode. Literal alternatives: \{"string": ["html", "richText"]\}. Other declared type alternatives remain available. Applicable native nodes: RichTextTooltipMarker, TooltipMarker. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{style}{Controls the native style setting of PlotEngineField_marker. Native path: style. Native declaration: Dictionary<unknown>. Applicable native nodes: RichTextTooltipMarker, TooltipMarker. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
