# Internal HTTP, JSON, CSV, validation, and attribute helpers for tradinglookup.

.TL_DEFAULT_BASE_URL <- "https://tradinglookup.com"
.TL_CC_BY_LICENSE <- "CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)"
.TL_CFD_RISK_WARNING <- paste0(
  "CFDs are complex instruments and come with a high risk of losing money ",
  "rapidly due to leverage."
)

.tl_base_url <- function(base_url = NULL) {
  if (is.null(base_url)) {
    base_url <- getOption("tradinglookup.base_url", .TL_DEFAULT_BASE_URL)
  }
  if (!is.character(base_url) || length(base_url) != 1L || is.na(base_url) ||
      !nzchar(trimws(base_url))) {
    stop("`base_url` must be a single non-empty character string.", call. = FALSE)
  }
  sub("/+$", "", trimws(base_url))
}

.tl_user_agent <- function() {
  ver <- tryCatch(
    as.character(utils::packageVersion("tradinglookup")),
    error = function(e) "0.1.0"
  )
  paste0("tradinglookup-r/", ver, " (https://tradinglookup.com/data/)")
}

.tl_build_url <- function(path, query = NULL, base_url = NULL) {
  root <- .tl_base_url(base_url)
  clean_path <- if (startsWith(path, "/")) path else paste0("/", path)
  full_url <- paste0(root, clean_path)

  if (is.null(query) || length(query) == 0L) {
    return(full_url)
  }

  keep <- vapply(query, function(v) {
    !is.null(v) && length(v) > 0L && !is.na(v[1L]) && nzchar(as.character(v[1L]))
  }, logical(1L))

  query <- query[keep]
  if (length(query) == 0L) {
    return(full_url)
  }

  encoded <- vapply(names(query), function(nm) {
    k <- utils::URLencode(nm, reserved = TRUE)
    v <- utils::URLencode(as.character(query[[nm]][1L]), reserved = TRUE)
    paste0(k, "=", v)
  }, character(1L))

  sep <- if (grepl("\\?", full_url)) "&" else "?"
  paste0(full_url, sep, paste(encoded, collapse = "&"))
}

.tl_validate_timeout <- function(timeout) {
  if (!is.numeric(timeout) || length(timeout) != 1L || is.na(timeout) ||
      !is.finite(timeout) || timeout <= 0) {
    stop("`timeout` must be a single positive finite number.", call. = FALSE)
  }
  as.numeric(timeout)
}

.tl_validate_date_arg <- function(x, arg_name) {
  if (is.null(x)) {
    return(NULL)
  }
  if (inherits(x, "Date") || inherits(x, "POSIXt")) {
    x <- format(x, "%Y-%m-%d")
  }
  if (!is.character(x) || length(x) != 1L || is.na(x) ||
      !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", trimws(x))) {
    stop(
      sprintf("`%s` must be a Date or YYYY-MM-DD character string.", arg_name),
      call. = FALSE
    )
  }
  trimws(x)
}

.tl_validate_string_arg <- function(x, arg_name) {
  if (is.null(x)) {
    return(NULL)
  }
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x))) {
    stop(
      sprintf("`%s` must be NULL or a single non-empty character string.", arg_name),
      call. = FALSE
    )
  }
  trimws(x)
}

.tl_strip_bom <- function(txt) {
  sub("^\ufeff", "", txt)
}

.tl_read_raw_connection <- function(con) {
  chunks <- list()
  idx <- 0L
  repeat {
    buf <- readBin(con, what = "raw", n = 65536L)
    if (length(buf) == 0L) {
      break
    }
    idx <- idx + 1L
    chunks[[idx]] <- buf
  }
  if (length(chunks) == 0L) {
    return("")
  }
  raw_all <- do.call(c, chunks)
  txt <- rawToChar(raw_all)
  Encoding(txt) <- "UTF-8"
  .tl_strip_bom(txt)
}

