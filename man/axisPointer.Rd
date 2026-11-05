\name{axisPointer}
\alias{axisPointer}
\title{axisPointer native ECharts configuration}
\description{Typed configuration for PlotEngineField\_axisPointer. Omission inherits existing values; explicit NULL clears a value.}
\usage{axisPointer(`animation` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasingUpdate` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `handle` = .pe_missing, `id` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `link` = .pe_missing, `mainType` = .pe_missing, `name` = .pe_missing, `seriesDataIndices` = .pe_missing, `shadowStyle` = .pe_missing, `show` = .pe_missing, `snap` = .pe_missing, `status` = .pe_missing, `triggerEmphasis` = .pe_missing, `triggerOn` = .pe_missing, `triggerTooltip` = .pe_missing, `type` = .pe_missing, `value` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing, `axis` = .pe_missing, `crossStyle` = .pe_missing)}
\arguments{
\item{animation}{Controls the native animation setting of PlotEngineField_axisPointer. Native path: animation. Native declaration: (boolean) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Controls the native animation duration update setting of PlotEngineField_axisPointer. Native path: animationDurationUpdate. Native declaration: number. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Controls the native animation easing update setting of PlotEngineField_axisPointer. Native path: animationEasingUpdate. Native declaration: ZREasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of PlotEngineField_axisPointer. Native path: coord. Native declaration: CoordinateSystemDataCoord. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{Controls the native coordinate system setting of PlotEngineField_axisPointer. Native path: coordinateSystem. Native declaration: string. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of PlotEngineField_axisPointer. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{handle}{Controls the native handle setting of PlotEngineField_axisPointer. Native path: handle. Native declaration: (\{
        show?: boolean;
        icon?: string;



        size?: number | number[];



        margin?: number;
        color?: ColorString;



        throttle?: number;
    \}) & (ShadowOptionMixin). Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PlotEngineField_axisPointer. Native path: id. Native declaration: OptionId. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_axisPointer. Native path: label. Native declaration: (LabelOption) & (\{
        precision?: 'auto' | number;
        margin?: number;



        formatter?: string | ((params: LabelFormatterParams) => string);
    \}) | Object | (LabelOption) & (\{
        precision?: 'auto' | number;
        margin?: number;



        formatter?: string | ((params: LabelFormatterParams) => string);
    \}) | Object | Object | Object. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, Grid3DOption.axisPointer, TooltipOption.axisPointer, XAxis3DOption.axisPointer, YAxis3DOption.axisPointer, ZAxis3DOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Available when type is 'line' Native path: lineStyle. Native declaration: LineStyleOption. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, Grid3DOption.axisPointer, TooltipOption.axisPointer, XAxis3DOption.axisPointer, YAxis3DOption.axisPointer, ZAxis3DOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{link}{Controls the native link setting of PlotEngineField_axisPointer. Native path: link. Native declaration: AxisPointerLink[]. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of PlotEngineField_axisPointer. Native path: mainType. Native declaration: 'axisPointer'. Literal alternatives: \{"string": ["axisPointer"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_axisPointer. Native path: name. Native declaration: OptionName. Applicable native nodes: AxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesDataIndices}{Controls the native series data indices setting of PlotEngineField_axisPointer. Native path: seriesDataIndices. Native declaration: \{
        seriesIndex: number;
        dataIndex: number;
        dataIndexInside: number;
    \}[]. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{shadowStyle}{Available when type is 'shadow' Native path: shadowStyle. Native declaration: AreaStyleOption. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of PlotEngineField_axisPointer. Native path: show. Native declaration: (boolean) | ('auto') | boolean | (boolean) | ('auto') | boolean | boolean | boolean. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, Grid3DOption.axisPointer, TooltipOption.axisPointer, XAxis3DOption.axisPointer, YAxis3DOption.axisPointer, ZAxis3DOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{snap}{Controls the native snap setting of PlotEngineField_axisPointer. Native path: snap. Native declaration: boolean. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{status}{Controls the native status setting of PlotEngineField_axisPointer. Native path: status. Native declaration: ('show') | ('hide'). Literal alternatives: \{"string": ["show", "hide"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{triggerEmphasis}{Controls the native trigger emphasis setting of PlotEngineField_axisPointer. Native path: triggerEmphasis. Native declaration: boolean. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{triggerOn}{Controls the native trigger on setting of PlotEngineField_axisPointer. Native path: triggerOn. Native declaration: ('click') | ('mousemove') | ('none') | ('mousemove|click'). Literal alternatives: \{"string": ["click", "mousemove", "none", "mousemove|click"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{triggerTooltip}{Controls the native trigger tooltip setting of PlotEngineField_axisPointer. Native path: triggerTooltip. Native declaration: boolean. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of PlotEngineField_axisPointer. Native path: type. Native declaration: ('line') | ('shadow') | ('cross') | ('none') | ('line') | ('shadow') | ('none') | ('line') | ('shadow') | ('cross') | ('none'). Literal alternatives: \{"string": ["line", "shadow", "cross", "none"]\}. Other declared type alternatives remain available. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{current value. When using axisPointer.handle, value can be set to define the initial position of axisPointer. Native path: value. Native declaration: ScaleDataValue. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of PlotEngineField_axisPointer. Native path: z. Native declaration: number. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{Controls the native zlevel setting of PlotEngineField_axisPointer. Native path: zlevel. Native declaration: number. Applicable native nodes: AxisPointerOption, CommonAxisPointerOption, TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axis}{Controls the native axis setting of PlotEngineField_axisPointer. Native path: axis. Native declaration: ('auto') | ('x') | ('y') | ('angle') | ('radius'). Literal alternatives: \{"string": ["auto", "x", "y", "angle", "radius"]\}. Other declared type alternatives remain available. Applicable native nodes: TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{crossStyle}{Controls the native cross style setting of PlotEngineField_axisPointer. Native path: crossStyle. Native declaration: (LineStyleOption) & (\{
            textStyle?: LabelOption;
        \}). Applicable native nodes: TooltipOption.axisPointer. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
