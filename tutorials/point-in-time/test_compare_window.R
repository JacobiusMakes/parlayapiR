for (file in c("replay.R", "replay-log.R", "compare-books.R", "compare-window.R")) source(file)
start <- "2026-10-01T14:00:00Z"
end <- "2026-10-01T14:00:11Z"
run <- function(age, first = start, last = end, step = 1000, path = "example-log.csv",
                event = "fictional-final", a = "north", b = "south") {
  compare_window(path, first, last, step, age, event, "game", "Harbor Owls", a, b)
}
four <- run(4000)
stopifnot(nrow(four) == 12L, identical(which(four$comparison != "unavailable"), c(6L, 8L)),
          four$comparison[6] == "book_b_higher", four$comparison[8] == "book_a_higher",
          four$a_state[7] == "stale", four$a_age_ms[7] == 5000, is.na(four$a_price[7]),
          four$a_state[10] == "withdrawn", four$b_state[1] == "unseen")
stopifnot(all(run(2000)$comparison == "unavailable"),
          identical(which(run(5000)$comparison != "unavailable"), 6:9))
for (i in seq_len(nrow(four))) {
  expected <- compare_books("example-log.csv", four$cutoff_utc[i], 4000, "fictional-final",
                            "game", "Harbor Owls", "north", "south")
  stopifnot(identical(expected$state, c(four$a_state[i], four$b_state[i])),
            identical(expected$eligible_decimal_price, c(four$a_price[i], four$b_price[i])))
}
# The late 2.10 becomes visible at .050 and the interval end need not be on the grid.
edge <- run(6000, "2026-10-01T14:00:06.049Z", "2026-10-01T14:00:06.050Z", 1)
stopifnot(identical(edge$a_price, c(1.9, 2.1)), nrow(run(4000, last = "2026-10-01T14:00:01.999Z")) == 2L,
          nrow(run(4000, last = start)) == 1, all(run(4000, event = "other")$a_state == "unseen"))
for (bad in list(0, NA_real_, Inf, 0.5, -1)) stopifnot(inherits(try(run(4000, step = bad), silent = TRUE), "try-error"))
stopifnot(inherits(try(run(4000, first = end, last = start), silent = TRUE), "try-error"),
          inherits(try(run(4000, step = 1), silent = TRUE), "try-error"),
          inherits(try(run(-1), silent = TRUE), "try-error"),
          inherits(try(run(4000, a = "north", b = "north"), silent = TRUE), "try-error"))
local({
  original <- read.csv("example-log.csv", colClasses = "character", na.strings = character())
  file <- tempfile(fileext = ".csv")
  on.exit(unlink(file))
  original$decimal_price[3] <- "1.95"
  write.csv(original, file, row.names = FALSE)
  stopifnot(run(4000, path = file)$comparison[8] == "tied")
  changed <- original[3, ]; changed$decimal_price <- "2.12"
  write.csv(rbind(original, changed), file, row.names = FALSE)
  conflict <- run(4000, path = file)
  stopifnot(conflict$a_state[8] == "conflict", conflict$comparison[8] == "unavailable")
  write.csv(original[FALSE, ], file, row.names = FALSE)
  empty <- run(4000, path = file)
  stopifnot(nrow(empty) == 12, all(empty$a_state == "unseen"), all(empty$b_state == "unseen"))
})
cat("Decision-window checks passed.\n")
