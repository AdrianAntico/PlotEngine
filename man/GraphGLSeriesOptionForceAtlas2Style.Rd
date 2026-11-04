\name{GraphGLSeriesOptionForceAtlas2Style}
\alias{GraphGLSeriesOptionForceAtlas2Style}
\title{GraphGLSeriesOptionForceAtlas2Style native ECharts configuration}
\description{Typed configuration for GraphGLSeriesOption.forceAtlas2. Omission inherits existing values; explicit NULL clears a value.}
\usage{GraphGLSeriesOptionForceAtlas2Style(`GPU` = .pe_missing, `barnesHutOptimize` = .pe_missing, `edgeWeight` = .pe_missing, `edgeWeightInfluence` = .pe_missing, `gravity` = .pe_missing, `gravityCenter` = .pe_missing, `linLogMode` = .pe_missing, `maxSteps` = .pe_missing, `nodeWeight` = .pe_missing, `preventOverlap` = .pe_missing, `repulsionByDegree` = .pe_missing, `scaling` = .pe_missing, `steps` = .pe_missing, `stopThreshold` = .pe_missing, `strongGravityMode` = .pe_missing)}
\arguments{
\item{GPU}{Whether to enable GPU layout. Native path: GPU. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{barnesHutOptimize}{Whether to enable \eqn{\backslash}[Barnes Hut\eqn{\backslash}] ([https://en.wikipedia.org/wiki/Barnes\%E2\%80\%93Hut\eqn{\backslash}_simulation](https://en.wikipedia.org/wiki/Barnes\%E2\%80\%93Hut_simulation)) optimization, valid when [forceAtlas2.GPU](option-gl.series-graphGL.md#forceAtlas2.GPU) is false.

The default is on when the number of nodes > 1000. Native path: barnesHutOptimize. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{edgeWeight}{The weight distribution of the edges. Mapped from [links.value](option-gl.series-graphGL.md#links.value).

Support is set to a single number, which is the uniform weight value. Native path: edgeWeight. Native declaration: Array|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{edgeWeightInfluence}{The influence factor of the edge weight. The larger the value, the greater the effect of edge weight on gravity.

Note: This factor is exponential, so it is invalid when the edge weights are `0` and `1`. Native path: edgeWeightInfluence. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{gravity}{The gravity that the node is subjected to. This force will make the nodes close to the center. Native path: gravity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{gravityCenter}{The position of the gravity center. By default, is the middle point of the initial position. Native path: gravityCenter. Native declaration: Array. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{linLogMode}{Whether it is the `lin-log` mode. The `lin-log` mode makes the nodes of the cluster more compact. Native path: linLogMode. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{maxSteps}{Controls the native max steps setting of GraphGLSeriesOption.forceAtlas2. Native path: maxSteps. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{nodeWeight}{The weight distribution of the nodes. Mapped from [nodes.value](option-gl.series-graphGL.md#nodes.value).

Support is set to a single number, which is the uniform weight value. Native path: nodeWeight. Native declaration: Array|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{preventOverlap}{Whether to prevent the nodes from overlapping. Native path: preventOverlap. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{repulsionByDegree}{Whether to calculate the repulsion factor of the node according to the degree of nodes, it is recommended to turn it on. Native path: repulsionByDegree. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{scaling}{The scaling factor of the layout. The larger the value, the greater the repulsive force between the nodes. Native path: scaling. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{steps}{The number of iterations of an update. Because the force-guided algorithm usually draws the results of each iteration, but because the drawing time tends to be greater than the layout time, the layout efficiency will be reduced. At this time, we can set a larger `steps` parameter to ensure the layout and Draw time equalization and speed up the layout. Native path: steps. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stopThreshold}{Stops the threshold of the layout and stops the layout when the global velocity factor of the layout is less than this threshold. Set to 0 to never stop. Native path: stopThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{strongGravityMode}{Controls the native strong gravity mode setting of GraphGLSeriesOption.forceAtlas2. Native path: strongGravityMode. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
