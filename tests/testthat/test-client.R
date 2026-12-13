# Offline unit tests using deterministic local fixture responses.
# All tests run cleanly without network access during R CMD check.

with_mock_fetch <- function(responder, code) {
  old <- options(tradinglookup.fetch_fn = responder)
  on.exit(options(old), add = TRUE)
  force(code)
}

fixture_cfd_json <- paste0(
  "{",
  '"about":"Retail CFD account loss rates.",',
  '"risk_warning":"CFDs are complex instruments and come with a high risk ',
  'of losing money rapidly due to leverage",',
  '"licence":"CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).",',
  '"updated":"2026-10-13",',
  '"source_page":"https://tradinglookup.com/brokers/cfd-loss-rates/",',
  '"count":2,',
  '"brokers":[',
  '{"broker":"IG","slug":"ig","loss_pct":70,',
  '"legal_entity":"IG Markets Ltd","entity_confirmed":true,',
  '"regulator":"FCA",',
  '"warning_text":"70% of retail investor accounts lose money",',
  '"checked":"2026-10-06","source_url":"https://www.ig.com/uk",',
  '"page_url":"https://tradinglookup.com/brokers/cfd-loss-rates/ig/",',
  '"second_read":"matched"},',
  '{"broker":"Libertex","slug":"libertex","loss_pct":84,',
  '"legal_entity":"Indication Investments Ltd","entity_confirmed":true,',
  '"regulator":"CySEC",',
  '"warning_text":"84% of retail investor accounts lose money",',
  '"checked":"2026-10-13","source_url":"https://libertex.com",',
  '"page_url":"https://tradinglookup.com/brokers/cfd-loss-rates/libertex/",',
  '"second_read":"matched"}',
  "]}"
)

fixture_cfd_history_csv <- paste(
  "broker,slug,entity,quarter,loss_rate_pct,archive_url,warning_text",
  paste0(
    "IG,ig,IG Markets Ltd,2026-Q3,70,",
    "https://web.archive.org/web/1,70% lose money"
  ),
  paste0(
    "CMC Markets,cmc-markets,CMC Markets UK plc,2026-Q3,69,",
    "https://web.archive.org/web/2,69% lose money"
  ),
  sep = "\n"
)

fixture_hours_json <- paste0(
  "{",
  '"as_of_utc":"2026-12-14T15:00:00.000Z",',
  '"canonical_url":"https://tradinglookup.com/market-hours/",',
  '"last_checked":"2026-12-08",',
  '"license":"CC BY 4.0",',
  '"markets":[',
  '{"slug":"nyse","name":"New York Stock Exchange","short":"NYSE",',
  '"country":"US","tz":"America/New_York","local_date":"2026-12-14",',
  '"local_time":"10:00",',
  '"page_url":"https://tradinglookup.com/market-hours/nyse/",',
  '"state":"open","phase":"open","reason":"closes 16:00",',
  '"sessions_local":[{"name":"Core","open":"09:30","close":"16:00"}]}',
  "]}"
)

fixture_hours_csv <- paste(
  paste0(
    "market_slug,exchange_name,short_name,country,timezone,weekdays,",
    "regular_sessions,next_holiday_date,next_holiday_kind,",
    "next_holiday_name,upcoming_holiday_count,checked_at,canonical_url"
  ),
  paste0(
    "nyse,New York Stock Exchange,NYSE,US,America/New_York,Mon-Fri,",
    "09:30-16:00,2026-12-24,early_close,Christmas Eve,24,2026-12-01,",
    "https://tradinglookup.com/market-hours/nyse/"
  ),
  paste0(
    "lse,London Stock Exchange,LSE,UK,Europe/London,Mon-Fri,",
    "08:00-16:30,2026-12-24,early_close,Christmas Eve,10,2026-12-01,",
    "https://tradinglookup.com/market-hours/"
  ),
  sep = "\n"
)

