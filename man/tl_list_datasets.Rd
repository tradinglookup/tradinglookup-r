\name{tl_list_datasets}
\alias{tl_list_datasets}
\title{List Available TradingLookup Open Financial Datasets}
\usage{
tl_list_datasets(keyword = NULL, base_url = NULL, timeout = 20)
}
\arguments{
\item{keyword}{Optional character string to filter datasets by identifier,
title, description, or keywords using a case-insensitive substring match.}

\item{base_url}{Optional base URL override. Defaults to
\code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.}

\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{20}.}
}
\value{
A base R \code{data.frame} listing all published TradingLookup CC BY 4.0
datasets along with canonical deep URLs, verified Zenodo DOIs, modification
dates, and primary file download URLs, or \code{NULL} invisibly if the remote
resource is unavailable.
}
\description{
Downloads the master open data catalog from TradingLookup
(\url{https://tradinglookup.com/data/catalog.json}).
}
\references{
Burnett, A., and Stones, S. (2026). TradingLookup Open Data Catalog
(CC BY 4.0). \url{https://tradinglookup.com/data/} and
\url{https://tradinglookup.com/academic-citations/}.
}
\seealso{
\code{\link{tl_cfd_losses}},
\code{\link{tl_exchange_hours}},
\code{\link{tl_macro_calendar}},
\code{\link{tl_cot_positioning}},
\code{\link{tl_prop_firms}}
}
\examples{
\donttest{
catalog <- tl_list_datasets()
if (!is.null(catalog)) {
  head(catalog[, c("id", "canonical_url", "doi", "modified")])
}
}
}
