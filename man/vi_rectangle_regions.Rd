\name{vi_rectangle_regions}
\alias{vi_rectangle_regions}
\title{Draw supplied rectangular uncertainty or decision regions}
\usage{vi_rectangle_regions(data, x_lower, x_upper, y_lower, y_upper, region,
 label = NULL, points = NULL, x = NULL, y = NULL, point_id = NULL,
 title = "Supplied rectangular regions", x_label = "x", y_label = "y",
 palette = c("#2563eb", "#d97706", "#0f766e"), opacity = .16,
 metadata = list(), native = list(), controls = NULL)}
\arguments{
\item{data}{Supplied table or prepared region table.}
\item{x_lower,x_upper,y_lower,y_upper}{Numeric supplied rectangle endpoints.}
\item{region}{Unique typed region-identity column.}
\item{label}{Optional display-label column; labels need not be unique.}
\item{points}{Optional supplied draw table or prepared table.}
\item{x,y,point_id}{Draw coordinates and optional identity column.}
\item{title,x_label,y_label,palette,opacity}{Display settings.}
\item{metadata}{Supplied region meaning, level, source and other metadata for raw tables.}
\item{native,controls}{Existing native option overrides and VI controls.}}
\description{Draws explicit axis-aligned rectangles and optional supplied points using native markArea and scatter. It never infers joint coverage from marginal intervals, computes probabilities or assigns point membership. Region and point identities remain typed in metadata.}
\value{An ordinary vi_chart.}
