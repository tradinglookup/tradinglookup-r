#' tradinglookup: Client for TradingLookup Open Financial Datasets
#'
#' Zero-authentication client for CC BY 4.0 open financial datasets published by
#' TradingLookup (<https://tradinglookup.com/data/>) for empirical finance,
#' economics, and econometrics coursework.
#'
#' @section Exported functions:
#' \itemize{
#'   \item \code{\link{tl_cfd_losses}}: Retail CFD losing-account disclosures
#'     under FCA COBS 22.5 and ESMA rules (live cross-section and quarterly
#'     historical panel from 2018-Q3).
#'   \item \code{\link{tl_exchange_hours}}: Global exchange trading sessions,
#'     time zones, holidays, and live or point-in-time open/closed status.
#'   \item \code{\link{tl_macro_calendar}}: Scheduled central bank policy
#'     decisions (FOMC, ECB, BoE, RBA, RBI, SARB, Banxico) and macroeconomic
#'     releases (CPI, NFP, GDP, PCE, PPI).
#'   \item \code{\link{tl_cot_positioning}}: Weekly CFTC Commitments of Traders
#'     non-reportable futures positioning and Crowd Gauge series.
#'   \item \code{\link{tl_prop_firms}}: Proprietary trading firm evaluation
#'     plans, activation fees, true cost to funded, drawdown rules, and profit
#'     splits.
#'   \item \code{\link{tl_list_datasets}}: Master index of TradingLookup open
#'     datasets with canonical URLs, Zenodo DOIs, and download endpoints.
#' }
#'
#' @section Offline and error handling:
#' Following CRAN policy for packages accessing internet resources, network,
#' HTTP, and parsing failures emit an informative message and return
#' \code{NULL} invisibly rather than raising an unhandled error.
#'
#' @section License and data attribution:
#' Package code is licensed under MIT. Retrieved datasets are published under
#' Creative Commons Attribution 4.0 International
#' (<https://creativecommons.org/licenses/by/4.0/>). Academic provenance and
#' Zenodo DOIs are listed at <https://tradinglookup.com/academic-citations/>.
#'
#' @keywords internal
"_PACKAGE"
