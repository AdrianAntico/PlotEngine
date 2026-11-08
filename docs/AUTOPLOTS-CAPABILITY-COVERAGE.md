# AutoPlots to PlotEngine capability coverage

Reference: `fd94ec27898eaadb01b1351044cb1fab1591bae3`. Both requested R files were parsed without executing their analytical code. This matrix covers **772 distinct formals** across **101 functions**. Helper and analytical inputs are explicitly distinguished from presentation capabilities.

This is a route/disposition audit, **not exhaustive runtime qualification**. Missing rows remain visible. Category 2 requires an ordinary-constructor Params route; expert-only reachability is not counted as equivalent routine usability.

| Class | Meaning | Rows |
| --- | --- | --- |
| 1 | Ordinary constructor/model parameter | 47 |
| 2 | Ordinary constructor nested Params | 676 |
| 3 | Update-only | 0 |
| 4 | Justified expert native boundary | 0 |
| 5 | Upstream or reference-helper responsibility | 49 |
| 6 | Missing or not yet resolved | 0 |

Full source/function locations and verification tiers are in the [machine-readable matrix](AUTOPLOTS-CAPABILITY-COVERAGE.json).

<details>
<summary>All configuration and helper dispositions</summary>

| Reference formal | Class | PlotEngine route / disposition |
| --- | --- | --- |
| `AddGLM` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `AggMethod` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `AreaMetric` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `CorrVarTrans` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `CorrVars` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `CostMatrixWeights` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `DarkMode` | 1 | darkMode |
| `DateVar` | 1 | Calendar(date=...) |
| `Debug` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `DualYVar` | 1 | y + y_axis |
| `DualYVarTrans` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `EchartsLabels` | 5 | Unused reference formal: it occurs in declarations/documentation but not any declaring function body. No implemented plotting capability is inferred from a dormant argument. |
| `FacetCols` | 1 | Display(columns=...) |
| `FacetLevels` | 1 | group + display |
| `FacetRows` | 1 | Display(layout=...) |
| `GroupVar` | 1 | group |
| `GroupVars` | 1 | group |
| `Height` | 1 | height |
| `LabelValues` | 5 | Reference preparation retains a named supplied column, but Bar never passes LabelValues to its label formatter. Supported ordinary bar labels use LabelParams(show=True, formatter="{b}: {c}"). Arbitrary extra label columns are not claimed as equivalent native encodings. |
| `MaxLags` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `MaxNAPercent` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `Method` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `Metrics` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `MouseScroll` | 1 | DataZoomParams(InsideZoomParams=InsideZoomParams()) |
| `NumLevels_X` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `NumLevels_Y` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `NumberBins` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `PreAgg` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `RateDenom` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `RateNumer` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `SampleSize` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `ShowLabels` | 1 | LabelParams(show=...) |
| `ShowSymbol` | 1 | showSymbol |
| `Smooth` | 1 | smooth |
| `Theme` | 1 | theme |
| `TimeLine` | 1 | World(time=..., keys=...) |
| `TimeUnit` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `Width` | 1 | width |
| `XVar` | 1 | x |
| `XVarTrans` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `YVar` | 1 | y |
| `YVarTrans` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `ZVar` | 1 | z |
| `ZVarTrans` | 5 | Upstream estimation, transformation, aggregation, binning or sampling; PlotEngine accepts prepared outputs. |
| `animationDelay` | 1 | animationDelay |
| `animationDuration` | 1 | animationDuration |
| `animationEasing` | 1 | animationEasing |
| `areaStyle.color` | 2 | AreaStyleParams( / ColorParams / color=... |
| `areaStyle.opacity` | 2 | AreaStyleParams( / opacity=... |
| `axis` | 1 | AxisParams |
| `backgroundStyle.color` | 2 | BackgroundStyleParams( / ColorParams / color=... |
| `backgroundStyle.opacity` | 2 | BackgroundStyleParams( / opacity=... |
| `blur.itemStyle.borderColor` | 2 | BlurParams( / ItemStyleParams( / BorderColorParams / borderColor=... |
| `blur.itemStyle.borderWidth` | 2 | BlurParams( / ItemStyleParams( / borderWidth=... |
| `blur.itemStyle.color` | 2 | BlurParams( / ItemStyleParams( / ColorParams / color / colorJS=... |
| `blur.itemStyle.opacity` | 2 | BlurParams( / ItemStyleParams( / opacity=... |
| `blur.itemStyle.shadowBlur` | 2 | BlurParams( / ItemStyleParams( / shadowBlur=... |
| `blur.itemStyle.shadowColor` | 2 | BlurParams( / ItemStyleParams( / shadowColor=... |
| `blur.itemStyle.shadowOffsetX` | 2 | BlurParams( / ItemStyleParams( / shadowOffsetX=... |
| `blur.itemStyle.shadowOffsetY` | 2 | BlurParams( / ItemStyleParams( / shadowOffsetY=... |
| `blur.label` | 2 | BlurParams( / LabelParams=... |
| `blur.labelLine` | 2 | BlurParams( / LabelLineParams=... |
| `blur.upperLabel` | 2 | BlurParams( / UpperLabelParams=... |
| `breadcrumb.bottom` | 2 | BreadcrumbParams( / bottom=... |
| `breadcrumb.emphasis.borderColor` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / BorderColorParams / borderColor=... |
| `breadcrumb.emphasis.borderWidth` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / borderWidth=... |
| `breadcrumb.emphasis.shadowBlur` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / shadowBlur=... |
| `breadcrumb.emphasis.shadowColor` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / shadowColor=... |
| `breadcrumb.emphasis.shadowOffsetX` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / shadowOffsetX=... |
| `breadcrumb.emphasis.shadowOffsetY` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / shadowOffsetY=... |
| `breadcrumb.emphasis.textStyle.color` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / TextStyleParams( / ColorParams / color / colorJS=... |
| `breadcrumb.emphasis.textStyle.fontFamily` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / TextStyleParams( / fontFamily=... |
| `breadcrumb.emphasis.textStyle.fontSize` | 2 | BreadcrumbParams( / EmphasisParams( / ItemStyleParams( / TextStyleParams( / fontSize=... |
| `breadcrumb.emptyItemWidth` | 2 | BreadcrumbParams( / emptyItemWidth=... |
| `breadcrumb.height` | 2 | BreadcrumbParams( / height=... |
| `breadcrumb.itemStyle.borderColor` | 2 | BreadcrumbParams( / ItemStyleParams( / BorderColorParams / borderColor=... |
| `breadcrumb.itemStyle.borderRadius` | 2 | BreadcrumbParams( / ItemStyleParams( / borderRadius=... |
| `breadcrumb.itemStyle.borderWidth` | 2 | BreadcrumbParams( / ItemStyleParams( / borderWidth=... |
| `breadcrumb.itemStyle.color` | 2 | BreadcrumbParams( / ItemStyleParams( / ColorParams / color / colorJS=... |
| `breadcrumb.itemStyle.shadowBlur` | 2 | BreadcrumbParams( / ItemStyleParams( / shadowBlur=... |
| `breadcrumb.itemStyle.shadowColor` | 2 | BreadcrumbParams( / ItemStyleParams( / shadowColor=... |
| `breadcrumb.itemStyle.shadowOffsetX` | 2 | BreadcrumbParams( / ItemStyleParams( / shadowOffsetX=... |
| `breadcrumb.itemStyle.shadowOffsetY` | 2 | BreadcrumbParams( / ItemStyleParams( / shadowOffsetY=... |
| `breadcrumb.itemStyle.textStyle.color` | 2 | BreadcrumbParams( / ItemStyleParams( / TextStyleParams( / ColorParams / color / colorJS=... |
| `breadcrumb.itemStyle.textStyle.fontFamily` | 2 | BreadcrumbParams( / ItemStyleParams( / TextStyleParams( / fontFamily=... |
| `breadcrumb.itemStyle.textStyle.fontSize` | 2 | BreadcrumbParams( / ItemStyleParams( / TextStyleParams( / fontSize=... |
| `breadcrumb.left` | 2 | BreadcrumbParams( / left=... |
| `breadcrumb.right` | 2 | BreadcrumbParams( / right=... |
| `breadcrumb.show` | 2 | BreadcrumbParams( / show=... |
| `breadcrumb.top` | 2 | BreadcrumbParams( / top=... |
| `byvars` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `category_var` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `childrenVisibleMin` | 1 | childrenVisibleMin |
| `colorAlpha` | 1 | colorAlpha |
| `colorMappingBy` | 1 | colorMappingBy |
| `colorSaturation` | 1 | colorSaturation |
| `cursor` | 1 | cursor |
| `dataZoom.angleAxisIndex` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / angleAxisIndex=... |
| `dataZoom.backgroundColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BackgroundColorParams / backgroundColor=... |
| `dataZoom.borderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BorderColorParams / borderColor=... |
| `dataZoom.borderRadius` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / borderRadius=... |
| `dataZoom.bottom` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / bottom=... |
| `dataZoom.brushSelect` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / brushSelect=... |
| `dataZoom.brushStyle.borderCap` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / borderCap=... |
| `dataZoom.brushStyle.borderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / BorderColorParams / borderColor=... |
| `dataZoom.brushStyle.borderDashOffset` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / borderDashOffset=... |
| `dataZoom.brushStyle.borderJoin` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / borderJoin=... |
| `dataZoom.brushStyle.borderMiterLimit` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / borderMiterLimit=... |
| `dataZoom.brushStyle.borderType` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / borderType=... |
| `dataZoom.brushStyle.borderWidth` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / borderWidth=... |
| `dataZoom.brushStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / ColorParams / color=... |
| `dataZoom.brushStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / opacity=... |
| `dataZoom.brushStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / shadowBlur=... |
| `dataZoom.brushStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / shadowColor=... |
| `dataZoom.brushStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / shadowOffsetX=... |
| `dataZoom.brushStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / BrushStyleParams( / shadowOffsetY=... |
| `dataZoom.dataBackground.areaStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / AreaStyleParams( / ColorParams / color=... |
| `dataZoom.dataBackground.areaStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / AreaStyleParams( / opacity=... |
| `dataZoom.dataBackground.areaStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / AreaStyleParams( / shadowBlur=... |
| `dataZoom.dataBackground.areaStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / AreaStyleParams( / shadowColor=... |
| `dataZoom.dataBackground.areaStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / AreaStyleParams( / shadowOffsetX=... |
| `dataZoom.dataBackground.areaStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / AreaStyleParams( / shadowOffsetY=... |
| `dataZoom.dataBackground.lineStyle.cap` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / cap=... |
| `dataZoom.dataBackground.lineStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / ColorParams / color=... |
| `dataZoom.dataBackground.lineStyle.dashOffset` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / dashOffset=... |
| `dataZoom.dataBackground.lineStyle.join` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / join=... |
| `dataZoom.dataBackground.lineStyle.miterLimit` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / miterLimit=... |
| `dataZoom.dataBackground.lineStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / opacity=... |
| `dataZoom.dataBackground.lineStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / shadowBlur=... |
| `dataZoom.dataBackground.lineStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / shadowColor=... |
| `dataZoom.dataBackground.lineStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / shadowOffsetX=... |
| `dataZoom.dataBackground.lineStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / shadowOffsetY=... |
| `dataZoom.dataBackground.lineStyle.type` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / type=... |
| `dataZoom.dataBackground.lineStyle.width` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / DataBackgroundParams( / LineStyleParams( / width=... |
| `dataZoom.emphasis.handleLabel.show` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / HandleLabelParams( / show=... |
| `dataZoom.emphasis.handleStyle.borderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / HandleStyleParams( / BorderColorParams / borderColor=... |
| `dataZoom.emphasis.handleStyle.borderType` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / HandleStyleParams( / borderType=... |
| `dataZoom.emphasis.handleStyle.borderWidth` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / HandleStyleParams( / borderWidth=... |
| `dataZoom.emphasis.handleStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / HandleStyleParams( / ColorParams / color=... |
| `dataZoom.emphasis.handleStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / HandleStyleParams( / opacity=... |
| `dataZoom.emphasis.moveHandleStyle.borderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / MoveHandleStyleParams( / BorderColorParams / borderColor=... |
| `dataZoom.emphasis.moveHandleStyle.borderType` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / MoveHandleStyleParams( / borderType=... |
| `dataZoom.emphasis.moveHandleStyle.borderWidth` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / MoveHandleStyleParams( / borderWidth=... |
| `dataZoom.emphasis.moveHandleStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / MoveHandleStyleParams( / ColorParams / color=... |
| `dataZoom.emphasis.moveHandleStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / EmphasisParams( / MoveHandleStyleParams( / opacity=... |
| `dataZoom.end` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / end=... |
| `dataZoom.endValue` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / endValue=... |
| `dataZoom.fillerColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / FillerColorParams / fillerColor=... |
| `dataZoom.filterMode` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / filterMode=... |
| `dataZoom.handleIcon` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / handleIcon=... |
| `dataZoom.handleLabel.show` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleLabelParams( / show=... |
| `dataZoom.handleSize` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / handleSize=... |
| `dataZoom.handleStyle.borderCap` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / borderCap=... |
| `dataZoom.handleStyle.borderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / BorderColorParams / borderColor=... |
| `dataZoom.handleStyle.borderDashOffset` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / borderDashOffset=... |
| `dataZoom.handleStyle.borderJoin` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / borderJoin=... |
| `dataZoom.handleStyle.borderMiterLimit` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / borderMiterLimit=... |
| `dataZoom.handleStyle.borderType` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / borderType=... |
| `dataZoom.handleStyle.borderWidth` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / borderWidth=... |
| `dataZoom.handleStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / ColorParams / color=... |
| `dataZoom.handleStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / opacity=... |
| `dataZoom.handleStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / shadowBlur=... |
| `dataZoom.handleStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / shadowColor=... |
| `dataZoom.handleStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / shadowOffsetX=... |
| `dataZoom.handleStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / HandleStyleParams( / shadowOffsetY=... |
| `dataZoom.height` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / height=... |
| `dataZoom.id` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / id=... |
| `dataZoom.labelFormatter` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / labelFormatter / labelFormatterJS=... |
| `dataZoom.labelPrecision` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / labelPrecision=... |
| `dataZoom.left` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / left=... |
| `dataZoom.maxSpan` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / maxSpan=... |
| `dataZoom.maxValueSpan` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / maxValueSpan=... |
| `dataZoom.minSpan` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / minSpan=... |
| `dataZoom.minValueSpan` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / minValueSpan=... |
| `dataZoom.moveHandleIcon` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / moveHandleIcon=... |
| `dataZoom.moveHandleSize` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / moveHandleSize=... |
| `dataZoom.moveHandleStyle.borderCap` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / borderCap=... |
| `dataZoom.moveHandleStyle.borderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / BorderColorParams / borderColor=... |
| `dataZoom.moveHandleStyle.borderDashOffset` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / borderDashOffset=... |
| `dataZoom.moveHandleStyle.borderJoin` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / borderJoin=... |
| `dataZoom.moveHandleStyle.borderMiterLimit` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / borderMiterLimit=... |
| `dataZoom.moveHandleStyle.borderType` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / borderType=... |
| `dataZoom.moveHandleStyle.borderWidth` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / borderWidth=... |
| `dataZoom.moveHandleStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / ColorParams / color=... |
| `dataZoom.moveHandleStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / opacity=... |
| `dataZoom.moveHandleStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / shadowBlur=... |
| `dataZoom.moveHandleStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / shadowColor=... |
| `dataZoom.moveHandleStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / shadowOffsetX=... |
| `dataZoom.moveHandleStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / MoveHandleStyleParams( / shadowOffsetY=... |
| `dataZoom.orient` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / orient=... |
| `dataZoom.radiusAxisIndex` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / radiusAxisIndex=... |
| `dataZoom.rangeMode` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / rangeMode=... |
| `dataZoom.realtime` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / realtime=... |
| `dataZoom.right` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / right=... |
| `dataZoom.selectedDataBackground.areaStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / AreaStyleParams( / ColorParams / color=... |
| `dataZoom.selectedDataBackground.areaStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / AreaStyleParams( / opacity=... |
| `dataZoom.selectedDataBackground.areaStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / AreaStyleParams( / shadowBlur=... |
| `dataZoom.selectedDataBackground.areaStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / AreaStyleParams( / shadowColor=... |
| `dataZoom.selectedDataBackground.areaStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / AreaStyleParams( / shadowOffsetX=... |
| `dataZoom.selectedDataBackground.areaStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / AreaStyleParams( / shadowOffsetY=... |
| `dataZoom.selectedDataBackground.lineStyle.cap` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / cap=... |
| `dataZoom.selectedDataBackground.lineStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / ColorParams / color=... |
| `dataZoom.selectedDataBackground.lineStyle.dashOffset` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / dashOffset=... |
| `dataZoom.selectedDataBackground.lineStyle.join` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / join=... |
| `dataZoom.selectedDataBackground.lineStyle.miterLimit` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / miterLimit=... |
| `dataZoom.selectedDataBackground.lineStyle.opacity` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / opacity=... |
| `dataZoom.selectedDataBackground.lineStyle.shadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / shadowBlur=... |
| `dataZoom.selectedDataBackground.lineStyle.shadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / shadowColor=... |
| `dataZoom.selectedDataBackground.lineStyle.shadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / shadowOffsetX=... |
| `dataZoom.selectedDataBackground.lineStyle.shadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / shadowOffsetY=... |
| `dataZoom.selectedDataBackground.lineStyle.type` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / type=... |
| `dataZoom.selectedDataBackground.lineStyle.width` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / SelectedDataBackgroundParams( / LineStyleParams( / width=... |
| `dataZoom.show` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / show=... |
| `dataZoom.showDataShadow` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / showDataShadow=... |
| `dataZoom.showDetail` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / showDetail=... |
| `dataZoom.start` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / start=... |
| `dataZoom.startValue` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / startValue=... |
| `dataZoom.textStyle.color` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / ColorParams / color / colorJS=... |
| `dataZoom.textStyle.ellipsis` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / ellipsis=... |
| `dataZoom.textStyle.fontFamily` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / fontFamily=... |
| `dataZoom.textStyle.fontSize` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / fontSize=... |
| `dataZoom.textStyle.fontStyle` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / fontStyle=... |
| `dataZoom.textStyle.fontWeight` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / fontWeight=... |
| `dataZoom.textStyle.height` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / height=... |
| `dataZoom.textStyle.lineHeight` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / lineHeight=... |
| `dataZoom.textStyle.overflow` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / overflow=... |
| `dataZoom.textStyle.textBorderColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textBorderColor=... |
| `dataZoom.textStyle.textBorderDashOffset` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textBorderDashOffset=... |
| `dataZoom.textStyle.textBorderType` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textBorderType=... |
| `dataZoom.textStyle.textBorderWidth` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textBorderWidth=... |
| `dataZoom.textStyle.textShadowBlur` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textShadowBlur=... |
| `dataZoom.textStyle.textShadowColor` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textShadowColor=... |
| `dataZoom.textStyle.textShadowOffsetX` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textShadowOffsetX=... |
| `dataZoom.textStyle.textShadowOffsetY` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / textShadowOffsetY=... |
| `dataZoom.textStyle.width` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / TextStyleParams( / width=... |
| `dataZoom.throttle` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / throttle=... |
| `dataZoom.top` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / top=... |
| `dataZoom.width` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / width=... |
| `dataZoom.xAxisIndex` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / xAxisIndex=... |
| `dataZoom.yAxisIndex` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / yAxisIndex=... |
| `dataZoom.z` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / z=... |
| `dataZoom.zlevel` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / zlevel=... |
| `dataZoom.zoomLock` | 2 | DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / zoomLock=... |
| `digits` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `drillDownIcon` | 1 | drillDownIcon |
| `dt` | 1 | data |
| `e` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `emphasis.blurScope` | 2 | EmphasisParams( / blurScope=... |
| `emphasis.disabled` | 2 | EmphasisParams( / disabled=... |
| `emphasis.focus` | 2 | EmphasisParams( / FocusParams / focus=... |
| `emphasis.itemStyle.borderColor` | 2 | EmphasisParams( / ItemStyleParams( / BorderColorParams / borderColor=... |
| `emphasis.itemStyle.borderWidth` | 2 | EmphasisParams( / ItemStyleParams( / borderWidth=... |
| `emphasis.itemStyle.color` | 2 | EmphasisParams( / ItemStyleParams( / ColorParams / color / colorJS=... |
| `emphasis.itemStyle.opacity` | 2 | EmphasisParams( / ItemStyleParams( / opacity=... |
| `emphasis.itemStyle.shadowBlur` | 2 | EmphasisParams( / ItemStyleParams( / shadowBlur=... |
| `emphasis.itemStyle.shadowColor` | 2 | EmphasisParams( / ItemStyleParams( / shadowColor=... |
| `emphasis.itemStyle.shadowOffsetX` | 2 | EmphasisParams( / ItemStyleParams( / shadowOffsetX=... |
| `emphasis.itemStyle.shadowOffsetY` | 2 | EmphasisParams( / ItemStyleParams( / shadowOffsetY=... |
| `emphasis.label` | 2 | EmphasisParams( / LabelParams=... |
| `emphasis.labelLine` | 2 | EmphasisParams( / LabelLineParams=... |
| `emphasis.shadowBlur` | 2 | EmphasisParams( / ItemStyleParams( / shadowBlur=... |
| `emphasis.shadowColor` | 2 | EmphasisParams( / ItemStyleParams( / shadowColor=... |
| `emphasis.upperLabel` | 2 | EmphasisParams( / UpperLabelParams=... |
| `grid.backgroundColor` | 2 | GridParams( / BackgroundColorParams / backgroundColor=... |
| `grid.borderColor` | 2 | GridParams( / BorderColorParams / borderColor=... |
| `grid.borderWidth` | 2 | GridParams( / borderWidth=... |
| `grid.bottom` | 2 | GridParams( / bottom=... |
| `grid.containLabel` | 2 | GridParams( / containLabel=... |
| `grid.height` | 2 | GridParams( / height=... |
| `grid.left` | 2 | GridParams( / left=... |
| `grid.right` | 2 | GridParams( / right=... |
| `grid.shadowBlur` | 2 | GridParams( / shadowBlur=... |
| `grid.shadowColor` | 2 | GridParams( / shadowColor=... |
| `grid.shadowOffsetX` | 2 | GridParams( / shadowOffsetX=... |
| `grid.shadowOffsetY` | 2 | GridParams( / shadowOffsetY=... |
| `grid.show` | 2 | GridParams( / show=... |
| `grid.silent` | 5 | Historical helper passes this field, but it is absent from the current native GridOption/LegendOption contract. It is not treated as supported merely because an arbitrary native property can be authored; supported axis/series interaction and item/text shadow controls remain available. |
| `grid.top` | 2 | GridParams( / top=... |
| `grid.width` | 2 | GridParams( / width=... |
| `grid.z` | 2 | GridParams( / z=... |
| `grid.zlevel` | 2 | GridParams( / zlevel=... |
| `i` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `index` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `itemStyle.borderCap` | 2 | ItemStyleParams( / borderCap=... |
| `itemStyle.borderColor` | 2 | ItemStyleParams( / BorderColorParams / borderColor=... |
| `itemStyle.borderColorSaturation` | 2 | ItemStyleParams( / borderColorSaturation=... |
| `itemStyle.borderRadius` | 2 | ItemStyleParams( / borderRadius=... |
| `itemStyle.borderType` | 2 | ItemStyleParams( / borderType=... |
| `itemStyle.borderWidth` | 2 | ItemStyleParams( / borderWidth=... |
| `itemStyle.color` | 2 | ItemStyleParams( / ColorParams / color / colorJS=... |
| `itemStyle.decal` | 2 | ItemStyleParams( / DecalParams / decal=... |
| `itemStyle.emphasis.label.align` | 2 | EmphasisParams( / LabelParams( / align=... |
| `itemStyle.emphasis.label.backgroundColor` | 2 | EmphasisParams( / LabelParams( / BackgroundColorParams / backgroundColor=... |
| `itemStyle.emphasis.label.borderColor` | 2 | EmphasisParams( / LabelParams( / BorderColorParams / borderColor=... |
| `itemStyle.emphasis.label.borderRadius` | 2 | EmphasisParams( / LabelParams( / borderRadius=... |
| `itemStyle.emphasis.label.borderType` | 2 | EmphasisParams( / LabelParams( / borderType=... |
| `itemStyle.emphasis.label.borderWidth` | 2 | EmphasisParams( / LabelParams( / borderWidth=... |
| `itemStyle.emphasis.label.color` | 2 | EmphasisParams( / LabelParams( / ColorParams / color=... |
| `itemStyle.emphasis.label.fontFamily` | 2 | EmphasisParams( / LabelParams( / fontFamily=... |
| `itemStyle.emphasis.label.fontSize` | 2 | EmphasisParams( / LabelParams( / fontSize=... |
| `itemStyle.emphasis.label.fontStyle` | 2 | EmphasisParams( / LabelParams( / fontStyle=... |
| `itemStyle.emphasis.label.fontWeight` | 2 | EmphasisParams( / LabelParams( / fontWeight=... |
| `itemStyle.emphasis.label.height` | 2 | EmphasisParams( / LabelParams( / height=... |
| `itemStyle.emphasis.label.shadowBlur` | 2 | EmphasisParams( / LabelParams( / shadowBlur=... |
| `itemStyle.emphasis.label.shadowColor` | 2 | EmphasisParams( / LabelParams( / shadowColor=... |
| `itemStyle.emphasis.label.shadowOffsetX` | 2 | EmphasisParams( / LabelParams( / shadowOffsetX=... |
| `itemStyle.emphasis.label.shadowOffsetY` | 2 | EmphasisParams( / LabelParams( / shadowOffsetY=... |
| `itemStyle.emphasis.label.show` | 2 | EmphasisParams( / LabelParams( / show=... |
| `itemStyle.emphasis.label.textBorderColor` | 2 | EmphasisParams( / LabelParams( / textBorderColor=... |
| `itemStyle.emphasis.label.textBorderWidth` | 2 | EmphasisParams( / LabelParams( / textBorderWidth=... |
| `itemStyle.emphasis.label.textShadowBlur` | 2 | EmphasisParams( / LabelParams( / textShadowBlur=... |
| `itemStyle.emphasis.label.textShadowColor` | 2 | EmphasisParams( / LabelParams( / textShadowColor=... |
| `itemStyle.emphasis.label.textShadowOffsetX` | 2 | EmphasisParams( / LabelParams( / textShadowOffsetX=... |
| `itemStyle.emphasis.label.textShadowOffsetY` | 2 | EmphasisParams( / LabelParams( / textShadowOffsetY=... |
| `itemStyle.emphasis.label.verticalAlign` | 2 | EmphasisParams( / LabelParams( / verticalAlign=... |
| `itemStyle.emphasis.label.width` | 2 | EmphasisParams( / LabelParams( / width=... |
| `itemStyle.gapWidth` | 2 | ItemStyleParams( / gapWidth=... |
| `itemStyle.opacity` | 2 | ItemStyleParams( / opacity=... |
| `itemStyle.shadowBlur` | 2 | ItemStyleParams( / shadowBlur=... |
| `itemStyle.shadowColor` | 2 | ItemStyleParams( / shadowColor=... |
| `itemStyle.shadowOffsetX` | 2 | ItemStyleParams( / shadowOffsetX=... |
| `itemStyle.shadowOffsetY` | 2 | ItemStyleParams( / shadowOffsetY=... |
| `label` | 1 | LabelParams |
| `label.align` | 2 | LabelParams( / align=... |
| `label.backgroundColor` | 2 | LabelParams( / BackgroundColorParams / backgroundColor=... |
| `label.borderColor` | 2 | LabelParams( / BorderColorParams / borderColor=... |
| `label.borderDashOffset` | 2 | LabelParams( / borderDashOffset=... |
| `label.borderRadius` | 2 | LabelParams( / borderRadius=... |
| `label.borderType` | 2 | LabelParams( / borderType=... |
| `label.borderWidth` | 2 | LabelParams( / borderWidth=... |
| `label.color` | 2 | LabelParams( / ColorParams / color=... |
| `label.distance` | 2 | LabelParams( / distance=... |
| `label.ellipsis` | 2 | LabelParams( / ellipsis=... |
| `label.fontFamily` | 2 | LabelParams( / fontFamily=... |
| `label.fontSize` | 2 | LabelParams( / fontSize=... |
| `label.fontStyle` | 2 | LabelParams( / fontStyle=... |
| `label.fontWeight` | 2 | LabelParams( / fontWeight=... |
| `label.formatter` | 2 | LabelParams( / FormatterParams / formatter / formatterJS=... |
| `label.height` | 2 | LabelParams( / height=... |
| `label.lineHeight` | 2 | LabelParams( / lineHeight=... |
| `label.minMargin` | 2 | LabelParams( / minMargin=... |
| `label.offset` | 2 | LabelParams( / offset=... |
| `label.overflow` | 2 | LabelParams( / overflow=... |
| `label.padding` | 2 | LabelParams( / padding=... |
| `label.position` | 2 | LabelParams( / PositionParams / position=... |
| `label.rich` | 2 | LabelParams( / RichParams=... |
| `label.richInheritPlainLabel` | 2 | LabelParams( / richInheritPlainLabel=... |
| `label.rotate` | 2 | LabelParams( / rotate=... |
| `label.shadowBlur` | 2 | LabelParams( / shadowBlur=... |
| `label.shadowColor` | 2 | LabelParams( / shadowColor=... |
| `label.shadowOffsetX` | 2 | LabelParams( / shadowOffsetX=... |
| `label.shadowOffsetY` | 2 | LabelParams( / shadowOffsetY=... |
| `label.show` | 2 | LabelParams( / show=... |
| `label.textBorderColor` | 2 | LabelParams( / textBorderColor=... |
| `label.textBorderDashOffset` | 2 | LabelParams( / textBorderDashOffset=... |
| `label.textBorderType` | 2 | LabelParams( / textBorderType=... |
| `label.textBorderWidth` | 2 | LabelParams( / textBorderWidth=... |
| `label.textMargin` | 2 | LabelParams( / textMargin=... |
| `label.textShadowBlur` | 2 | LabelParams( / textShadowBlur=... |
| `label.textShadowColor` | 2 | LabelParams( / textShadowColor=... |
| `label.textShadowOffsetX` | 2 | LabelParams( / textShadowOffsetX=... |
| `label.textShadowOffsetY` | 2 | LabelParams( / textShadowOffsetY=... |
| `label.verticalAlign` | 2 | LabelParams( / verticalAlign=... |
| `label.width` | 2 | LabelParams( / width=... |
| `leafDepth` | 1 | leafDepth |
| `legend.align` | 2 | LegendParams( / align=... |
| `legend.backgroundColor` | 2 | LegendParams( / BackgroundColorParams / backgroundColor=... |
| `legend.borderColor` | 2 | LegendParams( / BorderColorParams / borderColor=... |
| `legend.borderRadius` | 2 | LegendParams( / borderRadius=... |
| `legend.borderWidth` | 2 | LegendParams( / borderWidth=... |
| `legend.bottom` | 2 | LegendParams( / bottom=... |
| `legend.emphasis.selectorLabel.align` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / align=... |
| `legend.emphasis.selectorLabel.backgroundColor` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / BackgroundColorParams / backgroundColor=... |
| `legend.emphasis.selectorLabel.borderColor` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / BorderColorParams / borderColor=... |
| `legend.emphasis.selectorLabel.borderRadius` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / borderRadius=... |
| `legend.emphasis.selectorLabel.borderType` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / borderType=... |
| `legend.emphasis.selectorLabel.borderWidth` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / borderWidth=... |
| `legend.emphasis.selectorLabel.color` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / ColorParams / color=... |
| `legend.emphasis.selectorLabel.distance` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / distance=... |
| `legend.emphasis.selectorLabel.fontFamily` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / fontFamily=... |
| `legend.emphasis.selectorLabel.fontSize` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / fontSize=... |
| `legend.emphasis.selectorLabel.fontStyle` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / fontStyle=... |
| `legend.emphasis.selectorLabel.fontWeight` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / fontWeight=... |
| `legend.emphasis.selectorLabel.height` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / height=... |
| `legend.emphasis.selectorLabel.lineHeight` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / lineHeight=... |
| `legend.emphasis.selectorLabel.padding` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / padding=... |
| `legend.emphasis.selectorLabel.rotate` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / rotate=... |
| `legend.emphasis.selectorLabel.shadowBlur` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / shadowBlur=... |
| `legend.emphasis.selectorLabel.shadowColor` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / shadowColor=... |
| `legend.emphasis.selectorLabel.shadowOffsetX` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / shadowOffsetX=... |
| `legend.emphasis.selectorLabel.shadowOffsetY` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / shadowOffsetY=... |
| `legend.emphasis.selectorLabel.show` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / show=... |
| `legend.emphasis.selectorLabel.textBorderColor` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textBorderColor=... |
| `legend.emphasis.selectorLabel.textBorderType` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textBorderType=... |
| `legend.emphasis.selectorLabel.textBorderWidth` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textBorderWidth=... |
| `legend.emphasis.selectorLabel.textShadowBlur` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textShadowBlur=... |
| `legend.emphasis.selectorLabel.textShadowColor` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textShadowColor=... |
| `legend.emphasis.selectorLabel.textShadowOffsetX` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textShadowOffsetX=... |
| `legend.emphasis.selectorLabel.textShadowOffsetY` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / textShadowOffsetY=... |
| `legend.emphasis.selectorLabel.verticalAlign` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / verticalAlign=... |
| `legend.emphasis.selectorLabel.width` | 2 | LegendParams( / EmphasisParams( / SelectorLabelParams( / width=... |
| `legend.height` | 2 | LegendParams( / height=... |
| `legend.icon` | 2 | LegendParams( / IconParams / icon=... |
| `legend.itemGap` | 2 | LegendParams( / itemGap=... |
| `legend.itemStyle.borderColor` | 2 | LegendParams( / ItemStyleParams( / BorderColorParams / borderColor=... |
| `legend.itemStyle.borderType` | 2 | LegendParams( / ItemStyleParams( / borderType=... |
| `legend.itemStyle.borderWidth` | 2 | LegendParams( / ItemStyleParams( / borderWidth=... |
| `legend.itemStyle.color` | 2 | LegendParams( / ItemStyleParams( / ColorParams / color / colorJS=... |
| `legend.itemStyle.opacity` | 2 | LegendParams( / ItemStyleParams( / opacity=... |
| `legend.itemStyle.shadowBlur` | 2 | LegendParams( / ItemStyleParams( / shadowBlur=... |
| `legend.itemStyle.shadowColor` | 2 | LegendParams( / ItemStyleParams( / shadowColor=... |
| `legend.itemStyle.shadowOffsetX` | 2 | LegendParams( / ItemStyleParams( / shadowOffsetX=... |
| `legend.itemStyle.shadowOffsetY` | 2 | LegendParams( / ItemStyleParams( / shadowOffsetY=... |
| `legend.itemWidth` | 2 | LegendParams( / itemWidth=... |
| `legend.left` | 2 | LegendParams( / left=... |
| `legend.lineStyle.color` | 2 | LegendParams( / LineStyleParams( / ColorParams / color=... |
| `legend.lineStyle.inactiveColor` | 2 | LegendParams( / LineStyleParams( / InactiveColorParams / inactiveColor=... |
| `legend.lineStyle.inactiveWidth` | 2 | LegendParams( / LineStyleParams( / inactiveWidth=... |
| `legend.lineStyle.opacity` | 2 | LegendParams( / LineStyleParams( / opacity=... |
| `legend.lineStyle.shadowBlur` | 2 | LegendParams( / LineStyleParams( / shadowBlur=... |
| `legend.lineStyle.shadowColor` | 2 | LegendParams( / LineStyleParams( / shadowColor=... |
| `legend.lineStyle.shadowOffsetX` | 2 | LegendParams( / LineStyleParams( / shadowOffsetX=... |
| `legend.lineStyle.shadowOffsetY` | 2 | LegendParams( / LineStyleParams( / shadowOffsetY=... |
| `legend.lineStyle.type` | 2 | LegendParams( / LineStyleParams( / type=... |
| `legend.lineStyle.width` | 2 | LegendParams( / LineStyleParams( / width=... |
| `legend.orient` | 2 | LegendParams( / orient=... |
| `legend.padding` | 2 | LegendParams( / padding=... |
| `legend.pageTextStyle.color` | 2 | LegendParams( / PageTextStyleParams( / ColorParams / color=... |
| `legend.pageTextStyle.fontFamily` | 2 | LegendParams( / PageTextStyleParams( / fontFamily=... |
| `legend.pageTextStyle.fontSize` | 2 | LegendParams( / PageTextStyleParams( / fontSize=... |
| `legend.pageTextStyle.fontStyle` | 2 | LegendParams( / PageTextStyleParams( / fontStyle=... |
| `legend.pageTextStyle.fontWeight` | 2 | LegendParams( / PageTextStyleParams( / fontWeight=... |
| `legend.pageTextStyle.height` | 2 | LegendParams( / PageTextStyleParams( / height=... |
| `legend.pageTextStyle.lineHeight` | 2 | LegendParams( / PageTextStyleParams( / lineHeight=... |
| `legend.pageTextStyle.textBorderColor` | 2 | LegendParams( / PageTextStyleParams( / textBorderColor=... |
| `legend.pageTextStyle.textBorderType` | 2 | LegendParams( / PageTextStyleParams( / textBorderType=... |
| `legend.pageTextStyle.textBorderWidth` | 2 | LegendParams( / PageTextStyleParams( / textBorderWidth=... |
| `legend.pageTextStyle.textShadowBlur` | 2 | LegendParams( / PageTextStyleParams( / textShadowBlur=... |
| `legend.pageTextStyle.textShadowColor` | 2 | LegendParams( / PageTextStyleParams( / textShadowColor=... |
| `legend.pageTextStyle.textShadowOffsetX` | 2 | LegendParams( / PageTextStyleParams( / textShadowOffsetX=... |
| `legend.pageTextStyle.textShadowOffsetY` | 2 | LegendParams( / PageTextStyleParams( / textShadowOffsetY=... |
| `legend.pageTextStyle.width` | 2 | LegendParams( / PageTextStyleParams( / width=... |
| `legend.right` | 2 | LegendParams( / right=... |
| `legend.selector` | 2 | LegendParams( / SelectorParams / selector=... |
| `legend.shadowBlur` | 5 | Historical helper passes this field, but it is absent from the current native GridOption/LegendOption contract. It is not treated as supported merely because an arbitrary native property can be authored; supported axis/series interaction and item/text shadow controls remain available. |
| `legend.shadowColor` | 5 | Historical helper passes this field, but it is absent from the current native GridOption/LegendOption contract. It is not treated as supported merely because an arbitrary native property can be authored; supported axis/series interaction and item/text shadow controls remain available. |
| `legend.shadowOffsetX` | 5 | Historical helper passes this field, but it is absent from the current native GridOption/LegendOption contract. It is not treated as supported merely because an arbitrary native property can be authored; supported axis/series interaction and item/text shadow controls remain available. |
| `legend.shadowOffsetY` | 5 | Historical helper passes this field, but it is absent from the current native GridOption/LegendOption contract. It is not treated as supported merely because an arbitrary native property can be authored; supported axis/series interaction and item/text shadow controls remain available. |
| `legend.show` | 2 | LegendParams( / show=... |
| `legend.textStyle.backgroundColor` | 2 | LegendParams( / TextStyleParams( / BackgroundColorParams / backgroundColor=... |
| `legend.textStyle.borderColor` | 2 | LegendParams( / TextStyleParams( / BorderColorParams / borderColor=... |
| `legend.textStyle.borderRadius` | 2 | LegendParams( / TextStyleParams( / borderRadius=... |
| `legend.textStyle.borderType` | 2 | LegendParams( / TextStyleParams( / borderType=... |
| `legend.textStyle.borderWidth` | 2 | LegendParams( / TextStyleParams( / borderWidth=... |
| `legend.textStyle.color` | 2 | LegendParams( / TextStyleParams( / ColorParams / color / colorJS=... |
| `legend.textStyle.fontFamily` | 2 | LegendParams( / TextStyleParams( / fontFamily=... |
| `legend.textStyle.fontSize` | 2 | LegendParams( / TextStyleParams( / fontSize=... |
| `legend.textStyle.fontStyle` | 2 | LegendParams( / TextStyleParams( / fontStyle=... |
| `legend.textStyle.fontWeight` | 2 | LegendParams( / TextStyleParams( / fontWeight=... |
| `legend.textStyle.height` | 2 | LegendParams( / TextStyleParams( / height=... |
| `legend.textStyle.padding` | 2 | LegendParams( / TextStyleParams( / padding=... |
| `legend.textStyle.shadowBlur` | 2 | LegendParams( / TextStyleParams( / shadowBlur=... |
| `legend.textStyle.shadowColor` | 2 | LegendParams( / TextStyleParams( / shadowColor=... |
| `legend.textStyle.shadowOffsetX` | 2 | LegendParams( / TextStyleParams( / shadowOffsetX=... |
| `legend.textStyle.shadowOffsetY` | 2 | LegendParams( / TextStyleParams( / shadowOffsetY=... |
| `legend.textStyle.textBorderColor` | 2 | LegendParams( / TextStyleParams( / textBorderColor=... |
| `legend.textStyle.textBorderType` | 2 | LegendParams( / TextStyleParams( / textBorderType=... |
| `legend.textStyle.textBorderWidth` | 2 | LegendParams( / TextStyleParams( / textBorderWidth=... |
| `legend.textStyle.textShadowBlur` | 2 | LegendParams( / TextStyleParams( / textShadowBlur=... |
| `legend.textStyle.textShadowColor` | 2 | LegendParams( / TextStyleParams( / textShadowColor=... |
| `legend.textStyle.textShadowOffsetX` | 2 | LegendParams( / TextStyleParams( / textShadowOffsetX=... |
| `legend.textStyle.textShadowOffsetY` | 2 | LegendParams( / TextStyleParams( / textShadowOffsetY=... |
| `legend.textStyle.width` | 2 | LegendParams( / TextStyleParams( / width=... |
| `legend.top` | 2 | LegendParams( / top=... |
| `legend.type` | 2 | LegendParams( / type=... |
| `legend.width` | 2 | LegendParams( / width=... |
| `lineStyle.color` | 2 | LineStyleParams( / ColorParams / color=... |
| `lineStyle.emphasis.color` | 2 | EmphasisParams( / LineStyleParams( / ColorParams / color=... |
| `lineStyle.emphasis.opacity` | 2 | EmphasisParams( / LineStyleParams( / opacity=... |
| `lineStyle.emphasis.shadowBlur` | 2 | EmphasisParams( / LineStyleParams( / shadowBlur=... |
| `lineStyle.emphasis.shadowColor` | 2 | EmphasisParams( / LineStyleParams( / shadowColor=... |
| `lineStyle.emphasis.shadowOffsetX` | 2 | EmphasisParams( / LineStyleParams( / shadowOffsetX=... |
| `lineStyle.emphasis.shadowOffsetY` | 2 | EmphasisParams( / LineStyleParams( / shadowOffsetY=... |
| `lineStyle.emphasis.type` | 2 | EmphasisParams( / LineStyleParams( / type=... |
| `lineStyle.emphasis.width` | 2 | EmphasisParams( / LineStyleParams( / width=... |
| `lineStyle.opacity` | 2 | LineStyleParams( / opacity=... |
| `lineStyle.shadowBlur` | 2 | LineStyleParams( / shadowBlur=... |
| `lineStyle.shadowColor` | 2 | LineStyleParams( / shadowColor=... |
| `lineStyle.shadowOffsetX` | 2 | LineStyleParams( / shadowOffsetX=... |
| `lineStyle.shadowOffsetY` | 2 | LineStyleParams( / shadowOffsetY=... |
| `lineStyle.type` | 2 | LineStyleParams( / type=... |
| `lineStyle.width` | 2 | LineStyleParams( / width=... |
| `n_levels` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `n_series` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `name` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `nodeClick` | 1 | nodeClick |
| `numvars` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `plot_family` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `rm_x` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `rm_y` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `roam` | 1 | roam |
| `scaleLimit.max` | 2 | ScaleLimitParams( / max=... |
| `scaleLimit.min` | 2 | ScaleLimitParams( / min=... |
| `serie` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `showSymbol` | 1 | showSymbol |
| `silent` | 1 | silent |
| `smooth` | 1 | smooth |
| `squareRatio` | 1 | squareRatio |
| `title.Align` | 2 | TitleParams( / textAlign=... |
| `title.backgroundColor` | 2 | TitleParams( / BackgroundColorParams / backgroundColor=... |
| `title.borderColor` | 2 | TitleParams( / BorderColorParams / borderColor=... |
| `title.borderRadius` | 2 | TitleParams( / borderRadius=... |
| `title.borderWidth` | 2 | TitleParams( / borderWidth=... |
| `title.bottom` | 2 | TitleParams( / bottom=... |
| `title.itemGap` | 2 | TitleParams( / itemGap=... |
| `title.left` | 2 | TitleParams( / left=... |
| `title.link` | 2 | TitleParams( / LinkParams / link=... |
| `title.padding` | 2 | TitleParams( / padding=... |
| `title.right` | 2 | TitleParams( / right=... |
| `title.shadowBlur` | 2 | TitleParams( / TextStyleParams( / shadowBlur=... |
| `title.shadowColor` | 2 | TitleParams( / TextStyleParams( / shadowColor=... |
| `title.shadowOffsetX` | 2 | TitleParams( / TextStyleParams( / shadowOffsetX=... |
| `title.shadowOffsetY` | 2 | TitleParams( / TextStyleParams( / shadowOffsetY=... |
| `title.sublink` | 2 | TitleParams( / sublink=... |
| `title.subtext` | 2 | TitleParams( / subtext=... |
| `title.subtextStyle.align` | 2 | TitleParams( / SubtextStyleParams( / align=... |
| `title.subtextStyle.color` | 2 | TitleParams( / SubtextStyleParams( / ColorParams / color=... |
| `title.subtextStyle.fontFamily` | 2 | TitleParams( / SubtextStyleParams( / fontFamily=... |
| `title.subtextStyle.fontSize` | 2 | TitleParams( / SubtextStyleParams( / fontSize=... |
| `title.subtextStyle.fontStyle` | 2 | TitleParams( / SubtextStyleParams( / fontStyle=... |
| `title.subtextStyle.fontWeight` | 2 | TitleParams( / SubtextStyleParams( / fontWeight=... |
| `title.subtextStyle.height` | 2 | TitleParams( / SubtextStyleParams( / height=... |
| `title.subtextStyle.lineHeight` | 2 | TitleParams( / SubtextStyleParams( / lineHeight=... |
| `title.subtextStyle.textBorderColor` | 2 | TitleParams( / SubtextStyleParams( / textBorderColor=... |
| `title.subtextStyle.textBorderDashOffset` | 2 | TitleParams( / SubtextStyleParams( / textBorderDashOffset=... |
| `title.subtextStyle.textBorderType` | 2 | TitleParams( / SubtextStyleParams( / textBorderType=... |
| `title.subtextStyle.textBorderWidth` | 2 | TitleParams( / SubtextStyleParams( / textBorderWidth=... |
| `title.subtextStyle.textShadowBlur` | 2 | TitleParams( / SubtextStyleParams( / textShadowBlur=... |
| `title.subtextStyle.textShadowColor` | 2 | TitleParams( / SubtextStyleParams( / textShadowColor=... |
| `title.subtextStyle.textShadowOffsetX` | 2 | TitleParams( / SubtextStyleParams( / textShadowOffsetX=... |
| `title.subtextStyle.textShadowOffsetY` | 2 | TitleParams( / SubtextStyleParams( / textShadowOffsetY=... |
| `title.subtextStyle.width` | 2 | TitleParams( / SubtextStyleParams( / width=... |
| `title.text` | 2 | TitleParams( / text=... |
| `title.textStyle.color` | 2 | TitleParams( / TextStyleParams( / ColorParams / color / colorJS=... |
| `title.textStyle.fontFamily` | 2 | TitleParams( / TextStyleParams( / fontFamily=... |
| `title.textStyle.fontSize` | 2 | TitleParams( / TextStyleParams( / fontSize=... |
| `title.textStyle.fontStyle` | 2 | TitleParams( / TextStyleParams( / fontStyle=... |
| `title.textStyle.fontWeight` | 2 | TitleParams( / TextStyleParams( / fontWeight=... |
| `title.textStyle.height` | 2 | TitleParams( / TextStyleParams( / height=... |
| `title.textStyle.lineHeight` | 2 | TitleParams( / TextStyleParams( / lineHeight=... |
| `title.textStyle.textBorderColor` | 2 | TitleParams( / TextStyleParams( / textBorderColor=... |
| `title.textStyle.textBorderDashOffset` | 2 | TitleParams( / TextStyleParams( / textBorderDashOffset=... |
| `title.textStyle.textBorderType` | 2 | TitleParams( / TextStyleParams( / textBorderType=... |
| `title.textStyle.textBorderWidth` | 2 | TitleParams( / TextStyleParams( / textBorderWidth=... |
| `title.textStyle.textShadowBlur` | 2 | TitleParams( / TextStyleParams( / textShadowBlur=... |
| `title.textStyle.textShadowColor` | 2 | TitleParams( / TextStyleParams( / textShadowColor=... |
| `title.textStyle.textShadowOffsetX` | 2 | TitleParams( / TextStyleParams( / textShadowOffsetX=... |
| `title.textStyle.textShadowOffsetY` | 2 | TitleParams( / TextStyleParams( / textShadowOffsetY=... |
| `title.textStyle.width` | 2 | TitleParams( / TextStyleParams( / width=... |
| `title.top` | 2 | TitleParams( / top=... |
| `toolbox.bottom` | 2 | ToolboxParams( / bottom=... |
| `toolbox.emphasis.iconStyle.borderColor` | 2 | ToolboxParams( / EmphasisParams( / IconStyleParams( / BorderColorParams / borderColor=... |
| `toolbox.feature.dataView.show` | 2 | ToolboxParams( / FeatureParams( / DataViewParams( / show=... |
| `toolbox.feature.dataZoom.show` | 2 | ToolboxParams( / FeatureParams( / DataZoomParams(InsideZoomParams=InsideZoomParams(...), SliderZoomParams=SliderZoomParams(...)) / show=... |
| `toolbox.feature.magicType.show` | 2 | ToolboxParams( / FeatureParams( / MagicTypeParams( / show=... |
| `toolbox.feature.magicType.type` | 2 | ToolboxParams( / FeatureParams( / MagicTypeParams( / type=... |
| `toolbox.feature.restore.show` | 2 | ToolboxParams( / FeatureParams( / RestoreParams( / show=... |
| `toolbox.feature.saveAsImage.show` | 2 | ToolboxParams( / FeatureParams( / SaveAsImageParams( / show=... |
| `toolbox.heigth` | 2 | ToolboxParams( / height=... |
| `toolbox.iconStyle.borderColor` | 2 | ToolboxParams( / IconStyleParams( / BorderColorParams / borderColor=... |
| `toolbox.iconStyle.color` | 2 | ToolboxParams( / IconStyleParams( / ColorParams / color=... |
| `toolbox.iconStyle.shadowBlur` | 2 | ToolboxParams( / IconStyleParams( / shadowBlur=... |
| `toolbox.iconStyle.shadowColor` | 2 | ToolboxParams( / IconStyleParams( / shadowColor=... |
| `toolbox.iconStyle.shadowOffsetX` | 2 | ToolboxParams( / IconStyleParams( / shadowOffsetX=... |
| `toolbox.iconStyle.shadowOffsetY` | 2 | ToolboxParams( / IconStyleParams( / shadowOffsetY=... |
| `toolbox.itemGap` | 2 | ToolboxParams( / itemGap=... |
| `toolbox.itemSize` | 2 | ToolboxParams( / itemSize=... |
| `toolbox.left` | 2 | ToolboxParams( / left=... |
| `toolbox.orient` | 2 | ToolboxParams( / orient=... |
| `toolbox.right` | 2 | ToolboxParams( / right=... |
| `toolbox.show` | 2 | ToolboxParams( / show=... |
| `toolbox.top` | 2 | ToolboxParams( / top=... |
| `toolbox.width` | 2 | ToolboxParams( / width=... |
| `tooltip` | 1 | TooltipParams |
| `tooltip.axisPointer.lineStyle.color` | 2 | TooltipParams( / AxisPointerParams( / LineStyleParams( / ColorParams / color=... |
| `tooltip.axisPointer.shadowStyle.color` | 2 | TooltipParams( / AxisPointerParams( / ShadowStyleParams( / ColorParams / color=... |
| `tooltip.axisPointer.shadowStyle.opacity` | 2 | TooltipParams( / AxisPointerParams( / ShadowStyleParams( / opacity=... |
| `tooltip.axisPointer.shadowStyle.shadowBlur` | 2 | TooltipParams( / AxisPointerParams( / ShadowStyleParams( / shadowBlur=... |
| `tooltip.axisPointer.shadowStyle.shadowOffsetX` | 2 | TooltipParams( / AxisPointerParams( / ShadowStyleParams( / shadowOffsetX=... |
| `tooltip.axisPointer.shadowStyle.shadowOffsetY` | 2 | TooltipParams( / AxisPointerParams( / ShadowStyleParams( / shadowOffsetY=... |
| `tooltip.axisPointer.type` | 2 | TooltipParams( / AxisPointerParams( / type=... |
| `tooltip.backgroundColor` | 2 | TooltipParams( / BackgroundColorParams / backgroundColor=... |
| `tooltip.borderColor` | 2 | TooltipParams( / BorderColorParams / borderColor=... |
| `tooltip.borderWidth` | 2 | TooltipParams( / borderWidth=... |
| `tooltip.padding` | 2 | TooltipParams( / padding=... |
| `tooltip.show` | 2 | TooltipParams( / show=... |
| `tooltip.textStyle.color` | 2 | TooltipParams( / TextStyleParams( / ColorParams / color / colorJS=... |
| `tooltip.textStyle.fontFamily` | 2 | TooltipParams( / TextStyleParams( / fontFamily=... |
| `tooltip.textStyle.fontStyle` | 2 | TooltipParams( / TextStyleParams( / fontStyle=... |
| `tooltip.textStyle.fontWeight` | 2 | TooltipParams( / TextStyleParams( / fontWeight=... |
| `tooltip.textStyle.height` | 2 | TooltipParams( / TextStyleParams( / height=... |
| `tooltip.textStyle.lineHeight` | 2 | TooltipParams( / TextStyleParams( / lineHeight=... |
| `tooltip.textStyle.textBorderColor` | 2 | TooltipParams( / TextStyleParams( / textBorderColor=... |
| `tooltip.textStyle.textBorderType` | 2 | TooltipParams( / TextStyleParams( / textBorderType=... |
| `tooltip.textStyle.textBorderWidth` | 2 | TooltipParams( / TextStyleParams( / textBorderWidth=... |
| `tooltip.textStyle.textShadowBlur` | 2 | TooltipParams( / TextStyleParams( / textShadowBlur=... |
| `tooltip.textStyle.textShadowColor` | 2 | TooltipParams( / TextStyleParams( / textShadowColor=... |
| `tooltip.textStyle.textShadowOffsetX` | 2 | TooltipParams( / TextStyleParams( / textShadowOffsetX=... |
| `tooltip.textStyle.textShadowOffsetY` | 2 | TooltipParams( / TextStyleParams( / textShadowOffsetY=... |
| `tooltip.textStyle.width` | 2 | TooltipParams( / TextStyleParams( / width=... |
| `tooltip.trigger` | 2 | TooltipParams( / trigger=... |
| `upperLabel.align` | 2 | UpperLabelParams( / align=... |
| `upperLabel.backgroundColor` | 2 | UpperLabelParams( / BackgroundColorParams / backgroundColor=... |
| `upperLabel.borderColor` | 2 | UpperLabelParams( / BorderColorParams / borderColor=... |
| `upperLabel.borderDashOffset` | 2 | UpperLabelParams( / borderDashOffset=... |
| `upperLabel.borderRadius` | 2 | UpperLabelParams( / borderRadius=... |
| `upperLabel.borderType` | 2 | UpperLabelParams( / borderType=... |
| `upperLabel.borderWidth` | 2 | UpperLabelParams( / borderWidth=... |
| `upperLabel.color` | 2 | UpperLabelParams( / ColorParams / color=... |
| `upperLabel.distance` | 2 | UpperLabelParams( / distance=... |
| `upperLabel.ellipsis` | 2 | UpperLabelParams( / ellipsis=... |
| `upperLabel.fontFamily` | 2 | UpperLabelParams( / fontFamily=... |
| `upperLabel.fontSize` | 2 | UpperLabelParams( / fontSize=... |
| `upperLabel.fontStyle` | 2 | UpperLabelParams( / fontStyle=... |
| `upperLabel.fontWeight` | 2 | UpperLabelParams( / fontWeight=... |
| `upperLabel.formatter` | 2 | UpperLabelParams( / FormatterParams / formatter / formatterJS=... |
| `upperLabel.height` | 2 | UpperLabelParams( / height=... |
| `upperLabel.lineHeight` | 2 | UpperLabelParams( / lineHeight=... |
| `upperLabel.offset` | 2 | UpperLabelParams( / offset=... |
| `upperLabel.overflow` | 2 | UpperLabelParams( / overflow=... |
| `upperLabel.padding` | 2 | UpperLabelParams( / padding=... |
| `upperLabel.position` | 2 | UpperLabelParams( / PositionParams / position=... |
| `upperLabel.rich` | 2 | UpperLabelParams( / RichParams=... |
| `upperLabel.richInheritPlainLabel` | 2 | UpperLabelParams( / richInheritPlainLabel=... |
| `upperLabel.rotate` | 2 | UpperLabelParams( / rotate=... |
| `upperLabel.shadowBlur` | 2 | UpperLabelParams( / shadowBlur=... |
| `upperLabel.shadowColor` | 2 | UpperLabelParams( / shadowColor=... |
| `upperLabel.shadowOffsetX` | 2 | UpperLabelParams( / shadowOffsetX=... |
| `upperLabel.shadowOffsetY` | 2 | UpperLabelParams( / shadowOffsetY=... |
| `upperLabel.show` | 2 | UpperLabelParams( / show=... |
| `upperLabel.textBorderColor` | 2 | UpperLabelParams( / textBorderColor=... |
| `upperLabel.textBorderDashOffset` | 2 | UpperLabelParams( / textBorderDashOffset=... |
| `upperLabel.textBorderType` | 2 | UpperLabelParams( / textBorderType=... |
| `upperLabel.textBorderWidth` | 2 | UpperLabelParams( / textBorderWidth=... |
| `upperLabel.textShadowBlur` | 2 | UpperLabelParams( / textShadowBlur=... |
| `upperLabel.textShadowColor` | 2 | UpperLabelParams( / textShadowColor=... |
| `upperLabel.textShadowOffsetX` | 2 | UpperLabelParams( / textShadowOffsetX=... |
| `upperLabel.textShadowOffsetY` | 2 | UpperLabelParams( / textShadowOffsetY=... |
| `upperLabel.verticalAlign` | 2 | UpperLabelParams( / verticalAlign=... |
| `upperLabel.width` | 2 | UpperLabelParams( / width=... |
| `value_var` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `var` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `vars` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `visibleMin` | 1 | visibleMin |
| `visualDimension` | 1 | visualDimension |
| `visualMap.InRange.color` | 2 | VisualMapParams( / InRangeParams( / ColorParams / color=... |
| `visualMap.InRange.opacity` | 2 | VisualMapParams( / InRangeParams( / opacity=... |
| `visualMap.InRange.symbol` | 2 | VisualMapParams( / InRangeParams( / symbol=... |
| `visualMap.InRange.symbolSize` | 2 | VisualMapParams( / InRangeParams( / symbolSize=... |
| `visualMap.backgroundColor` | 2 | VisualMapParams( / BackgroundColorParams / backgroundColor=... |
| `visualMap.borderColor` | 2 | VisualMapParams( / BorderColorParams / borderColor=... |
| `visualMap.borderWidth` | 2 | VisualMapParams( / borderWidth=... |
| `visualMap.bottom` | 2 | VisualMapParams( / bottom=... |
| `visualMap.left` | 2 | VisualMapParams( / left=... |
| `visualMap.max` | 2 | VisualMapParams( / max=... |
| `visualMap.min` | 2 | VisualMapParams( / min=... |
| `visualMap.orient` | 2 | VisualMapParams( / orient=... |
| `visualMap.right` | 2 | VisualMapParams( / right=... |
| `visualMap.show` | 2 | VisualMapParams( / show=... |
| `visualMap.top` | 2 | VisualMapParams( / top=... |
| `visualMax` | 1 | visualMax |
| `visualMin` | 1 | visualMin |
| `x` | 1 | x |
| `xAxis.axisLabel.align` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / align=... |
| `xAxis.axisLabel.backgroundColor` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / BackgroundColorParams / backgroundColor=... |
| `xAxis.axisLabel.borderColor` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / BorderColorParams / borderColor=... |
| `xAxis.axisLabel.borderRadius` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / borderRadius=... |
| `xAxis.axisLabel.borderType` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / borderType=... |
| `xAxis.axisLabel.borderWidth` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / borderWidth=... |
| `xAxis.axisLabel.color` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / ColorParams / color / colorJS=... |
| `xAxis.axisLabel.fontFamily` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / fontFamily=... |
| `xAxis.axisLabel.fontSize` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / fontSize=... |
| `xAxis.axisLabel.fontStyle` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / fontStyle=... |
| `xAxis.axisLabel.fontWeight` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / fontWeight=... |
| `xAxis.axisLabel.margin` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / margin=... |
| `xAxis.axisLabel.overflow` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / overflow=... |
| `xAxis.axisLabel.padding` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / padding=... |
| `xAxis.axisLabel.rotate` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / rotate=... |
| `xAxis.axisLabel.shadowBlur` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / shadowBlur=... |
| `xAxis.axisLabel.shadowColor` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / shadowColor=... |
| `xAxis.axisLabel.shadowOffsetX` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / shadowOffsetX=... |
| `xAxis.axisLabel.shadowOffsetY` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / shadowOffsetY=... |
| `xAxis.axisLabel.textBorderColor` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textBorderColor=... |
| `xAxis.axisLabel.textBorderType` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textBorderType=... |
| `xAxis.axisLabel.textBorderWidth` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textBorderWidth=... |
| `xAxis.axisLabel.textShadowBlur` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textShadowBlur=... |
| `xAxis.axisLabel.textShadowColor` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textShadowColor=... |
| `xAxis.axisLabel.textShadowOffsetX` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textShadowOffsetX=... |
| `xAxis.axisLabel.textShadowOffsetY` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / textShadowOffsetY=... |
| `xAxis.axisLabel.verticalAlign` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisLabelParams( / verticalAlign=... |
| `xAxis.axisTick.customValues` | 2 | AxisParams(XAxisParams=XAxisParams( / AxisTickParams( / customValues=... |
| `xAxis.max` | 2 | AxisParams(XAxisParams=XAxisParams( / max / maxJS=... |
| `xAxis.min` | 2 | AxisParams(XAxisParams=XAxisParams( / min / minJS=... |
| `xAxis.nameLocation` | 2 | AxisParams(XAxisParams=XAxisParams( / nameLocation=... |
| `xAxis.nameTextStyle.align` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / align=... |
| `xAxis.nameTextStyle.color` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / ColorParams / color=... |
| `xAxis.nameTextStyle.fontFamily` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / fontFamily=... |
| `xAxis.nameTextStyle.fontSize` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / fontSize=... |
| `xAxis.nameTextStyle.fontStyle` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / fontStyle=... |
| `xAxis.nameTextStyle.fontWeight` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / fontWeight=... |
| `xAxis.nameTextStyle.padding` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / padding=... |
| `xAxis.nameTextStyle.textShadowBlur` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / textShadowBlur=... |
| `xAxis.nameTextStyle.textShadowColor` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / textShadowColor=... |
| `xAxis.nameTextStyle.textShadowOffsetX` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / textShadowOffsetX=... |
| `xAxis.nameTextStyle.textShadowOffsetY` | 2 | AxisParams(XAxisParams=XAxisParams( / NameTextStyleParams( / textShadowOffsetY=... |
| `xAxis.position` | 2 | AxisParams(XAxisParams=XAxisParams( / PositionParams / position=... |
| `xAxis.splitNumber` | 2 | AxisParams(XAxisParams=XAxisParams( / splitNumber=... |
| `xAxis.title` | 2 | AxisParams(XAxisParams=XAxisParams( / name=... |
| `xAxis.values` | 2 | AxisParams(XAxisParams=XAxisParams( / DataParams / data=... |
| `x_index` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `y` | 1 | y |
| `yAxis.axisLabel.align` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / align=... |
| `yAxis.axisLabel.backgroundColor` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / BackgroundColorParams / backgroundColor=... |
| `yAxis.axisLabel.borderColor` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / BorderColorParams / borderColor=... |
| `yAxis.axisLabel.borderRadius` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / borderRadius=... |
| `yAxis.axisLabel.borderType` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / borderType=... |
| `yAxis.axisLabel.borderWidth` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / borderWidth=... |
| `yAxis.axisLabel.color` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / ColorParams / color / colorJS=... |
| `yAxis.axisLabel.fontFamily` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / fontFamily=... |
| `yAxis.axisLabel.fontSize` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / fontSize=... |
| `yAxis.axisLabel.fontStyle` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / fontStyle=... |
| `yAxis.axisLabel.fontWeight` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / fontWeight=... |
| `yAxis.axisLabel.margin` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / margin=... |
| `yAxis.axisLabel.overflow` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / overflow=... |
| `yAxis.axisLabel.padding` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / padding=... |
| `yAxis.axisLabel.rotate` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / rotate=... |
| `yAxis.axisLabel.shadowBlur` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / shadowBlur=... |
| `yAxis.axisLabel.shadowColor` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / shadowColor=... |
| `yAxis.axisLabel.shadowOffsetX` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / shadowOffsetX=... |
| `yAxis.axisLabel.shadowOffsetY` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / shadowOffsetY=... |
| `yAxis.axisLabel.textBorderColor` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textBorderColor=... |
| `yAxis.axisLabel.textBorderType` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textBorderType=... |
| `yAxis.axisLabel.textBorderWidth` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textBorderWidth=... |
| `yAxis.axisLabel.textShadowBlur` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textShadowBlur=... |
| `yAxis.axisLabel.textShadowColor` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textShadowColor=... |
| `yAxis.axisLabel.textShadowOffsetX` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textShadowOffsetX=... |
| `yAxis.axisLabel.textShadowOffsetY` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / textShadowOffsetY=... |
| `yAxis.axisLabel.verticalAlign` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisLabelParams( / verticalAlign=... |
| `yAxis.axisTick.customValues` | 2 | AxisParams(YAxisParams=YAxisParams( / AxisTickParams( / customValues=... |
| `yAxis.max` | 2 | AxisParams(YAxisParams=YAxisParams( / max / maxJS=... |
| `yAxis.min` | 2 | AxisParams(YAxisParams=YAxisParams( / min / minJS=... |
| `yAxis.nameLocation` | 2 | AxisParams(YAxisParams=YAxisParams( / nameLocation=... |
| `yAxis.nameTextStyle.align` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / align=... |
| `yAxis.nameTextStyle.color` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / ColorParams / color=... |
| `yAxis.nameTextStyle.fontFamily` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / fontFamily=... |
| `yAxis.nameTextStyle.fontSize` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / fontSize=... |
| `yAxis.nameTextStyle.fontStyle` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / fontStyle=... |
| `yAxis.nameTextStyle.fontWeight` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / fontWeight=... |
| `yAxis.nameTextStyle.padding` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / padding=... |
| `yAxis.nameTextStyle.textShadowBlur` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / textShadowBlur=... |
| `yAxis.nameTextStyle.textShadowColor` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / textShadowColor=... |
| `yAxis.nameTextStyle.textShadowOffsetX` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / textShadowOffsetX=... |
| `yAxis.nameTextStyle.textShadowOffsetY` | 2 | AxisParams(YAxisParams=YAxisParams( / NameTextStyleParams( / textShadowOffsetY=... |
| `yAxis.position` | 2 | AxisParams(YAxisParams=YAxisParams( / PositionParams / position=... |
| `yAxis.splitNumber` | 2 | AxisParams(YAxisParams=YAxisParams( / splitNumber=... |
| `yAxis.title` | 2 | AxisParams(YAxisParams=YAxisParams( / name=... |
| `yAxis.values` | 2 | AxisParams(YAxisParams=YAxisParams( / DataParams / data=... |
| `y_index` | 5 | Reference helper/model argument, not a distinct plotting presentation capability; no flattened helper interface is reproduced. |
| `z` | 1 | z |
| `zAxis.title` | 2 | ZAxis3DParams( / name=... |
| `zAxis.values` | 2 | ZAxis3DParams( / DataParams / data=... |
| `zoomToNodeRatio` | 1 | zoomToNodeRatio |

</details>
