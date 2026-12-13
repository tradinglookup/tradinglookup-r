\name{tl_exchange_hours}
\alias{tl_exchange_hours}
\title{Retrieve Global Exchange Market Hours}
\usage{
tl_exchange_hours(
  exchange = NULL,
  at = NULL,
  format = c("live", "schedule"),
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{exchange}{Optional character string to filter exchanges by slug, short
code, name, or country (for example \code{"nyse"}, \code{"lse"}, or
\code{"tse"}).}

\item{at}{Optional ISO 8601 UTC timestamp string (such as
\code{"2026-12-14T15:00:00Z"}), \code{POSIXt}, or \code{Date} value for
point-in-time market status evaluation when \code{format = "live"}.}

\item{format}{Character scalar. \code{"live"} (default) queries
\code{/api/v1/market-hours} for live or point-in-time open/closed status.
\code{"schedule"} downloads the static session and upcoming holiday table from
\code{/data/live/market-hours-full.csv}.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} of exchange hours, time zones, and open/closed
status, or \code{NULL} invisibly if the remote resource is unavailable.
}
\description{
Downloads global financial exchange trading sessions, local time zones,
holiday schedules, and live or point-in-time open/closed status from
TradingLookup (\url{https://tradinglookup.com/market-hours/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup global market hours dataset
(CC BY 4.0). \doi{10.5281/zenodo.24484299}.
\url{https://tradinglookup.com/market-hours/}
}
\seealso{
\code{\link{tl_macro_calendar}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
hours <- tl_exchange_hours(exchange = "nyse")
if (!is.null(hours)) {
  hours[, c("short", "tz", "state", "reason")]
}

sched <- tl_exchange_hours(format = "schedule")
if (!is.null(sched)) {
  head(sched[, c("market_slug", "timezone", "regular_sessions")])
}
}
}
