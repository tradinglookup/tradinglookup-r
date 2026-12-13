# tradinglookup

Zero-authentication R client for open, CC BY 4.0 financial and market
microstructure datasets published by TradingLookup
(<https://tradinglookup.com/data/>), engineered for empirical finance,
economics, econometrics, and regulatory research.

All exported functions return standard base R `data.frame` objects with
minimal dependencies (`jsonlite` and base `utils`), attach provenance
attributes (`canonical_url`, `data_url`, `doi`, `license`, and
`last_checked`), and fail gracefully with an informative `message()` and
invisible `NULL` return when offline or when a remote endpoint is unavailable.

## Installation

### Immediate installation via R-universe

Install prebuilt binaries or source builds directly from
`tradinglookup.r-universe.dev`:

```r
install.packages(
  "tradinglookup",
  repos = c(
    "https://tradinglookup.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

### CRAN installation (once published)

```r
install.packages("tradinglookup")
```

## Quickstart

```r
library(tradinglookup)

catalog <- tl_list_datasets()
cfd <- tl_cfd_losses()
hours <- tl_exchange_hours(exchange = "nyse")
fomc <- tl_macro_calendar(event = "fomc", currency = "USD")
cot <- tl_cot_positioning(series = "latest")
plans <- tl_prop_firms(market = "futures", account_size = 50000)

# Flagship research datasets
payouts <- tl_onchain_payouts(series = "summary")
calibration <- tl_prediction_calibration(table = "brier")
positioning <- tl_positioning_panel(market = "gold")
drag <- tl_execution_drag(instrument = "EURUSD")
warnings_df <- tl_regulatory_warnings(regulator = "FCA")
```

## Exported Functions

| Function | Dataset Scope |
| --- | --- |
| `tl_cfd_losses()` | Retail CFD losing-account disclosures (FCA / ESMA) |
| `tl_exchange_hours()` | Global exchange trading sessions, holidays, and live status |
| `tl_macro_calendar()` | Scheduled central bank and macroeconomic calendar releases |
| `tl_cot_positioning()` | Weekly CFTC COT non-reportable positioning and Crowd Gauge |
| `tl_prop_firms()` | Proprietary trading firm evaluation fees, rules, and true cost |
| `tl_onchain_payouts()` | Verified on-chain proprietary trading firm payout series |
| `tl_prediction_calibration()` | Prediction-market macro calibration, Brier scores, and spreads |
| `tl_positioning_panel()` | Retail-vs-institutional CFTC positioning divergence panel |
| `tl_execution_drag()` | Cross-venue retail execution drag in bps per $100K notional |
| `tl_regulatory_warnings()` | Global financial regulatory warning panel (FCA, CFTC, ASIC) |
| `tl_list_datasets()` | Master CC BY 4.0 dataset catalog and Zenodo DOIs |

## Canonical Links

- Open Data Hub: <https://tradinglookup.com/data/>
- Academic Citations: <https://tradinglookup.com/academic-citations/>
- Read-Only MCP Endpoint: <https://tradinglookup.com/mcp>

## Mandatory Retail CFD Risk Warning (FCA COBS 22.5)

Whenever retail CFD loss-rate figures retrieved via `tl_cfd_losses()` are
displayed, published, or redistributed, retain the verbatim warning stored in
`attr(df, "risk_warning")`:

> CFDs are complex instruments and come with a high risk of losing money rapidly due to leverage.

All datasets are reference data for research and educational use only and do
not constitute financial or investment advice.

## Academic Citation and License

Run `citation("tradinglookup")` for BibTeX and text citations.

- **Package source code:** MIT License (`LICENSE` and `LICENSE.md`).
- **Datasets:** Creative Commons Attribution 4.0 International
  ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)).
