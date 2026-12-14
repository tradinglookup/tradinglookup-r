\name{tl_execution_drag}
\alias{tl_execution_drag}
\title{Retrieve Cross-Venue Retail Execution Drag Benchmark}
\usage{
tl_execution_drag(
  instrument = NULL,
  venue_type = NULL,
  venue = NULL,
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{instrument}{Optional character string to filter rows by instrument code
or name (for example \code{"XAU"}, \code{"SPX"}, \code{"EURUSD"}, or
\code{"BTC"}).}

\item{venue_type}{Optional character string to filter rows by venue class (for
example \code{"prop"}, \code{"crypto_perp"}, \code{"cfd"}, or
\code{"futures"}).}

\item{venue}{Optional character string to filter rows by venue name or slug
using a case-insensitive substring match.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} of normalized cross-venue execution drag metrics in
basis points per 100,000 USD notional, or \code{NULL} invisibly if the remote
resource is unavailable.
}
\description{
Downloads normalized all-in basis-points execution cost per 100,000 USD
notional across Gold (XAU/GC), S&P 500 (SPX/ES/MES), EUR/USD, and BTC covering
proprietary trading firms, crypto perpetual venues, retail CFD brokers, and
regulated futures (\url{https://tradinglookup.com/data/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup Cross-Venue Retail Execution
Drag Benchmark (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.25169885}.
\url{https://tradinglookup.com/data/} and
\url{https://tradinglookup.com/academic-citations/}.
}
\seealso{
\code{\link{tl_prop_firms}}, \code{\link{tl_cfd_losses}},
\code{\link{tl_list_datasets}}
}
\examples{
\donttest{
drag <- tl_execution_drag(instrument = "EURUSD")
if (!is.null(drag)) {
  head(drag)
}
}
}
