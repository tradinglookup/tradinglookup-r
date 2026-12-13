# tradinglookup 0.1.0

* Initial CRAN-ready release for university finance, economics, and econometrics coursework.
* Added six exported dataset functions returning base R `data.frame` objects with minimal dependencies (`jsonlite` and base `utils`):
  * `tl_cfd_losses()`: Live cross-section and quarterly historical panel (2018-Q3 onward) of regulator-mandated retail CFD losing-account disclosures with the mandatory FCA COBS 22.5 risk warning attached as an attribute.
  * `tl_exchange_hours()`: Live or point-in-time global exchange status (`/api/v1/market-hours`) and static exchange schedules (`/data/live/market-hours-full.csv`).
  * `tl_macro_calendar()`: Scheduled central bank policy decisions (FOMC, ECB, BoE, RBA, RBI, SARB, Banxico) and macroeconomic releases (CPI, NFP, GDP, PCE, PPI).
  * `tl_cot_positioning()`: Weekly CFTC Commitments of Traders non-reportable positioning and TradingLookup Crowd Gauge series (`latest`, `history`, and `observations`).
  * `tl_prop_firms()`: Proprietary trading firm evaluation fees, activation fees, true cost to funded, drawdown rules, and profit splits across futures, forex, crypto, and stocks.
  * `tl_list_datasets()`: Master CC BY 4.0 catalog with canonical deep URLs and verified Zenodo DOIs.
* Implemented CRAN-compliant graceful offline error handling: network, HTTP, and parsing failures emit an informative message and return `NULL` invisibly.
* Added academic `inst/CITATION` entries, offline `testthat` unit tests, an empirical finance vignette, and an R-Universe bridge configuration (`r-universe/packages.json`).
