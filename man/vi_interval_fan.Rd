\name{vi_interval_fan}
\alias{vi_interval_fan}
\title{Display multiple supplied uncertainty intervals}
\usage{vi_interval_fan(data, x, y, intervals, x_type = c("value", "time"),
 title = NULL, palette = c("#64748b", "#2563eb", "#0e7490"),
 line_color = "#172554", line_width = 2, connect = TRUE,
 native = list(), controls = NULL, metadata = list())}
\arguments{
\item{data}{Supplied table or prepared data with table-qualified uncertainty records.}
\item{x,y}{One supplied coordinate and target column.}
\item{intervals}{Unique supplied interval IDs in back-to-front display order.}
\item{x_type}{Numeric value or admitted time coordinate.}
\item{title}{Chart title.}
\item{palette}{Interval display colors, recycled in supplied order.}
\item{line_color,line_width}{Supplied target line appearance.}
\item{connect}{Draw straight adjacent-row interval bands and target connections; FALSE draws separate endpoint glyphs.}
\item{native}{Explicit native ECharts option overrides.}
\item{controls}{Existing renderer controls.}
\item{metadata}{Supplied metadata for raw tables; prepared input retains its own metadata.}}
\value{An ordinary vi_chart retaining supplied metadata.}
\description{Composes existing uncertainty glyphs for multiple explicitly supplied intervals. No quantiles, estimates, nesting or interval probabilities are calculated.}
\details{The upstream interval kind and level are retained individually. Supplied order is not sorted. Missing endpoints or target values break bands. Select one supplied scenario/group before construction; unrelated series are never connected. Explicitly unselected interval IDs remain in metadata as not displayed. Arbitrary native overrides remain caller responsibility.}
