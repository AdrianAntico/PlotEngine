\encoding{UTF-8}
\name{TransformParams}
\alias{TransformParams}
\title{TransformParams typed configuration}
\description{TransformParams authors native transform configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{TransformParams(`type` = .pe_missing, `config` = .pe_missing, `print` = .pe_missing)}
\arguments{
\item{type}{Authors the native type property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: DataTransformType. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: DataTransformOption, PipedDataTransformOption.}
\item{config}{Authors the native config property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: DataTransformConfig. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: DataTransformOption, PipedDataTransformOption.}
\item{print}{Authors the native print property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: boolean. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: DataTransformOption, PipedDataTransformOption.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{TransformParams(print=TRUE)}
\seealso{\code{Update}, \code{Lines}}
