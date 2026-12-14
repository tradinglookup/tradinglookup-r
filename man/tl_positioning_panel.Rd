\name{tl_positioning_panel}
\alias{tl_positioning_panel}
\title{Retrieve Retail-versus-Institutional Positioning Panel}
\usage{
tl_positioning_panel(
  market = NULL,
  series = c("panel", "divergence"),
  from = NULL,
  to = NULL,
  base_url = NULL,
  timeout = 30
)
}
\arguments{
\item{market}{Optional character string to filter rows by market slug, asset
class, or contract code (for example \code{"sp500"}, \code{"gold"},
\code{"euro"}, or \code{"bitcoin"}).}

\item{series}{Character scalar selecting which table to download:
\code{"panel"} (default) downloads the weekly joined panel;
\code{"divergence"} downloads the latest cross-market divergence summary.}

\item{from}{Optional inclusive start date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string.}

\item{to}{Optional inclusive end date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{30}.}
}
\value{
A base R \code{data.frame} of weekly institutional and retail positioning
divergence metrics, or \code{NULL} invisibly if the remote resource is
unavailable.
}
\description{
Downloads weekly joined CFTC Traders in Financial Futures (TFF) and
Disaggregated Commitments of Traders institutional positioning z-scores paired
with TradingLookup Crowd Gauge retail positioning snapshots
(\url{https://tradinglookup.com/data/crowd-gauge/cot-report/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup Retail-vs-Institutional
Positioning Panel (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.25169883}.
\url{https://tradinglookup.com/data/} and
\url{https://tradinglookup.com/academic-citations/}.
}
\seealso{
\code{\link{tl_cot_positioning}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
panel <- tl_positioning_panel(market = "gold", from = "2024-01-01")
if (!is.null(panel)) {
  head(panel)
}
}
}
