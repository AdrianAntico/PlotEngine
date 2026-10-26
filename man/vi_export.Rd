\name{vi_export}
\alias{vi_export}
\title{Export a VI display with local assets and integrity receipts}
\usage{vi_export(x, path, title = "VisualizationIntelligence display")}
\arguments{
\item{x}{A VI chart, widget, retained layout, board, tabs or sections.}
\item{path}{A new directory. Missing parent directories are created; existing output paths refuse.}
\item{title}{Browser document title.}}
\description{Saves the existing chart lifecycle with local assets, original license notices and a SHA-256 inventory. Requires the suggested digest package.}
\details{Data and JavaScript callbacks are embedded. Export only material the recipient may receive. No RDS or source is copied. Evolution starts at the authored frame. Host access control belongs to the consumer; this is not authentication or a sandbox. Integrity hashes are not a signature.}
\value{Invisible receipt containing index and manifest paths.}
