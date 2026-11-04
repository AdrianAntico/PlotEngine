\name{TooltipOptionAxisPointerStyle}
\alias{TooltipOptionAxisPointerStyle}
\title{TooltipOptionAxisPointerStyle native ECharts configuration}
\description{Typed configuration for TooltipOption.axisPointer. Omission inherits existing values; explicit NULL clears a value.}
\usage{TooltipOptionAxisPointerStyle(`animation` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasingUpdate` = .pe_missing, `axis` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `crossStyle` = .pe_missing, `handle` = .pe_missing, `id` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `link` = .pe_missing, `mainType` = .pe_missing, `name` = .pe_missing, `seriesDataIndices` = .pe_missing, `shadowStyle` = .pe_missing, `show` = .pe_missing, `snap` = .pe_missing, `status` = .pe_missing, `triggerEmphasis` = .pe_missing, `triggerOn` = .pe_missing, `triggerTooltip` = .pe_missing, `type` = .pe_missing, `value` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{animation}{Controls the native animation setting of TooltipOption.axisPointer. Native path: animation. Native declaration: (boolean) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Controls the native animation duration update setting of TooltipOption.axisPointer. Native path: animationDurationUpdate. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Controls the native animation easing update setting of TooltipOption.axisPointer. Native path: animationEasingUpdate. Native declaration: ZREasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axis}{Controls the native axis setting of TooltipOption.axisPointer. Native path: axis. Native declaration: ('auto') | ('x') | ('y') | ('angle') | ('radius'). Literal alternatives: \{"string": ["auto", "x", "y", "angle", "radius"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of TooltipOption.axisPointer. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{Controls the native coordinate system setting of TooltipOption.axisPointer. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of TooltipOption.axisPointer. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{crossStyle}{Controls the native cross style setting of TooltipOption.axisPointer. Native path: crossStyle. Native declaration: (LineStyleOption) & (\{
            textStyle?: LabelOption;
        \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{handle}{Controls the native handle setting of TooltipOption.axisPointer. Native path: handle. Native declaration: (\{
        show?: boolean;
        icon?: string;



        size?: number | number[];



        margin?: number;
        color?: ColorString;



        throttle?: number;
    \}) & (ShadowOptionMixin). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of TooltipOption.axisPointer. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of TooltipOption.axisPointer. Native path: label. Native declaration: (LabelOption) & (\{
        precision?: 'auto' | number;
        margin?: number;



        formatter?: string | ((params: LabelFormatterParams) => string);
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of TooltipOption.axisPointer. Native path: lineStyle. Native declaration: LineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{link}{Controls the native link setting of TooltipOption.axisPointer. Native path: link. Native declaration: AxisPointerLink[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of TooltipOption.axisPointer. Native path: mainType. Native declaration: 'axisPointer'. Literal alternatives: \{"string": ["axisPointer"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of TooltipOption.axisPointer. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesDataIndices}{Controls the native series data indices setting of TooltipOption.axisPointer. Native path: seriesDataIndices. Native declaration: \{
        seriesIndex: number;
        dataIndex: number;
        dataIndexInside: number;
    \}[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{shadowStyle}{Controls the native shadow style setting of TooltipOption.axisPointer. Native path: shadowStyle. Native declaration: AreaStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of TooltipOption.axisPointer. Native path: show. Native declaration: (boolean) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{snap}{Controls the native snap setting of TooltipOption.axisPointer. Native path: snap. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{status}{Controls the native status setting of TooltipOption.axisPointer. Native path: status. Native declaration: ('show') | ('hide'). Literal alternatives: \{"string": ["show", "hide"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{triggerEmphasis}{Controls the native trigger emphasis setting of TooltipOption.axisPointer. Native path: triggerEmphasis. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{triggerOn}{Controls the native trigger on setting of TooltipOption.axisPointer. Native path: triggerOn. Native declaration: ('click') | ('mousemove') | ('none') | ('mousemove|click'). Literal alternatives: \{"string": ["click", "mousemove", "none", "mousemove|click"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{triggerTooltip}{Controls the native trigger tooltip setting of TooltipOption.axisPointer. Native path: triggerTooltip. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of TooltipOption.axisPointer. Native path: type. Native declaration: ('line') | ('shadow') | ('cross') | ('none'). Literal alternatives: \{"string": ["line", "shadow", "cross", "none"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of TooltipOption.axisPointer. Native path: value. Native declaration: ScaleDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of TooltipOption.axisPointer. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{Controls the native zlevel setting of TooltipOption.axisPointer. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
