# Run from this directory after installing jsonlite.
source("capture-preview.R")
received <- "2026-05-15T18:00:06.123Z"
teams <- list(list(name = "Harbor", price = -110), list(name = "Vale", price = 105))
market <- list(key = "h2h", last_update = "2026-05-15T18:00:00Z", outcomes = teams)
book <- list(key = "fictional", last_update = "2026-05-15T18:00:04Z", markets = list(market))
event <- list(id = "fixture", sport_key = "basketball_nba", home_team = "Harbor",
              away_team = "Vale", bookmakers = list(book))
board <- list(sport_key = "basketball_nba", events_returned = 1L, events = list(event))
first <- function(b) first_moneyline_quote(preview_record(b, received))
sample <- first(board)
stopifnot(sample$outcome == "Harbor", sample$american_price == -110,
          sample$market_updated_raw == market$last_update,
          sample$book_updated_raw == book$last_update, sample$response_received_utc == received)
bad <- board
bad$events[[1]]$bookmakers[[1]]$markets[[1]]$last_update <- NULL
stopifnot(is.na(first(bad)$market_updated_raw), first(bad)$book_updated_raw == book$last_update)
bad <- board
bad$events[[1]]$bookmakers[[1]]$markets[[1]]$outcomes[[1]]$price <- "off"
stopifnot(first(bad)$outcome == "Vale")
bad$events[[1]]$bookmakers[[1]]$markets[[1]]$outcomes[[2]]$name <- "Unknown"
stopifnot(is.null(first(bad)))
bad <- board
bad$events[[1]]$sport_key <- "baseball_mlb"
stopifnot(is.null(first(bad)))
empty <- jsonlite::fromJSON('{"sport_key":"basketball_nba","events_returned":0,"events":[]}', simplifyVector = FALSE)
stopifnot(preview_record(empty, received)$events_returned == 0, is.null(first(empty)))
mismatch <- empty
mismatch$events_returned <- 1L
stopifnot(inherits(try(first(mismatch), silent = TRUE), "try-error"))
wrong <- empty
wrong$sport_key <- "baseball_mlb"
stopifnot(inherits(try(first(wrong), silent = TRUE), "try-error"))
malformed <- jsonlite::fromJSON('{"sport_key":"basketball_nba","events_returned":0,"events":{}}', simplifyVector = FALSE)
stopifnot(inherits(try(first(malformed), silent = TRUE), "try-error"))
