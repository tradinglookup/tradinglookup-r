\name{tl_macro_calendar}
\alias{tl_macro_calendar}
\title{Retrieve Scheduled Central Bank and Macroeconomic Calendar Releases}
\usage{
tl_macro_calendar(
  event = NULL,
  currency = NULL,
  country = NULL,
  impact = NULL,
  from = NULL,
  to = NULL,
  limit = NULL,
  source = c("json", "csv"),
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{event}{Optional character string to filter releases by event slug,
name, short title, or publishing agency (for example \code{"fomc"},
\code{"cpi"}, or \code{"nfp"}).}

\item{currency}{Optional three-letter ISO currency code filter (for example
\code{"USD"}, \code{"EUR"}, or \code{"GBP"}).}

\item{country}{Optional two-letter country code filter (for example
\code{"US"} or \code{"UK"}).}

\item{impact}{Optional impact tier filter (for example \code{"high"}).}

\item{from}{Optional inclusive start date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string.}

\item{to}{Optional inclusive end date as a \code{Date} object or
\code{"YYYY-MM-DD"} character string.}

\item{limit}{Optional positive integer maximum number of rows to return.}

\item{source}{Character scalar. \code{"json"} (default) downloads
\code{/data/agent/economic-releases.json}. \code{"csv"} downloads
\code{/data/economic-calendar.csv}.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} of scheduled central bank and macroeconomic
releases, or \code{NULL} invisibly if the remote resource is unavailable.
}
\description{
Downloads official scheduled central bank monetary policy announcements (FOMC,
ECB, BoE, RBA, RBI, SARB, Banxico) and major macroeconomic data releases (CPI,
NFP, GDP, PCE, PPI) from TradingLookup
(\url{https://tradinglookup.com/economic-calendar/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup economic calendar dataset
(CC BY 4.0). \doi{10.5281/zenodo.24827771}.
\url{https://tradinglookup.com/economic-calendar/}
}
\seealso{
\code{\link{tl_exchange_hours}}, \code{\link{tl_cot_positioning}}
}
\examples{
\donttest{
fomc <- tl_macro_calendar(event = "fomc", currency = "USD")
if (!is.null(fomc)) {
  head(fomc[, c("date", "datetime_utc", "event_name", "impact")])
}
}
}
