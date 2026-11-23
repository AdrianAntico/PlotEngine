\encoding{UTF-8}
\name{DocumentParams}
\alias{DocumentParams}
\title{DocumentParams Word placement}
\description{A .docx path, a 0-based paragraph index, and the chart extent in English Metric Units.}
\usage{DocumentParams(path, index, width, height)}
\arguments{
\item{path}{Path of the .docx file. A missing file is created when index is 0.}
\item{index}{0-based paragraph index. The chart is inserted at this paragraph.}
\item{width}{Positive integer width in EMU. 914400 EMU is one inch.}
\item{height}{Positive integer height in EMU.}
}
\value{A typed DocumentParams value.}
\seealso{\code{AddToDocument}}
