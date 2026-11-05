\name{Tree}
\alias{Tree}
\title{Tree}
\description{Create a new Tree representation from exact supplied observations.}
\usage{Tree(
  `data`=NULL,
  `id`="id",
  `parent`="parent",
  `label`=NULL,
  `value`=NULL,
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
  `colorLayer`=.pe_missing,
  `emphasis`=.pe_missing,
  `itemStyle`=.pe_missing,
  `labelLine`=.pe_missing,
  `leaves`=.pe_missing,
  `lineStyle`=.pe_missing,
  `markArea`=.pe_missing,
  `markLine`=.pe_missing,
  `markPoint`=.pe_missing,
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
  `edgeForkPosition`=.pe_missing,
  `edgeShape`=.pe_missing,
  `expandAndCollapse`=.pe_missing,
  `hoverLayerThreshold`=.pe_missing,
  `initialTreeDepth`=.pe_missing,
  `labelLayout`=.pe_missing,
  `layout`=.pe_missing,
  `left`=.pe_missing,
  `legendHoverLink`=.pe_missing,
  `mainType`=.pe_missing,
  `matrixId`=.pe_missing,
  `matrixIndex`=.pe_missing,
  `nodeScaleRatio`=.pe_missing,
  `orient`=.pe_missing,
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
  `symbol`=.pe_missing,
  `symbolKeepAspect`=.pe_missing,
  `symbolOffset`=.pe_missing,
  `symbolRotate`=.pe_missing,
  `symbolSize`=.pe_missing,
  `top`=.pe_missing,
  `universalTransition`=.pe_missing,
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
\item{id}{Supplied persistent observation/node identity column; values remain source-owned and are never generated from analytical results.}
\item{parent}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{label}{Supplied human-readable label column. Labels do not replace persistent identities.}
\item{value}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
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
\item{colorLayer}{Typed colorLayer configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{emphasis}{Typed emphasis configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{itemStyle}{Typed itemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{labelLine}{Typed labelLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{leaves}{Typed leaves configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{lineStyle}{Typed lineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markArea}{Typed markArea configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markLine}{Typed markLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markPoint}{Typed markPoint configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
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
\item{edgeForkPosition}{Canonical native edgeForkPosition property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeShape}{Canonical native edgeShape property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{expandAndCollapse}{Canonical native expandAndCollapse property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{hoverLayerThreshold}{Canonical native hoverLayerThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{initialTreeDepth}{Canonical native initialTreeDepth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{labelLayout}{Canonical native labelLayout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{layout}{Canonical native layout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{left}{Canonical native left property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legendHoverLink}{Canonical native legendHoverLink property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{mainType}{Canonical native mainType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixId}{Canonical native matrixId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixIndex}{Canonical native matrixIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeScaleRatio}{Canonical native nodeScaleRatio property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{orient}{Canonical native orient property; accepted declaration and applicability come from the pinned ECharts authority.}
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
\item{symbol}{Canonical native symbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolKeepAspect}{Canonical native symbolKeepAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolOffset}{Canonical native symbolOffset property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolRotate}{Canonical native symbolRotate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolSize}{Canonical native symbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{top}{Canonical native top property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{universalTransition}{Canonical native universalTransition property; accepted declaration and applicability come from the pinned ECharts authority.}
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
