\name{tl_cfd_losses}
\alias{tl_cfd_losses}
\title{Retrieve Retail CFD Account Loss-Rate Disclosures}
\usage{
tl_cfd_losses(
  broker = NULL,
  regulator = NULL,
  history = FALSE,
  base_url = NULL,
  timeout = 20
)
}
\arguments{
\item{broker}{Optional character string to filter rows by broker name, slug,
or legal entity using a case-insensitive substring match.}

\item{regulator}{Optional character string to filter live rows by regulator
name such as \code{"FCA"}, \code{"CySEC"}, or \code{"BaFin"} using a
case-insensitive substring match. Applies when \code{history = FALSE}.}

\item{history}{Logical scalar. If \code{FALSE} (default), downloads the live
cross-section from \code{/data/agent/cfd-loss-rates.json}. If \code{TRUE},
downloads the quarterly archived panel from
\code{/data/cfd-loss-rates-history.csv} covering 2018-Q3 onward.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} containing retail CFD account loss-rate disclosures,
or \code{NULL} invisibly if the remote resource is unavailable. Provenance
metadata (\code{canonical_url}, \code{data_url}, \code{doi}, \code{license},
\code{last_checked}, and the mandatory FCA COBS 22.5 \code{risk_warning}) are
attached via \code{attributes()}.
}
\description{
Downloads regulator-mandated retail CFD losing-account percentages published
under FCA COBS 22.5 (UK) and ESMA product intervention rules (EU) from
TradingLookup (\url{https://tradinglookup.com/brokers/cfd-loss-rates/}).
}
\details{
Whenever retail CFD loss-rate figures are displayed or redistributed, retain
the mandatory FCA COBS 22.5 risk warning stored in
\code{attr(df, "risk_warning")}:
\dQuote{CFDs are complex instruments and come with a high risk of losing money
rapidly due to leverage.}

Data are published as reference material under CC BY 4.0 and do not constitute
financial or investment advice.
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup CFD loss-rate series
(CC BY 4.0). \doi{10.5281/zenodo.23735499}.
\url{https://tradinglookup.com/brokers/cfd-loss-rates/}
}
\seealso{
\code{\link{tl_list_datasets}}, \code{\link{tl_prop_firms}}
}
\examples{
\donttest{
cfd <- tl_cfd_losses()
if (!is.null(cfd)) {
  head(cfd[, c("broker", "loss_pct", "regulator")])
  attr(cfd, "risk_warning")
}

hist_cfd <- tl_cfd_losses(history = TRUE)
if (!is.null(hist_cfd)) {
  head(hist_cfd[, c("broker", "quarter", "loss_rate_pct")])
}
}
}
