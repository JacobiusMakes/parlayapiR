source("replay.R")
log <- example_log()
at <- function(s, rows = log, key = "home") quote_at(rows, key, example_start() + s)

stopifnot(at(0)$state == "unseen", is.na(at(0)$price),
          at(4)$price == 1.90, at(6)$price == 2.10, at(7)$price == 2.10,
          at(9)$state == "withdrawn", is.na(at(9)$price), at(11)$price == 1.97,
          at(4, key = "away")$price == 1.80, at(12, key = "missing")$state == "unseen")

# Later arrivals cannot change an earlier decision. Arrival order in the file
# also cannot change an answer, even when source updates arrive out of order.
stopifnot(identical(at(4), at(4, log[log$received <= example_start() + 4, ])),
          identical(at(7), at(7, log[nrow(log):1, ])))
copy <- log[3, ]
copy$received <- example_start() + 7
stopifnot(identical(at(7), at(7, rbind(log, copy))))
copy$price <- 2.20
conflicting <- rbind(log, copy)
stopifnot(at(6, conflicting)$price == 2.10, at(7, conflicting)$state == "conflict",
          is.na(at(7, conflicting)$price), at(9, conflicting)$state == "withdrawn")
copy$received <- example_start() + 10
stopifnot(at(10, rbind(log, copy))$state == "withdrawn")

bad <- log
bad$received[1] <- bad$updated[1] - 1
stopifnot(inherits(try(at(4, bad), silent = TRUE), "try-error"))
bad$received[1] <- as.POSIXct(NA)
stopifnot(inherits(try(at(4, bad), silent = TRUE), "try-error"))
# Filtering by source time is a retrospective view. Receipt time is the default.
from_source <- function(s, rows = log) quote_at(rows, "home", example_start() + s, clock = "updated")
stopifnot(from_source(0)$state == "unseen", from_source(4)$price == 2.10,
          at(8)$price == 2.10, from_source(8)$state == "withdrawn",
          at(10)$state == "withdrawn", from_source(10)$price == 1.97,
          from_source(6)$price == at(6)$price, from_source(7)$price == 2.10,
          from_source(9)$state == at(9)$state, from_source(11)$price == at(11)$price,
          from_source(4, conflicting)$state == "conflict",
          is.na(from_source(4, conflicting)$price))

# Counting deliberately selected cutoffs and measuring elapsed time answer
# different questions. Verify the half-open windows and the two input clocks.
t0 <- example_start()
times <- t0 + c(0, 4, 6, 7, 8, 9, 10, 11)
decisions <- compare_clocks(log, "home", times)
stopifnot(identical(decisions$cutoff[decisions$different], t0 + c(4, 8, 10)),
          identical(decisions$source_state[decisions$different], c("quoted", "withdrawn", "quoted")),
          identical(decisions$price[decisions$different], c(1.90, 2.10, NA_real_)))
windows <- clock_intervals(log, "home", t0, t0 + 12)
stopifnot(all(windows$seconds > 0), sum(windows$seconds) == 12,
          sum(windows$seconds[windows$different]) == 7,
          identical(windows, clock_intervals(log[nrow(log):1, ], "home", t0, t0 + 12)))
price_difference <- windows$different & windows$state == "quoted" & windows$source_state == "quoted"
stopifnot(sum(windows$seconds[price_difference]) == 4)
clipped <- clock_intervals(log, "home", t0 + 5.75, t0 + 6.25)
stopifnot(identical(clipped$seconds, c(0.25, 0.25)),
          identical(clipped$different, c(TRUE, FALSE)))
missing <- clock_intervals(log, "unknown", t0, t0 + 2)
stopifnot(nrow(missing) == 1L, !missing$different, missing$seconds == 2)
stopifnot(inherits(try(clock_intervals(log, "home", t0, t0), silent = TRUE), "try-error"))
# The standalone clock-report download includes only replay.R and these tests.
# Also check the optional sampling exercise in the complete tutorial.
if (file.exists("sampling.R")) {
  # Independent sampling example. Exercise every possible whole-minute offset.
  source("sampling.R", local = TRUE)
  for (step in c(1, 5, 15)) {
    for (phase in seq_len(step) - 1L) {
      row <- sample_window(step, phase)
      stopifnot(row$monthly_credits == 10800 / step,
                row$observations == 15 / step,
                row$high_seen == (phase %in% (c(7, 8) %% step)))
    }
  }
  stopifnot(!sample_window(5)$high_seen, sample_window(5, 3)$high_seen,
            !sample_window(15, 9)$high_seen, sample_window(15, 7)$high_seen)
  for (bad in list(-1, 1.5, 5, NA_real_, Inf, c(2, 3))) {
    stopifnot(inherits(try(sample_window(5, bad), silent = TRUE), "try-error"))
  }
  stopifnot(inherits(try(sample_window(0), silent = TRUE), "try-error"))
}

cat("Point-in-time replay checks passed.\n")
