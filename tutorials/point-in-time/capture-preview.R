# Source this file in R, then run snapshot <- capture_nba_preview().
# The only network request in the example is for the public five-event preview.
capture_nba_preview <- function() {
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    stop("Install jsonlite before running the preview.")
  }
  body <- tempfile(fileext = ".json")
  on.exit(unlink(body))
  status <- utils::download.file("https://parlay-api.com/v1/try/basketball_nba/odds",
                                 body, mode = "wb", quiet = TRUE)
  received_utc <- format(Sys.time(), "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC")
  if (!identical(status, 0L)) stop("The download failed. The event count is unknown.")
  board <- jsonlite::fromJSON(body, simplifyVector = FALSE)
  preview_record(board, received_utc)
}

preview_record <- function(board, received_utc) {
  n <- board[["events_returned"]]
  events <- board[["events"]]
  if (!identical(board[["sport_key"]], "basketball_nba") ||
      !is.list(events) || !is.null(names(events)) ||
      !is.numeric(n) || length(n) != 1L || !is.finite(n) ||
      n != length(events) || n > 5) {
    stop("Expected the NBA preview with an event count matching its array.")
  }
  list(received_utc = received_utc, events_returned = n, board = board)
}

first_moneyline_quote <- function(snapshot) {
  scalar_text <- function(x) {
    if (is.character(x) && length(x) == 1L && !is.na(x) && nzchar(trimws(x))) x else NA_character_
  }
  for (event in snapshot$board$events) {
    if (!is.list(event) || !identical(event[["sport_key"]], "basketball_nba")) next
    id <- scalar_text(event[["id"]])
    teams <- c(scalar_text(event[["home_team"]]), scalar_text(event[["away_team"]]))
    if (is.na(id) || anyNA(teams) || teams[1] == teams[2]) next
    for (book in event[["bookmakers"]]) {
      if (!is.list(book) || is.na(scalar_text(book[["key"]]))) next
      for (market in book[["markets"]]) {
        if (!is.list(market) || !identical(market[["key"]], "h2h")) next
        for (outcome in market[["outcomes"]]) {
          if (!is.list(outcome)) next
          team <- scalar_text(outcome[["name"]])
          price <- outcome[["price"]]
          if (!team %in% teams || !is.numeric(price) || length(price) != 1L ||
              !is.finite(price) || abs(price) < 100) next
          return(data.frame(event_id = id, bookmaker = book[["key"]], market = "h2h",
                            outcome = team, american_price = price,
                            market_updated_raw = scalar_text(market[["last_update"]]),
                            book_updated_raw = scalar_text(book[["last_update"]]),
                            response_received_utc = snapshot$received_utc))
        }
      }
    }
  }
  NULL
}
