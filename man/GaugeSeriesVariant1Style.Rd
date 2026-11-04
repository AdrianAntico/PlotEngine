\name{GaugeSeriesVariant1Style}
\alias{GaugeSeriesVariant1Style}
\title{GaugeSeriesVariant1Style native ECharts configuration}
\description{Typed configuration for GaugeSeriesOption$1. Omission inherits existing values; explicit NULL clears a value.}
\usage{GaugeSeriesVariant1Style(`anchor` = .pe_missing, `animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `axisLabel` = .pe_missing, `axisLine` = .pe_missing, `axisTick` = .pe_missing, `blendMode` = .pe_missing, `blur` = .pe_missing, `calendarId` = .pe_missing, `calendarIndex` = .pe_missing, `center` = .pe_missing, `clockwise` = .pe_missing, `color` = .pe_missing, `colorBy` = .pe_missing, `colorLayer` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `cursor` = .pe_missing, `data` = .pe_missing, `dataGroupId` = .pe_missing, `datasetId` = .pe_missing, `datasetIndex` = .pe_missing, `detail` = .pe_missing, `dimensions` = .pe_missing, `emphasis` = .pe_missing, `encode` = .pe_missing, `endAngle` = .pe_missing, `hoverLayerThreshold` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `labelLayout` = .pe_missing, `labelLine` = .pe_missing, `legendHoverLink` = .pe_missing, `mainType` = .pe_missing, `markArea` = .pe_missing, `markLine` = .pe_missing, `markPoint` = .pe_missing, `matrixId` = .pe_missing, `matrixIndex` = .pe_missing, `max` = .pe_missing, `min` = .pe_missing, `name` = .pe_missing, `pointer` = .pe_missing, `progress` = .pe_missing, `progressive` = .pe_missing, `progressiveChunkMode` = .pe_missing, `progressiveThreshold` = .pe_missing, `radius` = .pe_missing, `select` = .pe_missing, `selectedMap` = .pe_missing, `selectedMode` = .pe_missing, `seriesLayoutBy` = .pe_missing, `silent` = .pe_missing, `sourceHeader` = .pe_missing, `splitLine` = .pe_missing, `splitNumber` = .pe_missing, `startAngle` = .pe_missing, `stateAnimation` = .pe_missing, `title` = .pe_missing, `tooltip` = .pe_missing, `type` = .pe_missing, `universalTransition` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{anchor}{Controls the native anchor setting of GaugeSeriesOption$1. Native path: anchor. Native declaration: AnchorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animation}{If enable animation Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: number | AnimationDelayCallback. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: number | AnimationDelayCallback. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: number | AnimationDurationCallback. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDurationUpdate. Native declaration: number | AnimationDurationCallback. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Easing of data update animation. Native path: animationEasingUpdate. Native declaration: AnimationEasing. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axisLabel}{Controls the native axis label setting of GaugeSeriesOption$1. Native path: axisLabel. Native declaration: Omit<LabelOption, 'rotate'> & \{
        formatter?: LabelFormatter$1 | string;
        rotate?: 'tangential' | 'radial' | number;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axisLine}{Controls the native axis line setting of GaugeSeriesOption$1. Native path: axisLine. Native declaration: \{
        show?: boolean;
        roundCap?: boolean;
        lineStyle?: Omit<LineStyleOption, 'color'> & \{
            color?: GaugeColorStop[];
        \};
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{axisTick}{Controls the native axis tick setting of GaugeSeriesOption$1. Native path: axisTick. Native declaration: \{
        show?: boolean;
        splitNumber?: number;
           
                         
           
        length?: number | string;
        distance?: number;
        lineStyle?: LineStyleOption;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blendMode}{Controls the native blend mode setting of GaugeSeriesOption$1. Native path: blendMode. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{calendarId}{Controls the native calendar id setting of GaugeSeriesOption$1. Native path: calendarId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{calendarIndex}{Controls the native calendar index setting of GaugeSeriesOption$1. Native path: calendarIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{center}{Controls the native center setting of GaugeSeriesOption$1. Native path: center. Native declaration: (number | string)[] | TNuance['centerExtra']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{clockwise}{Controls the native clockwise setting of GaugeSeriesOption$1. Native path: clockwise. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of GaugeSeriesOption$1. Native path: color. Native declaration: ZRColor | ZRColor[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorBy}{Controls the native color by setting of GaugeSeriesOption$1. Native path: colorBy. Native declaration: ColorBy. Literal alternatives: \{"string": ["series", "data"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorLayer}{Controls the native color layer setting of GaugeSeriesOption$1. Native path: colorLayer. Native declaration: ZRColor[][]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of GaugeSeriesOption$1. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{Controls the native coordinate system setting of GaugeSeriesOption$1. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of GaugeSeriesOption$1. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Cursor when mouse on the elements Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{data}{Controls the native data setting of GaugeSeriesOption$1. Native path: data. Native declaration: (OptionDataValueNumeric | GaugeDataItemOption)[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{dataGroupId}{groupId of data. can be used for doing drilldown / up animation It will be ignored if: - groupId is specified in each data - encode.itemGroupId is given. Native path: dataGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{datasetId}{Controls the native dataset id setting of GaugeSeriesOption$1. Native path: datasetId. Native declaration: string | number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{datasetIndex}{Controls the native dataset index setting of GaugeSeriesOption$1. Native path: datasetIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{detail}{Controls the native detail setting of GaugeSeriesOption$1. Native path: detail. Native declaration: DetailOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{dimensions}{Controls the native dimensions setting of GaugeSeriesOption$1. Native path: dimensions. Native declaration: DimensionDefinitionLoose[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{encode}{Controls the native encode setting of GaugeSeriesOption$1. Native path: encode. Native declaration: OptionEncode. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{endAngle}{Controls the native end angle setting of GaugeSeriesOption$1. Native path: endAngle. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hoverLayerThreshold}{Controls the native hover layer threshold setting of GaugeSeriesOption$1. Native path: hoverLayerThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of GaugeSeriesOption$1. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of GaugeSeriesOption$1. Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLayout}{Overall label layout option in label layout stage. Native path: labelLayout. Native declaration: LabelLayoutOption | LabelLayoutOptionCallback. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of GaugeSeriesOption$1. Native path: labelLine. Native declaration: LabelLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{legendHoverLink}{Controls the native legend hover link setting of GaugeSeriesOption$1. Native path: legendHoverLink. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of GaugeSeriesOption$1. Native path: mainType. Native declaration: 'series'. Literal alternatives: \{"string": ["series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{markArea}{Controls the native mark area setting of GaugeSeriesOption$1. Native path: markArea. Native declaration: MarkAreaOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{markLine}{Controls the native mark line setting of GaugeSeriesOption$1. Native path: markLine. Native declaration: MarkLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{markPoint}{Controls the native mark point setting of GaugeSeriesOption$1. Native path: markPoint. Native declaration: MarkPointOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{matrixId}{Controls the native matrix id setting of GaugeSeriesOption$1. Native path: matrixId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{matrixIndex}{Controls the native matrix index setting of GaugeSeriesOption$1. Native path: matrixIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{max}{Controls the native max setting of GaugeSeriesOption$1. Native path: max. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{min}{Controls the native min setting of GaugeSeriesOption$1. Native path: min. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of GaugeSeriesOption$1. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{pointer}{Controls the native pointer setting of GaugeSeriesOption$1. Native path: pointer. Native declaration: PointerOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progress}{Controls the native progress setting of GaugeSeriesOption$1. Native path: progress. Native declaration: ProgressOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressive}{Configurations about progressive rendering Native path: progressive. Native declaration: number | false. Literal alternatives: \{"boolean": [false]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveChunkMode}{Controls the native progressive chunk mode setting of GaugeSeriesOption$1. Native path: progressiveChunkMode. Native declaration: 'mod'. Literal alternatives: \{"string": ["mod"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveThreshold}{Controls the native progressive threshold setting of GaugeSeriesOption$1. Native path: progressiveThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{radius}{Controls the native radius setting of GaugeSeriesOption$1. Native path: radius. Native declaration: number | string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMap}{Map of selected data key is name or index of data. Native path: selectedMap. Native declaration: Dictionary<boolean> | 'all'. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMode}{Controls the native selected mode setting of GaugeSeriesOption$1. Native path: selectedMode. Native declaration: 'single' | 'multiple' | 'series' | boolean. Literal alternatives: \{"string": ["single", "multiple", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesLayoutBy}{Controls the native series layout by setting of GaugeSeriesOption$1. Native path: seriesLayoutBy. Native declaration: SeriesLayoutBy. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{silent}{Controls the native silent setting of GaugeSeriesOption$1. Native path: silent. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{sourceHeader}{Controls the native source header setting of GaugeSeriesOption$1. Native path: sourceHeader. Native declaration: OptionSourceHeader. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{splitLine}{Controls the native split line setting of GaugeSeriesOption$1. Native path: splitLine. Native declaration: \{
        show?: boolean;
           
                         
           
        length?: number;
        distance?: number;
        lineStyle?: LineStyleOption;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{splitNumber}{Controls the native split number setting of GaugeSeriesOption$1. Native path: splitNumber. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{startAngle}{Controls the native start angle setting of GaugeSeriesOption$1. Native path: startAngle. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateAnimation}{Animation config for state transition. Native path: stateAnimation. Native declaration: AnimationOption$1. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of GaugeSeriesOption$1. Native path: title. Native declaration: TitleOption$1. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of GaugeSeriesOption$1. Native path: tooltip. Native declaration: SeriesTooltipOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of GaugeSeriesOption$1. Native path: type. Native declaration: 'gauge'. Literal alternatives: \{"string": ["gauge"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{universalTransition}{If enabled universal transition cross series. @example universalTransition: true universalTransition: \{ enabled: true \} Native path: universalTransition. Native declaration: boolean | UniversalTransitionOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of GaugeSeriesOption$1. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{Controls the native zlevel setting of GaugeSeriesOption$1. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