fixture_macro_json <- paste0(
  "{",
  '"licence":"CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).",',
  '"updated":"2026-12-08",',
  '"source_page":"https://tradinglookup.com/economic-calendar/",',
  '"count":2,',
  '"releases":[',
  '{"event_id":"fomc-2027-01-27","date":"2027-01-27","time_local":"14:00",',
  '"tz":"America/New_York","datetime_utc":"2027-01-27T19:00Z",',
  '"event_slug":"fomc","event_name":"FOMC interest rate decision",',
  '"short":"Fed rate decision","agency":"Federal Reserve","country":"US",',
  '"currency":"USD","impact":"high","period":"January 2027",',
  '"official_source_url":"https://www.federalreserve.gov/",',
  '"page_url":"https://tradinglookup.com/economic-calendar/fomc/",',
  '"checked":"2026-12-08"},',
  '{"event_id":"ecb-2027-02-04","date":"2027-02-04","time_local":"14:15",',
  '"tz":"Europe/Berlin","datetime_utc":"2027-02-04T13:15Z",',
  '"event_slug":"ecb","event_name":"ECB monetary policy decision",',
  '"short":"ECB rate decision","agency":"European Central Bank",',
  '"country":"EU","currency":"EUR","impact":"high","period":"February 2027",',
  '"official_source_url":"https://www.ecb.europa.eu/",',
  '"page_url":"https://tradinglookup.com/economic-calendar/ecb/",',
  '"checked":"2026-12-08"}',
  "]}"
)

fixture_macro_csv <- paste(
  paste0(
    "event_id,date,time_local,tz,datetime_utc,event_slug,event_name,short,",
    "agency,country,currency,impact,period,claim_id,source_url,checked_at"
  ),
  paste0(
    "fomc-2027-01-27,2027-01-27,14:00,America/New_York,2027-01-27T19:00Z,",
    "fomc,FOMC interest rate decision,Fed rate decision,Federal Reserve,",
    "US,USD,high,January 2027,c001,https://www.federalreserve.gov/,",
    "2026-12-08"
  ),
  sep = "\n"
)

fixture_cot_latest_json <- paste0(
  "{",
  '"name":"TradingLookup Crowd Gauge",',
  '"licence":"CC BY 4.0",',
  '"as_of":"2026-12-11",',
  '"markets":[',
  '{"slug":"sp500","name":"S&P 500","group":"stocks",',
  '"contract":"CME E-mini S&P 500 futures","composite_class":"futures",',
  '"backtested":true,',
  '"gauge":{"date":"2026-12-11","value":99.68,"band":"crowded_long",',
  '"week_ago":81.09,"year_ago":89.42,"high_3y":99.68,"low_3y":30.45,',
  '"first_date":"2006-01-06","readings":1093},',
  '"legs":[{"leg":"cftc:13874A","source":"cftc","as_of":"2026-12-08",',
  '"released":"2026-12-11","long":269446.0,"short":129169.0,',
  '"long_share_pct":67.6,"percentile":99.68,"flow_percentile":72.12}]},',
  '{"slug":"gold","name":"Gold","group":"metals",',
  '"contract":"COMEX Gold futures","composite_class":"futures",',
  '"backtested":true,',
  '"gauge":{"date":"2026-12-11","value":62.40,"band":"balanced",',
  '"week_ago":60.10,"year_ago":55.00,"high_3y":95.00,"low_3y":20.00,',
  '"first_date":"2006-01-06","readings":1093},',
  '"legs":[{"leg":"cftc:088691","source":"cftc","as_of":"2026-12-08",',
  '"released":"2026-12-11","long":82000.0,"short":41000.0,',
  '"long_share_pct":66.67,"percentile":62.40,"flow_percentile":51.00}]}',
  "]}"
)

fixture_cot_history_csv <- paste(
  "date,scope,value_0_100,band,legs,method_version",
  "2026-12-04,sp500,81.09,crowded_long,1,1.0",
  "2026-12-11,sp500,99.68,crowded_long,1,1.0",
  "2026-12-11,gold,62.40,balanced,1,1.0",
  sep = "\n"
)

fixture_cot_obs_csv <- paste(
  paste0(
    "leg,market,as_of_date,released_date,nonrep_long,nonrep_short,",
    "long_share_pct,percentile_156w,flow_percentile_156w"
  ),
  "cftc:13874A,sp500,2026-12-08,2026-12-11,269446,129169,67.6,99.68,72.12",
  sep = "\n"
)

