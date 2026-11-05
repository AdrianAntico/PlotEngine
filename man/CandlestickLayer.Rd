\name{CandlestickLayer}
\alias{CandlestickLayer}
\title{CandlestickLayer}
\description{Create a new CandlestickLayer representation from exact supplied observations.}
\usage{CandlestickLayer(
  `y`=.pe_missing,
  `axis`=0L,
  `id`=.pe_missing,
  `name`=.pe_missing,
  `blur`=.pe_missing,
  `colorLayer`=.pe_missing,
  `emphasis`=.pe_missing,
  `itemStyle`=.pe_missing,
  `label`=.pe_missing,
  `labelLine`=.pe_missing,
  `markArea`=.pe_missing,
  `markLine`=.pe_missing,
  `markPoint`=.pe_missing,
  `select`=.pe_missing,
  `stateAnimation`=.pe_missing,
  `tooltip`=.pe_missing,
  `animation`=.pe_missing,
  `animationDelay`=.pe_missing,
  `animationDelayUpdate`=.pe_missing,
  `animationDuration`=.pe_missing,
  `animationDurationUpdate`=.pe_missing,
  `animationEasing`=.pe_missing,
  `animationEasingUpdate`=.pe_missing,
  `animationThreshold`=.pe_missing,
  `barMaxWidth`=.pe_missing,
  `barMinWidth`=.pe_missing,
  `barWidth`=.pe_missing,
  `blendMode`=.pe_missing,
  `clip`=.pe_missing,
  `color`=.pe_missing,
  `colorBy`=.pe_missing,
  `coord`=.pe_missing,
  `coordinateSystem`=.pe_missing,
  `coordinateSystemUsage`=.pe_missing,
  `cursor`=.pe_missing,
  `dataGroupId`=.pe_missing,
  `hoverLayerThreshold`=.pe_missing,
  `labelLayout`=.pe_missing,
  `large`=.pe_missing,
  `largeThreshold`=.pe_missing,
  `layout`=.pe_missing,
  `legendHoverLink`=.pe_missing,
  `mainType`=.pe_missing,
  `progressive`=.pe_missing,
  `progressiveChunkMode`=.pe_missing,
  `progressiveThreshold`=.pe_missing,
  `selectedMap`=.pe_missing,
  `selectedMode`=.pe_missing,
  `seriesLayoutBy`=.pe_missing,
  `silent`=.pe_missing,
  `sourceHeader`=.pe_missing,
  `universalTransition`=.pe_missing,
  `xAxisId`=.pe_missing,
  `yAxisId`=.pe_missing,
  `z`=.pe_missing,
  `zlevel`=.pe_missing
)}
\arguments{
\item{y}{Ordered supplied column names: open, close, lowest, highest. No quartiles, bounds or values are calculated.}
\item{axis}{Native zero-based value-axis index for this additional series.}
\item{id}{Optional authored stable component identifier.}
\item{name}{Literal name or stable target identity according to this constructor.}
\item{blur}{Typed blur configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{colorLayer}{Typed colorLayer configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{emphasis}{Typed emphasis configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{itemStyle}{Typed itemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{label}{Typed label configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{labelLine}{Typed labelLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markArea}{Typed markArea configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markLine}{Typed markLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markPoint}{Typed markPoint configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{select}{Typed select configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{stateAnimation}{Typed stateAnimation configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{tooltip}{Typed tooltip configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{animation}{Canonical native animation property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelay}{Canonical native animationDelay property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelayUpdate}{Canonical native animationDelayUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDuration}{Canonical native animationDuration property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDurationUpdate}{Canonical native animationDurationUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasing}{Canonical native animationEasing property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasingUpdate}{Canonical native animationEasingUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationThreshold}{Canonical native animationThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barMaxWidth}{Canonical native barMaxWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barMinWidth}{Canonical native barMinWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barWidth}{Canonical native barWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blendMode}{Canonical native blendMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{clip}{Canonical native clip property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{color}{Typed color configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{colorBy}{Canonical native colorBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coord}{Canonical native coord property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystem}{Canonical native coordinateSystem property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystemUsage}{Canonical native coordinateSystemUsage property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{cursor}{Canonical native cursor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{dataGroupId}{Canonical native dataGroupId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{hoverLayerThreshold}{Canonical native hoverLayerThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{labelLayout}{Canonical native labelLayout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{large}{Canonical native large property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{largeThreshold}{Canonical native largeThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{layout}{Canonical native layout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legendHoverLink}{Canonical native legendHoverLink property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{mainType}{Canonical native mainType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressive}{Canonical native progressive property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveChunkMode}{Canonical native progressiveChunkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveThreshold}{Canonical native progressiveThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMap}{Canonical native selectedMap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMode}{Canonical native selectedMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{seriesLayoutBy}{Canonical native seriesLayoutBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{silent}{Canonical native silent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sourceHeader}{Canonical native sourceHeader property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{universalTransition}{Canonical native universalTransition property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{xAxisId}{Canonical native xAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{yAxisId}{Canonical native yAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{z}{Canonical native z property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zlevel}{Canonical native zlevel property; accepted declaration and applicability come from the pinned ECharts authority.}
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{title}, \code{lineStyle}, \code{axis}, \code{series}}
