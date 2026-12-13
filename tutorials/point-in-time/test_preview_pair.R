# Two fictional receipts. The books or teams may appear in any order.
local({
  source("capture-preview.R", local = TRUE)
  source("compare-previews.R", local = TRUE)
  shot <- function(price = -120, book_id = "north", id = "game", reverse = FALSE,
                   receipt = "2026-12-01T01:02:03.002Z", extra = NULL,
                   market_key = "h2h", market_time = "2026-12-01T01:01:59Z") {
    sides <- list(list(name = "Owls", price = price), list(name = "Vale", price = 110))
    if (reverse) sides <- rev(sides)
    market <- list(key = market_key, last_update = market_time, outcomes = c(sides, extra))
    book <- list(key = book_id, markets = list(market))
    event <- list(id = id, sport_key = "basketball_nba", home_team = "Owls",
                  away_team = "Vale", bookmakers = list(book))
    preview_record(list(sport_key = "basketball_nba", events_returned = 1,
                        events = list(event)), receipt)
  }
  a <- shot(receipt = "2026-12-01T01:02:03.001Z")
  b <- shot(-130, reverse = TRUE)
  result <- compare_previews(a, b)
  owls <- result[result$team == "Owls", ]
  stopifnot(nrow(result) == 2L, owls$price_first == -120, owls$price_second == -130,
            owls$prices_differ, !result$prices_differ[result$team == "Vale"],
            owls$received_second == b$received_utc, owls$received_first == a$received_utc)
  for (second in list(shot("off"), shot(0), shot(Inf), shot(100.5),
                      shot(extra = list(list(name = "Owls", price = 140))))) {
    stopifnot(identical(compare_previews(a, second)$team, "Vale"))
  }
  empty <- preview_record(list(sport_key = "basketball_nba", events_returned = 0L,
                               events = list()), b$received_utc)
  other <- shot()
  other$board$events[[1]]$home_team <- "Rovers"
  period <- shot()
  period$board$events[[1]]$bookmakers[[1]]$markets[[1]]$period <- "first_half"
  for (second in list(empty, other, period, shot(book_id = "south"), shot(id = "game2"),
                      shot(market_key = "spreads"))) {
    stopifnot(is.null(compare_previews(a, second)))
  }
  missing <- compare_previews(a, shot(market_time = NULL))
  stopifnot(nrow(missing) == 2L, all(is.na(missing$market_time_raw_second)))
  wrong <- b
  wrong$board$sport_key <- "baseball_mlb"
  mismatch <- b
  mismatch$board$events_returned <- 2L
  for (second in list(a, wrong, mismatch, shot(receipt = "2026-12-01T01:02:03.000Z"),
                      shot(receipt = "bad"), shot(receipt = "2026-02-30T01:02:03.222Z"))) {
    stopifnot(inherits(try(compare_previews(a, second), silent = TRUE), "try-error"))
  }
  cat("Two-receipt comparison checks passed.\n")
})
