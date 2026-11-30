# Run from the tutorial directory. The workflow also exercises the CLI.
source("../point-in-time/replay.R")
source("fixture_report.R")
fixtures <- read_card("fixtures.csv")
log <- read_card("observations.csv")
card <- read_card("scope.csv")
run <- function(scope = card, records = log, events = fixtures) {
  fixture_report(events, records, scope)
}
refuses <- function(expr, reason) {
  msg <- tryCatch({ force(expr); "" }, error = conditionMessage)
  stopifnot(grepl(reason, msg, fixed = TRUE))
}

early <- run()
stopifnot(identical(early$side, c("home", "away")), all(early$fixture_id == "HL-103"),
          identical(early$decimal_price, c(1.91, NA_real_)),
          identical(early$state, c("quoted", "unseen")), all(early$pair == "incomplete"),
          is.na(early$updated_utc[2]), identical(early, run(records = log[nrow(log):1, ])))
other_date <- run(transform(card, start_utc = "2026-10-10T19:00:00Z"))
stopifnot(all(other_date$fixture_id == "HL-110"), identical(other_date$decimal_price, c(NA_real_, 2.25)))
late_card <- transform(card, cutoff_utc = "2026-10-03T18:55:06Z")
late <- run(late_card)
stopifnot(all(late$pair == "complete"), identical(late$decimal_price, c(1.91, 2.02)))
withdrawn <- run(transform(card, cutoff_utc = "2026-10-03T18:55:10Z"))
stopifnot(withdrawn$state[2] == "withdrawn", is.na(withdrawn$decimal_price[2]),
          all(withdrawn$pair == "incomplete"))
conflict <- transform(subset(log, price == "2.02"), price = "2.03")
disputed <- run(late_card, rbind(log, conflict))
stopifnot(disputed$state[2] == "conflict", is.na(disputed$decimal_price[2]),
          all(disputed$pair == "incomplete"))
for (field in c("fixture_id", "book", "market", "period")) {
  decoy <- subset(log, price == "2.02")
  decoy[[field]] <- "somewhere else"
  decoy$price <- "3.50"
  stopifnot(identical(late, run(late_card, rbind(log, decoy))))
}
empty <- run(transform(card, book = "Absent Desk"))
stopifnot(all(empty$state == "unseen"), all(is.na(empty$decimal_price)), all(empty$pair == "incomplete"))
refuses(run(transform(card, start_utc = "")), "Scope card needs a value for start_utc")
refuses(run(transform(card, start_utc = "2026-10-04T19:00:00Z")), "exactly one fixture")
refuses(run(events = rbind(fixtures, transform(fixtures[1, ], fixture_id = "HL-999"))), "exactly one fixture")
refuses(run(transform(card, cutoff_utc = card$start_utc)), "pregame")
refuses(run(transform(card, period = "first_half")), "full-game")
refuses(run(transform(card, cutoff_utc = "2026-10-03T18:55:00")), "UTC timestamp")
refuses(run(records = transform(log, price = "oops")), "decimal prices")
cat("Fixture-report checks passed.\n")
