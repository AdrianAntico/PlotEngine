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
  `AxisStyle`=.pe_missing,
  `SeriesStyle`=.pe_missing,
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
  `SeriesTooltipStyle`=.pe_missing,
  `UniversalTransitionStyle`=.pe_missing,
  `BarSeriesVariant1BackgroundStyle`=.pe_missing,
  `BarSeriesVariant1BlurStyle`=.pe_missing,
  `BarSeriesVariant1EmphasisStyle`=.pe_missing,
  `BarSeriesLabelStyle`=.pe_missing,
  `BarSeriesVariant1SelectStyle`=.pe_missing,
  `ScatterSeriesVariant1BlurStyle`=.pe_missing,
  `ScatterSeriesVariant1EmphasisStyle`=.pe_missing,
  `ScatterSeriesVariant1SelectStyle`=.pe_missing,
  `GraphSeriesOptionBlurStyle`=.pe_missing,
  `GraphCategoryItemStyle`=.pe_missing,
  `GraphSeriesOptionCircularStyle`=.pe_missing,
  `SeriesLineLabelStyle`=.pe_missing,
  `GraphEdgeItemStyle`=.pe_missing,
  `GraphSeriesOptionEmphasisStyle`=.pe_missing,
  `GraphSeriesOptionForceStyle`=.pe_missing,
  `RoamOptionMixinScaleLimitStyle`=.pe_missing,
  `GraphSeriesOptionSelectStyle`=.pe_missing,
  `CustomSeriesOptionEmphasisStyle`=.pe_missing,
  `LabelStyle`=.pe_missing,
  `CustomSeriesVariant1SelectStyle`=.pe_missing,
  `HeatmapSeriesVariant1BlurStyle`=.pe_missing,
  `HeatmapSeriesVariant1EmphasisStyle`=.pe_missing,
  `HeatmapSeriesVariant1SelectStyle`=.pe_missing,
  `CandlestickSeriesVariant1BlurStyle`=.pe_missing,
  `CandlestickSeriesVariant1EmphasisStyle`=.pe_missing,
  `CandlestickSeriesVariant1SelectStyle`=.pe_missing,
  `PieSeriesVariant1BlurStyle`=.pe_missing,
  `PieSeriesVariant1EmphasisStyle`=.pe_missing,
  `PieItemStyle`=.pe_missing,
  `PieLabelStyle`=.pe_missing,
  `PieLabelLineStyle`=.pe_missing,
  `PieSeriesVariant1SelectStyle`=.pe_missing,
  `SankeySeriesVariant1BlurStyle`=.pe_missing,
  `SankeySeriesVariant1EdgeLabelStyle`=.pe_missing,
  `SankeyEdgeItemStyle`=.pe_missing,
  `SankeySeriesVariant1EmphasisStyle`=.pe_missing,
  `SankeyLevelStyle`=.pe_missing,
  `SankeyNodeItemStyle`=.pe_missing,
  `SankeySeriesVariant1SelectStyle`=.pe_missing,
  `TreeSeriesVariant1BlurStyle`=.pe_missing,
  `TreeSeriesVariant1EmphasisStyle`=.pe_missing,
  `TreeSeriesLeavesStyle`=.pe_missing,
  `TreeSeriesVariant1SelectStyle`=.pe_missing,
  `TreemapSeriesVariant1BlurStyle`=.pe_missing,
  `TreemapSeriesVariant1BreadcrumbStyle`=.pe_missing,
  `TreemapSeriesVariant1EmphasisStyle`=.pe_missing,
  `TreemapSeriesLabelStyle`=.pe_missing,
  `TreemapSeriesLevelStyle`=.pe_missing,
  `TreemapSeriesVariant1SelectStyle`=.pe_missing,
  `SunburstSeriesVariant1BlurStyle`=.pe_missing,
  `SunburstSeriesVariant1EmphasisStyle`=.pe_missing,
  `SunburstLabelStyle`=.pe_missing,
  `SunburstSeriesLevelStyle`=.pe_missing,
  `SunburstSeriesVariant1SelectStyle`=.pe_missing,
  `ParallelSeriesVariant1BlurStyle`=.pe_missing,
  `ParallelSeriesVariant1EmphasisStyle`=.pe_missing,
  `ParallelAxisStyle`=.pe_missing,
  `ParallelSeriesVariant1SelectStyle`=.pe_missing,
  `FunnelSeriesVariant1BlurStyle`=.pe_missing,
  `FunnelSeriesVariant1EmphasisStyle`=.pe_missing,
  `FunnelLabelStyle`=.pe_missing,
  `FunnelSeriesVariant1SelectStyle`=.pe_missing,
  `AnchorStyle`=.pe_missing,
  `GaugeSeriesVariant1AxisLabelStyle`=.pe_missing,
  `GaugeSeriesOptionAxisLineStyle`=.pe_missing,
  `GaugeSeriesOptionAxisTickStyle`=.pe_missing,
  `GaugeSeriesVariant1BlurStyle`=.pe_missing,
  `DetailStyle`=.pe_missing,
  `GaugeSeriesVariant1EmphasisStyle`=.pe_missing,
  `PointerStyle`=.pe_missing,
  `ProgressStyle`=.pe_missing,
  `GaugeSeriesVariant1SelectStyle`=.pe_missing,
  `GaugeSeriesOptionSplitLineStyle`=.pe_missing,
  `TitleVariant1Style`=.pe_missing,
  `BoxplotSeriesVariant1BlurStyle`=.pe_missing,
  `BoxplotSeriesVariant1EmphasisStyle`=.pe_missing,
  `BoxplotSeriesVariant1SelectStyle`=.pe_missing,
  `AreaStyle`=.pe_missing,
  `RadarSeriesVariant1BlurStyle`=.pe_missing,
  `RadarSeriesVariant1EmphasisStyle`=.pe_missing,
  `RadarSeriesVariant1SelectStyle`=.pe_missing,
  `ComponentShadingMixinOptionColorMaterialStyle`=.pe_missing,
  `SeriesOptionEmphasisStyle`=.pe_missing,
  `SurfaceSeriesOptionEquationStyle`=.pe_missing,
  `ComponentShadingMixinOptionHatchingMaterialStyle`=.pe_missing,
  `LambertMaterialStyle`=.pe_missing,
  `SurfaceSeriesOptionParametricEquationStyle`=.pe_missing,
  `RealisticMaterialStyle`=.pe_missing,
  `SeriesOptionSelectStyle`=.pe_missing,
  `SurfaceSeriesOptionWireframeStyle`=.pe_missing,
  `Scatter3DSeriesOptionEmphasisStyle`=.pe_missing,
  `Scatter3DSeriesOptionLabelStyle`=.pe_missing,
  `Bar3DSeriesOptionEmphasisStyle`=.pe_missing,
  `Bar3DSeriesOptionLabelStyle`=.pe_missing,
  `Lines3DSeriesOptionEffectStyle`=.pe_missing,
  `EffectScatterSeriesVariant1BlurStyle`=.pe_missing,
  `EffectScatterSeriesVariant1EmphasisStyle`=.pe_missing,
  `EffectScatterSeriesVariant1SelectStyle`=.pe_missing,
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
  `zlevel`=.pe_missing,
  `backgroundColor`=.pe_missing,
  `baseOption`=.pe_missing,
  `darkMode`=.pe_missing,
  `legacyMinMaxDontInverseAxis`=.pe_missing,
  `legacyViewCoordSysCenterBase`=.pe_missing,
  `options`=.pe_missing,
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
  `nodes`=.pe_missing,
  `preserveAspect`=.pe_missing,
  `preserveAspectAlign`=.pe_missing,
  `preserveAspectVerticalAlign`=.pe_missing,
  `right`=.pe_missing,
  `roam`=.pe_missing,
  `roamTrigger`=.pe_missing,
  `top`=.pe_missing,
  `width`=.pe_missing,
  `zoom`=.pe_missing,
  `blur`=.pe_missing,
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
  `lineStyle`=.pe_missing,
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
  `rippleEffect`=.pe_missing,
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
\item{AxisStyle}{Typed AxisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesStyle}{Typed SeriesStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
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
\item{SeriesTooltipStyle}{Typed SeriesTooltipStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{UniversalTransitionStyle}{Typed UniversalTransitionStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BarSeriesVariant1BackgroundStyle}{Typed BarSeriesVariant1BackgroundStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BarSeriesVariant1BlurStyle}{Typed BarSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BarSeriesVariant1EmphasisStyle}{Typed BarSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BarSeriesLabelStyle}{Typed BarSeriesLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BarSeriesVariant1SelectStyle}{Typed BarSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ScatterSeriesVariant1BlurStyle}{Typed ScatterSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ScatterSeriesVariant1EmphasisStyle}{Typed ScatterSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ScatterSeriesVariant1SelectStyle}{Typed ScatterSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionBlurStyle}{Typed GraphSeriesOptionBlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphCategoryItemStyle}{Typed GraphCategoryItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionCircularStyle}{Typed GraphSeriesOptionCircularStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesLineLabelStyle}{Typed SeriesLineLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphEdgeItemStyle}{Typed GraphEdgeItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionEmphasisStyle}{Typed GraphSeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionForceStyle}{Typed GraphSeriesOptionForceStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RoamOptionMixinScaleLimitStyle}{Typed RoamOptionMixinScaleLimitStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GraphSeriesOptionSelectStyle}{Typed GraphSeriesOptionSelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CustomSeriesOptionEmphasisStyle}{Typed CustomSeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LabelStyle}{Typed LabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CustomSeriesVariant1SelectStyle}{Typed CustomSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{HeatmapSeriesVariant1BlurStyle}{Typed HeatmapSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{HeatmapSeriesVariant1EmphasisStyle}{Typed HeatmapSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{HeatmapSeriesVariant1SelectStyle}{Typed HeatmapSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CandlestickSeriesVariant1BlurStyle}{Typed CandlestickSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CandlestickSeriesVariant1EmphasisStyle}{Typed CandlestickSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{CandlestickSeriesVariant1SelectStyle}{Typed CandlestickSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PieSeriesVariant1BlurStyle}{Typed PieSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PieSeriesVariant1EmphasisStyle}{Typed PieSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PieItemStyle}{Typed PieItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PieLabelStyle}{Typed PieLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PieLabelLineStyle}{Typed PieLabelLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PieSeriesVariant1SelectStyle}{Typed PieSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeySeriesVariant1BlurStyle}{Typed SankeySeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeySeriesVariant1EdgeLabelStyle}{Typed SankeySeriesVariant1EdgeLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeyEdgeItemStyle}{Typed SankeyEdgeItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeySeriesVariant1EmphasisStyle}{Typed SankeySeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeyLevelStyle}{Typed SankeyLevelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeyNodeItemStyle}{Typed SankeyNodeItemStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SankeySeriesVariant1SelectStyle}{Typed SankeySeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreeSeriesVariant1BlurStyle}{Typed TreeSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreeSeriesVariant1EmphasisStyle}{Typed TreeSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreeSeriesLeavesStyle}{Typed TreeSeriesLeavesStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreeSeriesVariant1SelectStyle}{Typed TreeSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreemapSeriesVariant1BlurStyle}{Typed TreemapSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreemapSeriesVariant1BreadcrumbStyle}{Typed TreemapSeriesVariant1BreadcrumbStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreemapSeriesVariant1EmphasisStyle}{Typed TreemapSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreemapSeriesLabelStyle}{Typed TreemapSeriesLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreemapSeriesLevelStyle}{Typed TreemapSeriesLevelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TreemapSeriesVariant1SelectStyle}{Typed TreemapSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SunburstSeriesVariant1BlurStyle}{Typed SunburstSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SunburstSeriesVariant1EmphasisStyle}{Typed SunburstSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SunburstLabelStyle}{Typed SunburstLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SunburstSeriesLevelStyle}{Typed SunburstSeriesLevelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SunburstSeriesVariant1SelectStyle}{Typed SunburstSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ParallelSeriesVariant1BlurStyle}{Typed ParallelSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ParallelSeriesVariant1EmphasisStyle}{Typed ParallelSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ParallelAxisStyle}{Typed ParallelAxisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ParallelSeriesVariant1SelectStyle}{Typed ParallelSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{FunnelSeriesVariant1BlurStyle}{Typed FunnelSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{FunnelSeriesVariant1EmphasisStyle}{Typed FunnelSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{FunnelLabelStyle}{Typed FunnelLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{FunnelSeriesVariant1SelectStyle}{Typed FunnelSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{AnchorStyle}{Typed AnchorStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesVariant1AxisLabelStyle}{Typed GaugeSeriesVariant1AxisLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesOptionAxisLineStyle}{Typed GaugeSeriesOptionAxisLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesOptionAxisTickStyle}{Typed GaugeSeriesOptionAxisTickStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesVariant1BlurStyle}{Typed GaugeSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{DetailStyle}{Typed DetailStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesVariant1EmphasisStyle}{Typed GaugeSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{PointerStyle}{Typed PointerStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ProgressStyle}{Typed ProgressStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesVariant1SelectStyle}{Typed GaugeSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{GaugeSeriesOptionSplitLineStyle}{Typed GaugeSeriesOptionSplitLineStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{TitleVariant1Style}{Typed TitleVariant1Style configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BoxplotSeriesVariant1BlurStyle}{Typed BoxplotSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BoxplotSeriesVariant1EmphasisStyle}{Typed BoxplotSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{BoxplotSeriesVariant1SelectStyle}{Typed BoxplotSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{AreaStyle}{Typed AreaStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RadarSeriesVariant1BlurStyle}{Typed RadarSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RadarSeriesVariant1EmphasisStyle}{Typed RadarSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RadarSeriesVariant1SelectStyle}{Typed RadarSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ComponentShadingMixinOptionColorMaterialStyle}{Typed ComponentShadingMixinOptionColorMaterialStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesOptionEmphasisStyle}{Typed SeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SurfaceSeriesOptionEquationStyle}{Typed SurfaceSeriesOptionEquationStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{ComponentShadingMixinOptionHatchingMaterialStyle}{Typed ComponentShadingMixinOptionHatchingMaterialStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{LambertMaterialStyle}{Typed LambertMaterialStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SurfaceSeriesOptionParametricEquationStyle}{Typed SurfaceSeriesOptionParametricEquationStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{RealisticMaterialStyle}{Typed RealisticMaterialStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SeriesOptionSelectStyle}{Typed SeriesOptionSelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{SurfaceSeriesOptionWireframeStyle}{Typed SurfaceSeriesOptionWireframeStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Scatter3DSeriesOptionEmphasisStyle}{Typed Scatter3DSeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Scatter3DSeriesOptionLabelStyle}{Typed Scatter3DSeriesOptionLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Bar3DSeriesOptionEmphasisStyle}{Typed Bar3DSeriesOptionEmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Bar3DSeriesOptionLabelStyle}{Typed Bar3DSeriesOptionLabelStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{Lines3DSeriesOptionEffectStyle}{Typed Lines3DSeriesOptionEffectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{EffectScatterSeriesVariant1BlurStyle}{Typed EffectScatterSeriesVariant1BlurStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{EffectScatterSeriesVariant1EmphasisStyle}{Typed EffectScatterSeriesVariant1EmphasisStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
\item{EffectScatterSeriesVariant1SelectStyle}{Typed EffectScatterSeriesVariant1SelectStyle configuration. Consult its constructor help for every native property; omission inherits existing values and explicit NULL clears.}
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
\item{backgroundColor}{Canonical native backgroundColor property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{baseOption}{Canonical native baseOption property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{darkMode}{Canonical native darkMode property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyMinMaxDontInverseAxis}{Canonical native legacyMinMaxDontInverseAxis property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{legacyViewCoordSysCenterBase}{Canonical native legacyViewCoordSysCenterBase property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{options}{Canonical native options property; accepted declaration and applicability come from the pinned ECharts authority.}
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
\item{nodes}{Canonical native nodes property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspect}{Canonical native preserveAspect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectAlign}{Canonical native preserveAspectAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{preserveAspectVerticalAlign}{Canonical native preserveAspectVerticalAlign property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{right}{Canonical native right property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roam}{Canonical native roam property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{roamTrigger}{Canonical native roamTrigger property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{top}{Canonical native top property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{width}{Existing host width, in pixels or a supported CSS measure.}
\item{zoom}{Canonical native zoom property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{blur}{Canonical native blur property; accepted declaration and applicability come from the pinned ECharts authority.}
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
\item{lineStyle}{Canonical native lineStyle property; accepted declaration and applicability come from the pinned ECharts authority.}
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
\item{rippleEffect}{Canonical native rippleEffect property; accepted declaration and applicability come from the pinned ECharts authority.}
\item{showEffectOn}{Canonical native showEffectOn property; accepted declaration and applicability come from the pinned ECharts authority.}
}
\value{An editable retained chart/layer/theme, or the existing live operation receipt. R live sends queue work; only an actual browser acknowledgement proves completion.}
\details{Native axes are zero-based. Frame positions remain one-based. Exact series ids or unambiguous names select individual series. Supplied scientific values, source metadata and identities remain with the retained engine. No callbacks are authorized by a saved file.}
\seealso{\code{TitleStyle}, \code{LineStyle}, \code{AxisStyle}, \code{SeriesStyle}}
