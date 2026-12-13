#' Retrieve Retail CFD Account Loss-Rate Disclosures
#'
#' Downloads regulator-mandated retail CFD losing-account percentages under
#' FCA COBS 22.5 (UK) and ESMA product intervention rules (EU) from
#' TradingLookup (<https://tradinglookup.com/brokers/cfd-loss-rates/>).
#'
#' @param broker Optional character string to filter rows by broker name, slug,
#'   or legal entity (case-insensitive substring match).
#' @param regulator Optional character string to filter live rows by regulator
#'   name such as \code{"FCA"}, \code{"CySEC"}, or \code{"BaFin"}
#'   (case-insensitive substring match; applies when \code{history = FALSE}).
#' @param history Logical scalar. If \code{FALSE} (default), fetches the live
#'   cross-section from \code{/data/agent/cfd-loss-rates.json}. If \code{TRUE},
#'   fetches the quarterly archived panel from
#'   \code{/data/cfd-loss-rates-history.csv} (2018-Q3 onward).
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} containing broker loss-rate disclosures,
#'   or \code{NULL} invisibly if the remote resource is unavailable. Provenance
#'   metadata including \code{canonical_url}, \code{data_url}, \code{doi},
#'   \code{license}, \code{last_checked}, and the mandatory FCA COBS 22.5
#'   \code{risk_warning} are stored in \code{attributes(result)}.
#'
#' @details
#' Whenever retail CFD loss-rate figures are displayed or redistributed, retain
#' the mandatory FCA COBS 22.5 risk warning stored in
#' \code{attr(df, "risk_warning")}:
#' \dQuote{CFDs are complex instruments and come with a high risk of losing
#' money rapidly due to leverage.}
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup CFD loss-rate series
#' (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.23735499}.
#' <https://tradinglookup.com/brokers/cfd-loss-rates/>
#'
#' @examples
#' \donttest{
#' cfd <- tl_cfd_losses()
#' if (!is.null(cfd)) {
#'   head(cfd[, c("broker", "loss_pct", "regulator")])
#'   attr(cfd, "risk_warning")
#' }
#' }
#'
#' @export
tl_cfd_losses <- function(broker = NULL,
                          regulator = NULL,
                          history = FALSE,
                          base_url = NULL,
                          timeout = 20) {
  broker <- .tl_validate_string_arg(broker, "broker")
  regulator <- .tl_validate_string_arg(regulator, "regulator")
  if (!is.logical(history) || length(history) != 1L || is.na(history)) {
    stop("`history` must be a single logical value (TRUE or FALSE).", call. = FALSE)
  }

  canonical <- "https://tradinglookup.com/brokers/cfd-loss-rates/"
  doi <- "10.5281/zenodo.23735499"

  if (isTRUE(history)) {
    url <- .tl_build_url("/data/cfd-loss-rates-history.csv", base_url = base_url)
    df <- .tl_fetch_csv(url, timeout = timeout)
    if (is.null(df)) {
      return(invisible(NULL))
    }
    if ("loss_rate_pct" %in% names(df)) {
      df$loss_rate_pct <- suppressWarnings(as.numeric(df$loss_rate_pct))
    }
    if (!is.null(broker) && nrow(df) > 0L) {
      df <- df[.tl_match_any(df, c("broker", "slug", "entity"), broker), , drop = FALSE]
    }
    if (!is.null(regulator)) {
      message(
        "Note: historical quarterly archive rows do not include a separate ",
        "`regulator` column; returning all matched brokers."
      )
    }
    return(.tl_attach_meta(
      df,
      canonical_url = canonical,
      data_url = url,
      doi = doi,
      risk_warning = .TL_CFD_RISK_WARNING
    ))
  }

  url <- .tl_build_url("/data/agent/cfd-loss-rates.json", base_url = base_url)
  payload <- .tl_fetch_json(url, timeout = timeout)
  if (is.null(payload)) {
    return(invisible(NULL))
  }

  rows <- payload[["brokers"]]
  if (!is.list(rows)) {
    message("Unexpected CFD loss-rates payload structure from ", url, ".")
    return(invisible(NULL))
  }

  n <- length(rows)
  df <- data.frame(
    broker = vapply(rows, function(r) .tl_chr(r[["broker"]]), character(1L)),
    slug = vapply(rows, function(r) .tl_chr(r[["slug"]]), character(1L)),
    loss_pct = vapply(rows, function(r) .tl_num(r[["loss_pct"]]), numeric(1L)),
    legal_entity = vapply(rows, function(r) .tl_chr(r[["legal_entity"]]), character(1L)),
    entity_confirmed = vapply(rows, function(r) .tl_lgl(r[["entity_confirmed"]]), logical(1L)),
    regulator = vapply(rows, function(r) .tl_chr(r[["regulator"]]), character(1L)),
    warning_text = vapply(rows, function(r) .tl_chr(r[["warning_text"]]), character(1L)),
    checked = vapply(rows, function(r) .tl_chr(r[["checked"]]), character(1L)),
    source_url = vapply(rows, function(r) .tl_chr(r[["source_url"]]), character(1L)),
    page_url = vapply(rows, function(r) .tl_chr(r[["page_url"]]), character(1L)),
    second_read = vapply(rows, function(r) .tl_chr(r[["second_read"]]), character(1L)),
    stringsAsFactors = FALSE
  )

  if (n > 0L && !is.null(broker)) {
    df <- df[.tl_match_any(df, c("broker", "slug", "legal_entity"), broker), , drop = FALSE]
  }
  if (nrow(df) > 0L && !is.null(regulator)) {
    df <- df[.tl_match_any(df, "regulator", regulator), , drop = FALSE]
  }

  raw_warning <- .tl_chr(payload[["risk_warning"]], default = .TL_CFD_RISK_WARNING)
  if (!grepl("CFDs are complex instruments", raw_warning, fixed = TRUE)) {
    raw_warning <- .TL_CFD_RISK_WARNING
  } else if (!grepl("\\.$", raw_warning)) {
    raw_warning <- paste0(raw_warning, ".")
  }

  .tl_attach_meta(
    df,
    canonical_url = .tl_chr(payload[["source_page"]], default = canonical),
    data_url = url,
    doi = doi,
    last_checked = .tl_chr(payload[["updated"]], default = NA_character_),
    license = .tl_chr(payload[["licence"]], default = .TL_CC_BY_LICENSE),
    risk_warning = raw_warning
  )
}