fixture_prop_all_csv <- paste(
  paste0(
    "firm_plan,firm_slug,firm_name,market,plan,account_size_usd,",
    "eval_price_usd,activation_fee_usd,true_cost_usd,billing,profit_split,",
    "drawdown_type,checked_at,canonical_url"
  ),
  paste0(
    "Alpha Futures Standard 50K,alpha-futures,Alpha Futures,futures,",
    "Standard 50K,50000,99,0,99,monthly,90%,EOD trailing,2026-12-08,",
    "https://tradinglookup.com/prop-firms/alpha-futures/"
  ),
  paste0(
    "FTMO 100K,ftmo,FTMO,forex,FTMO 100K,100000,540,0,540,one-off,80%,",
    "Static,2026-12-08,https://tradinglookup.com/prop-firms/forex/ftmo/"
  ),
  sep = "\n"
)

fixture_prop_futures_json <- paste0(
  "{",
  '"licence":"CC BY 4.0",',
  '"market":"futures",',
  '"updated":"2026-12-08",',
  '"firms":{',
  '"alpha-futures":{"slug":"alpha-futures","name":"Alpha Futures",',
  '"market":"futures",',
  '"facts_page":"https://tradinglookup.com/prop-firms/alpha-futures/",',
  '"checked":"2026-12-08","profit_split":"90%","drawdown":"EOD trailing",',
  '"consistency_rule":"40%","time_limit":"No time limit",',
  '"has_onchain_payout_proof":true}',
  "},",
  '"plans":[',
  '{"firm":"alpha-futures","plan":"Standard 50K","account_size_usd":50000,',
  '"price_usd":99,"billing":"monthly","activation_fee_usd":0,',
  '"cost_to_funded_usd":99,"drawdown":"EOD trailing, $2000",',
  '"profit_split":"90%","steps":"1-step"},',
  '{"firm":"alpha-futures","plan":"Standard 100K","account_size_usd":100000,',
  '"price_usd":199,"billing":"monthly","activation_fee_usd":0,',
  '"cost_to_funded_usd":199,"drawdown":"EOD trailing, $4000",',
  '"profit_split":"90%","steps":"1-step"}',
  "]}"
)

fixture_catalog_json <- paste0(
  "{",
  '"name":"TradingLookup open data",',
  '"url":"https://tradinglookup.com/data/",',
  '"licence":"https://creativecommons.org/licenses/by/4.0/",',
  '"modified":"2026-12-12",',
  '"dataset_count":2,',
  '"datasets":[',
  '{"id":"brokers-cfd-loss-rates","name":"CFD loss-rate series",',
  '"description":"Retail CFD account loss rates.",',
  '"page":"https://tradinglookup.com/brokers/cfd-loss-rates/",',
  '"licence":"https://creativecommons.org/licenses/by/4.0/",',
  '"doi":"10.5281/zenodo.23735499",',
  '"doi_url":"https://doi.org/10.5281/zenodo.23735499","version":"1.0.0",',
  '"modified":"2026-10-13","keywords":["CFD","FCA","ESMA"],',
  '"files":[{"url":"https://tradinglookup.com/data/cfd-loss-rates.csv",',
  '"format":"csv","rows":31}]},',
  '{"id":"crowd-gauge","name":"Crowd Gauge",',
  '"description":"Weekly CFTC COT positioning.",',
  '"page":"https://tradinglookup.com/data/crowd-gauge/",',
  '"licence":"https://creativecommons.org/licenses/by/4.0/",',
  '"doi":"10.5281/zenodo.24827727",',
  '"doi_url":"https://doi.org/10.5281/zenodo.24827727","version":"1.0.0",',
  '"modified":"2026-12-11","keywords":["CFTC","COT","positioning"],',
  '"files":[{"url":"https://tradinglookup.com/data/crowd-gauge-history.csv",',
  '"format":"csv","rows":21352}]}',
  "]}"
)

