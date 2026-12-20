\encoding{UTF-8}
\name{DimensionsParams}
\alias{DimensionsParams}
\title{DimensionsParams typed configuration}
\description{DimensionsParams authors native dimensions configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{DimensionsParams(`name` = .pe_missing, `type` = .pe_missing, `displayName` = .pe_missing, `ComponentsParams` = .pe_missing)}
\arguments{
\item{name}{Authors the native name property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: DimensionName. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: DimensionDefinition, DimensionDefinitionLoose.}
\item{type}{Authors the native type property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: DataStoreDimensionType. Declared literal alternatives: \{"string": ["float", "int", "ordinal", "number", "time"]\}. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: DimensionDefinition, DimensionDefinitionLoose.}
\item{displayName}{Authors the native displayName property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: DimensionDefinition, DimensionDefinitionLoose.}
\item{ComponentsParams}{ComponentsParams(...) groups matching typed items. Supply this argument alone. Do not mix collection and scalar settings.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{DimensionsParams(type="float")}
\seealso{\code{Update}, \code{Lines}}
