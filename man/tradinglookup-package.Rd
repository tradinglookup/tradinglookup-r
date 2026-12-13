\docType{package}
\name{tradinglookup-package}
\alias{tradinglookup}
\alias{tradinglookup-package}
\title{tradinglookup: Client for TradingLookup Open Financial Datasets}
\description{
Provides zero-authentication access to open, CC BY 4.0 financial datasets
published by TradingLookup (\url{https://tradinglookup.com/data/}) for
university finance, economics, and econometrics coursework.
}
\details{
All exported functions return standard base R \code{data.frame} objects with
minimal dependencies (\pkg{jsonlite} and base \pkg{utils}) and attach
provenance metadata (\code{canonical_url}, \code{data_url}, \code{license},
and dataset \code{doi} where assigned) as object attributes.

Exported functions:
\itemize{
  \item \code{\link{tl_cfd_losses}}: Retail CFD losing-account disclosures
    under FCA COBS 22.5 and ESMA rules (live cross-section and quarterly
    archived panel from 2018-Q3).
  \item \code{\link{tl_exchange_hours}}: Global exchange trading sessions,
    time zones, holidays, and live or point-in-time open/closed status.
  \item \code{\link{tl_macro_calendar}}: Scheduled central bank decisions
    (FOMC, ECB, BoE, RBA, RBI, SARB, Banxico) and macroeconomic releases
    (CPI, NFP, GDP, PCE, PPI).
  \item \code{\link{tl_cot_positioning}}: Weekly CFTC Commitments of Traders
    non-reportable futures positioning and Crowd Gauge series.
  \item \code{\link{tl_prop_firms}}: Proprietary trading firm evaluation
    plans, activation fees, true cost to funded, drawdown rules, and profit
    splits.
  \item \code{\link{tl_list_datasets}}: Master index of TradingLookup open
    datasets with canonical URLs, Zenodo DOIs, and download endpoints.
}

Following CRAN policy for packages accessing internet resources, network,
HTTP, and parsing errors emit an informative message and return \code{NULL}
invisibly.

Package code is licensed under MIT. Retrieved datasets are published under
Creative Commons Attribution 4.0 International
(\url{https://creativecommons.org/licenses/by/4.0/}). Academic citations and
verified Zenodo DOIs are documented at
\url{https://tradinglookup.com/academic-citations/}.
}
\author{
Alexander Burnett \email{hello@tradinglookup.com}

Sydney Stones \email{hello@tradinglookup.com} (Maintainer)
}
\seealso{
\code{\link{tl_cfd_losses}},
\code{\link{tl_exchange_hours}},
\code{\link{tl_macro_calendar}},
\code{\link{tl_cot_positioning}},
\code{\link{tl_prop_firms}},
\code{\link{tl_list_datasets}}
}
\keyword{package}
