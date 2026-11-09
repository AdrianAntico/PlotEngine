\name{CaptureSize}
\alias{CaptureSize}
\title{Store an explicit browser size capture on a chart or display}
\description{
Applies a version 1 size record to a retained chart or display.
Drag gestures stay in the browser until this record is stored and saved.
}
\usage{CaptureSize(chart, capture)}
\arguments{
\item{chart}{Retained chart or display.}
\item{capture}{List with version 1, host width and height, and board column weights.}
}
\value{The retained chart or display with those sizes stored.}
\details{
Standalone width must be at least 160 and height at least 120.
Panel height must be at least 100. Column weights must be positive.
The original object is unchanged until the returned value is kept.
}
\seealso{\code{Save}, \code{Open}, \code{Display}}