#' Retrieve Global Exchange Market Hours
#'
#' Downloads global stock, derivatives, and financial exchange trading hours
#' and live or point-in-time open/closed status from TradingLookup
#' (<https://tradinglookup.com/market-hours/>).
#'
#' @param exchange Optional character string to filter exchanges by slug,
#'   short code, name, or country (for example \code{"nyse"}, \code{"lse"},
#'   or \code{"tse"}).
#' @param at Optional ISO 8601 UTC timestamp string (such as
#'   \code{"2026-12-14T15:00:00Z"}) or \code{POSIXt} object for point-in-time
#'   status evaluation. Used when \code{format = "live"}.
#' @param format Character scalar: \code{"live"} (default) queries
#'   \code{/api/v1/market-hours} for live or point-in-time status across tracked
#'   exchanges; \code{"schedule"} downloads the static session and upcoming
#'   holiday CSV table from \code{/data/live/market-hours-full.csv}.
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} of exchange trading hours and status, or
#'   \code{NULL} invisibly if the remote resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup global market hours
#' dataset (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.24484299}.
#' <https://tradinglookup.com/market-hours/>
#'
#' @examples
#' \donttest{
#' hours <- tl_exchange_hours(exchange = "nyse")
#' if (!is.null(hours)) {
#'   hours[, c("short", "tz", "state", "reason")]
#' }
#' }
#'
#' @export
tl_exchange_hours <- function(exchange = NULL,
                              at = NULL,
                              format = c("live", "schedule"),
                              base_url = NULL,
                              timeout = 20) {
  exchange <- .tl_validate_string_arg(exchange, "exchange")
  format <- match.arg(format)

  if (!is.null(at)) {
    if (inherits(at, "POSIXt")) {
      at <- format(at, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    } else if (inherits(at, "Date")) {
      at <- paste0(format(at, "%Y-%m-%d"), "T12:00:00Z")
    } else {
      at <- .tl_validate_string_arg(at, "at")
    }
  }

  canonical <- "https://tradinglookup.com/market-hours/"
  doi <- "10.5281/zenodo.24484299"

  if (format == "schedule") {
    url <- .tl_build_url("/data/live/market-hours-full.csv", base_url = base_url)
    df <- .tl_fetch_csv(url, timeout = timeout)
    if (is.null(df)) {
      return(invisible(NULL))
    }
    if ("upcoming_holiday_count" %in% names(df)) {
      df$upcoming_holiday_count <- suppressWarnings(
        as.integer(df$upcoming_holiday_count)
      )
    }
    if (!is.null(exchange) && nrow(df) > 0L) {
      df <- df[
        .tl_match_any(
          df,
          c("market_slug", "exchange_name", "short_name", "country"),
          exchange
        ),
        ,
        drop = FALSE
      ]
    }
    return(.tl_attach_meta(
      df,
      canonical_url = canonical,
      data_url = url,
      doi = doi
    ))
  }

  url <- .tl_build_url(
    "/api/v1/market-hours",
    query = list(exchange = exchange, at = at),
    base_url = base_url
  )
  payload <- .tl_fetch_json(url, timeout = timeout)
  if (is.null(payload)) {
    return(invisible(NULL))
  }

  markets <- payload[["markets"]]
  if (!is.list(markets)) {
    message("Unexpected market hours payload structure from ", url, ".")
    return(invisible(NULL))
  }

  format_sessions <- function(sess_list) {
    if (!is.list(sess_list) || length(sess_list) == 0L) {
      return(NA_character_)
    }
    parts <- vapply(sess_list, function(s) {
      op <- .tl_chr(s[["open"]], default = "")
      cl <- .tl_chr(s[["close"]], default = "")
      if (nzchar(op) && nzchar(cl)) paste0(op, "-", cl) else NA_character_
    }, character(1L))
    parts <- parts[!is.na(parts)]
    if (length(parts) == 0L) NA_character_ else paste(parts, collapse = "; ")
  }

  df <- data.frame(
    slug = vapply(markets, function(m) .tl_chr(m[["slug"]]), character(1L)),
    name = vapply(markets, function(m) .tl_chr(m[["name"]]), character(1L)),
    short = vapply(markets, function(m) .tl_chr(m[["short"]]), character(1L)),
    country = vapply(markets, function(m) .tl_chr(m[["country"]]), character(1L)),
    tz = vapply(markets, function(m) .tl_chr(m[["tz"]]), character(1L)),
    local_date = vapply(markets, function(m) .tl_chr(m[["local_date"]]), character(1L)),
    local_time = vapply(markets, function(m) .tl_chr(m[["local_time"]]), character(1L)),
    state = vapply(markets, function(m) .tl_chr(m[["state"]]), character(1L)),
    phase = vapply(markets, function(m) .tl_chr(m[["phase"]]), character(1L)),
    reason = vapply(markets, function(m) .tl_chr(m[["reason"]]), character(1L)),
    sessions = vapply(markets, function(m) format_sessions(m[["sessions_local"]]), character(1L)),
    holiday = vapply(markets, function(m) .tl_chr(m[["holiday"]]), character(1L)),
    early_close_name = vapply(markets, function(m) {
      ec <- m[["early_close"]]
      if (is.list(ec)) .tl_chr(ec[["name"]]) else NA_character_
    }, character(1L)),
    early_close_time = vapply(markets, function(m) {
      ec <- m[["early_close"]]
      if (is.list(ec)) .tl_chr(ec[["close"]]) else NA_character_
    }, character(1L)),
    page_url = vapply(markets, function(m) .tl_chr(m[["page_url"]]), character(1L)),
    stringsAsFactors = FALSE
  )

  as_of <- .tl_chr(payload[["as_of_utc"]], default = NA_character_)
  if (!is.na(as_of)) {
    attr(df, "as_of_utc") <- as_of
  }

  .tl_attach_meta(
    df,
    canonical_url = .tl_chr(payload[["canonical_url"]], default = canonical),
    data_url = url,
    doi = doi,
    last_checked = .tl_chr(payload[["last_checked"]], default = NA_character_),
    license = .tl_chr(payload[["license"]], default = .TL_CC_BY_LICENSE)
  )
}

#' Retrieve Scheduled Central Bank and Macroeconomic Calendar Releases
#'
#' Downloads scheduled central bank interest-rate decisions (FOMC, ECB, BoE,
#' RBA, RBI, SARB, Banxico) and major macroeconomic indicator releases (CPI,
#' NFP, GDP, PCE, PPI) from TradingLookup
#' (<https://tradinglookup.com/economic-calendar/>).
#'
#' @param event Optional character string to filter releases by event slug,
#'   name, short title, or publishing agency (for example \code{"fomc"},
#'   \code{"cpi"}, or \code{"nfp"}).
#' @param currency Optional three-letter ISO currency code filter (for example
#'   \code{"USD"}, \code{"EUR"}, or \code{"GBP"}).
#' @param country Optional two-letter country code filter (for example
#'   \code{"US"} or \code{"UK"}).
#' @param impact Optional impact tier filter (for example \code{"high"}).
#' @param from Optional inclusive start date as a \code{Date} or
#'   \code{"YYYY-MM-DD"} string.
#' @param to Optional inclusive end date as a \code{Date} or
#'   \code{"YYYY-MM-DD"} string.
#' @param limit Optional positive integer maximum number of rows to return.
#' @param source Character scalar: \code{"json"} (default) downloads
#'   \code{/data/agent/economic-releases.json}; \code{"csv"} downloads
#'   \code{/data/economic-calendar.csv}.
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} of scheduled macroeconomic releases, or
#'   \code{NULL} invisibly if the remote resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup economic calendar dataset
#' (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.24827771}.
#' <https://tradinglookup.com/economic-calendar/>
#'
#' @examples
#' \donttest{
#' fomc <- tl_macro_calendar(event = "fomc", currency = "USD")
#' if (!is.null(fomc)) {
#'   head(fomc[, c("date", "datetime_utc", "event_name", "impact")])
#' }
#' }
#'
#' @export
tl_macro_calendar <- function(event = NULL,
                              currency = NULL,
                              country = NULL,
                              impact = NULL,
                              from = NULL,
                              to = NULL,
                              limit = NULL,
                              source = c("json", "csv"),
                              base_url = NULL,
                              timeout = 20) {
  event <- .tl_validate_string_arg(event, "event")
  currency <- .tl_validate_string_arg(currency, "currency")
  country <- .tl_validate_string_arg(country, "country")
  impact <- .tl_validate_string_arg(impact, "impact")
  from <- .tl_validate_date_arg(from, "from")
  to <- .tl_validate_date_arg(to, "to")
  source <- match.arg(source)

  if (!is.null(limit)) {
    if (!is.numeric(limit) || length(limit) != 1L || is.na(limit) ||
        limit < 1 || limit != as.integer(limit)) {
      stop("`limit` must be NULL or a single positive integer.", call. = FALSE)
    }
    limit <- as.integer(limit)
  }

  canonical <- "https://tradinglookup.com/economic-calendar/"
  doi <- "10.5281/zenodo.24827771"
  last_checked <- NA_character_
  license_val <- .TL_CC_BY_LICENSE

  if (source == "csv") {
    url <- .tl_build_url("/data/economic-calendar.csv", base_url = base_url)
    df <- .tl_fetch_csv(url, timeout = timeout)
    if (is.null(df)) {
      return(invisible(NULL))
    }
  } else {
    url <- .tl_build_url(
      "/data/agent/economic-releases.json",
      base_url = base_url
    )
    payload <- .tl_fetch_json(url, timeout = timeout)
    if (is.null(payload)) {
      return(invisible(NULL))
    }
    releases <- payload[["releases"]]
    if (!is.list(releases)) {
      message("Unexpected economic calendar payload structure from ", url, ".")
      return(invisible(NULL))
    }
    canonical <- .tl_chr(payload[["source_page"]], default = canonical)
    last_checked <- .tl_chr(payload[["updated"]], default = NA_character_)
    license_val <- .tl_chr(payload[["licence"]], default = .TL_CC_BY_LICENSE)

    df <- data.frame(
      event_id = vapply(releases, function(r) .tl_chr(r[["event_id"]]), character(1L)),
      date = vapply(releases, function(r) .tl_chr(r[["date"]]), character(1L)),
      time_local = vapply(releases, function(r) .tl_chr(r[["time_local"]]), character(1L)),
      tz = vapply(releases, function(r) .tl_chr(r[["tz"]]), character(1L)),
      datetime_utc = vapply(releases, function(r) .tl_chr(r[["datetime_utc"]]), character(1L)),
      event_slug = vapply(releases, function(r) .tl_chr(r[["event_slug"]]), character(1L)),
      event_name = vapply(releases, function(r) .tl_chr(r[["event_name"]]), character(1L)),
      short = vapply(releases, function(r) .tl_chr(r[["short"]]), character(1L)),
      agency = vapply(releases, function(r) .tl_chr(r[["agency"]]), character(1L)),
      country = vapply(releases, function(r) .tl_chr(r[["country"]]), character(1L)),
      currency = vapply(releases, function(r) .tl_chr(r[["currency"]]), character(1L)),
      impact = vapply(releases, function(r) .tl_chr(r[["impact"]]), character(1L)),
      period = vapply(releases, function(r) .tl_chr(r[["period"]]), character(1L)),
      official_source_url = vapply(
        releases,
        function(r) .tl_chr(r[["official_source_url"]]),
        character(1L)
      ),
      page_url = vapply(releases, function(r) .tl_chr(r[["page_url"]]), character(1L)),
      checked = vapply(releases, function(r) .tl_chr(r[["checked"]]), character(1L)),
      stringsAsFactors = FALSE
    )
  }

  if (nrow(df) > 0L) {
    if (!is.null(event)) {
      df <- df[
        .tl_match_any(df, c("event_slug", "event_name", "short", "agency"), event),
        ,
        drop = FALSE
      ]
    }
    if (!is.null(currency) && "currency" %in% names(df)) {
      cur_vec <- toupper(ifelse(is.na(df$currency), "", as.character(df$currency)))
      df <- df[cur_vec == toupper(currency), , drop = FALSE]
    }
    if (!is.null(country) && "country" %in% names(df)) {
      ctry_vec <- toupper(ifelse(is.na(df$country), "", as.character(df$country)))
      df <- df[ctry_vec == toupper(country), , drop = FALSE]
    }
    if (!is.null(impact) && "impact" %in% names(df)) {
      imp_vec <- tolower(ifelse(is.na(df$impact), "", as.character(df$impact)))
      df <- df[imp_vec == tolower(impact), , drop = FALSE]
    }
    if (!is.null(from) && "date" %in% names(df)) {
      d_vec <- ifelse(is.na(df$date), "", as.character(df$date))
      df <- df[nzchar(d_vec) & d_vec >= from, , drop = FALSE]
    }
    if (!is.null(to) && "date" %in% names(df)) {
      d_vec <- ifelse(is.na(df$date), "", as.character(df$date))
      df <- df[nzchar(d_vec) & d_vec <= to, , drop = FALSE]
    }
    if (!is.null(limit) && nrow(df) > limit) {
      df <- df[seq_len(limit), , drop = FALSE]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi,
    last_checked = last_checked,
    license = license_val
  )
}

#' Retrieve CFTC Commitments of Traders Positioning Series
#'
#' Downloads weekly CFTC Commitments of Traders (COT) non-reportable futures
#' positioning and TradingLookup Crowd Gauge series from TradingLookup
#' (<https://tradinglookup.com/data/crowd-gauge/cot-report/>).
#'
#' @param series Character scalar selecting which series to download:
#'   \itemize{
#'     \item \code{"latest"} (default): Latest cross-sectional snapshot across
#'       tracked futures and crypto markets from
#'       \code{/data/crowd-gauge-latest.json}.
#'     \item \code{"history"}: Full weekly normalized 0--100 Crowd Gauge
#'       history (2006 onward) from \code{/data/crowd-gauge-history.csv}.
#'     \item \code{"observations"}: Raw weekly CFTC COT non-reportable long and
#'       short contract counts and 156-week rolling percentiles from
#'       \code{/data/crowd-gauge-observations.csv}.
#'   }
#' @param market Optional character string to filter rows by market slug, scope,
#'   or name (for example \code{"sp500"}, \code{"gold"},
#'   \code{"us-dollar-index"}, or \code{"euro"}).
#' @param from Optional inclusive start date (\code{Date} or
#'   \code{"YYYY-MM-DD"}) for \code{"history"} or \code{"observations"}.
#' @param to Optional inclusive end date (\code{Date} or \code{"YYYY-MM-DD"})
#'   for \code{"history"} or \code{"observations"}.
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{30}.
#'
#' @return A base R \code{data.frame} of CFTC COT positioning data, or
#'   \code{NULL} invisibly if the remote resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup Crowd Gauge and CFTC COT
#' positioning dataset (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.24827727}.
#' <https://tradinglookup.com/data/crowd-gauge/cot-report/>
#'
#' @examples
#' \donttest{
#' cot <- tl_cot_positioning(series = "latest")
#' if (!is.null(cot)) {
#'   head(cot[, c("slug", "date", "value_0_100", "band", "long_share_pct")])
#' }
#' }
#'
#' @export
tl_cot_positioning <- function(series = c("latest", "history", "observations"),
                               market = NULL,
                               from = NULL,
                               to = NULL,
                               base_url = NULL,
                               timeout = 30) {
  series <- match.arg(series)
  market <- .tl_validate_string_arg(market, "market")
  from <- .tl_validate_date_arg(from, "from")
  to <- .tl_validate_date_arg(to, "to")

  canonical <- "https://tradinglookup.com/data/crowd-gauge/cot-report/"
  doi <- "10.5281/zenodo.24827727"

  if (series == "history") {
    url <- .tl_build_url("/data/crowd-gauge-history.csv", base_url = base_url)
    df <- .tl_fetch_csv(url, timeout = timeout)
    if (is.null(df)) {
      return(invisible(NULL))
    }
    if ("value_0_100" %in% names(df)) {
      df$value_0_100 <- suppressWarnings(as.numeric(df$value_0_100))
    }
    if ("legs" %in% names(df)) {
      df$legs <- suppressWarnings(as.integer(df$legs))
    }
    if (nrow(df) > 0L) {
      if (!is.null(market)) {
        df <- df[.tl_match_any(df, "scope", market), , drop = FALSE]
      }
      if (!is.null(from) && "date" %in% names(df)) {
        df <- df[!is.na(df$date) & df$date >= from, , drop = FALSE]
      }
      if (!is.null(to) && "date" %in% names(df)) {
        df <- df[!is.na(df$date) & df$date <= to, , drop = FALSE]
      }
    }
    return(.tl_attach_meta(
      df,
      canonical_url = canonical,
      data_url = url,
      doi = doi
    ))
  }

  if (series == "observations") {
    url <- .tl_build_url(
      "/data/crowd-gauge-observations.csv",
      base_url = base_url
    )
    df <- .tl_fetch_csv(url, timeout = timeout)
    if (is.null(df)) {
      return(invisible(NULL))
    }
    num_cols <- c(
      "nonrep_long", "nonrep_short", "long_share_pct",
      "percentile_156w", "flow_percentile_156w"
    )
    for (col in intersect(num_cols, names(df))) {
      df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
    }
    if (nrow(df) > 0L) {
      if (!is.null(market)) {
        df <- df[.tl_match_any(df, c("market", "leg"), market), , drop = FALSE]
      }
      date_col <- if ("released_date" %in% names(df)) "released_date" else "as_of_date"
      if (!is.null(from) && date_col %in% names(df)) {
        df <- df[!is.na(df[[date_col]]) & df[[date_col]] >= from, , drop = FALSE]
      }
      if (!is.null(to) && date_col %in% names(df)) {
        df <- df[!is.na(df[[date_col]]) & df[[date_col]] <= to, , drop = FALSE]
      }
    }
    return(.tl_attach_meta(
      df,
      canonical_url = canonical,
      data_url = url,
      doi = doi
    ))
  }

  url <- .tl_build_url("/data/crowd-gauge-latest.json", base_url = base_url)
  payload <- .tl_fetch_json(url, timeout = timeout)
  if (is.null(payload)) {
    return(invisible(NULL))
  }

  markets <- payload[["markets"]]
  if (!is.list(markets)) {
    message("Unexpected COT Crowd Gauge payload structure from ", url, ".")
    return(invisible(NULL))
  }

  first_cftc_leg <- function(m) {
    legs <- m[["legs"]]
    if (!is.list(legs) || length(legs) == 0L) {
      return(list())
    }
    for (lg in legs) {
      if (is.list(lg) && identical(tolower(.tl_chr(lg[["source"]], "")), "cftc")) {
        return(lg)
      }
    }
    if (is.list(legs[[1L]])) legs[[1L]] else list()
  }

  df <- data.frame(
    slug = vapply(markets, function(m) .tl_chr(m[["slug"]]), character(1L)),
    name = vapply(markets, function(m) .tl_chr(m[["name"]]), character(1L)),
    group = vapply(markets, function(m) .tl_chr(m[["group"]]), character(1L)),
    contract = vapply(markets, function(m) .tl_chr(m[["contract"]]), character(1L)),
    composite_class = vapply(markets, function(m) .tl_chr(m[["composite_class"]]), character(1L)),
    date = vapply(markets, function(m) .tl_chr(m[["gauge"]][["date"]]), character(1L)),
    value_0_100 = vapply(markets, function(m) .tl_num(m[["gauge"]][["value"]]), numeric(1L)),
    band = vapply(markets, function(m) .tl_chr(m[["gauge"]][["band"]]), character(1L)),
    week_ago = vapply(markets, function(m) .tl_num(m[["gauge"]][["week_ago"]]), numeric(1L)),
    year_ago = vapply(markets, function(m) .tl_num(m[["gauge"]][["year_ago"]]), numeric(1L)),
    high_3y = vapply(markets, function(m) .tl_num(m[["gauge"]][["high_3y"]]), numeric(1L)),
    low_3y = vapply(markets, function(m) .tl_num(m[["gauge"]][["low_3y"]]), numeric(1L)),
    first_date = vapply(markets, function(m) .tl_chr(m[["gauge"]][["first_date"]]), character(1L)),
    readings = vapply(markets, function(m) .tl_int(m[["gauge"]][["readings"]]), integer(1L)),
    cftc_leg = vapply(markets, function(m) .tl_chr(first_cftc_leg(m)[["leg"]]), character(1L)),
    cftc_as_of = vapply(markets, function(m) .tl_chr(first_cftc_leg(m)[["as_of"]]), character(1L)),
    cftc_released = vapply(
      markets,
      function(m) .tl_chr(first_cftc_leg(m)[["released"]]),
      character(1L)
    ),
    nonrep_long = vapply(markets, function(m) .tl_num(first_cftc_leg(m)[["long"]]), numeric(1L)),
    nonrep_short = vapply(markets, function(m) .tl_num(first_cftc_leg(m)[["short"]]), numeric(1L)),
    long_share_pct = vapply(
      markets,
      function(m) .tl_num(first_cftc_leg(m)[["long_share_pct"]]),
      numeric(1L)
    ),
    percentile_156w = vapply(
      markets,
      function(m) .tl_num(first_cftc_leg(m)[["percentile"]]),
      numeric(1L)
    ),
    flow_percentile_156w = vapply(
      markets,
      function(m) .tl_num(first_cftc_leg(m)[["flow_percentile"]]),
      numeric(1L)
    ),
    backtested = vapply(markets, function(m) .tl_lgl(m[["backtested"]]), logical(1L)),
    stringsAsFactors = FALSE
  )

  if (nrow(df) > 0L) {
    if (!is.null(market)) {
      df <- df[.tl_match_any(df, c("slug", "name", "group", "contract"), market), , drop = FALSE]
    }
    if (!is.null(from)) {
      df <- df[!is.na(df$date) & df$date >= from, , drop = FALSE]
    }
    if (!is.null(to)) {
      df <- df[!is.na(df$date) & df$date <= to, , drop = FALSE]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi,
    last_checked = .tl_chr(payload[["as_of"]], default = NA_character_),
    license = .tl_chr(payload[["licence"]], default = .TL_CC_BY_LICENSE)
  )
}

#' Retrieve Proprietary Trading Firm Fee and Rule Ledgers
#'
#' Downloads verified proprietary trading firm evaluation plans, activation
#' fees, true cost to funded, drawdown structures, and profit splits from
#' TradingLookup (<https://tradinglookup.com/prop-firms/>).
#'
#' @param market Character scalar selecting the prop firm segment:
#'   \code{"all"} (default, downloads \code{/data/live/prop-costs-full.csv}),
#'   \code{"futures"}, \code{"forex"}, \code{"crypto"} (each downloads
#'   \code{/data/agent/prop-plans/<market>.json} with firm metadata joined), or
#'   \code{"stocks"} (downloads \code{/data/prop-stocks.csv}).
#' @param firm Optional character string to filter rows by firm slug or name
#'   (case-insensitive substring match).
#' @param account_size Optional positive numeric account size in USD (for
#'   example \code{50000} or \code{100000}).
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} of proprietary trading firm plans and
#'   verified rule attributes, or \code{NULL} invisibly if the remote resource
#'   is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup State of Prop Firms
#' dataset (CC BY 4.0). Zenodo DOI: \doi{10.5281/zenodo.24827851}.
#' <https://tradinglookup.com/prop-firms/>
#'
#' @examples
#' \donttest{
#' plans <- tl_prop_firms(market = "futures", account_size = 50000)
#' if (!is.null(plans)) {
#'   head(plans[, c("firm_name", "plan", "price_usd", "cost_to_funded_usd")])
#' }
#' }
#'
#' @export
tl_prop_firms <- function(market = c("all", "futures", "forex", "crypto", "stocks"),
                          firm = NULL,
                          account_size = NULL,
                          base_url = NULL,
                          timeout = 20) {
  market <- match.arg(market)
  firm <- .tl_validate_string_arg(firm, "firm")
  if (!is.null(account_size)) {
    if (!is.numeric(account_size) || length(account_size) != 1L ||
        is.na(account_size) || !is.finite(account_size) || account_size <= 0) {
      stop("`account_size` must be NULL or a single positive number.", call. = FALSE)
    }
    account_size <- as.numeric(account_size)
  }

  doi <- "10.5281/zenodo.24827851"

  if (market == "all" || market == "stocks") {
    path <- if (market == "all") "/data/live/prop-costs-full.csv" else "/data/prop-stocks.csv"
    canonical <- if (market == "all") {
      "https://tradinglookup.com/prop-firms/"
    } else {
      "https://tradinglookup.com/prop-firms/stocks/"
    }
    url <- .tl_build_url(path, base_url = base_url)
    df <- .tl_fetch_csv(url, timeout = timeout)
    if (is.null(df)) {
      return(invisible(NULL))
    }
    num_cols <- c(
      "account_size_usd", "eval_price_usd", "activation_fee_usd",
      "true_cost_usd", "price_usd", "cost_to_funded_usd"
    )
    for (col in intersect(num_cols, names(df))) {
      df[[col]] <- suppressWarnings(as.numeric(df[[col]]))
    }
    if (nrow(df) > 0L) {
      if (!is.null(firm)) {
        df <- df[
          .tl_match_any(df, c("firm_slug", "firm_name", "firm", "firm_plan"), firm),
          ,
          drop = FALSE
        ]
      }
      if (!is.null(account_size) && "account_size_usd" %in% names(df)) {
        df <- df[
          !is.na(df$account_size_usd) & df$account_size_usd == account_size,
          ,
          drop = FALSE
        ]
      }
    }
    return(.tl_attach_meta(
      df,
      canonical_url = canonical,
      data_url = url,
      doi = doi
    ))
  }

  url <- .tl_build_url(
    paste0("/data/agent/prop-plans/", market, ".json"),
    base_url = base_url
  )
  payload <- .tl_fetch_json(url, timeout = timeout)
  if (is.null(payload)) {
    return(invisible(NULL))
  }

  plans <- payload[["plans"]]
  firms <- payload[["firms"]]
  if (!is.list(plans)) {
    message("Unexpected prop firm payload structure from ", url, ".")
    return(invisible(NULL))
  }
  if (!is.list(firms)) {
    firms <- list()
  }

  canonical <- if (market == "futures") {
    "https://tradinglookup.com/prop-firms/"
  } else {
    paste0("https://tradinglookup.com/prop-firms/", market, "/")
  }

  firm_meta <- function(slug) {
    if (is.na(slug) || !nzchar(slug) || is.null(firms[[slug]])) {
      return(list())
    }
    firms[[slug]]
  }

  df <- data.frame(
    firm_slug = vapply(plans, function(p) .tl_chr(p[["firm"]]), character(1L)),
    firm_name = vapply(plans, function(p) {
      slug <- .tl_chr(p[["firm"]], default = "")
      .tl_chr(firm_meta(slug)[["name"]], default = slug)
    }, character(1L)),
    market = rep(market, length(plans)),
    plan = vapply(plans, function(p) .tl_chr(p[["plan"]]), character(1L)),
    account_size_usd = vapply(plans, function(p) .tl_num(p[["account_size_usd"]]), numeric(1L)),
    price_usd = vapply(plans, function(p) .tl_num(p[["price_usd"]]), numeric(1L)),
    activation_fee_usd = vapply(plans, function(p) .tl_num(p[["activation_fee_usd"]]), numeric(1L)),
    cost_to_funded_usd = vapply(plans, function(p) .tl_num(p[["cost_to_funded_usd"]]), numeric(1L)),
    billing = vapply(plans, function(p) .tl_chr(p[["billing"]]), character(1L)),
    drawdown = vapply(plans, function(p) {
      val <- .tl_chr(p[["drawdown"]])
      if (is.na(val)) .tl_chr(firm_meta(.tl_chr(p[["firm"]], ""))[["drawdown"]]) else val
    }, character(1L)),
    profit_split = vapply(plans, function(p) {
      val <- .tl_chr(p[["profit_split"]])
      if (is.na(val)) .tl_chr(firm_meta(.tl_chr(p[["firm"]], ""))[["profit_split"]]) else val
    }, character(1L)),
    steps = vapply(plans, function(p) .tl_chr(p[["steps"]]), character(1L)),
    consistency_rule = vapply(plans, function(p) {
      .tl_chr(firm_meta(.tl_chr(p[["firm"]], ""))[["consistency_rule"]])
    }, character(1L)),
    time_limit = vapply(plans, function(p) {
      .tl_chr(firm_meta(.tl_chr(p[["firm"]], ""))[["time_limit"]])
    }, character(1L)),
    has_onchain_payout_proof = vapply(plans, function(p) {
      .tl_lgl(firm_meta(.tl_chr(p[["firm"]], ""))[["has_onchain_payout_proof"]], default = FALSE)
    }, logical(1L)),
    checked_at = vapply(plans, function(p) {
      .tl_chr(firm_meta(.tl_chr(p[["firm"]], ""))[["checked"]])
    }, character(1L)),
    canonical_url = vapply(plans, function(p) {
      .tl_chr(firm_meta(.tl_chr(p[["firm"]], ""))[["facts_page"]], default = canonical)
    }, character(1L)),
    stringsAsFactors = FALSE
  )

  if (nrow(df) > 0L) {
    if (!is.null(firm)) {
      df <- df[.tl_match_any(df, c("firm_slug", "firm_name"), firm), , drop = FALSE]
    }
    if (!is.null(account_size)) {
      df <- df[
        !is.na(df$account_size_usd) & df$account_size_usd == account_size,
        ,
        drop = FALSE
      ]
    }
  }

  .tl_attach_meta(
    df,
    canonical_url = canonical,
    data_url = url,
    doi = doi,
    last_checked = .tl_chr(payload[["updated"]], default = NA_character_),
    license = .tl_chr(payload[["licence"]], default = .TL_CC_BY_LICENSE)
  )
}

#' List Available TradingLookup Open Financial Datasets
#'
#' Downloads the master CC BY 4.0 open data catalog from TradingLookup
#' (<https://tradinglookup.com/data/catalog.json>) with canonical deep URLs,
#' Zenodo DOIs, modification dates, and primary file download URLs.
#'
#' @param keyword Optional character string to filter datasets by identifier,
#'   title, description, or keywords (case-insensitive substring match).
#' @param base_url Optional base URL override. Defaults to
#'   \code{getOption("tradinglookup.base_url", "https://tradinglookup.com")}.
#' @param timeout Positive numeric request timeout in seconds. Defaults to
#'   \code{20}.
#'
#' @return A base R \code{data.frame} listing published datasets and their
#'   canonical TradingLookup URLs and Zenodo DOIs, or \code{NULL} invisibly if
#'   the remote resource is unavailable.
#'
#' @references
#' Burnett, A., and Stones, S. (2026). TradingLookup Open Data Catalog
#' (CC BY 4.0). <https://tradinglookup.com/data/> and
#' <https://tradinglookup.com/academic-citations/>.
#'
#' @examples
#' \donttest{
#' catalog <- tl_list_datasets()
#' if (!is.null(catalog)) {
#'   head(catalog[, c("id", "canonical_url", "doi", "modified")])
#' }
#' }
#'
#' @export
tl_list_datasets <- function(keyword = NULL,
                             base_url = NULL,
                             timeout = 20) {
  keyword <- .tl_validate_string_arg(keyword, "keyword")

  canonical <- "https://tradinglookup.com/data/"
  url <- .tl_build_url("/data/catalog.json", base_url = base_url)
  payload <- .tl_fetch_json(url, timeout = timeout)
  if (is.null(payload)) {
    return(invisible(NULL))
  }

  datasets <- payload[["datasets"]]
  if (!is.list(datasets)) {
    message("Unexpected dataset catalog payload structure from ", url, ".")
    return(invisible(NULL))
  }

  first_file <- function(ds) {
    files <- ds[["files"]]
    if (is.list(files) && length(files) > 0L && is.list(files[[1L]])) {
      return(files[[1L]])
    }
    list()
  }

  kw_string <- function(ds) {
    kws <- ds[["keywords"]]
    if (!is.list(kws) || length(kws) == 0L) {
      return(NA_character_)
    }
    vals <- vapply(kws, function(k) .tl_chr(k, default = ""), character(1L))
    vals <- vals[nzchar(vals)]
    if (length(vals) == 0L) NA_character_ else paste(vals, collapse = ", ")
  }

  df <- data.frame(
    id = vapply(datasets, function(d) .tl_chr(d[["id"]]), character(1L)),
    name = vapply(datasets, function(d) .tl_chr(d[["name"]]), character(1L)),
    description = vapply(datasets, function(d) .tl_chr(d[["description"]]), character(1L)),
    canonical_url = vapply(
      datasets,
      function(d) .tl_chr(d[["page"]], default = canonical),
      character(1L)
    ),
    doi = vapply(datasets, function(d) .tl_chr(d[["doi"]]), character(1L)),
    doi_url = vapply(datasets, function(d) .tl_chr(d[["doi_url"]]), character(1L)),
    version = vapply(datasets, function(d) .tl_chr(d[["version"]]), character(1L)),
    modified = vapply(datasets, function(d) .tl_chr(d[["modified"]]), character(1L)),
    file_count = vapply(datasets, function(d) {
      files <- d[["files"]]
      if (is.list(files)) as.integer(length(files)) else 0L
    }, integer(1L)),
    primary_file_url = vapply(datasets, function(d) .tl_chr(first_file(d)[["url"]]), character(1L)),
    primary_format = vapply(
      datasets,
      function(d) .tl_chr(first_file(d)[["format"]]),
      character(1L)
    ),
    keywords = vapply(datasets, kw_string, character(1L)),
    license = vapply(
      datasets,
      function(d) .tl_chr(d[["licence"]], default = .TL_CC_BY_LICENSE),
      character(1L)
    ),
    stringsAsFactors = FALSE
  )

  if (nrow(df) > 0L && !is.null(keyword)) {
    df <- df[
      .tl_match_any(df, c("id", "name", "description", "keywords"), keyword),
      ,
      drop = FALSE
    ]
  }

  .tl_attach_meta(
    df,
    canonical_url = .tl_chr(payload[["url"]], default = canonical),
    data_url = url,
    last_checked = .tl_chr(payload[["modified"]], default = NA_character_),
    license = .tl_chr(payload[["licence"]], default = .TL_CC_BY_LICENSE)
  )
}
