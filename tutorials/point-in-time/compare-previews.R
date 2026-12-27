# Source capture-preview.R first. No network calls or API keys here.
# Compare two captured NBA h2h samples. Only the fields visible in the
# public preview can be matched. This does not reconstruct a tick history.
compare_previews <- function(earlier, later, keep_unmatched = FALSE) {
  if (!is.logical(keep_unmatched) || length(keep_unmatched) != 1L || is.na(keep_unmatched)) {
    stop("Use TRUE or FALSE for keep_unmatched.")
  }
  receipt <- function(x) {
    stamp <- x[["received_utc"]]
    if (!is.character(stamp) || length(stamp) != 1L || is.na(stamp) ||
        !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[.][0-9]{3}Z$", stamp)) {
      stop("Use the UTC receipt times from capture_nba_preview().")
    }
    whole <- substr(stamp, 1L, 19L)
    clock <- as.POSIXct(whole, format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")
    if (is.na(clock) || format(clock, "%Y-%m-%dT%H:%M:%S", tz = "UTC") != whole) {
      stop("Invalid UTC receipt time.")
    }
    as.numeric(clock) * 1000 + as.numeric(substr(stamp, 21L, 23L))
  }
  if (receipt(later) <= receipt(earlier)) stop("The second receipt must be later.")

  key <- c("event_id", "home", "away", "book", "team")
  text <- function(s) {
    is.character(s) && length(s) == 1L && !is.na(s) &&
      nzchar(trimws(s)) && !grepl("[[:cntrl:]]", s)
  }
  rows <- function(x) {
    board <- preview_record(x[["board"]], x[["received_utc"]])$board
    out <- list()
    for (event in board[["events"]]) {
      if (!is.list(event) || !identical(event[["sport_key"]], "basketball_nba")) next
      id <- event[["id"]]
      home <- event[["home_team"]]
      away <- event[["away_team"]]
      if (!text(id) || !text(home) || !text(away) || home == away) next
      for (book in event[["bookmakers"]]) {
        if (!is.list(book) || !text(book[["key"]])) next
        for (market in book[["markets"]]) {
          if (!is.list(market) || !identical(market[["key"]], "h2h")) next
          # Fail closed if the preview starts distinguishing periods or lines.
          if (!all(names(market) %in% c("key", "last_update", "outcomes"))) next
          clock <- market[["last_update"]]
          for (side in market[["outcomes"]]) {
            if (!is.list(side) || !text(side[["name"]]) ||
                !side[["name"]] %in% c(home, away)) next
            price <- side[["price"]]
            ok <- all(names(side) %in% c("name", "price")) &&
              is.numeric(price) && length(price) == 1L && is.finite(price) &&
              abs(price) >= 100 && price == trunc(price)
            out[[length(out) + 1L]] <- data.frame(
              event_id = id, home = home, away = away, book = book[["key"]],
              team = side[["name"]], price = if (ok) price else NA_real_,
              market_time_raw = if (text(clock)) clock else NA_character_,
              stringsAsFactors = FALSE)
          }
        }
      }
    }
    if (!length(out)) return(NULL)
    quotes <- do.call(rbind, out)
    # Reject all copies of an ambiguous selection, including conflicting prices.
    dup <- duplicated(quotes[key]) | duplicated(quotes[key], fromLast = TRUE)
    quotes[!dup & !is.na(quotes$price), , drop = FALSE]
  }
  a <- rows(earlier)
  b <- rows(later)
  if (!NROW(a) && !NROW(b)) return(NULL)
  if (!keep_unmatched && (!NROW(a) || !NROW(b))) return(NULL)
  # Supply the missing schema so a successful empty board still joins.
  if (is.null(a)) a <- b[0, , drop = FALSE]
  if (is.null(b)) b <- a[0, , drop = FALSE]
  pairs <- merge(a, b, by = key, all = keep_unmatched, suffixes = c("_first", "_second"))
  if (!nrow(pairs)) return(NULL)
  # Keep both raw signs in the report. +100 and -100 pay the same.
  normalize <- function(price) ifelse(price == -100, 100, price)
  pairs$prices_differ <- normalize(pairs$price_first) != normalize(pairs$price_second)
  pairs$received_first <- earlier[["received_utc"]]
  pairs$received_second <- later[["received_utc"]]
  pairs
}
