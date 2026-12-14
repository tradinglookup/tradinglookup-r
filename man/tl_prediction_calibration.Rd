\name{tl_prediction_calibration}
\alias{tl_prediction_calibration}
\title{Retrieve Prediction Market Macro-Calibration Panel}
\usage{
tl_prediction_calibration(
  venue = NULL,
  category = NULL,
  table = c("panel", "brier", "calibration", "spreads", "regulatory"),
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{venue}{Optional character string to filter rows by venue name or slug
(for example \code{"kalshi"} or \code{"polymarket"}).}

\item{category}{Optional character string to filter rows by macroeconomic
category (for example \code{"fomc"}, \code{"cpi"}, \code{"nfp"}, or
\code{"gdp"}).}

\item{table}{Character scalar selecting which table to download:
\code{"panel"} (default), \code{"brier"}, \code{"calibration"},
\code{"spreads"}, or \code{"regulatory"}.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} containing prediction-market calibration metrics,
Brier score summaries, fee-adjusted spreads, or state-level US regulatory
status records, or \code{NULL} invisibly if the remote resource is unavailable.
}
\description{
Downloads resolved macroeconomic prediction-market calibration records, Brier
score summaries, calibration decile tables, fee-adjusted spread comparisons,
or state-level US regulatory status ledgers from TradingLookup
(\url{https://tradinglookup.com/data/}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup Prediction Market
Macro-Calibration Panel (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.25169870}.
\url{https://tradinglookup.com/data/} and
\url{https://tradinglookup.com/academic-citations/}.
}
\seealso{
\code{\link{tl_macro_calendar}}, \code{\link{tl_list_datasets}}
}
\examples{
\donttest{
cal <- tl_prediction_calibration(table = "brier")
if (!is.null(cal)) {
  head(cal)
}
}
}
