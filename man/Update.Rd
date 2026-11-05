\name{Update}
\alias{Update}
\title{Update}
\description{Modify existing retained/live configuration without silently replacing supplied observations.}
\usage{Update(
  chart,
  data=.pe_missing,
  replacement=.pe_missing,
  theme=.pe_missing,
  view=NULL,
  timeout=10,
  replaceMerge=.pe_missing,
  `axis`=.pe_missing,
  `series`=.pe_missing,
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
  `areaStyle`=.pe_missing,
  `blur`=.pe_missing,
  `colorLayer`=.pe_missing,
  `emphasis`=.pe_missing,
  `endLabel`=.pe_missing,
  `itemStyle`=.pe_missing,
  `label`=.pe_missing,
  `labelLine`=.pe_missing,
  `lineStyle`=.pe_missing,
  `markArea`=.pe_missing,
  `markLine`=.pe_missing,
  `markPoint`=.pe_missing,
  `select`=.pe_missing,
  `backgroundStyle`=.pe_missing,
  `categories`=.pe_missing,
  `circular`=.pe_missing,
  `edgeLabel`=.pe_missing,
  `edges`=.pe_missing,
  `force`=.pe_missing,
  `links`=.pe_missing,
  `nodes`=.pe_missing,
  `scaleLimit`=.pe_missing,
  `emptyCircleStyle`=.pe_missing,
  `color`=.pe_missing,
  `levels`=.pe_missing,
  `leaves`=.pe_missing,
  `breadcrumb`=.pe_missing,
  `upperLabel`=.pe_missing,
  `parallelAxisDefault`=.pe_missing,
  `anchor`=.pe_missing,
  `axisLabel`=.pe_missing,
  `axisLine`=.pe_missing,
  `axisTick`=.pe_missing,
  `detail`=.pe_missing,
  `pointer`=.pe_missing,
  `progress`=.pe_missing,
  `splitLine`=.pe_missing,
  `colorMaterial`=.pe_missing,
  `equation`=.pe_missing,
  `hatchingMaterial`=.pe_missing,
  `lambertMaterial`=.pe_missing,
  `parametricEquation`=.pe_missing,
  `realisticMaterial`=.pe_missing,
  `wireframe`=.pe_missing,
  `effect`=.pe_missing,
  `rippleEffect`=.pe_missing,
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
  `colorBy`=.pe_missing,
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
  `universalTransition`=.pe_missing,
  `xAxisId`=.pe_missing,
  `yAxisId`=.pe_missing,
  `z`=.pe_missing,
  `zlevel`=.pe_missing,
  `backgroundColor`=.pe_missing,
  `darkMode`=.pe_missing,
  `legacyMinMaxDontInverseAxis`=.pe_missing,
  `legacyViewCoordSysCenterBase`=.pe_missing,
  `useUTC`=.pe_missing,
  `barCategoryGap`=.pe_missing,
  `barGap`=.pe_missing,
  `barMaxWidth`=.pe_missing,
  `barMinAngle`=.pe_missing,
  `barMinHeight`=.pe_missing,
  `barMinWidth`=.pe_missing,
  `barWidth`=.pe_missing,
  `defaultBarGap`=.pe_missing,
  `large`=.pe_missing,
  `largeThreshold`=.pe_missing,
  `realtimeSort`=.pe_missing,
  `roundCap`=.pe_missing,
  `showBackground`=.pe_missing,
  `calendarId`=.pe_missing,
  `calendarIndex`=.pe_missing,
  `geoId`=.pe_missing,
  `geoIndex`=.pe_missing,
  `matrixId`=.pe_missing,
  `matrixIndex`=.pe_missing,
  `singleAxisId`=.pe_missing,
  `singleAxisIndex`=.pe_missing,
  `autoCurveness`=.pe_missing,
  `bottom`=.pe_missing,
  `center`=.pe_missing,
  `draggable`=.pe_missing,
  `edgeSymbol`=.pe_missing,
  `edgeSymbolSize`=.pe_missing,
  `focusNodeAdjacency`=.pe_missing,
  `height`=.pe_missing,
  `layout`=.pe_missing,
  `left`=.pe_missing,
  `nodeScaleRatio`=.pe_missing,
  `preserveAspect`=.pe_missing,
  `preserveAspectAlign`=.pe_missing,
  `preserveAspectVerticalAlign`=.pe_missing,
  `right`=.pe_missing,
  `roam`=.pe_missing,
  `roamTrigger`=.pe_missing,
  `top`=.pe_missing,
  `width`=.pe_missing,
  `zoom`=.pe_missing,
  `itemPayload`=.pe_missing,
  `renderItem`=.pe_missing,
  `blurSize`=.pe_missing,
  `maxOpacity`=.pe_missing,
  `minOpacity`=.pe_missing,
  `pointSize`=.pe_missing,
  `animationType`=.pe_missing,
  `animationTypeUpdate`=.pe_missing,
  `avoidLabelOverlap`=.pe_missing,
  `clockwise`=.pe_missing,
  `endAngle`=.pe_missing,
  `minAngle`=.pe_missing,
  `minShowLabelAngle`=.pe_missing,
  `padAngle`=.pe_missing,
  `percentPrecision`=.pe_missing,
  `radius`=.pe_missing,
  `roseType`=.pe_missing,
  `selectedOffset`=.pe_missing,
  `showEmptyCircle`=.pe_missing,
  `startAngle`=.pe_missing,
  `stillShowZeroSum`=.pe_missing,
  `layoutIterations`=.pe_missing,
  `nodeAlign`=.pe_missing,
  `nodeGap`=.pe_missing,
  `nodeWidth`=.pe_missing,
  `orient`=.pe_missing,
  `edgeForkPosition`=.pe_missing,
  `edgeShape`=.pe_missing,
  `expandAndCollapse`=.pe_missing,
  `initialTreeDepth`=.pe_missing,
  `childrenVisibleMin`=.pe_missing,
  `clipWindow`=.pe_missing,
  `colorAlpha`=.pe_missing,
  `colorMappingBy`=.pe_missing,
  `colorSaturation`=.pe_missing,
  `drillDownIcon`=.pe_missing,
  `leafDepth`=.pe_missing,
  `nodeClick`=.pe_missing,
  `sort`=.pe_missing,
  `squareRatio`=.pe_missing,
  `visibleMin`=.pe_missing,
  `visualDimension`=.pe_missing,
  `visualMax`=.pe_missing,
  `visualMin`=.pe_missing,
  `zoomToNodeRatio`=.pe_missing,
  `renderLabelForZeroData`=.pe_missing,
  `activeOpacity`=.pe_missing,
  `inactiveOpacity`=.pe_missing,
  `parallelId`=.pe_missing,
  `parallelIndex`=.pe_missing,
  `realtime`=.pe_missing,
  `funnelAlign`=.pe_missing,
  `gap`=.pe_missing,
  `max`=.pe_missing,
  `maxSize`=.pe_missing,
  `min`=.pe_missing,
  `minSize`=.pe_missing,
  `splitNumber`=.pe_missing,
  `boxWidth`=.pe_missing,
  `radarId`=.pe_missing,
  `radarIndex`=.pe_missing,
  `dataShape`=.pe_missing,
  `grid3DIndex`=.pe_missing,
  `parametric`=.pe_missing,
  `shading`=.pe_missing,
  `geo3DIndex`=.pe_missing,
  `globeIndex`=.pe_missing,
  `bevelSize`=.pe_missing,
  `bevelSmoothness`=.pe_missing,
  `minHeight`=.pe_missing,
  `onGridPlane`=.pe_missing,
  `polyline`=.pe_missing,
  `effectType`=.pe_missing,
  `showEffectOn`=.pe_missing
)}
\arguments{
\item{chart}{Existing retained chart, composition or live handle. Constructors never update existing charts.}
\item{data}{Supplied data.table/data.frame observations. In Update this explicitly replaces the retained primary table through its existing compiler; omission leaves observations unchanged. No analytical fitting or implicit aggregation.}
\item{replacement}{Explicit newly constructed retained replacement. Uses the existing structural update lifecycle; never an automatic styling fallback.}
\item{theme}{Built-in theme name or immutable value from Theme.}
\item{view}{Stable panel selector or nested selector path. R uses one-based indices. Omit for shared retained composition styling.}
\item{timeout}{Python live deadline; R sends are asynchronous and State reports browser completion.}
\item{replaceMerge}{Canonical ECharts component names to replace instead of merging. Omitted sibling instances of those components retire; supplied matching ids retain their properties. Explicit NULL or an empty component collection retires all instances. Scientific data/mapping changes still require explicit replacement.}
\item{axis}{Native zero-based value-axis index for this additional series.}
\item{series}{Typed series configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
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
\item{areaStyle}{Typed areaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{blur}{Typed blur configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{colorLayer}{Typed colorLayer configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{emphasis}{Typed emphasis configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{endLabel}{Typed endLabel configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{itemStyle}{Typed itemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{label}{Typed label configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{labelLine}{Typed labelLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{lineStyle}{Typed lineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markArea}{Typed markArea configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markLine}{Typed markLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{markPoint}{Typed markPoint configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{select}{Typed select configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{backgroundStyle}{Typed backgroundStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{categories}{Typed categories configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{circular}{Typed circular configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{edgeLabel}{Typed edgeLabel configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{edges}{Typed edges configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{force}{Typed force configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{links}{Typed links configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{nodes}{Typed nodes configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{scaleLimit}{Typed scaleLimit configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{emptyCircleStyle}{Typed emptyCircleStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{color}{Typed color configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{levels}{Typed levels configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{leaves}{Typed leaves configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{breadcrumb}{Typed breadcrumb configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{upperLabel}{Typed upperLabel configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{parallelAxisDefault}{Typed parallelAxisDefault configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{anchor}{Typed anchor configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{axisLabel}{Typed axisLabel configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{axisLine}{Typed axisLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{axisTick}{Typed axisTick configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{detail}{Typed detail configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{pointer}{Typed pointer configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{progress}{Typed progress configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{splitLine}{Typed splitLine configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{colorMaterial}{Typed colorMaterial configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{equation}{Typed equation configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{hatchingMaterial}{Typed hatchingMaterial configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{lambertMaterial}{Typed lambertMaterial configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{parametricEquation}{Typed parametricEquation configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{realisticMaterial}{Typed realisticMaterial configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{wireframe}{Typed wireframe configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{effect}{Typed effect configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{rippleEffect}{Typed rippleEffect configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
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
\item{colorBy}{Canonical native colorBy property; accepted declaration and applicability come from the pinned ECharts authority.}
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
\item{universalTransition}{Canonical native universalTransition property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{xAxisId}{Canonical native xAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{yAxisId}{Canonical native yAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{z}{Canonical native z property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zlevel}{Canonical native zlevel property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{backgroundColor}{Canonical native backgroundColor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{darkMode}{Canonical native darkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyMinMaxDontInverseAxis}{Canonical native legacyMinMaxDontInverseAxis property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyViewCoordSysCenterBase}{Canonical native legacyViewCoordSysCenterBase property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{useUTC}{Canonical native useUTC property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barCategoryGap}{Canonical native barCategoryGap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barGap}{Canonical native barGap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barMaxWidth}{Canonical native barMaxWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barMinAngle}{Canonical native barMinAngle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barMinHeight}{Canonical native barMinHeight property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barMinWidth}{Canonical native barMinWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{barWidth}{Canonical native barWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{defaultBarGap}{Canonical native defaultBarGap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{large}{Canonical native large property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{largeThreshold}{Canonical native largeThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{realtimeSort}{Canonical native realtimeSort property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roundCap}{Canonical native roundCap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showBackground}{Canonical native showBackground property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarId}{Canonical native calendarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarIndex}{Canonical native calendarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geoId}{Canonical native geoId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geoIndex}{Canonical native geoIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixId}{Canonical native matrixId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixIndex}{Canonical native matrixIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{singleAxisId}{Canonical native singleAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{singleAxisIndex}{Canonical native singleAxisIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{autoCurveness}{Canonical native autoCurveness property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{bottom}{Canonical native bottom property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{center}{Canonical native center property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{draggable}{Canonical native draggable property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeSymbol}{Canonical native edgeSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeSymbolSize}{Canonical native edgeSymbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{focusNodeAdjacency}{Canonical native focusNodeAdjacency property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{height}{Existing host height, in pixels or a supported CSS measure.}
\item{layout}{Canonical native layout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{left}{Canonical native left property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeScaleRatio}{Canonical native nodeScaleRatio property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspect}{Canonical native preserveAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectAlign}{Canonical native preserveAspectAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectVerticalAlign}{Canonical native preserveAspectVerticalAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{right}{Canonical native right property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roam}{Canonical native roam property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roamTrigger}{Canonical native roamTrigger property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{top}{Canonical native top property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{width}{Existing host width, in pixels or a supported CSS measure.}
\item{zoom}{Canonical native zoom property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{itemPayload}{Canonical native itemPayload property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{renderItem}{Canonical native renderItem property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blurSize}{Canonical native blurSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{maxOpacity}{Canonical native maxOpacity property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{minOpacity}{Canonical native minOpacity property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{pointSize}{Canonical native pointSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationType}{Canonical native animationType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationTypeUpdate}{Canonical native animationTypeUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{avoidLabelOverlap}{Canonical native avoidLabelOverlap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{clockwise}{Canonical native clockwise property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{endAngle}{Canonical native endAngle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{minAngle}{Canonical native minAngle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{minShowLabelAngle}{Canonical native minShowLabelAngle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{padAngle}{Canonical native padAngle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{percentPrecision}{Canonical native percentPrecision property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{radius}{Canonical native radius property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roseType}{Canonical native roseType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedOffset}{Canonical native selectedOffset property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showEmptyCircle}{Canonical native showEmptyCircle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{startAngle}{Canonical native startAngle property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{stillShowZeroSum}{Canonical native stillShowZeroSum property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{layoutIterations}{Canonical native layoutIterations property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeAlign}{Canonical native nodeAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeGap}{Canonical native nodeGap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeWidth}{Canonical native nodeWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{orient}{Canonical native orient property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeForkPosition}{Canonical native edgeForkPosition property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeShape}{Canonical native edgeShape property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{expandAndCollapse}{Canonical native expandAndCollapse property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{initialTreeDepth}{Canonical native initialTreeDepth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{childrenVisibleMin}{Canonical native childrenVisibleMin property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{clipWindow}{Canonical native clipWindow property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorAlpha}{Canonical native colorAlpha property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorMappingBy}{Canonical native colorMappingBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorSaturation}{Canonical native colorSaturation property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{drillDownIcon}{Canonical native drillDownIcon property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{leafDepth}{Canonical native leafDepth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeClick}{Canonical native nodeClick property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sort}{Canonical native sort property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{squareRatio}{Canonical native squareRatio property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{visibleMin}{Canonical native visibleMin property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{visualDimension}{Canonical native visualDimension property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{visualMax}{Canonical native visualMax property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{visualMin}{Canonical native visualMin property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zoomToNodeRatio}{Canonical native zoomToNodeRatio property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{renderLabelForZeroData}{Canonical native renderLabelForZeroData property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{activeOpacity}{Canonical native activeOpacity property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{inactiveOpacity}{Canonical native inactiveOpacity property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{parallelId}{Canonical native parallelId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{parallelIndex}{Canonical native parallelIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{realtime}{Canonical native realtime property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{funnelAlign}{Canonical native funnelAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{gap}{Canonical native gap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{max}{Canonical native max property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{maxSize}{Canonical native maxSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{min}{Canonical native min property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{minSize}{Canonical native minSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{splitNumber}{Canonical native splitNumber property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{boxWidth}{Canonical native boxWidth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{radarId}{Canonical native radarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{radarIndex}{Canonical native radarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{dataShape}{Canonical native dataShape property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{grid3DIndex}{Canonical native grid3DIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{parametric}{Canonical native parametric property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{shading}{Canonical native shading property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geo3DIndex}{Canonical native geo3DIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{globeIndex}{Canonical native globeIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{bevelSize}{Canonical native bevelSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{bevelSmoothness}{Canonical native bevelSmoothness property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{minHeight}{Canonical native minHeight property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{onGridPlane}{Canonical native onGridPlane property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polyline}{Canonical native polyline property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{effectType}{Canonical native effectType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showEffectOn}{Canonical native showEffectOn property; accepted declaration and applicability come from the pinned ECharts authority.}
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{title}, \code{lineStyle}, \code{axis}, \code{series}}
