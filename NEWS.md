# tradinglookup 0.1.0

* Initial CRAN-ready release for empirical finance, economics, econometrics,
  and regulatory research.
* Exported 11 zero-authentication dataset functions returning base R
  `data.frame` objects with minimal dependencies (`jsonlite` and base `utils`):
  * `tl_cfd_losses()`: Live cross-section and quarterly historical panel
    (2018-Q3 onward) of regulator-mandated retail CFD losing-account
    disclosures with the mandatory FCA COBS 22.5 risk warning attribute.
  * `tl_exchange_hours()`: Live or point-in-time global exchange status
    (`/api/v1/market-hours`) and static exchange schedules.
  * `tl_macro_calendar()`: Scheduled central bank policy decisions and
    macroeconomic indicator releases.
  * `tl_cot_positioning()`: Weekly CFTC Commitments of Traders non-reportable
    positioning and Crowd Gauge series.
  * `tl_prop_firms()`: Proprietary trading firm evaluation fees, activation
    fees, true cost to funded, drawdown rules, and profit splits.
  * `tl_onchain_payouts()`: Verified on-chain proprietary trading firm payout
    tracker summaries and daily payout series.
  * `tl_prediction_calibration()`: Resolved macroeconomic prediction-market
    calibration panel, Brier scores, decile calibration buckets, fee-adjusted
    spreads, and US state regulatory ledgers.
  * `tl_positioning_panel()`: Weekly joined CFTC institutional positioning
    z-scores and retail Crowd Gauge divergence panel.
  * `tl_execution_drag()`: Normalized cross-venue retail execution drag
    benchmark in basis points per 100,000 USD notional.
  * `tl_regulatory_warnings()`: Standardized global financial regulatory
    enforcement and unlicensed-entity warning panel (FCA, CFTC, ASIC).
  * `tl_list_datasets()`: Master CC BY 4.0 catalog with canonical deep URLs
    and verified Zenodo DOIs.
* Hardened for strict CRAN compliance: offline-safe `NULL` + `message()` HTTP
  failure handling, zero writes outside `tempdir()`, strict Title Case
  `DESCRIPTION`, modern `bibentry()` in `inst/CITATION`, zero `<<-` global
  assignments, and all R source and test lines kept within 100 characters.
