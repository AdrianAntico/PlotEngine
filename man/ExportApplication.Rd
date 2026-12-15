\name{ExportApplication}
\alias{ExportApplication}
\title{Publish a connected Display inside a custom HTML page}
\usage{ExportApplication(chart, path, template, overwrite = FALSE)}
\arguments{
\item{chart}{A Display with link_by and a TableEngine table.}
\item{path}{Destination HTML file.}
\item{template}{Trusted HTML string containing one \code{<!--plotengine-->} in its body. Scripts after the slot can use \code{window.plotApplication}.}
\item{overwrite}{Replace an existing file.}
}
\description{Embeds the runtime and supplied panels offline. Use only trusted templates and data intended for the recipient.}
\value{The path, invisibly.}
