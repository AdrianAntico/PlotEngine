\name{data}
\alias{data}
\title{data native ECharts configuration}
\description{Typed configuration for PlotEngineField\_data. Omission inherits existing values; explicit NULL clears a value.}
\usage{data(`textStyle` = .pe_missing, `value` = .pe_missing, `allData` = .pe_missing, `excludeDimensionId` = .pe_missing, `maxCount` = .pe_missing, `partialData` = .pe_missing, `separator` = .pe_missing, `withName` = .pe_missing, `withoutName` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `blur` = .pe_missing, `childGroupId` = .pe_missing, `cursor` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `formatter` = .pe_missing, `icon` = .pe_missing, `inactiveBorderColor` = .pe_missing, `inactiveBorderWidth` = .pe_missing, `inactiveColor` = .pe_missing, `lineStyle` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolRotate` = .pe_missing, `tooltip` = .pe_missing, `rippleEffect` = .pe_missing, `symbol` = .pe_missing, `symbolOffset` = .pe_missing, `symbolSize` = .pe_missing, `labelLine` = .pe_missing, `detail` = .pe_missing, `pointer` = .pe_missing, `progress` = .pe_missing, `title` = .pe_missing, `category` = .pe_missing, `draggable` = .pe_missing, `fixed` = .pe_missing, `x` = .pe_missing, `y` = .pe_missing, `endLabel` = .pe_missing, `coords` = .pe_missing, `effect` = .pe_missing, `fromName` = .pe_missing, `toName` = .pe_missing, `regionHeight` = .pe_missing, `silent` = .pe_missing, `type` = .pe_missing, `valueDim` = .pe_missing, `valueIndex` = .pe_missing, `xAxis` = .pe_missing, `yAxis` = .pe_missing, `z2` = .pe_missing, `angleAxis` = .pe_missing, `coord` = .pe_missing, `radiusAxis` = .pe_missing, `relativeTo` = .pe_missing, `coordClamp` = .pe_missing, `mergeCells` = .pe_missing, `children` = .pe_missing, `size` = .pe_missing, `animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `symbolBoundingData` = .pe_missing, `symbolClip` = .pe_missing, `symbolMargin` = .pe_missing, `symbolPatternSize` = .pe_missing, `symbolPosition` = .pe_missing, `symbolRepeat` = .pe_missing, `symbolRepeatDirection` = .pe_missing, `z` = .pe_missing, `areaStyle` = .pe_missing, `depth` = .pe_missing, `focusNodeAdjacency` = .pe_missing, `localX` = .pe_missing, `localY` = .pe_missing, `collapsed` = .pe_missing, `link` = .pe_missing, `nodeClick` = .pe_missing, `target` = .pe_missing, `checkpointStyle` = .pe_missing, `childrenVisibleMin` = .pe_missing, `color` = .pe_missing, `colorAlpha` = .pe_missing, `colorMappingBy` = .pe_missing, `colorSaturation` = .pe_missing, `decal` = .pe_missing, `upperLabel` = .pe_missing, `visibleMin` = .pe_missing, `visualDimension` = .pe_missing, `visualMax` = .pe_missing, `visualMin` = .pe_missing)}
\arguments{
\item{textStyle}{Controls the native text style setting of PlotEngineField_data. Native path: textStyle. Native declaration: TextCommonOption | LabelOption | Object | Object | Object. Applicable native nodes: AngleAxisOption.data, DataItem, XAxis3DOption.data, YAxis3DOption.data, ZAxis3DOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PlotEngineField_data. Native path: value. Native declaration: OrdinalRawValue | Array | ((OptionDataValue)[]) | (OptionDataValue) | BoxplotDataValue | CandlestickDataValue | ChordDataValue | ScatterDataValue | ((OptionDataValueNumeric)[]) | (OptionDataValueNumeric) | OptionDataValueNumeric | number|Array | GraphDataValue | HeatmapDataValue | Array | LineDataValue | Array|number | LinesValue | number | ((OptionDataValueNumeric)[]) | (OptionDataValueNumeric) | (string) | (number) | (string) | (number) | (string) | (number) | string | (string) | (NullUndefined$1) | (string) | (NullUndefined$1) | ((OptionDataValue)[]) | (OptionDataValue) | ((T)[]) | (T) | ParallelSeriesDataValue | ((OptionDataValue)[]) | (OptionDataValue) | ((OptionDataValueNumeric)[]) | (OptionDataValueNumeric) | ((RadarSeriesDataValue)[]) | (RadarSeriesDataValue) | ((OptionDataValue)[]) | (OptionDataValue) | ((OptionDataValue)[]) | (OptionDataValue) | number|Array | ((OptionDataValue)[]) | (OptionDataValue) | Array | OptionDataValue | ((OptionDataValue)[]) | (OptionDataValue) | TreemapSeriesDataValue | string | string | string. Applicable native nodes: AngleAxisOption.data, Bar3DSeriesOption.data, BarDataItemOption, BoxplotDataItemOption, CandlestickDataItemOption, ChordNodeItemOption, EffectScatterDataItemOption, FunnelDataItemOption, GaugeDataItemOption, GraphGLSeriesOption.data, GraphNodeItemOption, HeatmapDataItemOption, Line3DSeriesOption.data, LineDataItemOption, Lines3DSeriesOption.data, LinesDataItemOption, Map3DSeriesOption.data, MapDataItemOption, MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, MatrixBodyCornerCellOption, MatrixDimensionCellLooseOption, MatrixDimensionCellOption, OptionDataItem, OptionDataItemObject, ParallelSeriesDataItemOption, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, ScatterGLSeriesOption.data, SunburstSeriesNodeItemOption, SurfaceSeriesOption.data, TimelineDataItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption, XAxis3DOption.data, YAxis3DOption.data, ZAxis3DOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{allData}{Controls the native all data setting of PlotEngineField_data. Native path: allData. Native declaration: string. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{excludeDimensionId}{Controls the native exclude dimension id setting of PlotEngineField_data. Native path: excludeDimensionId. Native declaration: number[]. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{maxCount}{Controls the native max count setting of PlotEngineField_data. Native path: maxCount. Native declaration: number. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{partialData}{Controls the native partial data setting of PlotEngineField_data. Native path: partialData. Native declaration: string. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{separator}{Controls the native separator setting of PlotEngineField_data. Native path: separator. Native declaration: \{
            middle?: string;
            end?: string;
        \}. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{withName}{Controls the native with name setting of PlotEngineField_data. Native path: withName. Native declaration: string. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{withoutName}{Controls the native without name setting of PlotEngineField_data. Native path: withoutName. Native declaration: string. Applicable native nodes: AriaLabelOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{emphasis}{Configure labels and styles for a single data item highlighting. Native path: emphasis. Native declaration: Object | (BarStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (BoxplotStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (CandlestickStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (ChordNodeStateOption) & (ExtraEmphasisState$1) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (EffectScatterStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean | number;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (FunnelStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (GaugeStateOption<CallbackDataParams>) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (GraphNodeStateOption) & (ExtraEmphasisState) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (HeatmapStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (LineStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean | number;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (LinesStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | Object | (MapStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (MarkAreaStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (MarkAreaStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (MarkLineStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (MarkLineStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (MarkPointStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (ParallelStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (PictorialBarStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (PieStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
        scaleSize?: number;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (RadarSeriesStateOption<CallbackDataParams>) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (SankeyNodeStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'adjacency' | 'trajectory';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (ScatterStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean | number;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (SunburstStateOption<SunburstDataParams>) & (\{
        focus?: DefaultEmphasisFocus | 'descendant' | 'ancestor' | 'relative';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | \{
        itemStyle?: ItemStyleOption;
        label?: TimelineLabelOption;
        checkpointStyle?: TimelineCheckpointStyle;
    \} | (TreeSeriesStateOption<CallbackDataParams>) & (\{
        focus?: DefaultEmphasisFocus | 'ancestor' | 'descendant' | 'relative';
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (TreemapStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'descendant' | 'ancestor';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: Bar3DSeriesOption.data, BarDataItemOption, BoxplotDataItemOption, CandlestickDataItemOption, ChordNodeItemOption, EffectScatterDataItemOption, FunnelDataItemOption, GaugeDataItemOption, GraphNodeItemOption, HeatmapDataItemOption, LineDataItemOption, LinesDataItemOption, Map3DSeriesOption.data, MapDataItemOption, MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, ParallelSeriesDataItemOption, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{itemStyle}{The style setting of a single data item. Native path: itemStyle. Native declaration: Object | BarItemStyleOption<(never)> | ItemStyleOption<(never)> | CandlestickItemStyleOption | ChordItemStyleOption<(never)> | LegendItemStyleOption | ItemStyleOption<(never)> | (ItemStyleOption) & (\{
        width?: number | string;
        height?: number | string;
    \}) | ItemStyleOption<(never)> | Object | ItemStyleOption<(never)> | (ItemStyleOption<(never)>) & (\{
        borderRadius?: number | number[];
    \}) | Object | ItemStyleOption<(never)> | Object | GeoItemStyleOption<(never)> | ItemStyleOption | ItemStyleOption | ItemStyleOption | ItemStyleOption | ItemStyleOption | ItemStyleOption | ItemStyleOption | ItemStyleOption | ItemStyleOption | PieItemStyleOption<(never)> | ItemStyleOption<(CallbackDataParams)> | ItemStyleOption<(never)> | ItemStyleOption<(never)> | Object | SunburstItemStyleOption<(SunburstDataParams)> | Object | ItemStyleOption | ItemStyleOption<(CallbackDataParams)> | TreemapSeriesItemStyleOption<(never)>. Applicable native nodes: Bar3DSeriesOption.data, BarDataItemOption, BoxplotDataItemOption, CandlestickDataItemOption, ChordNodeItemOption, DataItem, EffectScatterDataItemOption, FunnelDataItemOption, GaugeDataItemOption, GraphGLSeriesOption.data, GraphNodeItemOption, HeatmapDataItemOption, Line3DSeriesOption.data, LineDataItemOption, Map3DSeriesOption.data, MapDataItemOption, MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, MatrixBodyCornerCellOption, MatrixDimensionCellLooseOption, MatrixDimensionCellOption, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, ScatterGLSeriesOption.data, SunburstSeriesNodeItemOption, SurfaceSeriesOption.data, TimelineDataItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{The label setting of a single data item. Native path: label. Native declaration: Object | BarSeriesLabelOption | SeriesLabelOption | SeriesLabelOption | ChordNodeLabelOption | SeriesLabelOption | FunnelLabelOption | SeriesLabelOption | SeriesLabelOption | SeriesLabelOption | SeriesLineLabelOption | Object | SeriesLabelOption | SeriesLabelOption | SeriesLabelOption | SeriesLineLabelOption | SeriesLineLabelOption | SeriesLabelOption | MatrixLabelOption | MatrixLabelOption | MatrixLabelOption | SeriesLabelOption | SeriesLabelOption<CallbackDataParams, \{
        positionExtra: 'outside';
    \}> | PieLabelOption | SeriesLabelOption | SeriesLabelOption | SeriesLabelOption | SunburstLabelOption | TimelineLabelOption | SeriesLabelOption | TreemapSeriesLabelOption. Applicable native nodes: Bar3DSeriesOption.data, BarDataItemOption, BoxplotDataItemOption, CandlestickDataItemOption, ChordNodeItemOption, EffectScatterDataItemOption, FunnelDataItemOption, GraphNodeItemOption, HeatmapDataItemOption, LineDataItemOption, LinesDataItemOption, Map3DSeriesOption.data, MapDataItemOption, MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, MatrixBodyCornerCellOption, MatrixDimensionCellLooseOption, MatrixDimensionCellOption, ParallelSeriesDataItemOption, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{name}{The name of data item. Native path: name. Native declaration: string | OptionName | string | string | string | OptionName | string | string | string | string | string | string | string | OptionName | string | string | string | string | string | OptionName | OptionName | OptionName | OptionName | OptionName | OptionName | OptionName | string | OptionName | string | OptionName | OptionName. Applicable native nodes: Bar3DSeriesOption.data, BarDataItemOption, ChordNodeItemOption, DataItem, EffectScatterDataItemOption, FunnelDataItemOption, GaugeDataItemOption, GraphGLSeriesOption.data, GraphNodeItemOption, Line3DSeriesOption.data, LineDataItemOption, LinesDataItemOption, Map3DSeriesOption.data, MapDataItemOption, MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, OptionDataItem, OptionDataItemObject, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, ScatterGLSeriesOption.data, SunburstSeriesNodeItemOption, SurfaceSeriesOption.data, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (BarStateOption) & ((BarStatesMixin)['blur']) | (BoxplotStateOption) & ((ExtraStateOption$3)['blur']) | (CandlestickStateOption) & ((ExtraStateOption$4)['blur']) | (ChordNodeStateOption) & ((ChordStatesMixin)['blur']) | (EffectScatterStateOption) & ((EffectScatterStatesOptionMixin)['blur']) | (FunnelStateOption) & ((FunnelStatesMixin)['blur']) | (GaugeStateOption<CallbackDataParams>) & ((GaugeStatesMixin)['blur']) | (GraphNodeStateOption) & ((GraphNodeStatesMixin)['blur']) | (HeatmapStateOption) & ((HeatmapStatesMixin)['blur']) | (LineStateOption) & ((LineStateOptionMixin)['blur']) | (LinesStateOption) & ((LinesStatesMixin)['blur']) | (MapStateOption) & (unknown) | (MarkAreaStateOption) & (unknown) | (MarkAreaStateOption) & (unknown) | (MarkLineStateOption) & (unknown) | (MarkLineStateOption) & (unknown) | (MarkPointStateOption) & (unknown) | (ParallelStateOption) & ((ParallelStatesMixin)['blur']) | (PictorialBarStateOption) & ((ExtraStateOption$5)['blur']) | (PieStateOption) & ((ExtraStateOption)['blur']) | (RadarSeriesStateOption<CallbackDataParams>) & ((RadarStatesMixin)['blur']) | (SankeyNodeStateOption) & ((ExtraStateOption$2)['blur']) | (ScatterStateOption) & ((ScatterStatesOptionMixin)['blur']) | (SunburstStateOption<SunburstDataParams>) & ((SunburstStatesMixin)['blur']) | (TreeSeriesStateOption<CallbackDataParams>) & ((TreeStatesMixin)['blur']) | (TreemapStateOption) & ((ExtraStateOption$1)['blur']). Applicable native nodes: BarDataItemOption, BoxplotDataItemOption, CandlestickDataItemOption, ChordNodeItemOption, EffectScatterDataItemOption, FunnelDataItemOption, GaugeDataItemOption, GraphNodeItemOption, HeatmapDataItemOption, LineDataItemOption, LinesDataItemOption, MapDataItemOption, MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, ParallelSeriesDataItemOption, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of PlotEngineField_data. Native path: childGroupId. Native declaration: OptionId. Applicable native nodes: BarDataItemOption, FunnelDataItemOption, MapDataItemOption, OptionDataItem, OptionDataItemObject, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of PlotEngineField_data. Native path: cursor. Native declaration: string. Applicable native nodes: BarDataItemOption, CandlestickDataItemOption, GraphNodeItemOption, MapDataItemOption, MatrixBodyCornerCellOption, MatrixDimensionCellLooseOption, MatrixDimensionCellOption, PictorialBarDataItemOption, PieDataItemOption, SunburstSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of PlotEngineField_data. Native path: groupId. Native declaration: OptionId. Applicable native nodes: BarDataItemOption, FunnelDataItemOption, MapDataItemOption, OptionDataItem, OptionDataItemObject, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PlotEngineField_data. Native path: id. Native declaration: OptionId | string | OptionId | string | OptionId | OptionId | OptionId | OptionId | OptionId | OptionId | string | OptionId | OptionId | OptionId | OptionId. Applicable native nodes: BarDataItemOption, ChordNodeItemOption, FunnelDataItemOption, GraphNodeItemOption, MapDataItemOption, OptionDataItem, OptionDataItemObject, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (BarStateOption) & ((BarStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (BoxplotStateOption) & ((ExtraStateOption$3)['select']) & (\{
        disabled?: boolean;
    \}) | (CandlestickStateOption) & ((ExtraStateOption$4)['select']) & (\{
        disabled?: boolean;
    \}) | (ChordNodeStateOption) & ((ChordStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (EffectScatterStateOption) & ((EffectScatterStatesOptionMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (FunnelStateOption) & ((FunnelStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (GaugeStateOption<CallbackDataParams>) & ((GaugeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (GraphNodeStateOption) & ((GraphNodeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (HeatmapStateOption) & ((HeatmapStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (LineStateOption) & ((LineStateOptionMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (LinesStateOption) & ((LinesStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (MapStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}) | (MarkAreaStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}) | (MarkAreaStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}) | (MarkLineStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}) | (MarkLineStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}) | (MarkPointStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}) | (ParallelStateOption) & ((ParallelStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (PictorialBarStateOption) & ((ExtraStateOption$5)['select']) & (\{
        disabled?: boolean;
    \}) | (PieStateOption) & ((ExtraStateOption)['select']) & (\{
        disabled?: boolean;
    \}) | (RadarSeriesStateOption<CallbackDataParams>) & ((RadarStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (SankeyNodeStateOption) & ((ExtraStateOption$2)['select']) & (\{
        disabled?: boolean;
    \}) | (ScatterStateOption) & ((ScatterStatesOptionMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (SunburstStateOption<SunburstDataParams>) & ((SunburstStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (TreeSeriesStateOption<CallbackDataParams>) & ((TreeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (TreemapStateOption) & ((ExtraStateOption$1)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: BarDataItemOption, BoxplotDataItemOption, CandlestickDataItemOption, ChordNodeItemOption, EffectScatterDataItemOption, FunnelDataItemOption, GaugeDataItemOption, GraphNodeItemOption, HeatmapDataItemOption, LineDataItemOption, LinesDataItemOption, MapDataItemOption, MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, ParallelSeriesDataItemOption, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of PlotEngineField_data. Native path: selected. Native declaration: boolean. Applicable native nodes: BarDataItemOption, FunnelDataItemOption, MapDataItemOption, OptionDataItem, OptionDataItemObject, PictorialBarDataItemOption, PieDataItemOption, RadarSeriesDataItemOption, SankeyNodeItemOption, ScatterDataItemOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{formatter}{Legend label formatter Native path: formatter. Native declaration: (string) | ((name: string) => string). Applicable native nodes: DataItem. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{icon}{Controls the native icon setting of PlotEngineField_data. Native path: icon. Native declaration: string. Applicable native nodes: DataItem. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{inactiveBorderColor}{Border color when legend item is not selected Native path: inactiveBorderColor. Native declaration: ColorString. Applicable native nodes: DataItem. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{inactiveBorderWidth}{Border color when legend item is not selected Native path: inactiveBorderWidth. Native declaration: (number) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Applicable native nodes: DataItem. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{inactiveColor}{Color when legend item is not selected Native path: inactiveColor. Native declaration: ColorString. Applicable native nodes: DataItem. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of PlotEngineField_data. Native path: lineStyle. Native declaration: LegendLineStyleOption | Object | LinesLineStyleOption<((never) extends never ? never : (params: (never)) => ZRColor) | ZRColor> | LineStyleOption | LineStyleOption | LineStyleOption<((never) extends never ? never : (params: (never)) => ZRColor) | ZRColor> | LineStyleOption | CurveLineStyleOption. Applicable native nodes: DataItem, Lines3DSeriesOption.data, LinesDataItemOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, ParallelSeriesDataItemOption, RadarSeriesDataItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{@deprecated Native path: symbolKeepAspect. Native declaration: boolean. Applicable native nodes: DataItem, EffectScatterDataItemOption, GraphNodeItemOption, LineDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, RadarSeriesDataItemOption, ScatterDataItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of PlotEngineField_data. Native path: symbolRotate. Native declaration: (number) | ('inherit') | (number) | (never) | (number) | (never) | (number) | (never) | (number[]) | (number) | (number) | (never) | (number) | (SymbolRotateCallback<(CallbackDataParams)>) | number | (number) | (never) | (number) | (never) | (number) | (never) | (number) | (SymbolRotateCallback<(CallbackDataParams)>). Literal alternatives: \{"string": ["inherit"]\}. Other declared type alternatives remain available. Applicable native nodes: DataItem, EffectScatterDataItemOption, GraphNodeItemOption, LineDataItemOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, PictorialBarDataItemOption, RadarSeriesDataItemOption, ScatterDataItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of PlotEngineField_data. Native path: tooltip. Native declaration: unknown | boolean. Applicable native nodes: DataItem, TimelineDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{rippleEffect}{Controls the native ripple effect setting of PlotEngineField_data. Native path: rippleEffect. Native declaration: RippleEffectOption. Applicable native nodes: EffectScatterDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | (never) | (string[]) | (string) | (string[]) | (string) | (string) | (never) | (string) | (SymbolCallback<(CallbackDataParams)>) | string | (string) | (never) | (string) | (never) | (string) | (never) | (string) | (SymbolCallback<(CallbackDataParams)>). Applicable native nodes: EffectScatterDataItemOption, GraphNodeItemOption, LineDataItemOption, LinesDataItemOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, PictorialBarDataItemOption, RadarSeriesDataItemOption, ScatterDataItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of PlotEngineField_data. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | (never) | (number) | (string) | ((number | string)[]) | (string) | (number) | ((string | number)[]) | (never) | (string) | (number) | ((string | number)[]) | (SymbolOffsetCallback<(CallbackDataParams)>) | ((number | string)[]) | (number) | (string) | (string) | (number) | ((string | number)[]) | (never) | (string) | (number) | ((string | number)[]) | (never) | (string) | (number) | ((string | number)[]) | (never) | (string) | (number) | ((string | number)[]) | (SymbolOffsetCallback<(CallbackDataParams)>). Applicable native nodes: EffectScatterDataItemOption, GraphNodeItemOption, LineDataItemOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, PictorialBarDataItemOption, RadarSeriesDataItemOption, ScatterDataItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | (never) | (number[]) | (number) | (number[]) | (number) | (number) | (number[]) | (never) | (number) | (number[]) | (SymbolSizeCallback<(CallbackDataParams)>) | ((number | string)[]) | (number) | (string) | (number) | (number[]) | (never) | (number) | (number[]) | (never) | (number) | (number[]) | (never) | (number) | (number[]) | (SymbolSizeCallback<(CallbackDataParams)>). Applicable native nodes: EffectScatterDataItemOption, GraphNodeItemOption, LineDataItemOption, LinesDataItemOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, PictorialBarDataItemOption, RadarSeriesDataItemOption, ScatterDataItemOption, TimelineDataItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of PlotEngineField_data. Native path: labelLine. Native declaration: LabelLineOption | PieLabelLineOption. Applicable native nodes: FunnelDataItemOption, PieDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{detail}{Controls the native detail setting of PlotEngineField_data. Native path: detail. Native declaration: DetailOption. Applicable native nodes: GaugeDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{pointer}{Controls the native pointer setting of PlotEngineField_data. Native path: pointer. Native declaration: PointerOption. Applicable native nodes: GaugeDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{progress}{Controls the native progress setting of PlotEngineField_data. Native path: progress. Native declaration: ProgressOption | \{
        lineStyle?: TimelineLineStyleOption;
        itemStyle?: ItemStyleOption;
        label?: TimelineLabelOption;
    \}. Applicable native nodes: GaugeDataItemOption, TimelineDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of PlotEngineField_data. Native path: title. Native declaration: TitleOption$1. Applicable native nodes: GaugeDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{category}{Index or name of category Native path: category. Native declaration: (number) | (string). Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{draggable}{Controls the native draggable setting of PlotEngineField_data. Native path: draggable. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption, SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{fixed}{If this node is fixed during force layout. Native path: fixed. Native declaration: boolean. Applicable native nodes: GraphNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{x}{Fixed x position Native path: x. Native declaration: number | (number) | (string) | (number) | (string) | (number) | (string). Applicable native nodes: GraphNodeItemOption, MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{y}{Fixed y position Native path: y. Native declaration: number | (number) | (string) | (number) | (string) | (number) | (string). Applicable native nodes: GraphNodeItemOption, MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{endLabel}{Controls the native end label setting of PlotEngineField_data. Native path: endLabel. Native declaration: LineEndLabelOption. Applicable native nodes: LineDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{coords}{An array of two or more latitude and longitude coordinates. When [polyline](option-gl.series-lines3D.md#polyline) is set to `true`, support more than two coordinates. Native path: coords. Native declaration: Array | LinesCoords | Array. Applicable native nodes: Lines3DSeriesOption.data, LinesDataItemOption, Polygons3DSeriesOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{effect}{Controls the native effect setting of PlotEngineField_data. Native path: effect. Native declaration: \{
        show?: boolean;
        period?: number;
        delay?: number | ((idx: number) => number);




        constantSpeed?: number;
        symbol?: string;
        symbolSize?: number | number[];
        loop?: boolean;
        roundTrip?: boolean;



        trailLength?: number;



        color?: ColorString;
    \}. Applicable native nodes: LinesDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{fromName}{Controls the native from name setting of PlotEngineField_data. Native path: fromName. Native declaration: string. Applicable native nodes: LinesDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{toName}{Controls the native to name setting of PlotEngineField_data. Native path: toName. Native declaration: string. Applicable native nodes: LinesDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{regionHeight}{The height of the area. Different heights can be set to express the size of the data. When GeoJSON is the data of the building, this value can also be used to represent the approximate height. As shown below：

![](../../documents/asset/gl/img/city-region-height.jpg) Native path: regionHeight. Native declaration: number. Applicable native nodes: Map3DSeriesOption.data. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{silent}{Controls the native silent setting of PlotEngineField_data. Native path: silent. Native declaration: boolean | (boolean) | (NullUndefined$1) | (boolean) | (NullUndefined$1) | (boolean) | (NullUndefined$1). Applicable native nodes: MapDataItemOption, MatrixBodyCornerCellOption, MatrixDimensionCellLooseOption, MatrixDimensionCellOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of PlotEngineField_data. Native path: type. Native declaration: MarkerStatisticType. Literal alternatives: \{"string": ["average", "min", "max", "median"]\}. Other declared type alternatives remain available. Applicable native nodes: MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{valueDim}{Controls the native value dim setting of PlotEngineField_data. Native path: valueDim. Native declaration: string. Applicable native nodes: MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{valueIndex}{Controls the native value index setting of PlotEngineField_data. Native path: valueIndex. Native declaration: number. Applicable native nodes: MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{xAxis}{Controls the native x axis setting of PlotEngineField_data. Native path: xAxis. Native declaration: number | ScaleDataValue | (number) | (string) | ScaleDataValue | ScaleDataValue. Applicable native nodes: MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{yAxis}{Controls the native y axis setting of PlotEngineField_data. Native path: yAxis. Native declaration: number | ScaleDataValue | (number) | (string) | ScaleDataValue | ScaleDataValue. Applicable native nodes: MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{z2}{Controls the native z2 setting of PlotEngineField_data. Native path: z2. Native declaration: number. Applicable native nodes: MarkArea1DDataItemOption, MarkArea2DDataItemDimOption, MarkLine1DDataItemOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, MatrixBodyCornerCellOption, MatrixDimensionCellLooseOption, MatrixDimensionCellOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{angleAxis}{Controls the native angle axis setting of PlotEngineField_data. Native path: angleAxis. Native declaration: ScaleDataValue. Applicable native nodes: MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{coord}{Coord on any coordinate system Native path: coord. Native declaration: (ScaleDataValue | MarkerStatisticType)[] | MatrixCoordRangeOption[]. Applicable native nodes: MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption, MatrixBodyCornerCellOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{radiusAxis}{Controls the native radius axis setting of PlotEngineField_data. Native path: radiusAxis. Native declaration: ScaleDataValue. Applicable native nodes: MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{relativeTo}{Controls the native relative to setting of PlotEngineField_data. Native path: relativeTo. Native declaration: ('container') | ('coordinate'). Literal alternatives: \{"string": ["container", "coordinate"]\}. Other declared type alternatives remain available. Applicable native nodes: MarkArea2DDataItemDimOption, MarkLine2DDataItemDimOption, MarkPointDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{coordClamp}{Controls the native coord clamp setting of PlotEngineField_data. Native path: coordClamp. Native declaration: boolean. Applicable native nodes: MatrixBodyCornerCellOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{mergeCells}{Controls the native merge cells setting of PlotEngineField_data. Native path: mergeCells. Native declaration: boolean. Applicable native nodes: MatrixBodyCornerCellOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{children}{Controls the native children setting of PlotEngineField_data. Native path: children. Native declaration: MatrixDimensionCellOption[] | SunburstSeriesNodeItemOption[] | TreeSeriesNodeItemOption[] | TreemapSeriesNodeItemOption[]. Applicable native nodes: MatrixDimensionCellLooseOption, MatrixDimensionCellOption, SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption, TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{size}{Controls the native size setting of PlotEngineField_data. Native path: size. Native declaration: PositionSizeOption. Applicable native nodes: MatrixDimensionCellLooseOption, MatrixDimensionCellOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animation}{If enable animation Native path: animation. Native declaration: boolean. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: (number) | (AnimationDelayCallback). Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: (number) | (AnimationDelayCallback). Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: (number) | (AnimationDurationCallback). Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDurationUpdate. Native declaration: (number) | (AnimationDurationCallback). Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Easing of data update animation. Native path: animationEasingUpdate. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolBoundingData}{It will define the size of graphic elements. Native path: symbolBoundingData. Native declaration: (number) | (number[]). Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolClip}{Controls the native symbol clip setting of PlotEngineField_data. Native path: symbolClip. Native declaration: boolean. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolMargin}{start margin and end margin. Can be a number or a percent string relative to symbolSize. Auto margin by default. Native path: symbolMargin. Native declaration: ((number | string)[]) | (number) | (string). Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolPatternSize}{Controls the native symbol pattern size setting of PlotEngineField_data. Native path: symbolPatternSize. Native declaration: number. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolPosition}{Default to be auto Native path: symbolPosition. Native declaration: ('start') | ('end') | ('center'). Literal alternatives: \{"string": ["start", "end", "center"]\}. Other declared type alternatives remain available. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolRepeat}{true: means auto calculate repeat times and cut by data. a number: specifies repeat times, and do not cut by data. 'fixed': means auto calculate repeat times but do not cut by data. Otherwise means no repeat Native path: symbolRepeat. Native declaration: (boolean) | (number) | ('fixed'). Literal alternatives: \{"string": ["fixed"]\}. Other declared type alternatives remain available. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{symbolRepeatDirection}{From start to end or end to start. Native path: symbolRepeatDirection. Native declaration: ('start') | ('end'). Literal alternatives: \{"string": ["start", "end"]\}. Other declared type alternatives remain available. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of PlotEngineField_data. Native path: z. Native declaration: number. Applicable native nodes: PictorialBarDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{areaStyle}{Controls the native area style setting of PlotEngineField_data. Native path: areaStyle. Native declaration: AreaStyleOption. Applicable native nodes: RadarSeriesDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{depth}{Controls the native depth setting of PlotEngineField_data. Native path: depth. Native declaration: number. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{focusNodeAdjacency}{Controls the native focus node adjacency setting of PlotEngineField_data. Native path: focusNodeAdjacency. Native declaration: FocusNodeAdjacency. Literal alternatives: \{"string": ["inEdges", "outEdges", "allEdges"]\}. Other declared type alternatives remain available. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{localX}{Controls the native local x setting of PlotEngineField_data. Native path: localX. Native declaration: number. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{localY}{Controls the native local y setting of PlotEngineField_data. Native path: localY. Native declaration: number. Applicable native nodes: SankeyNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{collapsed}{Controls the native collapsed setting of PlotEngineField_data. Native path: collapsed. Native declaration: boolean. Applicable native nodes: SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{link}{Controls the native link setting of PlotEngineField_data. Native path: link. Native declaration: string. Applicable native nodes: SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{nodeClick}{Controls the native node click setting of PlotEngineField_data. Native path: nodeClick. Native declaration: ('rootToNode') | ('link') | (false). Literal alternatives: \{"boolean": [false], "string": ["rootToNode", "link"]\}. Other declared type alternatives remain available. Applicable native nodes: SunburstSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{target}{Controls the native target setting of PlotEngineField_data. Native path: target. Native declaration: string. Applicable native nodes: SunburstSeriesNodeItemOption, TreeSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{checkpointStyle}{Controls the native checkpoint style setting of PlotEngineField_data. Native path: checkpointStyle. Native declaration: TimelineCheckpointStyle. Applicable native nodes: TimelineDataItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{childrenVisibleMin}{Children will not be shown when area size of a node is smaller than this value (unit: px square). Native path: childrenVisibleMin. Native declaration: number. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of PlotEngineField_data. Native path: color. Native declaration: (ColorString[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{colorAlpha}{Controls the native color alpha setting of PlotEngineField_data. Native path: colorAlpha. Native declaration: (number[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{colorMappingBy}{@deprecated Use colorBy instead Native path: colorMappingBy. Native declaration: ('value') | ('index') | ('id'). Literal alternatives: \{"string": ["value", "index", "id"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{colorSaturation}{Controls the native color saturation setting of PlotEngineField_data. Native path: colorSaturation. Native declaration: (number[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{decal}{Controls the native decal setting of PlotEngineField_data. Native path: decal. Native declaration: (DecalObject[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{upperLabel}{Controls the native upper label setting of PlotEngineField_data. Native path: upperLabel. Native declaration: TreemapSeriesLabelOption. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{visibleMin}{A node will not be shown when its area size is smaller than this value (unit: px square). Native path: visibleMin. Native declaration: number. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{visualDimension}{Which dimension will be applied with the visual properties. Native path: visualDimension. Native declaration: (number) | (string). Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{visualMax}{Controls the native visual max setting of PlotEngineField_data. Native path: visualMax. Native declaration: number. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{visualMin}{Controls the native visual min setting of PlotEngineField_data. Native path: visualMin. Native declaration: number. Applicable native nodes: TreemapSeriesNodeItemOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
