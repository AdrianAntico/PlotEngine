\name{Export}
\alias{Export}
\title{Export interactive HTML using the existing local renderer assets.}
\description{Export interactive HTML using the existing local renderer assets.}
\usage{Export(chart, path, overwrite=FALSE, format="html", PptxFrameParams=NULL, SlideExportParams=NULL) }
\arguments{
\item{chart}{Existing retained chart or host-specific live handle.}
\item{path}{Existing/new file or export path as appropriate. R editable chart archives use .rds; themes use portable JSON. format pptx is a .pptx file.}
\item{overwrite}{For format pptx, replace an existing file. HTML export still refuses an existing directory.}
\item{format}{html (default) or pptx. html is the existing folder export.}
\item{PptxFrameParams}{Optional PptxFrameParams box for format pptx. Omitted uses the 16:9 slide minus a half-inch margin.}
\item{SlideExportParams}{Optional SlideExportParams for format pptx.}
}
\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}
\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.}
\seealso{\code{Lines}, \code{Update}, \code{TitleStyle}}
