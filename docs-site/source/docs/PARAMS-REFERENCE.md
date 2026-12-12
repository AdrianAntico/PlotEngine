# Typed configuration vocabulary

Every parameter ending in **Params** accepts its identically named constructor (or an explicit ComponentsParams/NamedComponentsParams collection). Ordinary values keep descriptive names. JavaScript-capable arguments end in **JS** and require existing Trust authorization. No generic discovery API or opaque dictionary escape hatch is required.

Use installed R help (`?TitleParams`, `formals(Lines)`) or Python help/signatures (`help(pe.TitleParams)`, `inspect.signature(pe.Lines)`). The native schema remains authoritative for applicability, unions, clearing, targeting and geometry.

## Common configuration families

- Grouped display: DisplayParams, DisplayBreakpointParams, DisplayAspectParams (host layout, not native ECharts options).
- Titles/typography: TitleParams, TextStyleParams, SubtextStyleParams.
- Legend/toolbox/tooltip: LegendParams, ToolboxParams, TooltipParams, FeatureParams.
- Axes/navigation: AxisParams, AxisLabelParams, AxisLineParams, GridParams, DataZoomParams, BrushParams.
- Series/layers/annotations: SeriesParams, LineStyleParams, AreaStyleParams, ItemStyleParams, LabelParams, MarkLineParams, MarkPointParams, MarkAreaParams.
- Conditional color: VisualMapParams, InRangeParams, OutOfRangeParams, ColorParams.
- 3D: Grid3DParams, ViewControlParams, LightParams, PostEffectParams, RealisticMaterialParams, LambertMaterialParams, WireframeParams.

See [DisplayParams and its two typed nested records](DISPLAY-PARAMS.md) for the three host layout constructors.

## Full installed vocabulary

<details>
<summary>All 238 native typed constructors, native contexts and installed help</summary>

