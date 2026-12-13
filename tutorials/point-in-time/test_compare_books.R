source("replay.R")
source("replay-log.R")
source("compare-books.R")
at <- function(time, age = 6000, path = "example-log.csv", event = "fictional-final",
               period = "game", team = "Harbor Owls", a = "north", b = "south") {
  compare_books(path, paste0("2026-10-01T14:00:", time, "Z"), age, event, period, team, a, b)
}
before <- at("06.049")
after <- at("06.050")
stopifnot(identical(before$comparison, c("lower", "higher")), all(before$eligible_decimal_price == c(1.90, 1.95)),
          identical(after$comparison, c("higher", "lower")), all(after$eligible_decimal_price == c(2.10, 1.95)),
          all(after$source_age_ms == c(3050, 2049)), all(at("07")$eligible_decimal_price == c(2.10, 1.95)))
boundary <- at("06.050", 3050)
too_old <- at("06.050", 3049)
stopifnot(all(boundary$state == "quoted"), identical(too_old$state, c("stale", "quoted")),
          identical(is.na(too_old$eligible_decimal_price), c(TRUE, FALSE)), all(too_old$comparison == "unavailable"))
withdrawn <- at("09")
stopifnot(identical(withdrawn$state, c("withdrawn","quoted")), all(withdrawn$comparison == "unavailable"),
          identical(at("04")$state, c("quoted","unseen")), all(at("00")$state == "unseen"),
          all(at("06.050", event = "other")$state == "unseen"), all(at("06.050", period = "half")$state == "unseen"),
          identical(at("06.050", team = "Valley Foxes")$state, c("quoted", "unseen")),
          identical(at("06.050", a = "south", b = "north")$comparison, rev(after$comparison)))
local({
  rows <- read.csv("example-log.csv", colClasses = "character", na.strings = character())
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path))
  disagree <- rows[3, ]; disagree$decimal_price <- "2.05"
  write.csv(rbind(rows, disagree), path, row.names = FALSE)
  x <- at("06.050", path = path)
  stopifnot(identical(x$state, c("conflict", "quoted")), all(x$comparison == "unavailable"))
  rows$decimal_price[3] <- "1.95"
  write.csv(rows[nrow(rows):1, ], path, row.names = FALSE)
  stopifnot(all(at("06.050", path = path)$comparison == "tied"))
})
for (age in list(-1, 0.5, NA_real_, Inf, "1000", numeric())) {
  stopifnot(inherits(try(at("06.050", age), silent = TRUE), "try-error"))
}
stopifnot(inherits(try(at("06.050", b = "north"), silent = TRUE), "try-error"))
cat("Two-book cutoff, scope, freshness, withdrawal, conflict, tie and invalid-input checks passed.\n")

source("test_preview_pair.R")
