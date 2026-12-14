\name{tl_regulatory_warnings}
\alias{tl_regulatory_warnings}
\title{Retrieve Global Financial Regulatory Enforcement and Warning Panel}
\usage{
tl_regulatory_warnings(
  regulator = NULL,
  jurisdiction = NULL,
  asset_class = NULL,
  entity = NULL,
  from = NULL,
  to = NULL,
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{regulator}{Optional character string to filter rows by regulator code
(for example \code{"FCA"}, \code{"CFTC"}, or \code{"ASIC"}).}

\item{jurisdiction}{Optional character string to filter rows by jurisdiction
(for example \code{"UK"}, \code{"US"}, or \code{"AU"}).}

\item{asset_class}{Optional character string to filter rows by inferred asset
class (\code{"fx_cfd"}, \code{"crypto"}, \code{"prop_trading"},
\code{"derivatives"}, or \code{"other"}).}

\item{entity}{Optional character string to filter rows by entity name using a
case-insensitive substring match.}

\item{from}{Optional inclusive start published date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string.}

\item{to}{Optional inclusive end published date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} of standardized regulatory warning records with
columns \code{entity_name}, \code{regulator}, \code{jurisdiction},
\code{action_type}, \code{asset_class_inferred}, \code{published_date},
\code{official_notice_url}, and \code{last_verified_utc}, or \code{NULL}
invisibly if the remote resource is unavailable.
}
\description{
Downloads standardized official regulatory warning and unlicensed-entity
records aggregated from public registers (UK FCA Warning List, US CFTC RED
List, and ASIC Moneysmart Investor Alert List) published by TradingLookup
(\url{https://tradinglookup.com/data/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup Global Financial Regulatory
Enforcement Panel (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.25169887}.
\url{https://tradinglookup.com/data/} and
\url{https://tradinglookup.com/academic-citations/}.
}
\seealso{
\code{\link{tl_cfd_losses}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
warnings_df <- tl_regulatory_warnings(regulator = "FCA")
if (!is.null(warnings_df)) {
  head(warnings_df[, c("entity_name", "regulator", "asset_class_inferred")])
}
}
}
