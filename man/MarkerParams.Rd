\encoding{UTF-8}
\name{MarkerParams}
\alias{MarkerParams}
\title{MarkerParams typed configuration}
\description{MarkerParams authors native marker configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{MarkerParams(`content` = .pe_missing, `renderMode` = .pe_missing, `style` = .pe_missing, `StyleParams` = .pe_missing)}
\arguments{
\item{content}{Authors the native content property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: RichTextTooltipMarker, TooltipMarker.}
\item{renderMode}{Authors the native renderMode property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: TooltipRenderMode. Declared literal alternatives: \{"string": ["html", "richText"]\}. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: RichTextTooltipMarker, TooltipMarker.}
\item{style}{Authors the native style property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: Dictionary<unknown>. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: RichTextTooltipMarker, TooltipMarker.}
\item{StyleParams}{One StyleParams value or StyleParams(NamedComponentsParams=NamedComponentsParams(names=..., ComponentsParams=ComponentsParams(StyleParams(...), ...))) for exact native record keys. Authors the native style property. Raw configuration dictionaries and a different Params type refuse. Native declaration: Dictionary<unknown>. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: RichTextTooltipMarker, TooltipMarker.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{MarkerParams(content="Revenue")}
\seealso{\code{Update}, \code{Lines}}