router <- function(url) {
  if (grepl("/data/agent/cfd-loss-rates\\.json", url)) {
    return(fixture_cfd_json)
  }
  if (grepl("/data/cfd-loss-rates-history\\.csv", url)) {
    return(fixture_cfd_history_csv)
  }
  if (grepl("/api/v1/market-hours", url)) {
    return(fixture_hours_json)
  }
  if (grepl("/data/live/market-hours-full\\.csv", url)) {
    return(fixture_hours_csv)
  }
  if (grepl("/data/agent/economic-releases\\.json", url)) {
    return(fixture_macro_json)
  }
  if (grepl("/data/economic-calendar\\.csv", url)) {
    return(fixture_macro_csv)
  }
  if (grepl("/data/crowd-gauge-latest\\.json", url)) {
    return(fixture_cot_latest_json)
  }
  if (grepl("/data/crowd-gauge-history\\.csv", url)) {
    return(fixture_cot_history_csv)
  }
  if (grepl("/data/crowd-gauge-observations\\.csv", url)) {
    return(fixture_cot_obs_csv)
  }
  if (grepl("/data/live/prop-costs-full\\.csv", url)) {
    return(fixture_prop_all_csv)
  }
  if (grepl("/data/agent/prop-plans/futures\\.json", url)) {
    return(fixture_prop_futures_json)
  }
  if (grepl("/data/catalog\\.json", url)) {
    return(fixture_catalog_json)
  }
  stop("Unexpected URL in mock router: ", url)
}

test_that("tl_cfd_losses parses live JSON, filters, and attaches FCA warning", {
  with_mock_fetch(router, {
    df <- tl_cfd_losses()
    expect_s3_class(df, "data.frame")
    expect_equal(nrow(df), 2L)
    expect_equal(df$loss_pct, c(70, 84))
    expect_equal(
      attr(df, "canonical_url"),
      "https://tradinglookup.com/brokers/cfd-loss-rates/"
    )
    expect_equal(attr(df, "doi"), "10.5281/zenodo.23735499")
    expect_match(attr(df, "risk_warning"), "CFDs are complex instruments")

    fca <- tl_cfd_losses(regulator = "fca")
    expect_equal(nrow(fca), 1L)
    expect_equal(fca$slug, "ig")

    hist_df <- tl_cfd_losses(history = TRUE, broker = "cmc")
    expect_s3_class(hist_df, "data.frame")
    expect_equal(nrow(hist_df), 1L)
    expect_equal(hist_df$loss_rate_pct, 69)
  })
})

test_that("tl_exchange_hours parses live API and static schedule CSV", {
  state <- new.env(parent = emptyenv())
  state$captured_url <- NULL
  spy_router <- function(url) {
    state$captured_url <- url
    router(url)
  }

  with_mock_fetch(spy_router, {
    live <- tl_exchange_hours(exchange = "nyse", at = "2026-12-14T15:00:00Z")
    expect_s3_class(live, "data.frame")
    expect_equal(nrow(live), 1L)
    expect_equal(live$slug, "nyse")
    expect_equal(live$sessions, "09:30-16:00")
    expect_match(state$captured_url, "exchange=nyse")
    expect_match(state$captured_url, "at=2026-12-14T15%3A00%3A00Z")

    sched <- tl_exchange_hours(exchange = "lse", format = "schedule")
    expect_s3_class(sched, "data.frame")
    expect_equal(nrow(sched), 1L)
    expect_equal(sched$market_slug, "lse")
    expect_equal(sched$upcoming_holiday_count, 10L)
  })
})

test_that("tl_macro_calendar parses JSON and CSV and applies filters", {
  with_mock_fetch(router, {
    all_ev <- tl_macro_calendar()
    expect_s3_class(all_ev, "data.frame")
    expect_equal(nrow(all_ev), 2L)

    fomc <- tl_macro_calendar(
      event = "fomc",
      currency = "usd",
      impact = "high",
      from = as.Date("2027-01-01"),
      to = "2027-01-31",
      limit = 5
    )
    expect_equal(nrow(fomc), 1L)
    expect_equal(fomc$event_id, "fomc-2027-01-27")
    expect_equal(attr(fomc, "doi"), "10.5281/zenodo.24827771")

    csv_ev <- tl_macro_calendar(source = "csv")
    expect_equal(nrow(csv_ev), 1L)
    expect_equal(csv_ev$event_slug, "fomc")
  })
})

