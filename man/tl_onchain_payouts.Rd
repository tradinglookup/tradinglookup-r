\name{tl_onchain_payouts}
\alias{tl_onchain_payouts}
\title{Retrieve On-Chain Proprietary Trading Firm Payout Verification Data}
\usage{
tl_onchain_payouts(
  firm = NULL,
  window = NULL,
  series = c("summary", "daily"),
  from = NULL,
  to = NULL,
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{firm}{Optional character string to filter rows by firm slug or firm name
using a case-insensitive substring match.}

\item{window}{Optional rolling window filter for \code{series = "summary"}
(for example \code{"24h"}, \code{"7d"}, or \code{"30d"}).}

\item{series}{Character scalar selecting which series to download:
\code{"summary"} (default) downloads \code{/data/payout-tracker.csv};
\code{"daily"} downloads \code{/data/payout-tracker-daily.csv}.}

\item{from}{Optional inclusive start date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string applied when \code{series = "daily"}.}

\item{to}{Optional inclusive end date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string applied when \code{series = "daily"}.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} of on-chain payout verification metrics with
provenance attributes (\code{canonical_url}, \code{data_url}, \code{license}),
or \code{NULL} invisibly if the remote resource is unavailable.
}
\description{
Downloads verified on-chain proprietary trading firm payout tracker summaries
and daily payout series published by TradingLookup
(\url{https://tradinglookup.com/prop-firms/payout-tracker/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup On-Chain Payout Tracker
Dataset (CC BY 4.0). \url{https://tradinglookup.com/data/} and
\url{https://tradinglookup.com/academic-citations/}.
}
\seealso{
\code{\link{tl_prop_firms}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
payouts <- tl_onchain_payouts(series = "summary")
if (!is.null(payouts)) {
  head(payouts[, c("firm_slug", "window", "paid_usd", "payouts")])
}
}
}
