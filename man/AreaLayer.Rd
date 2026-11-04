\name{AreaLayer}
\alias{AreaLayer}
\title{AreaLayer}
\description{Create a new AreaLayer representation from exact supplied observations.}
\usage{AreaLayer(
  `y`=.pe_missing,
  `axis`=0L,
  `id`=.pe_missing,
  `name`=.pe_missing,
  `LineSeriesVariant1AreaStyle`=.pe_missing,
  `LineSeriesVariant1BlurStyle`=.pe_missing,
  `LineSeriesVariant1EmphasisStyle`=.pe_missing,
  `LineEndLabelStyle`=.pe_missing,
  `ItemStyle`=.pe_missing,
  `SeriesLabelStyle`=.pe_missing,
  `LabelLineStyle`=.pe_missing,
  `LineStyle`=.pe_missing,
  `MarkAreaStyle`=.pe_missing,
  `MarkLineStyle`=.pe_missing,
  `MarkPointStyle`=.pe_missing,
  `LineSeriesVariant1SelectStyle`=.pe_missing,
  `AnimationVariant1Style`=.pe_missing,
  `SeriesTooltipStyle`=.pe_missing,
  `UniversalTransitionStyle`=.pe_missing,
  `animation`=.pe_missing,
  `animationDelay`=.pe_missing,
  `animationDelayUpdate`=.pe_missing,
  `animationDuration`=.pe_missing,
  `animationDurationUpdate`=.pe_missing,
  `animationEasing`=.pe_missing,
  `animationEasingUpdate`=.pe_missing,
  `animationThreshold`=.pe_missing,
  `blendMode`=.pe_missing,
  `clip`=.pe_missing,
  `color`=.pe_missing,
  `colorBy`=.pe_missing,
  `colorLayer`=.pe_missing,
  `connectNulls`=.pe_missing,
  `coord`=.pe_missing,
  `coordinateSystem`=.pe_missing,
  `coordinateSystemUsage`=.pe_missing,
  `cursor`=.pe_missing,
  `dataGroupId`=.pe_missing,
  `hoverLayerThreshold`=.pe_missing,
  `labelLayout`=.pe_missing,
  `legendHoverLink`=.pe_missing,
  `mainType`=.pe_missing,
  `polarId`=.pe_missing,
  `polarIndex`=.pe_missing,
  `progressive`=.pe_missing,
  `progressiveChunkMode`=.pe_missing,
  `progressiveThreshold`=.pe_missing,
  `sampling`=.pe_missing,
  `selectedMap`=.pe_missing,
  `selectedMode`=.pe_missing,
  `seriesLayoutBy`=.pe_missing,
  `showAllSymbol`=.pe_missing,
  `showSymbol`=.pe_missing,
  `silent`=.pe_missing,
  `smooth`=.pe_missing,
  `smoothMonotone`=.pe_missing,
  `sourceHeader`=.pe_missing,
  `stack`=.pe_missing,
  `stackOrder`=.pe_missing,
  `stackStrategy`=.pe_missing,
  `step`=.pe_missing,
  `symbol`=.pe_missing,
  `symbolKeepAspect`=.pe_missing,
  `symbolOffset`=.pe_missing,
  `symbolRotate`=.pe_missing,
  `symbolSize`=.pe_missing,
  `triggerEvent`=.pe_missing,
  `triggerLineEvent`=.pe_missing,
  `xAxisId`=.pe_missing,
  `yAxisId`=.pe_missing,
  `z`=.pe_missing,
  `zlevel`=.pe_missing
)}
\arguments{
\item{y}{One or more supplied Y columns, or the family-specific supplied Y role.}
\item{axis}{Native zero-based value-axis index for this additional series.}
\item{id}{Optional authored stable component identifier.}
\item{name}{Literal name or stable target identity according to this constructor.}
\item{LineSeriesVariant1AreaStyle}{Typed LineSeriesVariant1AreaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1BlurStyle}{Typed LineSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1EmphasisStyle}{Typed LineSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineEndLabelStyle}{Typed LineEndLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ItemStyle}{Typed ItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesLabelStyle}{Typed SeriesLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LabelLineStyle}{Typed LabelLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineStyle}{Typed LineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkAreaStyle}{Typed MarkAreaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkLineStyle}{Typed MarkLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkPointStyle}{Typed MarkPointStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1SelectStyle}{Typed LineSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{AnimationVariant1Style}{Typed AnimationVariant1Style configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesTooltipStyle}{Typed SeriesTooltipStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{UniversalTransitionStyle}{Typed UniversalTransitionStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{animation}{Canonical native animation property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelay}{Canonical native animationDelay property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelayUpdate}{Canonical native animationDelayUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDuration}{Canonical native animationDuration property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDurationUpdate}{Canonical native animationDurationUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasing}{Canonical native animationEasing property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasingUpdate}{Canonical native animationEasingUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationThreshold}{Canonical native animationThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blendMode}{Canonical native blendMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{clip}{Canonical native clip property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{color}{Canonical native color property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorBy}{Canonical native colorBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorLayer}{Canonical native colorLayer property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{connectNulls}{Canonical native connectNulls property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coord}{Canonical native coord property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystem}{Canonical native coordinateSystem property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystemUsage}{Canonical native coordinateSystemUsage property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{cursor}{Canonical native cursor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{dataGroupId}{Canonical native dataGroupId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{hoverLayerThreshold}{Canonical native hoverLayerThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{labelLayout}{Canonical native labelLayout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legendHoverLink}{Canonical native legendHoverLink property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{mainType}{Canonical native mainType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarId}{Canonical native polarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarIndex}{Canonical native polarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressive}{Canonical native progressive property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveChunkMode}{Canonical native progressiveChunkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveThreshold}{Canonical native progressiveThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sampling}{Canonical native sampling property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMap}{Canonical native selectedMap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMode}{Canonical native selectedMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{seriesLayoutBy}{Canonical native seriesLayoutBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showAllSymbol}{Canonical native showAllSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showSymbol}{Canonical native showSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{silent}{Canonical native silent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{smooth}{Canonical native smooth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{smoothMonotone}{Canonical native smoothMonotone property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sourceHeader}{Canonical native sourceHeader property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{stack}{Canonical native stack property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{stackOrder}{Canonical native stackOrder property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{stackStrategy}{Canonical native stackStrategy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{step}{Canonical native step property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbol}{Canonical native symbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolKeepAspect}{Canonical native symbolKeepAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolOffset}{Canonical native symbolOffset property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolRotate}{Canonical native symbolRotate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolSize}{Canonical native symbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{triggerEvent}{Canonical native triggerEvent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{triggerLineEvent}{Canonical native triggerLineEvent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{xAxisId}{Canonical native xAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{yAxisId}{Canonical native yAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{z}{Canonical native z property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zlevel}{Canonical native zlevel property; accepted declaration and applicability come from the pinned ECharts authority.}
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{TitleStyle}, \code{LineStyle}, \code{AxisStyle}, \code{SeriesStyle}}
