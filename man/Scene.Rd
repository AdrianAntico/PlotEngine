\name{Scene}
\alias{Scene}
\title{Scene}
\description{Create a new Scene representation from exact supplied observations.}
\usage{Scene(
  `data`=NULL,
  `relationships`=NULL,
  `groups`=NULL,
  `annotations`=NULL,
  `relationship_id`=NULL,
  `layout`=NULL,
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
  `CustomSeriesOptionEmphasisStyle`=.pe_missing,
  `ItemStyle`=.pe_missing,
  `LabelStyle`=.pe_missing,
  `LabelLineStyle`=.pe_missing,
  `MarkAreaStyle`=.pe_missing,
  `MarkLineStyle`=.pe_missing,
  `MarkPointStyle`=.pe_missing,
  `CustomSeriesVariant1SelectStyle`=.pe_missing,
  `SeriesTooltipStyle`=.pe_missing,
  `UniversalTransitionStyle`=.pe_missing,
  `GraphSeriesOptionBlurStyle`=.pe_missing,
  `GraphCategoryItemStyle`=.pe_missing,
  `GraphSeriesOptionCircularStyle`=.pe_missing,
  `SeriesLineLabelStyle`=.pe_missing,
  `GraphEdgeItemStyle`=.pe_missing,
  `GraphSeriesOptionEmphasisStyle`=.pe_missing,
  `GraphSeriesOptionForceStyle`=.pe_missing,
  `SeriesLabelStyle`=.pe_missing,
  `LineStyle`=.pe_missing,
  `RoamOptionMixinScaleLimitStyle`=.pe_missing,
  `GraphSeriesOptionSelectStyle`=.pe_missing,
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
  `blur`=.pe_missing,
  `calendarId`=.pe_missing,
  `calendarIndex`=.pe_missing,
  `clip`=.pe_missing,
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
  `itemPayload`=.pe_missing,
  `labelLayout`=.pe_missing,
  `legendHoverLink`=.pe_missing,
  `mainType`=.pe_missing,
  `matrixId`=.pe_missing,
  `matrixIndex`=.pe_missing,
  `polarId`=.pe_missing,
  `polarIndex`=.pe_missing,
  `progressive`=.pe_missing,
  `progressiveChunkMode`=.pe_missing,
  `progressiveThreshold`=.pe_missing,
  `renderItem`=.pe_missing,
  `selectedMap`=.pe_missing,
  `selectedMode`=.pe_missing,
  `seriesLayoutBy`=.pe_missing,
  `silent`=.pe_missing,
  `singleAxisId`=.pe_missing,
  `singleAxisIndex`=.pe_missing,
  `sourceHeader`=.pe_missing,
  `xAxisId`=.pe_missing,
  `yAxisId`=.pe_missing,
  `z`=.pe_missing,
  `zlevel`=.pe_missing,
  `backgroundColor`=.pe_missing,
  `baseOption`=.pe_missing,
  `darkMode`=.pe_missing,
  `legacyMinMaxDontInverseAxis`=.pe_missing,
  `legacyViewCoordSysCenterBase`=.pe_missing,
  `options`=.pe_missing,
  `useUTC`=.pe_missing,
  `autoCurveness`=.pe_missing,
  `bottom`=.pe_missing,
  `center`=.pe_missing,
  `draggable`=.pe_missing,
  `edgeSymbol`=.pe_missing,
  `edgeSymbolSize`=.pe_missing,
  `focusNodeAdjacency`=.pe_missing,
  `left`=.pe_missing,
  `nodeScaleRatio`=.pe_missing,
  `nodes`=.pe_missing,
  `preserveAspect`=.pe_missing,
  `preserveAspectAlign`=.pe_missing,
  `preserveAspectVerticalAlign`=.pe_missing,
  `right`=.pe_missing,
  `roam`=.pe_missing,
  `roamTrigger`=.pe_missing,
  `symbol`=.pe_missing,
  `symbolKeepAspect`=.pe_missing,
  `symbolOffset`=.pe_missing,
  `symbolRotate`=.pe_missing,
  `symbolSize`=.pe_missing,
  `top`=.pe_missing,
  `zoom`=.pe_missing
)}
\arguments{
\item{data}{Supplied data.table/data.frame observations. In Update this explicitly replaces the retained primary table through its existing compiler; omission leaves observations unchanged. No analytical fitting or implicit aggregation.}
\item{relationships}{Supplied directed relationship table; source and target identify existing supplied nodes. Scene also accepts stable relationship id, literal label, width, color and straight/orthogonal/feedback route columns.}
\item{groups}{Supplied Scene group table or records: id, optional label/parent/pad/fill/stroke, and an optional complete x/y/width/height box. Parents must exist and be acyclic. Absent boxes enclose members; this is display geometry only.}
\item{annotations}{Supplied Scene annotation table or records: distinct id, literal text, finite x/y, and optional color. No scientific values are estimated.}
\item{relationship\_id}{Optional supplied persistent relationship identity column. Missing or duplicate identities refuse; no analytical relationship is inferred.}
\item{layout}{Scene: omitted chooses supplied Cartesian centers when complete, otherwise deterministic layered display placement; supplied/none preserve every center; layered uses supplied edges only for display. Explicit force/circular use native graph placement and refuse Scene group boxes and annotations. Display uses its existing named layout specification.}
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
\item{CustomSeriesOptionEmphasisStyle}{Typed CustomSeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ItemStyle}{Typed ItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LabelStyle}{Typed LabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LabelLineStyle}{Typed LabelLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkAreaStyle}{Typed MarkAreaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkLineStyle}{Typed MarkLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{MarkPointStyle}{Typed MarkPointStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CustomSeriesVariant1SelectStyle}{Typed CustomSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesTooltipStyle}{Typed SeriesTooltipStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{UniversalTransitionStyle}{Typed UniversalTransitionStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionBlurStyle}{Typed GraphSeriesOptionBlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphCategoryItemStyle}{Typed GraphCategoryItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionCircularStyle}{Typed GraphSeriesOptionCircularStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesLineLabelStyle}{Typed SeriesLineLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphEdgeItemStyle}{Typed GraphEdgeItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionEmphasisStyle}{Typed GraphSeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionForceStyle}{Typed GraphSeriesOptionForceStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesLabelStyle}{Typed SeriesLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LineStyle}{Typed LineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RoamOptionMixinScaleLimitStyle}{Typed RoamOptionMixinScaleLimitStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionSelectStyle}{Typed GraphSeriesOptionSelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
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
\item{blur}{Canonical native blur property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarId}{Canonical native calendarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{calendarIndex}{Canonical native calendarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{clip}{Canonical native clip property; accepted declaration and applicability come from the pinned ECharts authority.}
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
\item{itemPayload}{Canonical native itemPayload property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{labelLayout}{Canonical native labelLayout property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legendHoverLink}{Canonical native legendHoverLink property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{mainType}{Canonical native mainType property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixId}{Canonical native matrixId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{matrixIndex}{Canonical native matrixIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarId}{Canonical native polarId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{polarIndex}{Canonical native polarIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressive}{Canonical native progressive property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveChunkMode}{Canonical native progressiveChunkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{progressiveThreshold}{Canonical native progressiveThreshold property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{renderItem}{Canonical native renderItem property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMap}{Canonical native selectedMap property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{selectedMode}{Canonical native selectedMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{seriesLayoutBy}{Canonical native seriesLayoutBy property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{silent}{Canonical native silent property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{singleAxisId}{Canonical native singleAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{singleAxisIndex}{Canonical native singleAxisIndex property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{sourceHeader}{Canonical native sourceHeader property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{xAxisId}{Canonical native xAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{yAxisId}{Canonical native yAxisId property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{z}{Canonical native z property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zlevel}{Canonical native zlevel property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{backgroundColor}{Canonical native backgroundColor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{baseOption}{Canonical native baseOption property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{darkMode}{Canonical native darkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyMinMaxDontInverseAxis}{Canonical native legacyMinMaxDontInverseAxis property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyViewCoordSysCenterBase}{Canonical native legacyViewCoordSysCenterBase property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{options}{Canonical native options property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{useUTC}{Canonical native useUTC property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{autoCurveness}{Canonical native autoCurveness property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{bottom}{Canonical native bottom property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{center}{Canonical native center property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{draggable}{Canonical native draggable property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeSymbol}{Canonical native edgeSymbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{edgeSymbolSize}{Canonical native edgeSymbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{focusNodeAdjacency}{Canonical native focusNodeAdjacency property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{left}{Canonical native left property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodeScaleRatio}{Canonical native nodeScaleRatio property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{nodes}{Canonical native nodes property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspect}{Canonical native preserveAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectAlign}{Canonical native preserveAspectAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectVerticalAlign}{Canonical native preserveAspectVerticalAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{right}{Canonical native right property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roam}{Canonical native roam property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roamTrigger}{Canonical native roamTrigger property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbol}{Canonical native symbol property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolKeepAspect}{Canonical native symbolKeepAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolOffset}{Canonical native symbolOffset property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolRotate}{Canonical native symbolRotate property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{symbolSize}{Canonical native symbolSize property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{top}{Canonical native top property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{zoom}{Canonical native zoom property; accepted declaration and applicability come from the pinned ECharts authority.}
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{TitleStyle}, \code{LineStyle}, \code{AxisStyle}, \code{SeriesStyle}}
