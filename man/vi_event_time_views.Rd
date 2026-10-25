\name{vi_event_time_views}
\alias{vi_event_time_views}
\title{Inspect supplied event-time functions and numbers at risk}
\usage{vi_event_time_views(data, time, value, at_risk = NULL, interval = NULL,
 title = "Supplied event-time function", value_label = value,
 color = "#2563eb", native = list(), controls = NULL)}
\arguments{
\item{data}{Prepared supplied data with retained source and uncertainty metadata.}
\item{time,value}{Numeric time and supplied function-value columns. Times must be strictly increasing.}
\item{at_risk}{Optional supplied risk-count column. No risk sets are computed.}
\item{interval}{Optional supplied uncertainty record ID. Endpoints are drawn only at supplied times.}
\item{title,value_label,color}{Ordinary display settings.}
\item{native}{Native ECharts overrides for the curve.}
\item{controls}{Existing VI controls.}}
\description{Returns ordinary charts for right-continuous supplied survival, cumulative-incidence or other event-time functions, and optional supplied numbers at risk. No estimator, transformation, normalization or extrapolation is performed. Missing function values remain gaps.}
\value{Named list with curve and optional risk charts, usable by vi_board or vi_update_many.}
