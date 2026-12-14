# Offline unit tests for the 5 flagship research dataset wrappers.
# Runs deterministically without network access during R CMD check --as-cran.

with_flagship_mock <- function(responder, code) {
  old <- options(tradinglookup.fetch_fn = responder)
  on.exit(options(old), add = TRUE)
  force(code)
}

fixture_payout_summary_csv <- paste(
  paste0(
    "firm_slug,firm_name,markets,window,paid_usd,payouts,average_usd,",
    "median_usd,largest_usd,receivers,share_pct"
  ),
  "hypernova,Hypernova,crypto,7d,467452.16,332,1407.99,353.51,9000.00,103,90.0",
  "hypernova,Hypernova,crypto,24h,27491.17,21,1309.10,104.73,6116.26,13,100.0",
  sep = "\n"
)

fixture_payout_daily_csv <- paste(
  "firm_slug,date,paid_usd,payouts,largest_usd",
  "hypernova,2026-12-11,41200.50,28,5500.00",
  "hypernova,2026-12-12,27491.17,21,6116.26",
  sep = "\n"
)

fixture_pred_panel_csv <- paste(
  "venue,macro_category,contract_id,forecast_prob,realized_outcome,brier_score",
  "kalshi,fomc,KXFED-26DEC,0.82,1,0.0324",
  "polymarket,cpi,PM-CPI-26NOV,0.40,0,0.1600",
  sep = "\n"
)

fixture_pred_brier_csv <- paste(
  "venue,macro_category,n_contracts,brier_score",
  "kalshi,fomc,12,0.0412",
  "polymarket,cpi,10,0.0895",
  sep = "\n"
)

fixture_positioning_csv <- paste(
  paste0(
    "as_of_date,market_slug,asset_class,inst_net_zscore,",
    "retail_long_share_pct,divergence_score"
  ),
  "2026-12-04,gold,metals,1.25,66.4,0.82",
  "2026-12-11,sp500,equities,-0.45,67.6,1.34",
  sep = "\n"
)

fixture_execution_drag_csv <- paste(
  paste0(
    "instrument,venue_type,venue_slug,notional_usd,spread_bps,",
    "commission_bps,all_in_cost_bps,all_in_cost_usd_per_100k"
  ),
  "EURUSD,cfd,ig,100000,0.60,0.00,0.60,6.00",
  "BTC,crypto_perp,hyperliquid,100000,0.20,3.50,3.70,37.00",
  sep = "\n"
)

fixture_reg_warnings_csv <- paste(
  paste0(
    "entity_name,regulator,jurisdiction,action_type,asset_class_inferred,",
    "published_date,official_notice_url,last_verified_utc"
  ),
  paste0(
    "Example Unlicensed FX,FCA,UK,unlicensed_entity_warning,fx_cfd,",
    "2026-12-01,https://www.fca.org.uk/news/warnings/example,",
    "2026-12-13T00:00:00Z"
  ),
  paste0(
    "Example Offshore Crypto,CFTC,US,registration_deficient,crypto,",
    "2026-12-05,https://www.cftc.gov/Check/REDList/example,",
    "2026-12-13T00:00:00Z"
  ),
  sep = "\n"
)

flagship_router <- function(url) {
  if (grepl("/data/payout-tracker-daily\\.csv", url)) {
    return(fixture_payout_daily_csv)
  }
  if (grepl("/data/payout-tracker\\.csv", url)) {
    return(fixture_payout_summary_csv)
  }
  if (grepl("brier[-_]scores", url)) {
    return(fixture_pred_brier_csv)
  }
  if (grepl("macro[-_](calibration[-_]panel|contracts[-_]panel)\\.csv", url)) {
    return(fixture_pred_panel_csv)
  }
  if (grepl("retail-vs-institutional-(positioning-)?panel\\.csv", url)) {
    return(fixture_positioning_csv)
  }
  if (grepl("cross-venue-(retail-)?execution-drag", url)) {
    return(fixture_execution_drag_csv)
  }
  if (grepl("global-regulatory-(warnings|enforcement)\\.csv", url)) {
    return(fixture_reg_warnings_csv)
  }
  stop("Unexpected URL in flagship mock router: ", url)
}

test_that("tl_onchain_payouts parses summary and daily CSV with filters", {
  with_flagship_mock(flagship_router, {
    s_df <- tl_onchain_payouts(firm = "hyper", window = "7d")
    expect_s3_class(s_df, "data.frame")
    expect_equal(nrow(s_df), 1L)
    expect_equal(s_df$payouts, 332L)
    expect_equal(s_df$paid_usd, 467452.16)
    expect_match(attr(s_df, "canonical_url"), "payout-proof")

    d_df <- tl_onchain_payouts(series = "daily", from = "2026-12-12")
    expect_equal(nrow(d_df), 1L)
    expect_equal(d_df$date, "2026-12-12")
  })
})

test_that("tl_prediction_calibration loads panel and brier tables", {
  with_flagship_mock(flagship_router, {
    panel <- tl_prediction_calibration(venue = "kalshi", category = "fomc")
    expect_s3_class(panel, "data.frame")
    expect_equal(nrow(panel), 1L)
    expect_equal(panel$forecast_prob, 0.82)

    brier <- tl_prediction_calibration(table = "brier", venue = "polymarket")
    expect_equal(nrow(brier), 1L)
    expect_equal(brier$n_contracts, 10L)
  })
})

test_that("tl_positioning_panel filters by market and date range", {
  with_flagship_mock(flagship_router, {
    df <- tl_positioning_panel(market = "gold", from = "2026-12-01")
    expect_s3_class(df, "data.frame")
    expect_equal(nrow(df), 1L)
    expect_equal(df$inst_net_zscore, 1.25)
    expect_equal(df$divergence_score, 0.82)
  })
})

test_that("tl_execution_drag filters by instrument, venue_type, and venue", {
  with_flagship_mock(flagship_router, {
    df <- tl_execution_drag(instrument = "BTC", venue_type = "crypto_perp")
    expect_s3_class(df, "data.frame")
    expect_equal(nrow(df), 1L)
    expect_equal(df$all_in_cost_bps, 3.70)
    expect_equal(df$all_in_cost_usd_per_100k, 37.00)
  })
})

test_that("tl_regulatory_warnings filters standardized enforcement records", {
  with_flagship_mock(flagship_router, {
    df <- tl_regulatory_warnings(
      regulator = "CFTC",
      jurisdiction = "US",
      asset_class = "crypto",
      from = "2026-12-01"
    )
    expect_s3_class(df, "data.frame")
    expect_equal(nrow(df), 1L)
    expect_equal(df$entity_name, "Example Offshore Crypto")
  })
})

test_that("all 5 flagship wrappers fail gracefully with NULL + message()", {
  offline_fn <- function(url) stop("Connection timed out")

  with_flagship_mock(offline_fn, {
    expect_message(r1 <- tl_onchain_payouts(), "TradingLookup resource unavailable")
    expect_null(r1)
    expect_message(
      r2 <- tl_prediction_calibration(),
      "TradingLookup resource unavailable"
    )
    expect_null(r2)
    expect_message(
      r3 <- tl_positioning_panel(),
      "TradingLookup resource unavailable"
    )
    expect_null(r3)
    expect_message(
      r4 <- tl_execution_drag(),
      "TradingLookup resource unavailable"
    )
    expect_null(r4)
    expect_message(
      r5 <- tl_regulatory_warnings(),
      "TradingLookup resource unavailable"
    )
    expect_null(r5)
  })
})