test_that("tl_cot_positioning supports latest, history, and observations", {
  with_mock_fetch(router, {
    latest <- tl_cot_positioning(series = "latest")
    expect_s3_class(latest, "data.frame")
    expect_equal(nrow(latest), 2L)
    expect_equal(latest$cftc_leg[1L], "cftc:13874A")
    expect_equal(latest$value_0_100[1L], 99.68)
    expect_equal(
      attr(latest, "canonical_url"),
      "https://tradinglookup.com/data/crowd-gauge/cot-report/"
    )

    hist_sp <- tl_cot_positioning(
      series = "history",
      market = "sp500",
      from = "2026-12-10"
    )
    expect_equal(nrow(hist_sp), 1L)
    expect_equal(hist_sp$date, "2026-12-11")

    obs <- tl_cot_positioning(series = "observations", market = "sp500")
    expect_equal(nrow(obs), 1L)
    expect_equal(obs$nonrep_long, 269446)
  })
})

test_that("tl_prop_firms handles all-market CSV and single-market JSON", {
  with_mock_fetch(router, {
    all_plans <- tl_prop_firms(market = "all", account_size = 50000)
    expect_s3_class(all_plans, "data.frame")
    expect_equal(nrow(all_plans), 1L)
    expect_equal(all_plans$firm_slug, "alpha-futures")

    fut <- tl_prop_firms(
      market = "futures",
      firm = "alpha",
      account_size = 100000
    )
    expect_s3_class(fut, "data.frame")
    expect_equal(nrow(fut), 1L)
    expect_equal(fut$firm_name, "Alpha Futures")
    expect_equal(fut$cost_to_funded_usd, 199)
    expect_true(fut$has_onchain_payout_proof)
  })
})

test_that("tl_list_datasets returns catalog with canonical URLs and DOIs", {
  with_mock_fetch(router, {
    cat_df <- tl_list_datasets()
    expect_s3_class(cat_df, "data.frame")
    expect_equal(nrow(cat_df), 2L)
    req_cols <- c("id", "canonical_url", "doi", "primary_file_url")
    expect_true(all(req_cols %in% names(cat_df)))

    cot_only <- tl_list_datasets(keyword = "cftc")
    expect_equal(nrow(cot_only), 1L)
    expect_equal(cot_only$id, "crowd-gauge")
  })
})

test_that("network and parse failures fail gracefully per CRAN policy", {
  offline_fn <- function(url) stop("Could not resolve host")
  bad_json_fn <- function(url) "{not valid json"

  with_mock_fetch(offline_fn, {
    expect_message(res1 <- tl_cfd_losses(), "TradingLookup resource unavailable")
    expect_null(res1)
    expect_message(
      res2 <- tl_exchange_hours(),
      "TradingLookup resource unavailable"
    )
    expect_null(res2)
    expect_message(
      res3 <- tl_macro_calendar(),
      "TradingLookup resource unavailable"
    )
    expect_null(res3)
    expect_message(
      res4 <- tl_cot_positioning(),
      "TradingLookup resource unavailable"
    )
    expect_null(res4)
    expect_message(res5 <- tl_prop_firms(), "TradingLookup resource unavailable")
    expect_null(res5)
    expect_message(
      res6 <- tl_list_datasets(),
      "TradingLookup resource unavailable"
    )
    expect_null(res6)
  })

  with_mock_fetch(bad_json_fn, {
    expect_message(
      res <- tl_list_datasets(),
      "Failed to parse TradingLookup JSON"
    )
    expect_null(res)
  })
})

test_that("local argument validation rejects malformed arguments", {
  expect_error(tl_cfd_losses(history = "yes"), "logical")
  expect_error(tl_macro_calendar(from = "not-a-date"), "YYYY-MM-DD")
  expect_error(tl_macro_calendar(limit = -1), "positive integer")
  expect_error(tl_prop_firms(market = "invalid"), "should be one of")
  expect_error(tl_prop_firms(account_size = -100), "positive number")
  expect_error(tl_cot_positioning(series = "unknown"), "should be one of")
})