| Constructor | Explicit parameters | Native authoring positions |
| --- | --- | --- |
| [FXAAParams](../../../man/FXAAParams.Rd) | 1 | componentPostEffectMixinOption.postEffect.FXAA |
| [SSAOParams](../../../man/SSAOParams.Rd) | 4 | componentPostEffectMixinOption.postEffect.SSAO |
| [AmbientParams](../../../man/AmbientParams.Rd) | 3 | GlobeOption.light.ambient, Grid3DOption.light.ambient, Mapbox3DOption.light.ambient, componentLightMixinOption.light.ambient |
| [AmbientCubemapParams](../../../man/AmbientCubemapParams.Rd) | 4 | GlobeOption.light.ambientCubemap, Grid3DOption.light.ambientCubemap, Mapbox3DOption.light.ambientCubemap, componentLightMixinOption.light.ambientCubemap |
| [AnchorParams](../../../man/AnchorParams.Rd) | 9 | GaugeSeriesOption$1.anchor, GaugeSeriesOption.anchor, SeriesAny.anchor |
| [AngleAxisParams](../../../man/AngleAxisParams.Rd) | 72 | EChartsOption.angleAxis |
| [AreaColorParams](../../../man/AreaColorParams.Rd) | 22 | GeoItemStyleOption.areaColor |
| [AreaSelectStyleParams](../../../man/AreaSelectStyleParams.Rd) | 7 | ParallelAxisOption.areaSelectStyle |
| [AreaStyleParams](../../../man/AreaStyleParams.Rd) | 8 | Grid3DOption.splitArea.areaStyle, LineSeriesOption$1.areaStyle, LineSeriesOption$1.blur.areaStyle, LineSeriesOption$1.emphasis.areaStyle, LineSeriesOption.areaStyle, LineSeriesOption.blur.areaStyle, LineSeriesOption.emphasis.areaStyle, RadarSeriesDataItemOption.areaStyle (and other declared contexts) |
| [AriaParams](../../../man/AriaParams.Rd) | 8 | EChartsOption.aria |
| [AtmosphereParams](../../../man/AtmosphereParams.Rd) | 6 | GlobeOption.atmosphere |
| [AxisParams](../../../man/AxisParams.Rd) | 96 |  |
| [AxisLabelParams](../../../man/AxisLabelParams.Rd) | 68 | AngleAxisOption.axisLabel, AxisBaseOption.axisLabel, AxisBaseOptionCommon.axisLabel, CartesianAxisOption.axisLabel, CategoryAxisBaseOption.axisLabel, GaugeSeriesOption$1.axisLabel, GaugeSeriesOption.axisLabel, Grid3DOption.axisLabel (and other declared contexts) |
| [AxisLineParams](../../../man/AxisLineParams.Rd) | 11 | AngleAxisOption.axisLine, AxisBaseOption.axisLine, AxisBaseOptionCommon.axisLine, CartesianAxisOption.axisLine, CategoryAxisBaseOption.axisLine, GaugeSeriesOption$1.axisLine, GaugeSeriesOption.axisLine, Grid3DOption.axisLine (and other declared contexts) |
| [AxisNameParams](../../../man/AxisNameParams.Rd) | 53 | RadarOption.axisName |
| [AxisPointerParams](../../../man/AxisPointerParams.Rd) | 31 | AngleAxisOption.axisPointer, AxisBaseOption.axisPointer, AxisBaseOptionCommon.axisPointer, CartesianAxisOption.axisPointer, CategoryAxisBaseOption.axisPointer, EChartsOption.axisPointer, Grid3DOption.axisPointer, LogAxisBaseOption.axisPointer (and other declared contexts) |
| [AxisTickParams](../../../man/AxisTickParams.Rd) | 10 | AngleAxisOption.axisTick, AxisBaseOption.axisTick, AxisBaseOptionCommon.axisTick, CartesianAxisOption.axisTick, CategoryAxisBaseOption.axisTick, GaugeSeriesOption$1.axisTick, GaugeSeriesOption.axisTick, Grid3DOption.axisTick (and other declared contexts) |
| [BackgroundColorParams](../../../man/BackgroundColorParams.Rd) | 22 | AxisLabelBaseOption.backgroundColor, AxisLabelOption.backgroundColor, AxisNameTextStyleOption.backgroundColor, AxisPointerOption.label.backgroundColor, Bar3DSeriesOption.label.textStyle.backgroundColor, BarSeriesLabelOption.backgroundColor, CalendarOption.dayLabel.backgroundColor, CalendarOption.monthLabel.backgroundColor (and other declared contexts) |
| [BackgroundStyleParams](../../../man/BackgroundStyleParams.Rd) | 18 | BarSeriesOption$1.backgroundStyle, BarSeriesOption.backgroundStyle, MatrixOption.backgroundStyle, SeriesAny.backgroundStyle |
| [BarParams](../../../man/BarParams.Rd) | 292 | ToolboxMagicTypeFeatureOption.option.bar |
| [BaseOptionParams](../../../man/BaseOptionParams.Rd) | 69 | ECBasicOption.baseOption, EChartsOption.baseOption |
| [BloomParams](../../../man/BloomParams.Rd) | 3 | componentPostEffectMixinOption.postEffect.bloom |
| [BlurParams](../../../man/BlurParams.Rd) | 9 | BarDataItemOption.blur, BarSeriesOption$1.blur, BarSeriesOption.blur, BoxplotDataItemOption.blur, BoxplotSeriesOption$1.blur, BoxplotSeriesOption.blur, CandlestickDataItemOption.blur, CandlestickSeriesOption$1.blur (and other declared contexts) |
| [BodyParams](../../../man/BodyParams.Rd) | 6 | MatrixOption.body |
| [BorderColorParams](../../../man/BorderColorParams.Rd) | 22 | BarItemStyleOption.borderColor, BarSeriesOption$1.backgroundStyle.borderColor, BarSeriesOption.backgroundStyle.borderColor, BorderOptionMixin.borderColor, BreadcrumbItemStyleOption.borderColor, BrushOption.brushStyle.borderColor, CandlestickItemStyleOption.borderColor, ChordItemStyleOption.borderColor (and other declared contexts) |
| [BorderColorDojiParams](../../../man/BorderColorDojiParams.Rd) | 22 | CandlestickItemStyleOption.borderColorDoji |
| [BreadcrumbParams](../../../man/BreadcrumbParams.Rd) | 10 | SeriesAny.breadcrumb, TreemapSeriesOption$1.breadcrumb, TreemapSeriesOption.breadcrumb |
| [BreakAreaParams](../../../man/BreakAreaParams.Rd) | 7 | AngleAxisOption.breakArea, AxisBaseOption.breakArea, AxisBaseOptionCommon.breakArea, CartesianAxisOption.breakArea, CategoryAxisBaseOption.breakArea, LogAxisBaseOption.breakArea, NumericAxisBaseOptionCommon.breakArea, ParallelAxisOption.breakArea (and other declared contexts) |
| [BreakLabelLayoutParams](../../../man/BreakLabelLayoutParams.Rd) | 1 | AngleAxisOption.breakLabelLayout, AxisBaseOption.breakLabelLayout, AxisBaseOptionCommon.breakLabelLayout, CartesianAxisOption.breakLabelLayout, CategoryAxisBaseOption.breakLabelLayout, LogAxisBaseOption.breakLabelLayout, NumericAxisBaseOptionCommon.breakLabelLayout, ParallelAxisOption.breakLabelLayout (and other declared contexts) |
| [BreaksParams](../../../man/BreaksParams.Rd) | 4 | AngleAxisOption.breaks, AxisBaseOption.breaks, AxisBaseOptionCommon.breaks, CartesianAxisOption.breaks, CategoryAxisBaseOption.breaks, LogAxisBaseOption.breaks, NumericAxisBaseOptionCommon.breaks, ParallelAxisOption.breaks (and other declared contexts) |
| [BrushParams](../../../man/BrushParams.Rd) | 55 | EChartsOption.brush, ToolboxComponentOption.feature.brush |
| [BrushStyleParams](../../../man/BrushStyleParams.Rd) | 18 | BrushOption.brushStyle, DataZoomComponentOption.brushStyle, SliderDataZoomOption.brushStyle, ToolboxDataZoomFeatureOption.brushStyle |
| [CalendarParams](../../../man/CalendarParams.Rd) | 23 | EChartsOption.calendar |
| [CategoriesParams](../../../man/CategoriesParams.Rd) | 13 | GraphSeriesOption$1.categories, GraphSeriesOption.categories, SeriesAny.categories |
| [CategorySortInfoParams](../../../man/CategorySortInfoParams.Rd) | 1 | CartesianAxisOption.categorySortInfo, XAXisOption.categorySortInfo, YAXisOption.categorySortInfo |
| [CheckpointStyleParams](../../../man/CheckpointStyleParams.Rd) | 27 | SliderTimelineOption.checkpointStyle, TimelineDataItemOption.checkpointStyle, TimelineDataItemOption.emphasis.checkpointStyle, TimelineOption.checkpointStyle, TimelineOption.emphasis.checkpointStyle |
| [ChildrenParams](../../../man/ChildrenParams.Rd) | 111 | GraphicComponentElementOption.children, GraphicComponentGroupOption.children, GraphicComponentImageOption.children, GraphicComponentLooseOption.children, GraphicComponentTextOption.children, GraphicComponentZRPathOption.children, MatrixDimensionCellLooseOption.children, MatrixDimensionCellOption.children (and other declared contexts) |
| [CircularParams](../../../man/CircularParams.Rd) | 1 | GraphSeriesOption$1.circular, GraphSeriesOption.circular, SeriesAny.circular |
| [ClipPathParams](../../../man/ClipPathParams.Rd) | 63 | GraphicComponentElementOption.clipPath, GraphicComponentGroupOption.clipPath, GraphicComponentImageOption.clipPath, GraphicComponentLooseOption.clipPath, GraphicComponentTextOption.clipPath, GraphicComponentZRPathOption.clipPath |
| [ColorParams](../../../man/ColorParams.Rd) | 22 | AreaStyleOption.color, Bar3DSeriesOption.color, BarItemStyleOption.color, BarSeriesOption$1.backgroundStyle.color, BarSeriesOption$1.color, BarSeriesOption.backgroundStyle.color, BarSeriesOption.color, BaseBarSeriesOption.color (and other declared contexts) |
| [Color0Params](../../../man/Color0Params.Rd) | 22 | CandlestickItemStyleOption.color0 |
| [ColorCorrectionParams](../../../man/ColorCorrectionParams.Rd) | 7 | LinesGLSeriesOption.postEffect.colorCorrection, ScatterGLSeriesOption.postEffect.colorCorrection, componentPostEffectMixinOption.postEffect.colorCorrection |
| [ColorLayerParams](../../../man/ColorLayerParams.Rd) | 22 | Bar3DSeriesOption.colorLayer, BarSeriesOption$1.colorLayer, BarSeriesOption.colorLayer, BaseBarSeriesOption.colorLayer, BoxplotSeriesOption$1.colorLayer, BoxplotSeriesOption.colorLayer, CandlestickSeriesOption$1.colorLayer, CandlestickSeriesOption.colorLayer (and other declared contexts) |
| [ColorMaterialParams](../../../man/ColorMaterialParams.Rd) | 4 | Bar3DSeriesOption.colorMaterial, Geo3DOption.colorMaterial, GlobeOption.colorMaterial, Map3DSeriesOption.colorMaterial, Mapbox3DOption.colorMaterial, Polygons3DSeriesOption.colorMaterial, SurfaceSeriesOption.colorMaterial, componentShadingMixinOption.colorMaterial |
| [ColorStopsParams](../../../man/ColorStopsParams.Rd) | 3 | GradientObject.colorStops, LinearGradientObject.colorStops, RadialGradientObject.colorStops, ZRColor.colorStops |
| [ConnectedBackgroundColorParams](../../../man/ConnectedBackgroundColorParams.Rd) | 22 | ToolboxSaveAsImageFeatureOption.connectedBackgroundColor |
| [ContentColorParams](../../../man/ContentColorParams.Rd) | 22 | ContinuousVisualMapOption.contentColor, PiecewiseVisualMapOption.contentColor, VisualMapComponentOption.contentColor, VisualMapOption.contentColor |
| [ControlStyleParams](../../../man/ControlStyleParams.Rd) | 34 | SliderTimelineOption.controlStyle, TimelineOption.controlStyle, TimelineOption.emphasis.controlStyle |
| [ControllerParams](../../../man/ControllerParams.Rd) | 2 | ContinuousVisualMapOption.controller, PiecewiseVisualMapOption.controller, VisualMapComponentOption.controller, VisualMapOption.controller |
| [CornerParams](../../../man/CornerParams.Rd) | 6 | MatrixOption.corner |
| [CrossStyleParams](../../../man/CrossStyleParams.Rd) | 14 | TooltipOption.axisPointer.crossStyle |
| [DataParams](../../../man/DataParams.Rd) | 128 | AngleAxisOption.data, AriaLabelOption.data, AriaOption.data, AxisBaseOption.data, Bar3DSeriesOption.data, BarSeriesOption$1.data, BarSeriesOption.data, BoxplotSeriesOption$1.data (and other declared contexts) |
| [DataBackgroundParams](../../../man/DataBackgroundParams.Rd) | 2 | DataZoomComponentOption.dataBackground, SliderDataZoomOption.dataBackground |
| [DataViewParams](../../../man/DataViewParams.Rd) | 20 | ToolboxComponentOption.feature.dataView |
| [DataZoomParams](../../../man/DataZoomParams.Rd) | 3 | EChartsOption.dataZoom, ToolboxComponentOption.feature.dataZoom |
| [DatasetParams](../../../man/DatasetParams.Rd) | 22 | EChartsOption.dataset |
| [DayParams](../../../man/DayParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.day |
| [DayLabelParams](../../../man/DayLabelParams.Rd) | 53 | CalendarOption.dayLabel |
| [DecalParams](../../../man/DecalParams.Rd) | 30 | AriaOption.decal, BarItemStyleOption.decal, BarSeriesOption$1.backgroundStyle.decal, BarSeriesOption.backgroundStyle.decal, BreadcrumbItemStyleOption.decal, CandlestickItemStyleOption.decal, ChordItemStyleOption.decal, FunnelDataItemOption.itemStyle.decal (and other declared contexts) |
| [DecalsParams](../../../man/DecalsParams.Rd) | 12 | AriaOption.decal.decals |
| [DefaultItemStyleColorParams](../../../man/DefaultItemStyleColorParams.Rd) | 22 | GeoOption.defaultItemStyleColor |
| [DepthOfFieldParams](../../../man/DepthOfFieldParams.Rd) | 6 | componentPostEffectMixinOption.postEffect.depthOfField |
| [DetailParams](../../../man/DetailParams.Rd) | 55 | GaugeDataItemOption.detail, GaugeSeriesOption$1.detail, GaugeSeriesOption.detail, SeriesAny.detail |
| [DimensionsParams](../../../man/DimensionsParams.Rd) | 3 | BarSeriesOption$1.dimensions, BarSeriesOption.dimensions, BoxplotSeriesOption$1.dimensions, BoxplotSeriesOption.dimensions, CandlestickSeriesOption$1.dimensions, CandlestickSeriesOption.dimensions, CustomSeriesOption$1.dimensions, CustomSeriesOption.dimensions (and other declared contexts) |
| [DividerLineStyleParams](../../../man/DividerLineStyleParams.Rd) | 13 | MatrixDimensionOption.dividerLineStyle |
| [EdgeParams](../../../man/EdgeParams.Rd) | 1 | componentPostEffectMixinOption.postEffect.edge |
| [EdgeLabelParams](../../../man/EdgeLabelParams.Rd) | 54 | ChordSeriesOption$1.edgeLabel, ChordSeriesOption.blur.edgeLabel, ChordSeriesOption.edgeLabel, ChordSeriesOption.emphasis.edgeLabel, ChordSeriesOption.select.edgeLabel, GraphSeriesOption$1.edgeLabel, GraphSeriesOption.blur.edgeLabel, GraphSeriesOption.edgeLabel (and other declared contexts) |
| [EdgesParams](../../../man/EdgesParams.Rd) | 21 | ChordSeriesOption$1.edges, ChordSeriesOption.edges, GraphSeriesOption$1.edges, GraphSeriesOption.edges, SankeySeriesOption$1.edges, SankeySeriesOption.edges, SeriesAny.edges |
| [EffectParams](../../../man/EffectParams.Rd) | 16 | Lines3DSeriesOption.effect, LinesDataItemOption.effect, LinesSeriesOption$1.effect, LinesSeriesOption.effect, SeriesAny.effect |
| [ElementsParams](../../../man/ElementsParams.Rd) | 65 | GraphicComponentLooseOption.elements, GraphicComponentOption.elements |
| [EmphasisParams](../../../man/EmphasisParams.Rd) | 22 | Bar3DSeriesOption.data.emphasis, Bar3DSeriesOption.emphasis, BarDataItemOption.emphasis, BarSeriesOption$1.emphasis, BarSeriesOption.emphasis, BaseBarSeriesOption.emphasis, BoxplotDataItemOption.emphasis, BoxplotSeriesOption$1.emphasis (and other declared contexts) |
| [EmptyCircleStyleParams](../../../man/EmptyCircleStyleParams.Rd) | 18 | PieSeriesOption$1.emptyCircleStyle, PieSeriesOption.emptyCircleStyle, SeriesAny.emptyCircleStyle |
| [EncodeParams](../../../man/EncodeParams.Rd) | 9 | BarSeriesOption$1.encode, BarSeriesOption.encode, BoxplotSeriesOption$1.encode, BoxplotSeriesOption.encode, CandlestickSeriesOption$1.encode, CandlestickSeriesOption.encode, CustomSeriesOption$1.encode, CustomSeriesOption.encode (and other declared contexts) |
| [EndLabelParams](../../../man/EndLabelParams.Rd) | 54 | LineDataItemOption.blur.endLabel, LineDataItemOption.emphasis.endLabel, LineDataItemOption.endLabel, LineDataItemOption.select.endLabel, LineSeriesOption$1.blur.endLabel, LineSeriesOption$1.emphasis.endLabel, LineSeriesOption$1.endLabel, LineSeriesOption$1.select.endLabel (and other declared contexts) |
| [EnterAnimationParams](../../../man/EnterAnimationParams.Rd) | 4 | GraphicComponentElementOption.enterAnimation, GraphicComponentElementOption.shape.enterAnimation, GraphicComponentElementOption.style.enterAnimation, GraphicComponentGroupOption.enterAnimation, GraphicComponentImageOption.enterAnimation, GraphicComponentImageOption.style.enterAnimation, GraphicComponentLooseOption.enterAnimation, GraphicComponentLooseOption.shape.enterAnimation (and other declared contexts) |
| [EnterFromParams](../../../man/EnterFromParams.Rd) | 128 | GraphicComponentElementOption.enterFrom, GraphicComponentElementOption.style.enterFrom, GraphicComponentGroupOption.enterFrom, GraphicComponentImageOption.enterFrom, GraphicComponentImageOption.style.enterFrom, GraphicComponentLooseOption.enterFrom, GraphicComponentLooseOption.style.enterFrom, GraphicComponentTextOption.enterFrom (and other declared contexts) |
| [EquationParams](../../../man/EquationParams.Rd) | 3 | SurfaceSeriesOption.equation |
| [FeatureParams](../../../man/FeatureParams.Rd) | 15 | ToolboxComponentOption.feature, ToolboxOption.feature |
| [FillParams](../../../man/FillParams.Rd) | 22 | GraphicComponentElementOption.style.fill, GraphicComponentLooseOption.style.fill, GraphicComponentZRPathOption.style.fill, PathStyleProps.fill |
| [FillerColorParams](../../../man/FillerColorParams.Rd) | 22 | DataZoomComponentOption.fillerColor, SliderDataZoomOption.fillerColor |
| [FocusParams](../../../man/FocusParams.Rd) | 22 | ChordSeriesOption.emphasis.focus, GraphSeriesOption.emphasis.focus |
| [ForceParams](../../../man/ForceParams.Rd) | 6 | GraphSeriesOption$1.force, GraphSeriesOption.force, SeriesAny.force |
| [ForceAtlas2Params](../../../man/ForceAtlas2Params.Rd) | 15 | GraphGLSeriesOption.forceAtlas2 |
| [FormatterParams](../../../man/FormatterParams.Rd) | 14 | AxisLabelOption.formatter |
| [GeneralParams](../../../man/GeneralParams.Rd) | 2 | AriaLabelOption.general, AriaOption.general |
| [GeoParams](../../../man/GeoParams.Rd) | 65 | EChartsOption.geo |
| [Geo3DParams](../../../man/Geo3DParams.Rd) | 29 | EChartsOption.geo3D |
| [GlobeParams](../../../man/GlobeParams.Rd) | 31 | EChartsOption.globe |
| [GraphicParams](../../../man/GraphicParams.Rd) | 84 | EChartsOption.graphic |
| [GridParams](../../../man/GridParams.Rd) | 37 | EChartsOption.grid |
| [Grid3DParams](../../../man/Grid3DParams.Rd) | 22 | EChartsOption.grid3D |
| [GroundPlaneParams](../../../man/GroundPlaneParams.Rd) | 3 | Geo3DOption.groundPlane, Map3DSeriesOption.groundPlane |
| [HandleParams](../../../man/HandleParams.Rd) | 13 | AxisPointerOption.handle, CommonAxisPointerOption.handle, TooltipOption.axisPointer.handle |
| [HandleLabelParams](../../../man/HandleLabelParams.Rd) | 1 | DataZoomComponentOption.handleLabel, SliderDataZoomOption.emphasis.handleLabel, SliderDataZoomOption.handleLabel |
| [HandleStyleParams](../../../man/HandleStyleParams.Rd) | 18 | ContinuousVisualMapOption.emphasis.handleStyle, ContinuousVisualMapOption.handleStyle, DataZoomComponentOption.handleStyle, SliderDataZoomOption.emphasis.handleStyle, SliderDataZoomOption.handleStyle, VisualMapComponentOption.handleStyle |
| [HatchingMaterialParams](../../../man/HatchingMaterialParams.Rd) | 3 | Bar3DSeriesOption.hatchingMaterial, Geo3DOption.hatchingMaterial, GlobeOption.hatchingMaterial, Map3DSeriesOption.hatchingMaterial, Polygons3DSeriesOption.hatchingMaterial, SurfaceSeriesOption.hatchingMaterial, componentShadingMixinOption.hatchingMaterial |
| [HighlightParams](../../../man/HighlightParams.Rd) | 2 | SunburstSeriesLevelOption.highlight |
| [HourParams](../../../man/HourParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.hour |
| [IconParams](../../../man/IconParams.Rd) | 15 | ToolboxBrushFeatureOption.icon, ToolboxDataZoomFeatureOption.icon, ToolboxMagicTypeFeatureOption.icon |
| [IconStyleParams](../../../man/IconStyleParams.Rd) | 29 | ToolboxBrushFeatureOption.iconStyle, ToolboxComponentOption.iconStyle, ToolboxDataViewFeatureOption.iconStyle, ToolboxDataZoomFeatureOption.iconStyle, ToolboxFeatureOption.emphasis.iconStyle, ToolboxFeatureOption.iconStyle, ToolboxMagicTypeFeatureOption.iconStyle, ToolboxOption.emphasis.iconStyle (and other declared contexts) |
| [InBrushParams](../../../man/InBrushParams.Rd) | 11 | BrushOption.inBrush |
| [InRangeParams](../../../man/InRangeParams.Rd) | 11 | ContinuousVisualMapOption.inRange, PiecewiseVisualMapOption.inRange, VisualMapComponentOption.inRange, VisualMapOption.controller.inRange, VisualMapOption.controller.item.inRange, VisualMapOption.inRange, VisualMapOption.target.inRange |
| [InactiveColorParams](../../../man/InactiveColorParams.Rd) | 22 | ContinuousVisualMapOption.inactiveColor, PiecewiseVisualMapOption.inactiveColor, VisualMapComponentOption.inactiveColor, VisualMapOption.inactiveColor |
| [IndicatorParams](../../../man/IndicatorParams.Rd) | 7 | RadarOption.indicator |
| [IndicatorStyleParams](../../../man/IndicatorStyleParams.Rd) | 18 | ContinuousVisualMapOption.indicatorStyle, VisualMapComponentOption.indicatorStyle |
| [InsideZoomParams](../../../man/InsideZoomParams.Rd) | 40 | EChartsOption.dataZoom |
| [ItemStyleParams](../../../man/ItemStyleParams.Rd) | 33 | AnchorOption.itemStyle, AxisBaseOptionCommon.breakArea.itemStyle, Bar3DSeriesOption.data.emphasis.itemStyle, Bar3DSeriesOption.data.itemStyle, Bar3DSeriesOption.emphasis.itemStyle, Bar3DSeriesOption.itemStyle, BarDataItemOption.blur.itemStyle, BarDataItemOption.emphasis.itemStyle (and other declared contexts) |
| [KeyframeAnimationParams](../../../man/KeyframeAnimationParams.Rd) | 7 | GraphicComponentElementOption.keyframeAnimation, GraphicComponentGroupOption.keyframeAnimation, GraphicComponentImageOption.keyframeAnimation, GraphicComponentLooseOption.keyframeAnimation, GraphicComponentTextOption.keyframeAnimation, GraphicComponentZRPathOption.keyframeAnimation |
| [KeyframesParams](../../../man/KeyframesParams.Rd) | 3 | ElementKeyframeAnimationOption.keyframes |
| [LabelParams](../../../man/LabelParams.Rd) | 67 | AriaOption.label, AxisPointerOption.label, Bar3DSeriesOption.data.emphasis.label, Bar3DSeriesOption.data.label, Bar3DSeriesOption.emphasis.label, Bar3DSeriesOption.label, BarDataItemOption.blur.label, BarDataItemOption.emphasis.label (and other declared contexts) |
| [LabelLayoutParams](../../../man/LabelLayoutParams.Rd) | 16 | Bar3DSeriesOption.labelLayout, BarSeriesOption$1.labelLayout, BarSeriesOption.labelLayout, BaseBarSeriesOption.labelLayout, BoxplotSeriesOption$1.labelLayout, BoxplotSeriesOption.labelLayout, CandlestickSeriesOption$1.labelLayout, CandlestickSeriesOption.labelLayout (and other declared contexts) |
| [LabelLineParams](../../../man/LabelLineParams.Rd) | 8 | Bar3DSeriesOption.labelLine, BarSeriesOption$1.labelLine, BarSeriesOption.labelLine, BaseBarSeriesOption.labelLine, BoxplotSeriesOption$1.labelLine, BoxplotSeriesOption.labelLine, CandlestickSeriesOption$1.labelLine, CandlestickSeriesOption.labelLine (and other declared contexts) |
| [LambertMaterialParams](../../../man/LambertMaterialParams.Rd) | 4 | Bar3DSeriesOption.lambertMaterial, Geo3DOption.lambertMaterial, GlobeOption.lambertMaterial, Map3DSeriesOption.lambertMaterial, Mapbox3DOption.lambertMaterial, Polygons3DSeriesOption.lambertMaterial, SurfaceSeriesOption.lambertMaterial, componentShadingMixinOption.lambertMaterial |
| [LayersParams](../../../man/LayersParams.Rd) | 9 | GlobeOption.layers |
| [LayoutRectParams](../../../man/LayoutRectParams.Rd) | 6 | ElementTextConfig.layoutRect |
| [LeaveAnimationParams](../../../man/LeaveAnimationParams.Rd) | 4 | GraphicComponentElementOption.leaveAnimation, GraphicComponentElementOption.shape.leaveAnimation, GraphicComponentElementOption.style.leaveAnimation, GraphicComponentGroupOption.leaveAnimation, GraphicComponentImageOption.leaveAnimation, GraphicComponentImageOption.style.leaveAnimation, GraphicComponentLooseOption.leaveAnimation, GraphicComponentLooseOption.shape.leaveAnimation (and other declared contexts) |
| [LeaveToParams](../../../man/LeaveToParams.Rd) | 128 | GraphicComponentElementOption.leaveTo, GraphicComponentElementOption.style.leaveTo, GraphicComponentGroupOption.leaveTo, GraphicComponentImageOption.leaveTo, GraphicComponentImageOption.style.leaveTo, GraphicComponentLooseOption.leaveTo, GraphicComponentLooseOption.style.leaveTo, GraphicComponentTextOption.leaveTo (and other declared contexts) |
| [LeavesParams](../../../man/LeavesParams.Rd) | 6 | SeriesAny.leaves, TreeSeriesOption$1.leaves, TreeSeriesOption.leaves |
| [LegendParams](../../../man/LegendParams.Rd) | 78 | EChartsOption.legend |
| [LevelsParams](../../../man/LevelsParams.Rd) | 25 | MatrixDimensionOption.levels, SankeySeriesOption$1.levels, SankeySeriesOption.levels, SeriesAny.levels, SunburstSeriesOption$1.levels, SunburstSeriesOption.levels, TreemapSeriesOption$1.levels, TreemapSeriesOption.levels |
| [LightParams](../../../man/LightParams.Rd) | 3 | Geo3DOption.light, GlobeOption.light, Grid3DOption.light, Map3DSeriesOption.light, Mapbox3DOption.light, Maptalks3DOption.light, componentLightMixinOption.light |
| [LineParams](../../../man/LineParams.Rd) | 292 | ToolboxMagicTypeFeatureOption.option.line |
| [LineStyleParams](../../../man/LineStyleParams.Rd) | 19 | AngleAxisOption.axisTick.lineStyle, AxisBaseOption.axisTick.lineStyle, AxisLineOption.lineStyle, AxisPointerOption.lineStyle, AxisTickOption.lineStyle, CalendarOption.splitLine.lineStyle, CartesianAxisOption.axisTick.lineStyle, CategoryAxisBaseOption.axisTick.lineStyle (and other declared contexts) |
| [LinkParams](../../../man/LinkParams.Rd) | 16 | AxisPointerOption.link, TooltipOption.axisPointer.link |
| [LinksParams](../../../man/LinksParams.Rd) | 21 | ChordSeriesOption$1.links, ChordSeriesOption.links, GraphGLSeriesOption.links, GraphSeriesOption$1.links, GraphSeriesOption.links, SankeySeriesOption$1.links, SankeySeriesOption.links, SeriesAny.links |
| [MagicTypeParams](../../../man/MagicTypeParams.Rd) | 12 | ToolboxComponentOption.feature.magicType |
| [MainParams](../../../man/MainParams.Rd) | 8 | GlobeOption.light.main, Grid3DOption.light.main, Mapbox3DOption.light.main, Maptalks3DOption.light.main, componentLightMixinOption.light.main |
| [Mapbox3DParams](../../../man/Mapbox3DParams.Rd) | 16 | EChartsOption.mapbox3D |
| [Maptalks3DParams](../../../man/Maptalks3DParams.Rd) | 12 | EChartsOption.maptalks3D |
| [MarkAreaParams](../../../man/MarkAreaParams.Rd) | 33 | BarSeriesOption$1.markArea, BoxplotSeriesOption$1.markArea, CandlestickSeriesOption$1.markArea, ChordSeriesOption$1.markArea, CustomSeriesOption$1.markArea, EffectScatterSeriesOption$1.markArea, FunnelSeriesOption$1.markArea, GaugeSeriesOption$1.markArea (and other declared contexts) |
| [MarkLineParams](../../../man/MarkLineParams.Rd) | 38 | BarSeriesOption$1.markLine, BoxplotSeriesOption$1.markLine, CandlestickSeriesOption$1.markLine, ChordSeriesOption$1.markLine, CustomSeriesOption$1.markLine, EffectScatterSeriesOption$1.markLine, FunnelSeriesOption$1.markLine, GaugeSeriesOption$1.markLine (and other declared contexts) |
| [MarkPointParams](../../../man/MarkPointParams.Rd) | 42 | BarSeriesOption$1.markPoint, BoxplotSeriesOption$1.markPoint, CandlestickSeriesOption$1.markPoint, ChordSeriesOption$1.markPoint, CustomSeriesOption$1.markPoint, EffectScatterSeriesOption$1.markPoint, FunnelSeriesOption$1.markPoint, GaugeSeriesOption$1.markPoint (and other declared contexts) |
| [MarkerParams](../../../man/MarkerParams.Rd) | 4 | CallbackDataParams.marker, TooltipPositionCallbackParams.marker |
| [MatrixParams](../../../man/MatrixParams.Rd) | 23 | EChartsOption.matrix |
| [MediaParams](../../../man/MediaParams.Rd) | 2 | ECBasicOption.media, EChartsOption.media |
| [MillisecondParams](../../../man/MillisecondParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.millisecond |
| [MinorSplitLineParams](../../../man/MinorSplitLineParams.Rd) | 2 | AngleAxisOption.minorSplitLine, AxisBaseOption.minorSplitLine, AxisBaseOptionCommon.minorSplitLine, CartesianAxisOption.minorSplitLine, CategoryAxisBaseOption.minorSplitLine, LogAxisBaseOption.minorSplitLine, NumericAxisBaseOptionCommon.minorSplitLine, ParallelAxisOption.minorSplitLine (and other declared contexts) |
| [MinorTickParams](../../../man/MinorTickParams.Rd) | 4 | AngleAxisOption.minorTick, AxisBaseOption.minorTick, AxisBaseOptionCommon.minorTick, CartesianAxisOption.minorTick, CategoryAxisBaseOption.minorTick, LogAxisBaseOption.minorTick, NumericAxisBaseOptionCommon.minorTick, ParallelAxisOption.minorTick (and other declared contexts) |
| [MinuteParams](../../../man/MinuteParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.minute |
| [MonthParams](../../../man/MonthParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.month |
| [MonthLabelParams](../../../man/MonthLabelParams.Rd) | 55 | CalendarOption.monthLabel |
| [MoveHandleStyleParams](../../../man/MoveHandleStyleParams.Rd) | 18 | DataZoomComponentOption.moveHandleStyle, SliderDataZoomOption.emphasis.moveHandleStyle, SliderDataZoomOption.moveHandleStyle |
| [MultipleParams](../../../man/MultipleParams.Rd) | 4 | AriaLabelOption.series.multiple |
| [NameTextStyleParams](../../../man/NameTextStyleParams.Rd) | 42 | AngleAxisOption.nameTextStyle, AxisBaseOption.nameTextStyle, AxisBaseOptionCommon.nameTextStyle, CartesianAxisOption.nameTextStyle, CategoryAxisBaseOption.nameTextStyle, LogAxisBaseOption.nameTextStyle, NumericAxisBaseOptionCommon.nameTextStyle, ParallelAxisOption.nameTextStyle (and other declared contexts) |
| [NameTruncateParams](../../../man/NameTruncateParams.Rd) | 3 | AngleAxisOption.nameTruncate, AxisBaseOption.nameTruncate, AxisBaseOptionCommon.nameTruncate, CartesianAxisOption.nameTruncate, CategoryAxisBaseOption.nameTruncate, LogAxisBaseOption.nameTruncate, NumericAxisBaseOptionCommon.nameTruncate, ParallelAxisOption.nameTruncate (and other declared contexts) |
| [NodesParams](../../../man/NodesParams.Rd) | 29 | ChordSeriesOption$1.nodes, ChordSeriesOption.nodes, GraphSeriesOption$1.nodes, GraphSeriesOption.nodes, SankeySeriesOption$1.nodes, SankeySeriesOption.nodes, SeriesAny.nodes |
| [OptionParams](../../../man/OptionParams.Rd) | 341 | MediaUnit.option, ToolboxMagicTypeFeatureOption.option |
| [OptionsParams](../../../man/OptionsParams.Rd) | 69 | ECBasicOption.options, EChartsOption.options |
| [OutOfBrushParams](../../../man/OutOfBrushParams.Rd) | 11 | BrushOption.outOfBrush |
| [OutOfRangeParams](../../../man/OutOfRangeParams.Rd) | 11 | ContinuousVisualMapOption.outOfRange, PiecewiseVisualMapOption.outOfRange, VisualMapComponentOption.outOfRange, VisualMapOption.controller.item.outOfRange, VisualMapOption.controller.outOfRange, VisualMapOption.outOfRange, VisualMapOption.target.outOfRange |
| [OuterBoundsParams](../../../man/OuterBoundsParams.Rd) | 6 | GridOption.outerBounds |
| [PageIconColorParams](../../../man/PageIconColorParams.Rd) | 22 | LegendComponentOption.pageIconColor, ScrollableLegendOption.pageIconColor |
| [PageIconInactiveColorParams](../../../man/PageIconInactiveColorParams.Rd) | 22 | LegendComponentOption.pageIconInactiveColor, ScrollableLegendOption.pageIconInactiveColor |
| [PageIconsParams](../../../man/PageIconsParams.Rd) | 2 | LegendComponentOption.pageIcons, ScrollableLegendOption.pageIcons |
| [PageTextStyleParams](../../../man/PageTextStyleParams.Rd) | 51 | LegendComponentOption.pageTextStyle, ScrollableLegendOption.pageTextStyle |
| [ParallelParams](../../../man/ParallelParams.Rd) | 30 | EChartsOption.parallel |
| [ParallelAxisParams](../../../man/ParallelAxisParams.Rd) | 71 | EChartsOption.parallelAxis |
| [ParallelAxisDefaultParams](../../../man/ParallelAxisDefaultParams.Rd) | 71 | ParallelCoordinateSystemOption.parallelAxisDefault, ParallelSeriesOption$1.parallelAxisDefault, ParallelSeriesOption.parallelAxisDefault, SeriesAny.parallelAxisDefault |
| [ParametricEquationParams](../../../man/ParametricEquationParams.Rd) | 7 | SurfaceSeriesOption.parametricEquation |
| [ParentOptionParams](../../../man/ParentOptionParams.Rd) | 65 | GraphicComponentElementOption.parentOption, GraphicComponentGroupOption.parentOption, GraphicComponentImageOption.parentOption, GraphicComponentLooseOption.parentOption, GraphicComponentTextOption.parentOption, GraphicComponentZRPathOption.parentOption |
| [PiecesParams](../../../man/PiecesParams.Rd) | 21 | PiecewiseVisualMapOption.pieces, VisualMapComponentOption.pieces |
| [PointerParams](../../../man/PointerParams.Rd) | 9 | GaugeDataItemOption.pointer, GaugeSeriesOption$1.pointer, GaugeSeriesOption.pointer, SeriesAny.pointer |
| [PolarParams](../../../man/PolarParams.Rd) | 15 | EChartsOption.polar |
| [PositionParams](../../../man/PositionParams.Rd) | 6 | CommonTooltipOption.position, MapSeriesOption$1.markArea.tooltip.position, MapSeriesOption$1.markLine.tooltip.position, MapSeriesOption$1.markPoint.tooltip.position, MarkAreaOption.tooltip.position, MarkLineOption.tooltip.position, MarkPointOption.tooltip.position, MarkerOption.tooltip.position (and other declared contexts) |
| [PostEffectParams](../../../man/PostEffectParams.Rd) | 9 | Geo3DOption.postEffect, GlobeOption.postEffect, Grid3DOption.postEffect, LinesGLSeriesOption.postEffect, Map3DSeriesOption.postEffect, Mapbox3DOption.postEffect, Maptalks3DOption.postEffect, ScatterGLSeriesOption.postEffect (and other declared contexts) |
| [ProgressParams](../../../man/ProgressParams.Rd) | 8 | GaugeDataItemOption.progress, GaugeSeriesOption$1.progress, GaugeSeriesOption.progress, SeriesAny.progress, SliderTimelineOption.progress, TimelineDataItemOption.progress, TimelineOption.progress |
| [ProjectionParams](../../../man/ProjectionParams.Rd) | 3 | GeoCommonOptionMixin.projection, GeoOption.projection, MapSeriesOption$1.projection, MapSeriesOption.projection, SeriesAny.projection |
| [QueryParams](../../../man/QueryParams.Rd) | 6 | MediaUnit.query |
| [RadarParams](../../../man/RadarParams.Rd) | 31 | EChartsOption.radar |
| [RadiusAxisParams](../../../man/RadiusAxisParams.Rd) | 69 | EChartsOption.radiusAxis |
| [RealisticMaterialParams](../../../man/RealisticMaterialParams.Rd) | 12 | Bar3DSeriesOption.realisticMaterial, Geo3DOption.realisticMaterial, GlobeOption.realisticMaterial, Map3DSeriesOption.realisticMaterial, Mapbox3DOption.realisticMaterial, Polygons3DSeriesOption.realisticMaterial, SurfaceSeriesOption.realisticMaterial, componentShadingMixinOption.realisticMaterial |
| [RectParams](../../../man/RectParams.Rd) | 6 | TooltipPositionCallback.rect |
| [RegionsParams](../../../man/RegionsParams.Rd) | 10 | Geo3DOption.regions, GeoOption.regions |
| [RestoreParams](../../../man/RestoreParams.Rd) | 9 | ToolboxComponentOption.feature.restore |
| [RichParams](../../../man/RichParams.Rd) | 50 | AxisLabelBaseOption.rich, AxisLabelOption.rich, AxisNameTextStyleOption.rich, AxisPointerOption.label.rich, BarSeriesLabelOption.rich, CalendarOption.dayLabel.rich, CalendarOption.monthLabel.rich, CalendarOption.yearLabel.rich (and other declared contexts) |
| [RippleEffectParams](../../../man/RippleEffectParams.Rd) | 6 | EffectScatterDataItemOption.rippleEffect, EffectScatterSeriesOption$1.rippleEffect, EffectScatterSeriesOption.rippleEffect, SeriesAny.rippleEffect |
| [SaveAsImageParams](../../../man/SaveAsImageParams.Rd) | 18 | ToolboxComponentOption.feature.saveAsImage |
| [ScaleLimitParams](../../../man/ScaleLimitParams.Rd) | 2 | ChordSeriesOption$1.scaleLimit, ChordSeriesOption.scaleLimit, GeoCommonOptionMixin.scaleLimit, GeoOption.scaleLimit, GraphSeriesOption$1.scaleLimit, GraphSeriesOption.scaleLimit, MapSeriesOption$1.scaleLimit, MapSeriesOption.scaleLimit (and other declared contexts) |
| [ScreenSpaceAmbientOcclusionParams](../../../man/ScreenSpaceAmbientOcclusionParams.Rd) | 4 | componentPostEffectMixinOption.postEffect.screenSpaceAmbientOcclusion |
| [ScreenSpaceReflectionParams](../../../man/ScreenSpaceReflectionParams.Rd) | 3 | componentPostEffectMixinOption.postEffect.screenSpaceReflection |
| [SecondParams](../../../man/SecondParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.second |
| [SelectParams](../../../man/SelectParams.Rd) | 10 | Bar3DSeriesOption.select, BarDataItemOption.select, BarSeriesOption$1.select, BarSeriesOption.select, BaseBarSeriesOption.select, BoxplotDataItemOption.select, BoxplotSeriesOption$1.select, BoxplotSeriesOption.select (and other declared contexts) |
| [SelectedDataBackgroundParams](../../../man/SelectedDataBackgroundParams.Rd) | 2 | DataZoomComponentOption.selectedDataBackground, SliderDataZoomOption.selectedDataBackground |
| [SelectorParams](../../../man/SelectorParams.Rd) | 3 | LegendComponentOption.selector, LegendOption.selector, ScrollableLegendOption.selector |
| [SelectorLabelParams](../../../man/SelectorLabelParams.Rd) | 51 | LegendComponentOption.selectorLabel, LegendOption.emphasis.selectorLabel, LegendOption.selectorLabel, ScrollableLegendOption.selectorLabel |
| [SeparatorParams](../../../man/SeparatorParams.Rd) | 2 | AriaLabelOption.data.separator, AriaLabelOption.series.multiple.separator |
| [SeriesParams](../../../man/SeriesParams.Rd) | 296 | AriaLabelOption.series, AriaOption.series, EChartsOption.series |
| [SeriesDataIndicesParams](../../../man/SeriesDataIndicesParams.Rd) | 4 | AxisPointerOption.seriesDataIndices, CommonAxisPointerOption.seriesDataIndices, TooltipOption.axisPointer.seriesDataIndices |
| [SeriesIndexParams](../../../man/SeriesIndexParams.Rd) | 4 | ToolboxMagicTypeFeatureOption.seriesIndex |
| [SeriesTargetsParams](../../../man/SeriesTargetsParams.Rd) | 4 | ContinuousVisualMapOption.seriesTargets, PiecewiseVisualMapOption.seriesTargets, VisualMapComponentOption.seriesTargets, VisualMapOption.seriesTargets |
| [ShadowStyleParams](../../../man/ShadowStyleParams.Rd) | 7 | AxisPointerOption.shadowStyle, CommonAxisPointerOption.shadowStyle, TooltipOption.axisPointer.shadowStyle |
| [ShapeParams](../../../man/ShapeParams.Rd) | 8 | GraphicComponentElementOption.shape, GraphicComponentLooseOption.shape, GraphicComponentZRPathOption.shape |
| [SingleParams](../../../man/SingleParams.Rd) | 3 | AriaLabelOption.series.single |
| [SingleAxisParams](../../../man/SingleAxisParams.Rd) | 80 | EChartsOption.singleAxis |
| [SizeParams](../../../man/SizeParams.Rd) | 6 | TooltipPositionCallback.size |
| [SliderZoomParams](../../../man/SliderZoomParams.Rd) | 69 | EChartsOption.dataZoom |
| [SourceParams](../../../man/SourceParams.Rd) | 7 | DatasetOption.source |
| [SplitAreaParams](../../../man/SplitAreaParams.Rd) | 4 | AngleAxisOption.splitArea, AxisBaseOption.splitArea, AxisBaseOptionCommon.splitArea, CartesianAxisOption.splitArea, CategoryAxisBaseOption.splitArea, Grid3DOption.splitArea, LogAxisBaseOption.splitArea, NumericAxisBaseOptionCommon.splitArea (and other declared contexts) |
| [SplitLineParams](../../../man/SplitLineParams.Rd) | 8 | AngleAxisOption.splitLine, AxisBaseOption.splitLine, AxisBaseOptionCommon.splitLine, CalendarOption.splitLine, CartesianAxisOption.splitLine, CategoryAxisBaseOption.splitLine, GaugeSeriesOption$1.splitLine, GaugeSeriesOption.splitLine (and other declared contexts) |
| [StackParams](../../../man/StackParams.Rd) | 292 | ToolboxMagicTypeFeatureOption.option.stack |
| [StateAnimationParams](../../../man/StateAnimationParams.Rd) | 18 | Bar3DSeriesOption.stateAnimation, BarSeriesOption$1.stateAnimation, BarSeriesOption.stateAnimation, BaseBarSeriesOption.stateAnimation, BoxplotSeriesOption$1.stateAnimation, BoxplotSeriesOption.stateAnimation, CandlestickSeriesOption$1.stateAnimation, CandlestickSeriesOption.stateAnimation (and other declared contexts) |
| [StatesParams](../../../man/StatesParams.Rd) | 66 | Path.states, ZRText.states |
| [StrokeParams](../../../man/StrokeParams.Rd) | 22 | GraphicComponentElementOption.style.stroke, GraphicComponentLooseOption.style.stroke, GraphicComponentZRPathOption.style.stroke, PathStyleProps.stroke |
| [StyleParams](../../../man/StyleParams.Rd) | 72 | GraphicComponentElementOption.style, GraphicComponentImageOption.style, GraphicComponentLooseOption.style, GraphicComponentTextOption.style, GraphicComponentZRPathOption.style, ImageProps.style, PathProps.style, PathState.style (and other declared contexts) |
| [SubtextStyleParams](../../../man/SubtextStyleParams.Rd) | 51 | TitleOption.subtextStyle |
| [SvgElementParams](../../../man/SvgElementParams.Rd) | 6 | PatternObject.svgElement, SVGPatternObject.svgElement, ZRColor.svgElement |
| [TargetParams](../../../man/TargetParams.Rd) | 2 | ContinuousVisualMapOption.target, PiecewiseVisualMapOption.target, VisualMapComponentOption.target, VisualMapOption.target |
| [TemporalSuperSamplingParams](../../../man/TemporalSuperSamplingParams.Rd) | 1 | Geo3DOption.temporalSuperSampling, GlobeOption.temporalSuperSampling, Grid3DOption.temporalSuperSampling, Map3DSeriesOption.temporalSuperSampling, Mapbox3DOption.temporalSuperSampling, Maptalks3DOption.temporalSuperSampling, componentPostEffectMixinOption.temporalSuperSampling |
| [TextBackgroundColorParams](../../../man/TextBackgroundColorParams.Rd) | 2 | IconStyle.textBackgroundColor |
| [TextConfigParams](../../../man/TextConfigParams.Rd) | 14 | GraphicComponentElementOption.textConfig, GraphicComponentGroupOption.textConfig, GraphicComponentImageOption.textConfig, GraphicComponentLooseOption.textConfig, GraphicComponentTextOption.textConfig, GraphicComponentZRPathOption.textConfig, GroupProps.textConfig, ImageProps.textConfig (and other declared contexts) |
| [TextContentParams](../../../man/TextContentParams.Rd) | 62 | GraphicComponentElementOption.textContent, GraphicComponentGroupOption.textContent, GraphicComponentImageOption.textContent, GraphicComponentLooseOption.textContent, GraphicComponentTextOption.textContent, GraphicComponentZRPathOption.textContent |
| [TextStyleParams](../../../man/TextStyleParams.Rd) | 53 | AngleAxisOption.data.textStyle, Bar3DSeriesOption.data.emphasis.label.textStyle, Bar3DSeriesOption.data.label.textStyle, Bar3DSeriesOption.emphasis.label.textStyle, Bar3DSeriesOption.label.textStyle, BreadcrumbItemStyleOption.textStyle, CommonTooltipOption.textStyle, ContinuousVisualMapOption.textStyle (and other declared contexts) |
| [ThumbnailParams](../../../man/ThumbnailParams.Rd) | 25 | EChartsOption.thumbnail |
| [TimelineParams](../../../man/TimelineParams.Rd) | 52 | ECBasicOption.timeline, ECUnitOption.timeline, EChartsOption.timeline |
| [TitleParams](../../../man/TitleParams.Rd) | 106 | EChartsOption.title, GaugeDataItemOption.title, GaugeSeriesOption$1.title, GaugeSeriesOption.title, SeriesAny.title, ToolboxBrushFeatureOption.title, ToolboxDataZoomFeatureOption.title, ToolboxMagicTypeFeatureOption.title |
| [ToolboxParams](../../../man/ToolboxParams.Rd) | 41 | EChartsOption.toolbox |
| [ToolboxZoomParams](../../../man/ToolboxZoomParams.Rd) | 15 | ToolboxComponentOption.feature.dataZoom |
| [TooltipParams](../../../man/TooltipParams.Rd) | 50 | AngleAxisOption.tooltip, AxisBaseOption.tooltip, AxisBaseOptionCommon.tooltip, BarSeriesOption$1.tooltip, BoxplotSeriesOption$1.tooltip, CandlestickSeriesOption$1.tooltip, CartesianAxisOption.tooltip, CategoryAxisBaseOption.tooltip (and other declared contexts) |
| [TransformParams](../../../man/TransformParams.Rd) | 3 | DatasetOption.transform |
| [UParams](../../../man/UParams.Rd) | 3 | SurfaceSeriesOption.parametricEquation.u |
| [UniversalTransitionParams](../../../man/UniversalTransitionParams.Rd) | 4 | Bar3DSeriesOption.universalTransition, BarSeriesOption$1.universalTransition, BarSeriesOption.universalTransition, BaseBarSeriesOption.universalTransition, BoxplotSeriesOption$1.universalTransition, BoxplotSeriesOption.universalTransition, CandlestickSeriesOption$1.universalTransition, CandlestickSeriesOption.universalTransition (and other declared contexts) |
| [UpdateAnimationParams](../../../man/UpdateAnimationParams.Rd) | 4 | GraphicComponentElementOption.shape.updateAnimation, GraphicComponentElementOption.style.updateAnimation, GraphicComponentElementOption.updateAnimation, GraphicComponentGroupOption.updateAnimation, GraphicComponentImageOption.style.updateAnimation, GraphicComponentImageOption.updateAnimation, GraphicComponentLooseOption.shape.updateAnimation, GraphicComponentLooseOption.style.updateAnimation (and other declared contexts) |
| [UpperLabelParams](../../../man/UpperLabelParams.Rd) | 54 | SeriesAny.upperLabel, TreemapSeriesLevelOption.blur.upperLabel, TreemapSeriesLevelOption.emphasis.upperLabel, TreemapSeriesLevelOption.select.upperLabel, TreemapSeriesLevelOption.upperLabel, TreemapSeriesNodeItemOption.blur.upperLabel, TreemapSeriesNodeItemOption.emphasis.upperLabel, TreemapSeriesNodeItemOption.select.upperLabel (and other declared contexts) |
| [VParams](../../../man/VParams.Rd) | 3 | SurfaceSeriesOption.parametricEquation.v |
| [ValueParams](../../../man/ValueParams.Rd) | 7 | CallbackDataParams.value, TooltipPositionCallbackParams.value |
| [ViewControlParams](../../../man/ViewControlParams.Rd) | 29 | Geo3DOption.viewControl, GlobeOption.viewControl, Grid3DOption.viewControl, Map3DSeriesOption.viewControl, componentViewControlMixinOption.viewControl |
| [VisualMapParams](../../../man/VisualMapParams.Rd) | 85 | EChartsOption.visualMap |
| [WindowStyleParams](../../../man/WindowStyleParams.Rd) | 18 | ThumbnailOption.windowStyle |
| [WireframeParams](../../../man/WireframeParams.Rd) | 2 | SurfaceSeriesOption.wireframe |
| [XParams](../../../man/XParams.Rd) | 16 | MatrixOption.x, SurfaceSeriesOption.equation.x |
| [XAxisParams](../../../man/XAxisParams.Rd) | 73 | EChartsOption.xAxis |
| [XAxis3DParams](../../../man/XAxis3DParams.Rd) | 21 | EChartsOption.xAxis3D |
| [YParams](../../../man/YParams.Rd) | 16 | MatrixOption.y, SurfaceSeriesOption.equation.y |
| [YAxisParams](../../../man/YAxisParams.Rd) | 73 | EChartsOption.yAxis |
| [YAxis3DParams](../../../man/YAxis3DParams.Rd) | 21 | EChartsOption.yAxis3D |
| [YearParams](../../../man/YearParams.Rd) | 14 | TimeAxisLabelFormatterDictionaryOption.year |
| [YearLabelParams](../../../man/YearLabelParams.Rd) | 54 | CalendarOption.yearLabel |
| [ZAxis3DParams](../../../man/ZAxis3DParams.Rd) | 21 | EChartsOption.zAxis3D |

</details>

## Supplied label columns

`LabelParams(formatter="{@caption}", show=True)` (Python) or `LabelParams(formatter="{@caption}", show=TRUE)` (R) uses an existing supplied caption column at construction. Named references transport that column without estimating values; positional references retain the supplied column order. A sparse Update may reference only already transported dimensions. Use an explicit replacement chart to introduce another dimension. Native mark annotations keep their own supplied data contract.

## Ordinary versus typed versus JavaScript

`Lines(data=DT, x="Month", y="Revenue", TitleParams=TitleParams(text="Revenue", subtext="Monthly", TextStyleParams=TextStyleParams(fontSize=24)))` keeps the chart construction at the top level and the heading in `TitleParams`. Visibility and text come first inside that helper.

`TooltipParams(formatter="{b}: {c}")` is an ordinary native template. `TooltipParams(formatterJS=JS(...))` is an executable callback and still requires Trust. The two alternatives are mutually exclusive.

`color` and `ColorParams` are the mutually exclusive arms of one native `color` value: an ordinary palette string or sequence, or a typed gradient, pattern, or image. `backgroundColor` and `BackgroundColorParams` are the same split for the chart background. A series mark color stays on `ItemStyleParams` and is independent of both.

Native construction uses `NativeChart(SeriesParams=SeriesParams(...), AxisParams=...)`. Domain models such as data, themes, layers and Display layouts are not mechanically renamed.

[AutoPlots coverage and unresolved routes](AUTOPLOTS-CAPABILITY-COVERAGE.md) distinguish signature/schema reachability from actual runtime verification.
