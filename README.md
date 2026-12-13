# tradinglookup

Zero-authentication R client for open, CC BY 4.0 financial datasets published by TradingLookup (<https://tradinglookup.com/data/>), engineered for university finance, economics, and econometrics coursework.

All exported functions return standard base R `data.frame` objects with minimal dependencies (`jsonlite` and base `utils`), attach provenance attributes (`canonical_url`, `data_url`, `doi`, `license`, and `last_checked`), and fail gracefully with an informative message when offline or when a remote endpoint is temporarily unavailable.

## Installation

### Immediate installation via R-Universe

While CRAN reviews the source tarball, install binary or source builds directly from `tradinglookup.r-universe.dev`:

```r
install.packages(
  "tradinglookup",
  repos = c(
    "https://tradinglookup.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

The R-Universe package registry manifest is maintained in `r-universe/packages.json` and points to the public `https://github.com/tradinglookup/tradinglookup-r` mirror repository for automated builds.

### CRAN installation (once published)

```r
install.packages("tradinglookup")
```

## Quickstart

```r
library(tradinglookup)

# 1. Discover all published CC BY 4.0 datasets and verified Zenodo DOIs
catalog <- tl_list_datasets()
head(catalog[, c("id", "canonical_url", "doi", "modified")])

# 2. Retail CFD account loss-rate disclosures (FCA / ESMA)
cfd <- tl_cfd_losses()
head(cfd[, c("broker", "loss_pct", "regulator")])
attr(cfd, "risk_warning")

# Historical quarterly panel (2018-Q3 onward)
cfd_hist <- tl_cfd_losses(history = TRUE)

# 3. Global exchange hours (live or point-in-time status, or static schedule)
hours <- tl_exchange_hours(exchange = "nyse")
sched <- tl_exchange_hours(format = "schedule")

# 4. Scheduled central bank and macroeconomic calendar releases (FOMC, CPI, NFP)
fomc <- tl_macro_calendar(event = "fomc", currency = "USD")
head(fomc[, c("date", "datetime_utc", "event_name", "impact")])

# 5. Weekly CFTC Commitments of Traders (COT) positioning
cot_latest <- tl_cot_positioning(series = "latest")
cot_sp500 <- tl_cot_positioning(series = "history", market = "sp500", from = "2024-01-01")
cot_raw <- tl_cot_positioning(series = "observations", market = "gold")

# 6. Proprietary trading firm fee and rule ledgers
prop_all <- tl_prop_firms(market = "all", account_size = 50000)
prop_futures <- tl_prop_firms(market = "futures")
```

## Exported Functions and Live Endpoints

| Function | Live Endpoint(s) | Archival Zenodo DOI |
| --- | --- | --- |
| `tl_cfd_losses()` | `/data/agent/cfd-loss-rates.json`, `/data/cfd-loss-rates-history.csv` | `10.5281/zenodo.23735499` |
| `tl_exchange_hours()` | `/api/v1/market-hours`, `/data/live/market-hours-full.csv` | `10.5281/zenodo.24484299` |
| `tl_macro_calendar()` | `/data/agent/economic-releases.json`, `/data/economic-calendar.csv` | `10.5281/zenodo.24827771` |
| `tl_cot_positioning()` | `/data/crowd-gauge-latest.json`, `/data/crowd-gauge-history.csv`, `/data/crowd-gauge-observations.csv` | `10.5281/zenodo.24827727` |
| `tl_prop_firms()` | `/data/live/prop-costs-full.csv`, `/data/agent/prop-plans/{market}.json`, `/data/prop-stocks.csv` | `10.5281/zenodo.24827851` |
| `tl_list_datasets()` | `/data/catalog.json` | Catalog index |

## Canonical TradingLookup Reference Pages

| Resource | Canonical URL | Scope |
| --- | --- | --- |
| Open Data Hub | <https://tradinglookup.com/data/> | CC BY 4.0 CSV, JSON, and Frictionless open financial datasets |
| Academic Citations | <https://tradinglookup.com/academic-citations/> | Scholarly dataset abstracts, verified Zenodo DOIs, and BibTeX/APA/MLA blocks |
| Global Markets Hub | <https://tradinglookup.com/markets/> | Cross-market positioning, macro regimes, and financial structure data |
| Global Market Hours | <https://tradinglookup.com/market-hours/> | Official exchange sessions, local time zones, holidays, and early closes |
| Economic Calendar | <https://tradinglookup.com/economic-calendar/> | Scheduled central bank announcements (FOMC, ECB, BoE) and macro releases |
| CFTC COT Report | <https://tradinglookup.com/data/crowd-gauge/cot-report/> | Weekly CFTC Commitments of Traders non-reportable positioning series |
| Retail CFD Loss Rates | <https://tradinglookup.com/brokers/cfd-loss-rates/> | Mandatory UK FCA COBS 22.5 and EU ESMA retail CFD account loss disclosures |
| Prop Firm Tools | <https://tradinglookup.com/prop-firms/tools/> | Drawdown, evaluation pass-probability, and true-cost calculators |
| Read-Only MCP Endpoint | <https://tradinglookup.com/mcp> | Streamable HTTP Model Context Protocol server for programmatic queries |

## Mandatory Retail CFD Risk Warning (FCA COBS 22.5)

Whenever retail CFD loss-rate figures retrieved via `tl_cfd_losses()` are displayed, published, or redistributed, retain the verbatim FCA COBS 22.5 warning stored in `attr(df, "risk_warning")`:

> CFDs are complex instruments and come with a high risk of losing money rapidly due to leverage.

All TradingLookup datasets are reference data for research and educational use only and do not constitute financial or investment advice.

## Academic Citation

To generate formatted text and BibTeX entries for coursework, syllabi, or working papers, run:

```r
citation("tradinglookup")
```

Author ORCID identifiers for Alexander Burnett and Sydney Stones will be added to `DESCRIPTION` (`Authors@R` `comment = c(ORCID = ...)`) upon ORCID registration completion, matching the academic citation registry at <https://tradinglookup.com/academic-citations/>.

## License and Data Attribution

- **R package source code:** MIT License (see `LICENSE` and `LICENSE.md`).
- **Datasets:** Creative Commons Attribution 4.0 International ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). When publishing or redistributing figures retrieved through this package, credit **TradingLookup** and link to the canonical dataset page or verified Zenodo DOI.
