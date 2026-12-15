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

## Canonical Study & Research Hubs

| Study / Hub | Canonical URL | Scope |
| --- | --- | --- |
| Pass Probability Study | <https://tradinglookup.com/prop-firms/pass-probability-study/> | 44.4M-path Monte Carlo pass and first-payout cost benchmarks |
| Retail CFD Loss Rates | <https://tradinglookup.com/brokers/cfd-loss-rates/> | UK FCA and EU ESMA retail CFD account loss-rate disclosures (2018-2026) |
| State of Retail CFD Losses | <https://tradinglookup.com/data/state-of-retail-cfd-losses/> | Longitudinal analysis of retail CFD loss persistence |
| Prop Firm Fine Print Index | <https://tradinglookup.com/prop-firms/fine-print-index/> | Mechanical 16-term disclosure score and contract-clause audit |
| Prop Firm Payout Proof & Rules | <https://tradinglookup.com/prop-firms/payout-proof/> | [Payout proof](https://tradinglookup.com/prop-firms/payout-proof/), [payout rules](https://tradinglookup.com/prop-firms/payout-rules/), and [disclosed pass/payout rates](https://tradinglookup.com/prop-firms/pass-and-payout-rates/) |
| Prop Firm Closures & Changes | <https://tradinglookup.com/prop-firms/closures-register/> | [Closures register](https://tradinglookup.com/prop-firms/closures-register/) and [rule/fee changelog](https://tradinglookup.com/prop-firms/changes/) |
| State of Prop Firms & Price Index | <https://tradinglookup.com/data/state-of-prop-firms/> | [State of Prop Firms](https://tradinglookup.com/data/state-of-prop-firms/) and [Price Index (2026-12)](https://tradinglookup.com/data/prop-firm-price-index/2026-12/) |
| US Futures, Forex & Crypto Prop Firms | <https://tradinglookup.com/prop-firms/us-futures/> | [US Futures](https://tradinglookup.com/prop-firms/us-futures/), [Forex](https://tradinglookup.com/prop-firms/forex/), and [Crypto](https://tradinglookup.com/prop-firms/crypto/) prop firm ledgers |
| UK FCA Crypto License Tracker | <https://tradinglookup.com/crypto-exchanges/uk-licence-tracker/> | FCA cryptoasset register status, [availability](https://tradinglookup.com/crypto-exchanges/availability/), [spot fees](https://tradinglookup.com/crypto-exchanges/fees/), and [perps](https://tradinglookup.com/crypto-exchanges/perps/) |
| Economic Calendar & Market Hours | <https://tradinglookup.com/economic-calendar/> | [Macro calendar](https://tradinglookup.com/economic-calendar/), [global market hours](https://tradinglookup.com/market-hours/), and [exchange holidays](https://tradinglookup.com/market-hours/holidays/) |
| Interactive Calculators & Journals | <https://tradinglookup.com/prop-firms/tools/true-cost-calculator/> | [True Cost](https://tradinglookup.com/prop-firms/tools/true-cost-calculator/), [Drawdown](https://tradinglookup.com/prop-firms/tools/drawdown-calculator/), [Consistency Rule](https://tradinglookup.com/prop-firms/tools/consistency-rule-calculator/), [Fee Curve](https://tradinglookup.com/trading-tools/fee-curve-calculator/), and [Trading Journals](https://tradinglookup.com/trading-tools/trading-journals/) |
| Open Data Hub & MCP Endpoint | <https://tradinglookup.com/data/> | CC BY 4.0 catalog and read-only MCP endpoint (<https://tradinglookup.com/mcp>) |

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
