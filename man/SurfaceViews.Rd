\name{SurfaceViews}
\alias{SurfaceViews}
\title{SurfaceViews}
\description{Create a new SurfaceViews representation from exact supplied observations.}
\usage{SurfaceViews(
  `data`=NULL,
  `x`=NULL,
  `y`=NULL,
  `z`=NULL,
  `x_values`=NULL,
  `y_values`=NULL,
  `at_x`=NULL,
  `at_y`=NULL,
  `domain`=NULL,
  `columns`=2,
  `group`=.pe_missing,
  `display`=NULL,
  `keys`=.pe_missing,
  `selection_group`=.pe_missing,
  `theme`="nocturne",
  `width`="100\%",
  `height`=460,
  `AriaStyle`=.pe_missing,
  `AxisPointerStyle`=.pe_missing,
  `BrushStyle`=.pe_missing,
  `CalendarStyle`=.pe_missing,
  `DataZoomStyle`=.pe_missing,
  `GeoStyle`=.pe_missing,
  `Geo3DStyle`=.pe_missing,
  `GlobeStyle`=.pe_missing,
  `GraphicComponentLooseStyle`=.pe_missing,
  `GridStyle`=.pe_missing,
  `Grid3DStyle`=.pe_missing,
  `LegendStyle`=.pe_missing,
  `Mapbox3DStyle`=.pe_missing,
  `Maptalks3DStyle`=.pe_missing,
  `MatrixStyle`=.pe_missing,
  `MediaUnitStyle`=.pe_missing,
  `ParallelCoordinateSystemStyle`=.pe_missing,
  `PolarStyle`=.pe_missing,
  `RadarStyle`=.pe_missing,
  `AnimationVariant1Style`=.pe_missing,
  `TextStyle`=.pe_missing,
  `ThumbnailStyle`=.pe_missing,
  `TimelineStyle`=.pe_missing,
  `TitleStyle`=.pe_missing,
  `ToolboxStyle`=.pe_missing,
  `TooltipStyle`=.pe_missing,
  `VisualMapComponentStyle`=.pe_missing,
  `XAxis3DStyle`=.pe_missing,
  `YAxis3DStyle`=.pe_missing,
  `ZAxis3DStyle`=.pe_missing,
  `SliderDataZoomStyle`=.pe_missing,
  `InsideDataZoomStyle`=.pe_missing,
  `LegendOptionStyle`=.pe_missing,
  `ScrollableLegendStyle`=.pe_missing,
  `TextCommonStyle`=.pe_missing,
  `ContinuousVisualMapStyle`=.pe_missing,
  `PiecewiseVisualMapStyle`=.pe_missing,
  `HeatmapSeriesVariant1BlurStyle`=.pe_missing,
  `HeatmapSeriesVariant1EmphasisStyle`=.pe_missing,
  `ItemStyle`=.pe_missing,
  `SeriesLabelStyle`=.pe_missing,
  `LabelLineStyle`=.pe_missing,
  `MarkAreaStyle`=.pe_missing,
  `MarkLineStyle`=.pe_missing,
  `MarkPointStyle`=.pe_missing,
  `HeatmapSeriesVariant1SelectStyle`=.pe_missing,
  `SeriesTooltipStyle`=.pe_missing,
  `UniversalTransitionStyle`=.pe_missing,
  `LineSeriesVariant1AreaStyle`=.pe_missing,
  `LineSeriesVariant1BlurStyle`=.pe_missing,
  `LineSeriesVariant1EmphasisStyle`=.pe_missing,
  `LineEndLabelStyle`=.pe_missing,
  `LineStyle`=.pe_missing,
  `LineSeriesVariant1SelectStyle`=.pe_missing,
  `AxisStyle`=.pe_missing,
  `SeriesStyle`=.pe_missing,
  `animation`=.pe_missing,
  `animationDelay`=.pe_missing,
  `animationDelayUpdate`=.pe_missing,
  `animationDuration`=.pe_missing,
  `animationDurationUpdate`=.pe_missing,
  `animationEasing`=.pe_missing,
  `animationEasingUpdate`=.pe_missing,
  `animationThreshold`=.pe_missing,
  `blendMode`=.pe_missing,
  `blurSize`=.pe_missing,
  `calendarId`=.pe_missing,
  `calendarIndex`=.pe_missing,
  `color`=.pe_missing,
  `colorBy`=.pe_missing,
  `colorLayer`=.pe_missing,
  `coord`=.pe_missing,
  `coordinateSystem`=.pe_missing,
  `coordinateSystemUsage`=.pe_missing,
  `cursor`=.pe_missing,
  `dataGroupId`=.pe_missing,
  `geoId`=.pe_missing,
  `geoIndex`=.pe_missing,
  `hoverLayerThreshold`=.pe_missing,
  `labelLayout`=.pe_missing,
  `legendHoverLink`=.pe_missing,
  `mainType`=.pe_missing,
  `matrixId`=.pe_missing,
  `matrixIndex`=.pe_missing,
  `maxOpacity`=.pe_missing,
  `minOpacity`=.pe_missing,
  `pointSize`=.pe_missing,
  `progressive`=.pe_missing,
  `progressiveChunkMode`=.pe_missing,
  `progressiveThreshold`=.pe_missing,
  `selectedMap`=.pe_missing,
  `selectedMode`=.pe_missing,
  `seriesLayoutBy`=.pe_missing,
  `silent`=.pe_missing,
  `sourceHeader`=.pe_missing,
  `xAxisId`=.pe_missing,
  `yAxisId`=.pe_missing,
  `zlevel`=.pe_missing,
  `backgroundColor`=.pe_missing,
  `baseOption`=.pe_missing,
  `darkMode`=.pe_missing,
  `legacyMinMaxDontInverseAxis`=.pe_missing,
  `legacyViewCoordSysCenterBase`=.pe_missing,
  `options`=.pe_missing,
  `useUTC`=.pe_missing,
  `clip`=.pe_missing,
  `connectNulls`=.pe_missing,
  `polarId`=.pe_missing,
  `polarIndex`=.pe_missing,
  `sampling`=.pe_missing,
  `showAllSymbol`=.pe_missing,
  `showSymbol`=.pe_missing,
  `smooth`=.pe_missing,
  `smoothMonotone`=.pe_missing,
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
  `triggerLineEvent`=.pe_missing
)}
\arguments{
\item{data}{Supplied data.table/data.frame observations. In Update this explicitly replaces the retained primary table through its existing compiler; omission leaves observations unchanged. No analytical fitting or implicit aggregation.}
\item{x}{Supplied X column.}
\item{y}{One or more supplied Y columns, or the family-specific supplied Y role.}
\item{z}{Canonical native z property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{x\_values}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{y\_values}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{at\_x}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{at\_y}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{domain}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{columns}{Explicit supplied-data role for this chart family; values are retained, never estimated.}
\item{group}{One supplied group column.}
\item{display}{single, grid, tabs or sections. Partitioning requires an explicit group column.}
\item{keys}{Supplied persistent identity columns.}
\item{selection\_group}{Explicit linked-selection group; unrelated identities are never inferred.}
\item{theme}{Built-in theme name or immutable value from Theme.}
\item{width}{Existing host width, in pixels or a supported CSS measure.}
\item{height}{Existing host height, in pixels or a supported CSS measure.}
\item{AriaStyle}{Typed AriaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{AxisPointerStyle}{Typed AxisPointerStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BrushStyle}{Typed BrushStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CalendarStyle}{Typed CalendarStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{DataZoomStyle}{Typed DataZoomStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GeoStyle}{Typed GeoStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Geo3DStyle}{Typed Geo3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GlobeStyle}{Typed GlobeStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphicComponentLooseStyle}{Typed GraphicComponentLooseStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GridStyle}{Typed GridStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Grid3DStyle}{Typed Grid3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LegendStyle}{Typed LegendStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Mapbox3DStyle}{Typed Mapbox3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Maptalks3DStyle}{Typed Maptalks3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MatrixStyle}{Typed MatrixStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MediaUnitStyle}{Typed MediaUnitStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ParallelCoordinateSystemStyle}{Typed ParallelCoordinateSystemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PolarStyle}{Typed PolarStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RadarStyle}{Typed RadarStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{AnimationVariant1Style}{Typed AnimationVariant1Style configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TextStyle}{Typed TextStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ThumbnailStyle}{Typed ThumbnailStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TimelineStyle}{Typed TimelineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TitleStyle}{Typed TitleStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ToolboxStyle}{Typed ToolboxStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TooltipStyle}{Typed TooltipStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{VisualMapComponentStyle}{Typed VisualMapComponentStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{XAxis3DStyle}{Typed XAxis3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{YAxis3DStyle}{Typed YAxis3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ZAxis3DStyle}{Typed ZAxis3DStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SliderDataZoomStyle}{Typed SliderDataZoomStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{InsideDataZoomStyle}{Typed InsideDataZoomStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LegendOptionStyle}{Typed LegendOptionStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ScrollableLegendStyle}{Typed ScrollableLegendStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TextCommonStyle}{Typed TextCommonStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ContinuousVisualMapStyle}{Typed ContinuousVisualMapStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PiecewiseVisualMapStyle}{Typed PiecewiseVisualMapStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{HeatmapSeriesVariant1BlurStyle}{Typed HeatmapSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{HeatmapSeriesVariant1EmphasisStyle}{Typed HeatmapSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ItemStyle}{Typed ItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesLabelStyle}{Typed SeriesLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LabelLineStyle}{Typed LabelLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkAreaStyle}{Typed MarkAreaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkLineStyle}{Typed MarkLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkPointStyle}{Typed MarkPointStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{HeatmapSeriesVariant1SelectStyle}{Typed HeatmapSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesTooltipStyle}{Typed SeriesTooltipStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{UniversalTransitionStyle}{Typed UniversalTransitionStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1AreaStyle}{Typed LineSeriesVariant1AreaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1BlurStyle}{Typed LineSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1EmphasisStyle}{Typed LineSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineEndLabelStyle}{Typed LineEndLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineStyle}{Typed LineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineSeriesVariant1SelectStyle}{Typed LineSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{AxisStyle}{Typed AxisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesStyle}{Typed SeriesStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{animation}{Canonical native animation property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelay}{Canonical native animationDelay property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDelayUpdate}{Canonical native animationDelayUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDuration}{Canonical native animationDuration property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationDurationUpdate}{Canonical native animationDurationUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasing}{Canonical native animationEasing property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationEasingUpdate}{Canonical native animationEasingUpdate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{animationThreshold}{Canonical native animationThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blendMode}{Canonical native blendMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blurSize}{Canonical native blurSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarId}{Canonical native calendarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarIndex}{Canonical native calendarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{color}{Canonical native color property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorBy}{Canonical native colorBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{colorLayer}{Canonical native colorLayer property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coord}{Canonical native coord property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystem}{Canonical native coordinateSystem property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{coordinateSystemUsage}{Canonical native coordinateSystemUsage property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{cursor}{Canonical native cursor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{dataGroupId}{Canonical native dataGroupId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geoId}{Canonical native geoId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{geoIndex}{Canonical native geoIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{hoverLayerThreshold}{Canonical native hoverLayerThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{labelLayout}{Canonical native labelLayout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legendHoverLink}{Canonical native legendHoverLink property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{mainType}{Canonical native mainType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixId}{Canonical native matrixId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixIndex}{Canonical native matrixIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{maxOpacity}{Canonical native maxOpacity property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{minOpacity}{Canonical native minOpacity property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{pointSize}{Canonical native pointSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressive}{Canonical native progressive property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveChunkMode}{Canonical native progressiveChunkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveThreshold}{Canonical native progressiveThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMap}{Canonical native selectedMap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMode}{Canonical native selectedMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{seriesLayoutBy}{Canonical native seriesLayoutBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{silent}{Canonical native silent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sourceHeader}{Canonical native sourceHeader property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{xAxisId}{Canonical native xAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{yAxisId}{Canonical native yAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zlevel}{Canonical native zlevel property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{backgroundColor}{Canonical native backgroundColor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{baseOption}{Canonical native baseOption property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{darkMode}{Canonical native darkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyMinMaxDontInverseAxis}{Canonical native legacyMinMaxDontInverseAxis property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyViewCoordSysCenterBase}{Canonical native legacyViewCoordSysCenterBase property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{options}{Canonical native options property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{useUTC}{Canonical native useUTC property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{clip}{Canonical native clip property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{connectNulls}{Canonical native connectNulls property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarId}{Canonical native polarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarIndex}{Canonical native polarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sampling}{Canonical native sampling property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showAllSymbol}{Canonical native showAllSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showSymbol}{Canonical native showSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{smooth}{Canonical native smooth property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{smoothMonotone}{Canonical native smoothMonotone property; accepted declaration and applicability come from the pinned ECharts authority.}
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
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{TitleStyle}, \code{LineStyle}, \code{AxisStyle}, \code{SeriesStyle}}
