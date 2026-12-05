# Run from the directory containing this script and replay.R.
# Output is one CSV row per moneyline selection first received by the cutoff.
parse_utc <- function(x) {
  pattern <- "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]{1,3})?Z$"
  if (anyNA(x) || !all(grepl(pattern, x))) stop("Use UTC timestamps ending in Z, with up to three fractional digits.")
  whole <- substr(x, 1, 19)
  fmt <- "%Y-%m-%dT%H:%M:%S"
  parsed <- as.POSIXct(whole, format = fmt, tz = "UTC")
  if (anyNA(parsed) || !all(format(parsed, fmt, tz = "UTC") == whole)) stop("Invalid UTC date or time.")
  fraction <- rep(0, length(x))
  has_fraction <- nchar(x) > 20L
  fraction[has_fraction] <- as.numeric(sub("Z$", "", substring(x[has_fraction], 20)))
  parsed + fraction
}

utc_text <- function(x) {
  ms <- round(as.numeric(x) * 1000)
  seconds <- as.POSIXct(ms %/% 1000, origin = "1970-01-01", tz = "UTC")
  paste0(format(seconds, "%Y-%m-%dT%H:%M:%S", tz = "UTC"), sprintf(".%03dZ", as.integer(ms %% 1000)))
}

# Adapt the one-row result of capture-preview.R's first_moneyline_quote().
preview_log_row <- function(quote) {
  fields <- c("event_id", "bookmaker", "market", "outcome", "american_price",
              "market_updated_raw", "response_received_utc")
  if (!is.data.frame(quote) || nrow(quote) != 1L || !all(fields %in% names(quote)))
    stop("Choose one identifiable priced team from the public NBA preview.")
  for (field in setdiff(fields, "american_price")) {
    x <- quote[[field]]
    if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x)))
      stop("The preview quote is missing ", field, ". Keep the original observation.")
  }
  price <- quote$american_price
  if (!identical(quote$market, "h2h") || !is.numeric(price) ||
      length(price) != 1L || !is.finite(price) || abs(price) < 100)
    stop("Expected a moneyline selection with a valid American price.")
  updated <- parse_utc(quote$market_updated_raw)
  received <- parse_utc(quote$response_received_utc)
  if (received < updated) stop("The receipt precedes its market update. Check both clocks.")
  decimal <- if (price > 0) 1 + price / 100 else 1 + 100 / abs(price)
  if (!is.finite(decimal) || decimal <= 1) stop("The decimal price cannot be represented.")
  # This endpoint supplies no period or settlement field. Keep its rows separate.
  data.frame(event_id = quote$event_id, book = quote$bookmaker, market = quote$market,
             period = "nba_preview_unspecified", selection = quote$outcome,
             updated_utc = quote$market_updated_raw, received_utc = quote$response_received_utc,
             state = "quoted", decimal_price = decimal, stringsAsFactors = FALSE)
}

read_log <- function(file) {
  if (!file.exists(file) || dir.exists(file)) stop("Choose a local CSV file.")
  columns <- c("event_id", "book", "market", "period", "selection",
               "updated_utc", "received_utc", "state", "decimal_price")
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  if (!length(lines)) stop("The CSV needs a header.")
  lines[1L] <- sub("^\ufeff", "", lines[1L])
  # read.csv can silently discard the final row when a quoted field is cut off.
  quotes <- nchar(lines) - nchar(gsub('"', "", lines, fixed = TRUE))
  ends <- which(cumsum(as.double(quotes)) %% 2 == 0)
  if (!length(ends) || tail(ends, 1L) != length(lines)) stop("An input CSV quote is unclosed.")
  starts <- c(1L, head(ends, -1L) + 1L)
  records <- lines[ends]
  for (i in which(ends != starts))
    records[i] <- paste(lines[starts[i]:ends[i]], collapse = "\n")
  records <- records[nzchar(records)]
  field <- '(?:"(?:[^"]|"")*"|[^",\\r\\n]*)'
  pattern <- paste0("^", field, "(?:,", field, "){", length(columns) - 1L, "}$")
  if (!length(records) || any(!grepl(pattern, records, perl = TRUE)))
    stop("Each CSV record needs nine fields with valid CSV quoting.")
  rows <- read.csv(text = lines, colClasses = "character", na.strings = character(),
                   check.names = FALSE, fill = FALSE, row.names = NULL)
  if (nrow(rows) != length(records) - 1L) stop("The CSV reader did not recover every record.")
  if (anyDuplicated(names(rows)) || !setequal(names(rows), columns))
    stop("Use the nine named columns from example-log.csv.")
  for (field in columns[1:5]) {
    if (any(!nzchar(trimws(rows[[field]])))) stop("Every selection needs its complete identity.")
  }
  if (any(rows$market != "h2h")) stop("Use h2h moneyline observations.")
  rows$updated <- parse_utc(rows$updated_utc)
  rows$received <- parse_utc(rows$received_utc)
  if (any(rows$received < rows$updated)) stop("A receipt precedes its source update. Check both clocks.")
  quoted <- rows$state == "quoted"
  if (any(!rows$state %in% c("quoted", "withdrawn"))) stop("Use quoted or withdrawn.")
  if (any(nzchar(rows$decimal_price[!quoted]))) stop("Leave the price empty on a withdrawal.")
  rows$price <- suppressWarnings(as.numeric(rows$decimal_price))
  if (any(!is.finite(rows$price[quoted]) | rows$price[quoted] <= 1))
    stop("Quoted rows need a finite decimal price greater than one.")
  rows
}

replay_file <- function(path, cutoff_text) {
  cutoff <- parse_utc(cutoff_text)
  stopifnot(length(cutoff) == 1L)
  replay_rows(read_log(path), cutoff)
}

replay_rows <- function(rows, cutoff) {
  rows <- rows[rows$received <= cutoff, , drop = FALSE]
  fields <- c("event_id", "book", "market", "period", "selection")
  empty <- rows[FALSE, fields, drop = FALSE]
  empty$cutoff_utc <- empty$state <- empty$updated_utc <- character()
  empty$decimal_price <- numeric()
  if (!nrow(rows)) return(empty)

  # Sort separate identity columns so punctuation in a name cannot merge groups.
  rows <- rows[do.call(order, c(rows[fields], list(method = "radix"))), , drop = FALSE]
  changed <- rep(FALSE, nrow(rows) - 1L)
  for (field in fields) {
    values <- rows[[field]]
    changed <- changed | values[-1L] != values[-length(values)]
  }
  groups <- split(seq_len(nrow(rows)), cumsum(c(TRUE, changed)))
  results <- lapply(groups, function(indices) {
    group <- rows[indices, , drop = FALSE]
    group$stream <- rep("selected", nrow(group))
    result <- quote_at(group, "selected", cutoff)
    out <- group[1L, fields, drop = FALSE]
    out$cutoff_utc <- utc_text(cutoff)
    out$state <- result$state
    out$updated_utc <- utc_text(result$updated)
    out$decimal_price <- result$price
    out
  })
  do.call(rbind, results)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 2L) stop("Usage: Rscript replay-log.R FILE.csv CUTOFF_UTC", call. = FALSE)
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(dirname(normalizePath(script)), "replay.R"))
  output <- replay_file(args[1L], args[2L])
  write.csv(output, stdout(), row.names = FALSE, na = "")
}
