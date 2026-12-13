\name{tl_prop_firms}
\alias{tl_prop_firms}
\title{Retrieve Proprietary Trading Firm Fee and Rule Ledgers}
\usage{
tl_prop_firms(
  market = c("all", "futures", "forex", "crypto", "stocks"),
  firm = NULL,
  account_size = NULL,
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{market}{Character scalar selecting the proprietary trading firm segment:
\code{"all"} (default, downloads \code{/data/live/prop-costs-full.csv}),
\code{"futures"}, \code{"forex"}, \code{"crypto"} (each downloads
\code{/data/agent/prop-plans/<market>.json} with firm metadata joined), or
\code{"stocks"} (downloads \code{/data/prop-stocks.csv}).}

\item{firm}{Optional character string to filter rows by firm slug or firm name
using a case-insensitive substring match.}

\item{account_size}{Optional positive numeric account size in USD (for example
\code{50000} or \code{100000}).}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} of proprietary trading firm plans, headline prices,
activation fees, true cost to funded, drawdown structures, and profit splits,
or \code{NULL} invisibly if the remote resource is unavailable.
}
\description{
Downloads verified proprietary trading firm evaluation plans, activation fees,
true cost to funded, drawdown rules, and profit splits from TradingLookup
(\url{https://tradinglookup.com/prop-firms/}).
}
\details{
Prices reflect published list prices without promotional codes. Rankings and
returned records are independent of any commercial relationship. Interactive
drawdown and true-cost calculators are available at
\url{https://tradinglookup.com/prop-firms/tools/}.
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup State of Prop Firms dataset
(CC BY 4.0). \doi{10.5281/zenodo.24827851}.
\url{https://tradinglookup.com/prop-firms/}
}
\seealso{
\code{\link{tl_cfd_losses}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
plans <- tl_prop_firms(market = "futures", account_size = 50000)
if (!is.null(plans)) {
  head(plans[, c("firm_name", "plan", "price_usd", "cost_to_funded_usd")])
}
}
}
