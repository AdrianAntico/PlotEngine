\name{Transitions}
\alias{Transitions}
\title{Transitions}
\description{Create a new Transitions representation from exact supplied observations.}
\usage{Transitions(
  `data`=NULL,
  `transitions`=NULL,
  `id`="id",
  `label`="label",
  `source`="source",
  `target`="target",
  `value`=NULL,
  `x`=NULL,
  `y`=NULL,
  `focus`=NULL,
  `holding`=NULL,
  `populations`=NULL,
  `columns`=2,
  `relationship_id`=NULL,
  `group`=.pe_missing,
  `display`=NULL,
  `keys`=.pe_missing,
  `selection_group`=.pe_missing,
  `theme`="nocturne",
  `width`="100\%",
  `height`=460,
  `aria`=.pe_missing,
  `axisPointer`=.pe_missing,
  `baseOption`=.pe_missing,
  `brush`=.pe_missing,
  `calendar`=.pe_missing,
  `dataZoom`=.pe_missing,
  `geo`=.pe_missing,
  `geo3D`=.pe_missing,
  `globe`=.pe_missing,
  `graphic`=.pe_missing,
  `grid`=.pe_missing,
  `grid3D`=.pe_missing,
  `legend`=.pe_missing,
  `mapbox3D`=.pe_missing,
  `maptalks3D`=.pe_missing,
  `matrix`=.pe_missing,
  `media`=.pe_missing,
  `options`=.pe_missing,
  `parallel`=.pe_missing,
  `polar`=.pe_missing,
  `radar`=.pe_missing,
  `stateAnimation`=.pe_missing,
  `textStyle`=.pe_missing,
  `thumbnail`=.pe_missing,
  `timeline`=.pe_missing,
  `title`=.pe_missing,
  `toolbox`=.pe_missing,
  `tooltip`=.pe_missing,
  `visualMap`=.pe_missing,
  `xAxis3D`=.pe_missing,
  `yAxis3D`=.pe_missing,
  `zAxis3D`=.pe_missing,
  `blur`=.pe_missing,
  `categories`=.pe_missing,
  `circular`=.pe_missing,
  `colorLayer`=.pe_missing,
  `edgeLabel`=.pe_missing,
  `edges`=.pe_missing,
  `emphasis`=.pe_missing,
  `force`=.pe_missing,
  `itemStyle`=.pe_missing,
  `labelLine`=.pe_missing,
  `lineStyle`=.pe_missing,
  `links`=.pe_missing,
  `markArea`=.pe_missing,
  `markLine`=.pe_missing,
  `markPoint`=.pe_missing,
  `nodes`=.pe_missing,
  `scaleLimit`=.pe_missing,
  `select`=.pe_missing,
  `axis`=.pe_missing,
  `series`=.pe_missing,
  `animation`=.pe_missing,
  `animationDelay`=.pe_missing,
  `animationDelayUpdate`=.pe_missing,
  `animationDuration`=.pe_missing,
  `animationDurationUpdate`=.pe_missing,
  `animationEasing`=.pe_missing,
  `animationEasingUpdate`=.pe_missing,
  `animationThreshold`=.pe_missing,
  `autoCurveness`=.pe_missing,
  `blendMode`=.pe_missing,
  `bottom`=.pe_missing,
  `calendarId`=.pe_missing,
  `calendarIndex`=.pe_missing,
  `center`=.pe_missing,
  `color`=.pe_missing,
  `colorBy`=.pe_missing,
  `coord`=.pe_missing,
  `coordinateSystem`=.pe_missing,
  `coordinateSystemUsage`=.pe_missing,
  `cursor`=.pe_missing,
  `dataGroupId`=.pe_missing,
  `draggable`=.pe_missing,
  `edgeSymbol`=.pe_missing,
  `edgeSymbolSize`=.pe_missing,
  `focusNodeAdjacency`=.pe_missing,
  `geoId`=.pe_missing,
  `geoIndex`=.pe_missing,
  `hoverLayerThreshold`=.pe_missing,
  `labelLayout`=.pe_missing,
  `layout`=.pe_missing,
  `left`=.pe_missing,
  `legendHoverLink`=.pe_missing,
  `mainType`=.pe_missing,
  `matrixId`=.pe_missing,
  `matrixIndex`=.pe_missing,
  `nodeScaleRatio`=.pe_missing,
  `polarId`=.pe_missing,
  `polarIndex`=.pe_missing,
  `preserveAspect`=.pe_missing,
  `preserveAspectAlign`=.pe_missing,
  `preserveAspectVerticalAlign`=.pe_missing,
  `progressive`=.pe_missing,
  `progressiveChunkMode`=.pe_missing,
  `progressiveThreshold`=.pe_missing,
  `right`=.pe_missing,
  `roam`=.pe_missing,
  `roamTrigger`=.pe_missing,
  `selectedMap`=.pe_missing,
  `selectedMode`=.pe_missing,
  `seriesLayoutBy`=.pe_missing,
  `silent`=.pe_missing,
  `singleAxisId`=.pe_missing,
  `singleAxisIndex`=.pe_missing,
  `symbol`=.pe_missing,
  `symbolKeepAspect`=.pe_missing,
  `symbolOffset`=.pe_missing,
  `symbolRotate`=.pe_missing,
  `symbolSize`=.pe_missing,
  `top`=.pe_missing,
  `universalTransition`=.pe_missing,
  `xAxisId`=.pe_missing,
  `yAxisId`=.pe_missing,
  `z`=.pe_missing,
  `zlevel`=.pe_missing,
  `zoom`=.pe_missing,
  `backgroundColor`=.pe_missing,
  `darkMode`=.pe_missing,
  `legacyMinMaxDontInverseAxis`=.pe_missing,
  `legacyViewCoordSysCenterBase`=.pe_missing,
  `useUTC`=.pe_missing
)}
\arguments{
\item{data}{Supplied data.table/data.frame observations. In Update this explicitly replaces the retained primary table through its existing compiler; omission leaves observations unchanged. No analytical fitting or implicit aggregation.}
\item{transitions}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{id}{Supplied persistent observation/node identity column; values remain source-owned and are never generated from analytical results.}
\item{label}{Supplied human-readable label column. Labels do not replace persistent identities.}
\item{source}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{target}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{value}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{x}{Supplied X column.}
\item{y}{One or more supplied Y columns, or the family-specific supplied Y role.}
\item{focus}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{holding}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{populations}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{columns}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{relationship\_id}{Optional supplied persistent relationship identity column. Missing or duplicate identities refuse; no analytical relationship is inferred.}
\item{group}{One supplied group column.}
\item{display}{single, grid, tabs or sections. Partitioning requires an explicit group column.}
\item{keys}{Supplied persistent identity columns.}
\item{selection\_group}{Explicit linked-selection group; unrelated identities are never inferred.}
\item{theme}{Built-in theme name or immutable value from Theme.}
\item{width}{Existing host width, in pixels or a supported CSS measure.}
\item{height}{Existing host height, in pixels or a supported CSS measure.}
\item{aria}{Typed aria configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{axisPointer}{Typed axisPointer configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{baseOption}{Typed baseOption configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{brush}{Typed brush configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{calendar}{Typed calendar configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{dataZoom}{Typed dataZoom configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{geo}{Typed geo configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{geo3D}{Typed geo3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{globe}{Typed globe configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{graphic}{Typed graphic configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{grid}{Typed grid configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{grid3D}{Typed grid3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{legend}{Typed legend configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{mapbox3D}{Typed mapbox3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{maptalks3D}{Typed maptalks3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{matrix}{Typed matrix configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{media}{Typed media configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{options}{Typed options configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{parallel}{Typed parallel configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{polar}{Typed polar configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{radar}{Typed radar configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{stateAnimation}{Typed stateAnimation configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{textStyle}{Typed textStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{thumbnail}{Typed thumbnail configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{timeline}{Typed timeline configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{title}{Typed title configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{toolbox}{Typed toolbox configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{tooltip}{Typed tooltip configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{visualMap}{Typed visualMap configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{xAxis3D}{Typed xAxis3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{yAxis3D}{Typed yAxis3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{zAxis3D}{Typed zAxis3D configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{blur}{Typed blur configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{categories}{Typed categories configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{circular}{Typed circular configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{colorLayer}{Typed colorLayer configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{edgeLabel}{Typed edgeLabel configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{edges}{Typed edges configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{emphasis}{Typed emphasis configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{force}{Typed force configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{itemStyle}{Typed itemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{labelLine}{Typed labelLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{lineStyle}{Typed lineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{links}{Typed links configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markArea}{Typed markArea configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markLine}{Typed markLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markPoint}{Typed markPoint configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{nodes}{Typed nodes configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{scaleLimit}{Typed scaleLimit configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{select}{Typed select configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{axis}{Native zero-based value-axis index for this additional series.}
\item{series}{Typed series configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{animation}{Canonical native animation property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelay}{Canonical native animationDelay property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelayUpdate}{Canonical native animationDelayUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDuration}{Canonical native animationDuration property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDurationUpdate}{Canonical native animationDurationUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasing}{Canonical native animationEasing property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasingUpdate}{Canonical native animationEasingUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationThreshold}{Canonical native animationThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{autoCurveness}{Canonical native autoCurveness property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blendMode}{Canonical native blendMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{bottom}{Canonical native bottom property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarId}{Canonical native calendarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarIndex}{Canonical native calendarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{center}{Canonical native center property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{color}{Typed color configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{colorBy}{Canonical native colorBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coord}{Canonical native coord property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystem}{Canonical native coordinateSystem property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystemUsage}{Canonical native coordinateSystemUsage property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{cursor}{Canonical native cursor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{dataGroupId}{Canonical native dataGroupId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{draggable}{Canonical native draggable property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeSymbol}{Canonical native edgeSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeSymbolSize}{Canonical native edgeSymbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{focusNodeAdjacency}{Canonical native focusNodeAdjacency property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geoId}{Canonical native geoId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geoIndex}{Canonical native geoIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{hoverLayerThreshold}{Canonical native hoverLayerThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{labelLayout}{Canonical native labelLayout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{layout}{Canonical native layout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{left}{Canonical native left property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legendHoverLink}{Canonical native legendHoverLink property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{mainType}{Canonical native mainType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixId}{Canonical native matrixId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixIndex}{Canonical native matrixIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeScaleRatio}{Canonical native nodeScaleRatio property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarId}{Canonical native polarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarIndex}{Canonical native polarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspect}{Canonical native preserveAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectAlign}{Canonical native preserveAspectAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectVerticalAlign}{Canonical native preserveAspectVerticalAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressive}{Canonical native progressive property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveChunkMode}{Canonical native progressiveChunkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveThreshold}{Canonical native progressiveThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{right}{Canonical native right property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roam}{Canonical native roam property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roamTrigger}{Canonical native roamTrigger property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMap}{Canonical native selectedMap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMode}{Canonical native selectedMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{seriesLayoutBy}{Canonical native seriesLayoutBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{silent}{Canonical native silent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{singleAxisId}{Canonical native singleAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{singleAxisIndex}{Canonical native singleAxisIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbol}{Canonical native symbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolKeepAspect}{Canonical native symbolKeepAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolOffset}{Canonical native symbolOffset property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolRotate}{Canonical native symbolRotate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolSize}{Canonical native symbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{top}{Canonical native top property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{universalTransition}{Canonical native universalTransition property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{xAxisId}{Canonical native xAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{yAxisId}{Canonical native yAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{z}{Canonical native z property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zlevel}{Canonical native zlevel property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zoom}{Canonical native zoom property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{backgroundColor}{Canonical native backgroundColor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{darkMode}{Canonical native darkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyMinMaxDontInverseAxis}{Canonical native legacyMinMaxDontInverseAxis property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyViewCoordSysCenterBase}{Canonical native legacyViewCoordSysCenterBase property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{useUTC}{Canonical native useUTC property; accepted declaration and applicability come from the pinned ECharts authority.}
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{title}, \code{lineStyle}, \code{axis}, \code{series}}
