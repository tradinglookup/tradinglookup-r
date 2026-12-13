\name{tl_cot_positioning}
\alias{tl_cot_positioning}
\title{Retrieve CFTC Commitments of Traders Positioning Series}
\usage{
tl_cot_positioning(
  series = c("latest", "history", "observations"),
  market = NULL,
  from = NULL,
  to = NULL,
  base_url = NULL,
  timeout = 30
)
}
\arguments{
\item{series}{Character scalar selecting the positioning series:
\code{"latest"} (default) downloads the latest cross-sectional snapshot from
\code{/data/crowd-gauge-latest.json}; \code{"history"} downloads the full
weekly normalized 0--100 Crowd Gauge history (2006 onward) from
\code{/data/crowd-gauge-history.csv}; \code{"observations"} downloads raw
weekly CFTC COT non-reportable long and short contract counts and 156-week
percentiles from \code{/data/crowd-gauge-observations.csv}.}

\item{market}{Optional character string to filter rows by market slug, scope,
or contract name (for example \code{"sp500"}, \code{"gold"},
\code{"us-dollar-index"}, or \code{"euro"}).}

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
A base R \code{data.frame} of weekly CFTC COT positioning metrics, or
\code{NULL} invisibly if the remote resource is unavailable.
}
\description{
Downloads weekly CFTC Commitments of Traders (COT) non-reportable futures
positioning and normalized TradingLookup Crowd Gauge series from
TradingLookup (\url{https://tradinglookup.com/data/crowd-gauge/cot-report/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup Crowd Gauge and CFTC COT
positioning dataset (CC BY 4.0). \doi{10.5281/zenodo.24827727}.
\url{https://tradinglookup.com/data/crowd-gauge/cot-report/}
}
\seealso{
\code{\link{tl_macro_calendar}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
cot <- tl_cot_positioning(series = "latest")
if (!is.null(cot)) {
  head(cot[, c("slug", "date", "value_0_100", "band", "long_share_pct")])
}
}
}
