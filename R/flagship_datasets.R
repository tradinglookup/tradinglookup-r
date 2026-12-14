#' Retrieve On-Chain Proprietary Trading Firm Payout Verification Data
#'
#' Downloads verified on-chain payout tracker summaries and daily payout
#' series published by TradingLookup
#' (<https://tradinglookup.com/prop-firms/payout-proof/>).
#'
#' @param firm Optional character string to filter rows by firm slug or firm
#'   name (case-insensitive substring match).
#' @param window Optional rolling window filter for \code{series = "summary"}
#'   (for example \code{"24h"}, \code{"7d"}, or \code{"30d"}).
#' @param series Character scalar selecting which series to download:
#'   \code{"summary"} (default) downloads \code{/data/payout-tracker.csv};
#'   \code{"daily"} downloads \code{/data/payout-tracker-daily.csv}.
#' @param from Optional inclusive start date (\code{Date} or
#'   \code{"YYYY-MM-DD"}) applied when \code{series = "daily"}.
#' @param to Optional inclusive end date (\code{Date} or \code{"YYYY-MM-DD"})
#'   applied when \code{series = "daily"}.
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} of on-chain payout verification metrics,
#'   or \code{NULL} invisibly if the remote resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup On-Chain Payout Tracker
#' Dataset (CC BY 4.0). <https://tradinglookup.com/data/> and
#' <https://tradinglookup.com/academic-citations/>.
#'
#' @examples
#' \donttest{
#' payouts <- tl_onchain_payouts(series = "summary")
#' if (!is.null(payouts)) {
#'   head(payouts[, c("firm_slug", "window", "paid_usd", "payouts")])
#' }
#' }
#'
#' @export
tl_onchain_payouts <- function(firm = NULL,
                               window = NULL,
                               series = c("summary", "daily"),
                               from = NULL,
                               to = NULL,
                               base_url = NULL,
                               timeout = 20) {
  series <- match.arg(series)
  firm <- .tl_validate_string_arg(firm, "firm")
  window <- .tl_validate_string_arg(window, "window")
  from <- .tl_validate_date_arg(from, "from")
  to <- .tl_validate_date_arg(to, "to")

  path <- if (series == "daily") {
    "/data/payout-tracker-daily.csv"
  } else {
    "/data/payout-tracker.csv"
  }
  canonical <- "https://tradinglookup.com/prop-firms/payout-proof/"
  url <- .tl_build_url(path, base_url = base_url)
  df <- .tl_fetch_csv(url, timeout = timeout)
  if (is.null(df)) {
    return(invisible(NULL))
  }

  num_cols <- c(
    "paid_usd", "average_usd", "median_usd", "largest_usd",
    "share_pct", "prev_paid_usd", "change_pct"
  )
  int_cols <- c("payouts", "receivers")
  for (col in intersect(num_cols, names(df))) {
    df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
  }
  for (col in intersect(int_cols, names(df))) {
    df[[col]] <- suppressWarnings(as.integer(df[[col]]))
  }

  if (nrow(df) > 0L) {
    if (!is.null(firm)) {
      df <- df[
        .tl_match_any(df, c("firm_slug", "firm_name"), firm),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(window) && "window" %in% names(df)) {
      w_vec <- tolower(ifelse(is.na(df$window), "", as.character(df$window)))
      df <- df[w_vec == tolower(window), , drop = FALSE]
    }
    if (!is.null(from) && "date" %in% names(df)) {
      d_vec <- ifelse(is.na(df$date), "", as.character(df$date))
      df <- df[nzchar(d_vec) & d_vec >= from, , drop = FALSE]
    }
    if (!is.null(to) && "date" %in% names(df)) {
      d_vec <- ifelse(is.na(df$date), "", as.character(df$date))
      df <- df[nzchar(d_vec) & d_vec <= to, , drop = FALSE]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url
  )
}

#' Retrieve Prediction Market Macro-Calibration Panel
#'
#' Downloads resolved macroeconomic prediction-market calibration records,
#' Brier score summaries, calibration decile tables, fee-adjusted spread
#' comparisons, or state-level US regulatory status ledgers from TradingLookup
#' (<https://tradinglookup.com/data/>).
#'
#' @param venue Optional character string to filter rows by venue name or slug
#'   (for example \code{"kalshi"} or \code{"polymarket"}).
#' @param category Optional character string to filter rows by macroeconomic
#'   category (for example \code{"fomc"}, \code{"cpi"}, \code{"nfp"}, or
#'   \code{"gdp"}).
#' @param table Character scalar selecting which table to download:
#'   \code{"panel"} (default), \code{"brier"}, \code{"calibration"},
#'   \code{"spreads"}, or \code{"regulatory"}.
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} containing prediction-market calibration
#'   or regulatory records, or \code{NULL} invisibly if the remote resource is
#'   unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup Prediction Market
#' Macro-Calibration Panel (CC BY 4.0). Zenodo DOI:
#' \doi{10.5281/zenodo.25169870}. <https://tradinglookup.com/data/> and
#' <https://tradinglookup.com/academic-citations/>.
#'
#' @examples
#' \donttest{
#' cal <- tl_prediction_calibration(table = "brier")
#' if (!is.null(cal)) {
#'   head(cal)
#' }
#' }
#'
#' @export
tl_prediction_calibration <- function(venue = NULL,
                                      category = NULL,
                                      table = c(
                                        "panel",
                                        "brier",
                                        "calibration",
                                        "spreads",
                                        "regulatory"
                                      ),
                                      base_url = NULL,
                                      timeout = 20) {
  table <- match.arg(table)
  venue <- .tl_validate_string_arg(venue, "venue")
  category <- .tl_validate_string_arg(category, "category")

  path_map <- c(
    panel = "/data/research/prediction-market-calibration/macro-calibration-panel.csv",
    brier = "/data/research/prediction-market-calibration/brier-scores.csv",
    calibration = "/data/research/prediction-market-calibration/calibration-buckets.csv",
    spreads = "/data/research/prediction-market-calibration/fee-adjusted-spreads.csv",
    regulatory = "/data/prediction-markets.csv"
  )
  zenodo_map <- c(
    panel = paste0(
      "https://zenodo.org/records/25169870/files/",
      "macro_contracts_panel.csv?download=1"
    ),
    brier = paste0(
      "https://zenodo.org/records/25169870/files/",
      "brier_scores_summary.csv?download=1"
    ),
    calibration = paste0(
      "https://zenodo.org/records/25169870/files/",
      "calibration_buckets.csv?download=1"
    ),
    spreads = paste0(
      "https://zenodo.org/records/25169870/files/",
      "cross_venue_spreads.csv?download=1"
    )
  )
  canonical <- "https://tradinglookup.com/data/"
  doi <- "10.5281/zenodo.25169870"
  has_custom_base <- !is.null(base_url) ||
    !is.null(getOption("tradinglookup.base_url"))
  url <- if (!has_custom_base && table %in% names(zenodo_map)) {
    zenodo_map[[table]]
  } else {
    .tl_build_url(path_map[[table]], base_url = base_url)
  }
  df <- .tl_fetch_csv(url, timeout = timeout)
  if (is.null(df)) {
    return(invisible(NULL))
  }

  num_cols <- c(
    "forecast_prob", "realized_outcome", "brier_score", "mean_forecast",
    "realized_frequency", "calibration_error", "fee_bps", "spread_bps",
    "fee_adjusted_spread_bps", "horizon_days", "prob_t7d", "prob_t24h",
    "prob_t1h", "brier_t7d", "brier_t24h", "brier_t1h", "brier_skill_score"
  )
  int_cols <- c("contract_count", "n_contracts", "count")
  for (col in intersect(num_cols, names(df))) {
    df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
  }
  for (col in intersect(int_cols, names(df))) {
    df[[col]] <- suppressWarnings(as.integer(df[[col]]))
  }

  if (nrow(df) > 0L) {
    if (!is.null(venue)) {
      df <- df[
        .tl_match_any(df, c("venue", "platform_slug", "platform_name"), venue),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(category)) {
      df <- df[
        .tl_match_any(df, c("macro_category", "category", "event_slug"), category),
        ,
        drop = FALSE
      ]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi
  )
}

#' Retrieve Retail-versus-Institutional Positioning Panel
#'
#' Downloads weekly joined CFTC Traders in Financial Futures (TFF) and
#' Disaggregated Commitments of Traders institutional positioning z-scores
#' paired with TradingLookup Crowd Gauge retail positioning snapshots
#' (<https://tradinglookup.com/data/crowd-gauge/cot-report/>).
#'
#' @param market Optional character string to filter rows by market slug,
#'   asset class, or contract code (for example \code{"sp500"}, \code{"gold"},
#'   \code{"euro"}, or \code{"bitcoin"}).
#' @param series Character scalar selecting which table to download:
#'   \code{"panel"} (default) downloads the weekly joined panel;
#'   \code{"divergence"} downloads the latest cross-market divergence summary.
#' @param from Optional inclusive start date (\code{Date} or
#'   \code{"YYYY-MM-DD"}).
#' @param to Optional inclusive end date (\code{Date} or \code{"YYYY-MM-DD"}).
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{30}.
#'
#' @return A base R \code{data.frame} of weekly institutional and retail
#'   positioning divergence metrics, or \code{NULL} invisibly if the remote
#'   resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup Retail-vs-Institutional
#' Positioning Panel (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.25169883}.
#' <https://tradinglookup.com/data/> and
#' <https://tradinglookup.com/academic-citations/>.
#'
#' @examples
#' \donttest{
#' panel <- tl_positioning_panel(market = "gold", from = "2024-01-01")
#' if (!is.null(panel)) {
#'   head(panel)
#' }
#' }
#'
#' @export
tl_positioning_panel <- function(market = NULL,
                                 series = c("panel", "divergence"),
                                 from = NULL,
                                 to = NULL,
                                 base_url = NULL,
                                 timeout = 30) {
  series <- match.arg(series)
  market <- .tl_validate_string_arg(market, "market")
  from <- .tl_validate_date_arg(from, "from")
  to <- .tl_validate_date_arg(to, "to")

  path <- if (series == "divergence") {
    "/data/research/positioning-panel/divergence-summary.csv"
  } else {
    "/data/research/positioning-panel/retail-vs-institutional-panel.csv"
  }
  canonical <- "https://tradinglookup.com/data/crowd-gauge/cot-report/"
  doi <- "10.5281/zenodo.25169883"
  has_custom_base <- !is.null(base_url) ||
    !is.null(getOption("tradinglookup.base_url"))
  zenodo_url <- paste0(
    "https://zenodo.org/records/25169883/files/",
    "retail-vs-institutional-positioning-panel.csv?download=1"
  )
  url <- if (!has_custom_base) {
    zenodo_url
  } else {
    .tl_build_url(path, base_url = base_url)
  }
  df <- .tl_fetch_csv(url, timeout = timeout)
  if (is.null(df)) {
    return(invisible(NULL))
  }

  num_cols <- c(
    "inst_net_zscore", "inst_net_zscore_52w", "inst_net_zscore_156w",
    "retail_long_share_pct", "retail_imbalance", "divergence_score",
    "divergence_zscore_52w", "divergence_zscore_156w",
    "crowd_gauge_0_100", "open_interest"
  )
  for (col in intersect(num_cols, names(df))) {
    df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
  }

  if (nrow(df) > 0L) {
    date_col <- if ("as_of_date" %in% names(df)) "as_of_date" else "date"
    if (series == "divergence" && !has_custom_base &&
        "market_slug" %in% names(df) && date_col %in% names(df)) {
      ord <- order(df$market_slug, df[[date_col]], decreasing = TRUE)
      df <- df[ord, , drop = FALSE]
      df <- df[!duplicated(df$market_slug), , drop = FALSE]
    }
    if (!is.null(market)) {
      df <- df[
        .tl_match_any(
          df,
          c(
            "market", "market_slug", "market_name",
            "contract_code", "cftc_contract_code", "asset_class"
          ),
          market
        ),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(from) && date_col %in% names(df)) {
      d_vec <- ifelse(is.na(df[[date_col]]), "", as.character(df[[date_col]]))
      df <- df[nzchar(d_vec) & d_vec >= from, , drop = FALSE]
    }
    if (!is.null(to) && date_col %in% names(df)) {
      d_vec <- ifelse(is.na(df[[date_col]]), "", as.character(df[[date_col]]))
      df <- df[nzchar(d_vec) & d_vec <= to, , drop = FALSE]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi
  )
}

#' Retrieve Cross-Venue Retail Execution Drag Benchmark
#'
#' Downloads normalized all-in basis-points execution cost per 100,000 USD
#' notional across Gold (XAU/GC), S&P 500 (SPX/ES/MES), EUR/USD, and BTC
#' covering proprietary trading firms, crypto perpetual venues, retail CFD
#' brokers, and regulated futures (<https://tradinglookup.com/data/>).
#'
#' @param instrument Optional character string to filter rows by instrument
#'   code or name (for example \code{"XAU"}, \code{"SPX"}, \code{"EURUSD"},
#'   or \code{"BTC"}).
#' @param venue_type Optional character string to filter rows by venue class
#'   (for example \code{"prop"}, \code{"crypto_perp"}, \code{"cfd"}, or
#'   \code{"futures"}).
#' @param venue Optional character string to filter rows by venue name or slug
#'   (case-insensitive substring match).
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} of normalized cross-venue execution drag
#'   metrics in basis points per 100,000 USD notional, or \code{NULL} invisibly
#'   if the remote resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup Cross-Venue Retail
#' Execution Drag Benchmark (CC BY 4.0). Zenodo DOI:
#' \doi{10.5281/zenodo.25169885}. <https://tradinglookup.com/data/> and
#' <https://tradinglookup.com/academic-citations/>.
#'
#' @examples
#' \donttest{
#' drag <- tl_execution_drag(instrument = "EURUSD")
#' if (!is.null(drag)) {
#'   head(drag)
#' }
#' }
#'
#' @export
tl_execution_drag <- function(instrument = NULL,
                              venue_type = NULL,
                              venue = NULL,
                              base_url = NULL,
                              timeout = 20) {
  instrument <- .tl_validate_string_arg(instrument, "instrument")
  venue_type <- .tl_validate_string_arg(venue_type, "venue_type")
  venue <- .tl_validate_string_arg(venue, "venue")

  canonical <- "https://tradinglookup.com/data/"
  doi <- "10.5281/zenodo.25169885"
  has_custom_base <- !is.null(base_url) ||
    !is.null(getOption("tradinglookup.base_url"))
  zenodo_url <- paste0(
    "https://zenodo.org/records/25169885/files/",
    "cross-venue-retail-execution-drag-benchmark.csv?download=1"
  )
  url <- if (!has_custom_base) {
    zenodo_url
  } else {
    .tl_build_url(
      "/data/research/execution-drag/cross-venue-execution-drag-bps.csv",
      base_url = base_url
    )
  }
  df <- .tl_fetch_csv(url, timeout = timeout)
  if (is.null(df)) {
    return(invisible(NULL))
  }

  num_cols <- c(
    "notional_usd", "spread_bps", "commission_bps", "funding_or_swap_bps",
    "all_in_cost_bps", "all_in_cost_usd_per_100k",
    "all_in_measurable_drag_bps_per_100k",
    "all_in_measurable_drag_usd_per_100k"
  )
  for (col in intersect(num_cols, names(df))) {
    df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
  }

  if (nrow(df) > 0L) {
    if (!is.null(instrument)) {
      df <- df[
        .tl_match_any(
          df,
          c("instrument", "instrument_code", "instrument_label", "symbol", "asset"),
          instrument
        ),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(venue_type)) {
      df <- df[
        .tl_match_any(
          df,
          c("venue_type", "venue_class", "segment", "category"),
          venue_type
        ),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(venue)) {
      df <- df[
        .tl_match_any(df, c("venue", "venue_slug", "venue_name"), venue),
        ,
        drop = FALSE
      ]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi
  )
}

#' Retrieve Global Financial Regulatory Enforcement and Warning Panel
#'
#' Downloads standardized official regulatory warning and unlicensed-entity
#' records aggregated from public registers (UK FCA Warning List, US CFTC RED
#' List, and ASIC Moneysmart Investor Alert List) published by TradingLookup
#' (<https://tradinglookup.com/data/>).
#'
#' @param regulator Optional character string to filter rows by regulator code
#'   (for example \code{"FCA"}, \code{"CFTC"}, or \code{"ASIC"}).
#' @param jurisdiction Optional character string to filter rows by jurisdiction
#'   (for example \code{"UK"}, \code{"US"}, or \code{"AU"}).
#' @param asset_class Optional character string to filter rows by inferred
#'   asset class (\code{"fx_cfd"}, \code{"crypto"}, \code{"prop_trading"},
#'   \code{"derivatives"}, or \code{"other"}).
#' @param entity Optional character string to filter rows by entity name
#'   (case-insensitive substring match).
#' @param from Optional inclusive start published date (\code{Date} or
#'   \code{"YYYY-MM-DD"}).
#' @param to Optional inclusive end published date (\code{Date} or
#'   \code{"YYYY-MM-DD"}).
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} of standardized regulatory warning
#'   records with columns \code{entity_name}, \code{regulator},
#'   \code{jurisdiction}, \code{action_type}, \code{asset_class_inferred},
#'   \code{published_date}, \code{official_notice_url}, and
#'   \code{last_verified_utc}, or \code{NULL} invisibly if the remote resource
#'   is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup Global Financial
#' Regulatory Enforcement Panel (CC BY 4.0). Zenodo DOI:
#' \doi{10.5281/zenodo.25169887}. <https://tradinglookup.com/data/> and
#' <https://tradinglookup.com/academic-citations/>.
#'
#' @examples
#' \donttest{
#' warnings_df <- tl_regulatory_warnings(regulator = "FCA")
#' if (!is.null(warnings_df)) {
#'   head(warnings_df[, c("entity_name", "regulator", "asset_class_inferred")])
#' }
#' }
#'
#' @export
tl_regulatory_warnings <- function(regulator = NULL,
                                   jurisdiction = NULL,
                                   asset_class = NULL,
                                   entity = NULL,
                                   from = NULL,
                                   to = NULL,
                                   base_url = NULL,
                                   timeout = 20) {
  regulator <- .tl_validate_string_arg(regulator, "regulator")
  jurisdiction <- .tl_validate_string_arg(jurisdiction, "jurisdiction")
  asset_class <- .tl_validate_string_arg(asset_class, "asset_class")
  entity <- .tl_validate_string_arg(entity, "entity")
  from <- .tl_validate_date_arg(from, "from")
  to <- .tl_validate_date_arg(to, "to")

  canonical <- "https://tradinglookup.com/data/"
  doi <- "10.5281/zenodo.25169887"
  has_custom_base <- !is.null(base_url) ||
    !is.null(getOption("tradinglookup.base_url"))
  zenodo_url <- paste0(
    "https://zenodo.org/records/25169887/files/",
    "global-regulatory-enforcement.csv?download=1"
  )
  url <- if (!has_custom_base) {
    zenodo_url
  } else {
    .tl_build_url(
      "/data/research/regulatory-enforcement/global-regulatory-warnings.csv",
      base_url = base_url
    )
  }
  df <- .tl_fetch_csv(url, timeout = timeout)
  if (is.null(df)) {
    return(invisible(NULL))
  }

  if (nrow(df) > 0L) {
    if (!is.null(regulator)) {
      df <- df[.tl_match_any(df, "regulator", regulator), , drop = FALSE]
    }
    if (!is.null(jurisdiction)) {
      df <- df[.tl_match_any(df, "jurisdiction", jurisdiction), , drop = FALSE]
    }
    if (!is.null(asset_class)) {
      df <- df[
        .tl_match_any(df, "asset_class_inferred", asset_class),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(entity)) {
      df <- df[.tl_match_any(df, "entity_name", entity), , drop = FALSE]
    }
    if (!is.null(from) && "published_date" %in% names(df)) {
      d_vec <- ifelse(
        is.na(df$published_date),
        "",
        as.character(df$published_date)
      )
      df <- df[nzchar(d_vec) & d_vec >= from, , drop = FALSE]
    }
    if (!is.null(to) && "published_date" %in% names(df)) {
      d_vec <- ifelse(
        is.na(df$published_date),
        "",
        as.character(df$published_date)
      )
      df <- df[nzchar(d_vec) & d_vec <= to, , drop = FALSE]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi
  )
}
