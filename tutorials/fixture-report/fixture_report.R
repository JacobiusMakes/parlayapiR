# Input tables use character columns as read from the three tutorial CSVs.
read_card <- function(path) {
  read.csv(path, colClasses = "character", na.strings = "", check.names = FALSE)
}

utc_time <- function(x) {
  pattern <- "%Y-%m-%dT%H:%M:%SZ"
  value <- as.POSIXct(strptime(x, pattern, tz = "UTC"))
  if (anyNA(value) || any(format(value, pattern, tz = "UTC") != x)) {
    stop("Use a UTC timestamp such as 2026-10-03T18:55:00Z.")
  }
  value
}

require_fields <- function(table, fields, label) {
  if (!is.data.frame(table) || anyDuplicated(names(table))) {
    stop(label, " must be a table with unique column names.")
  }
  for (field in fields) {
    if (!field %in% names(table) || anyNA(table[[field]]) ||
        any(!nzchar(trimws(table[[field]])))) {
      stop(label, " needs a value for ", field, ".")
    }
  }
}

fixture_report <- function(fixtures, observations, scope) {
  identity <- c("competition", "home", "away", "start_utc")
  market_key <- c("book", "market", "period")
  require_fields(scope, c(identity, market_key, "cutoff_utc"), "Scope card")
  if (nrow(scope) != 1L) stop("Supply one scope card.")
  if (scope$market != "two_way_moneyline" || scope$period != "full_game_with_ot") {
    stop("This report covers a two-way full-game moneyline including overtime.")
  }
  cutoff <- utc_time(scope$cutoff_utc)
  if (cutoff >= utc_time(scope$start_utc)) stop("Choose a pregame cutoff.")

  require_fields(fixtures, c("fixture_id", identity), "Fixture catalogue")
  if (anyDuplicated(fixtures$fixture_id)) stop("Fixture IDs must be unique.")
  matches <- rep(TRUE, nrow(fixtures))
  for (field in identity) matches <- matches & fixtures[[field]] == scope[[field]]
  if (sum(matches) != 1L) stop("The scope must identify exactly one fixture.")
  fixture_id <- fixtures$fixture_id[matches]

  require_fields(observations, c("fixture_id", market_key, "stream", "updated",
                                 "received", "state"), "Observation log")
  if (!"price" %in% names(observations)) stop("Observation log needs a price column.")
  keep <- observations$fixture_id == fixture_id
  for (field in market_key) keep <- keep & observations[[field]] == scope[[field]]
  log <- observations[keep, , drop = FALSE]
  if (!all(log$stream %in% c("home", "away"))) stop("Unexpected selection in two-way market.")
  log$updated <- utc_time(log$updated)
  log$received <- utc_time(log$received)
  prices <- suppressWarnings(as.numeric(log$price))
  if (any(is.na(prices) & !is.na(log$price))) stop("Use decimal prices or an empty cell.")
  log$price <- prices

  sides <- rbind(quote_at(log, "home", cutoff), quote_at(log, "away", cutoff))
  pair <- if (all(sides$state == "quoted")) "complete" else "incomplete"
  data.frame(scope[rep(1L, 2L), , drop = FALSE], fixture_id = fixture_id,
             side = sides$stream, team = c(scope$home, scope$away),
             state = sides$state, updated_utc = format(sides$updated, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
             decimal_price = sides$price, pair = pair, row.names = NULL)
}
