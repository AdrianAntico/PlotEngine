\encoding{UTF-8}
\name{DocumentCapabilities}
\alias{DocumentCapabilities}
\title{Which charts are native Word charts}
\description{One row per family. placement is native-chart or vector-image.}
\usage{DocumentCapabilities(family=NULL, kind=NULL)}
\arguments{
\item{family}{Optional family name.}
\item{kind}{Optional kind name.}
}
\value{A list of placement records from the same table SlideCapabilities reads.}
\seealso{\code{AddToDocument}, \code{SlideCapabilities}}