.tl_fetch_text <- function(url, accept = "application/json", timeout = 20) {
  timeout <- .tl_validate_timeout(timeout)

  custom_fetch <- getOption("tradinglookup.fetch_fn")
  if (is.function(custom_fetch)) {
    res <- tryCatch(
      custom_fetch(url),
      error = function(e) {
        message(
          "TradingLookup resource unavailable at ", url, ": ",
          conditionMessage(e)
        )
        NULL
      }
    )
    if (is.null(res)) {
      return(NULL)
    }
    if (!is.character(res) || length(res) != 1L || is.na(res)) {
      message("TradingLookup resource at ", url, " returned invalid text content.")
      return(NULL)
    }
    return(.tl_strip_bom(res))
  }

  old_timeout <- getOption("timeout")
  on.exit(options(timeout = old_timeout), add = TRUE)
  options(timeout = timeout)

  tryCatch(
    {
      is_http <- grepl("^https?://", url, ignore.case = TRUE)
      con <- if (is_http) {
        url(
          description = url,
          open = "rb",
          headers = c("User-Agent" = .tl_user_agent(), "Accept" = accept)
        )
      } else {
        url(description = url, open = "rb")
      }
      on.exit(try(close(con), silent = TRUE), add = TRUE)
      .tl_read_raw_connection(con)
    },
    error = function(e) {
      message(
        "TradingLookup resource unavailable at ", url, ": ",
        conditionMessage(e)
      )
      NULL
    },
    warning = function(w) {
      message(
        "TradingLookup resource unavailable at ", url, ": ",
        conditionMessage(w)
      )
      NULL
    }
  )
}

.tl_fetch_json <- function(url, timeout = 20) {
  txt <- .tl_fetch_text(url, accept = "application/json", timeout = timeout)
  if (is.null(txt)) {
    return(NULL)
  }
  if (!nzchar(trimws(txt))) {
    message("TradingLookup JSON response was empty at ", url, ".")
    return(NULL)
  }
  tryCatch(
    jsonlite::fromJSON(txt, simplifyVector = FALSE, simplifyDataFrame = FALSE),
    error = function(e) {
      message(
        "Failed to parse TradingLookup JSON from ", url, ": ",
        conditionMessage(e)
      )
      NULL
    }
  )
}

.tl_fetch_csv <- function(url, timeout = 20) {
  txt <- .tl_fetch_text(
    url,
    accept = "text/csv, text/plain;q=0.9",
    timeout = timeout
  )
  if (is.null(txt)) {
    return(NULL)
  }
  if (!nzchar(trimws(txt))) {
    message("TradingLookup CSV response was empty at ", url, ".")
    return(NULL)
  }
  tryCatch(
    utils::read.csv(
      text = txt,
      stringsAsFactors = FALSE,
      check.names = FALSE,
      na.strings = c("", "NA")
    ),
    error = function(e) {
      message(
        "Failed to parse TradingLookup CSV from ", url, ": ",
        conditionMessage(e)
      )
      NULL
    }
  )
}

.tl_chr <- function(x, default = NA_character_) {
  if (is.null(x) || length(x) == 0L || is.na(x[[1L]])) {
    return(default)
  }
  val <- as.character(x[[1L]])
  if (!nzchar(val)) default else val
}

.tl_num <- function(x, default = NA_real_) {
  if (is.null(x) || length(x) == 0L || is.na(x[[1L]])) {
    return(default)
  }
  suppressWarnings(as.numeric(x[[1L]]))
}

.tl_int <- function(x, default = NA_integer_) {
  if (is.null(x) || length(x) == 0L || is.na(x[[1L]])) {
    return(default)
  }
  suppressWarnings(as.integer(x[[1L]]))
}

.tl_lgl <- function(x, default = NA) {
  if (is.null(x) || length(x) == 0L || is.na(x[[1L]])) {
    return(default)
  }
  as.logical(x[[1L]])
}

.tl_attach_meta <- function(df,
                            canonical_url,
                            data_url,
                            doi = NULL,
                            last_checked = NULL,
                            license = .TL_CC_BY_LICENSE,
                            risk_warning = NULL) {
  rownames(df) <- NULL
  attr(df, "canonical_url") <- canonical_url
  attr(df, "data_url") <- data_url
  attr(df, "license") <- license
  if (!is.null(doi) && !is.na(doi) && nzchar(doi)) {
    attr(df, "doi") <- doi
  }
  if (!is.null(last_checked) && !is.na(last_checked) && nzchar(last_checked)) {
    attr(df, "last_checked") <- last_checked
  }
  if (!is.null(risk_warning) && !is.na(risk_warning) && nzchar(risk_warning)) {
    attr(df, "risk_warning") <- risk_warning
  }
  df
}

.tl_match_any <- function(df, cols, pattern) {
  cols <- intersect(cols, names(df))
  if (length(cols) == 0L || nrow(df) == 0L) {
    return(rep(FALSE, nrow(df)))
  }
  q <- tolower(pattern)
  hit <- rep(FALSE, nrow(df))
  for (col in cols) {
    vals <- tolower(ifelse(is.na(df[[col]]), "", as.character(df[[col]])))
    hit <- hit | grepl(q, vals, fixed = TRUE)
  }
  hit
}
