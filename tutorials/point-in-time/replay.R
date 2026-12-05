# A stream identifies one fixture, bookmaker, market, period and selection.
# All observations in this example are invented. Times are UTC.
example_start <- function() as.POSIXct("2026-10-01 14:00:00", tz = "UTC")

example_log <- function() {
  t0 <- example_start()
  data.frame(
    stream = c("home", "away", "home", "home", "home", "home"),
    updated = t0 + c(1, 2, 3, 2, 8, 10),
    received = t0 + c(2, 3, 6, 7, 9, 11),
    state = c("quoted", "quoted", "quoted", "quoted", "withdrawn", "quoted"),
    price = c(1.90, 1.80, 2.10, 1.85, NA_real_, 1.97),
    stringsAsFactors = FALSE
  )
}

quote_at <- function(log, stream, cutoff, clock = c("received", "updated")) {
  clock <- match.arg(clock)
  stopifnot(is.data.frame(log),
            all(c("stream", "updated", "received", "state", "price") %in% names(log)),
            is.character(stream), length(stream) == 1L, !is.na(stream), nzchar(stream),
            inherits(cutoff, "POSIXct"), length(cutoff) == 1L, is.finite(cutoff),
            inherits(log$updated, "POSIXct"), inherits(log$received, "POSIXct"),
            all(is.finite(log$updated)), all(is.finite(log$received)),
            all(log$received >= log$updated), !anyNA(log$stream),
            all(nzchar(log$stream)), all(log$state %in% c("quoted", "withdrawn")),
            is.numeric(log$price))
  quoted <- log$state == "quoted"
  stopifnot(all(is.finite(log$price[quoted]) & log$price[quoted] > 1),
            all(is.na(log$price[!quoted])))

  known <- log[log$stream == stream & log[[clock]] <= cutoff, , drop = FALSE]
  result <- data.frame(stream = stream, cutoff = cutoff, state = "unseen",
                       updated = as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"),
                       price = NA_real_, stringsAsFactors = FALSE)
  if (!nrow(known)) return(result)

  result$updated <- max(known$updated)
  latest <- known[known$updated == result$updated, , drop = FALSE]
  states <- unique(latest[c("state", "price")])
  if (nrow(states) > 1L) {
    result$state <- "conflict"
    return(result)
  }
  result$state <- states$state
  result$price <- states$price
  result
}

# Keep the original receipt-based columns and add the retrospective result.
compare_clocks <- function(log, stream, cutoffs) {
  stopifnot(inherits(cutoffs, "POSIXct"), length(cutoffs) > 0L)
  rows <- lapply(seq_along(cutoffs), function(i) {
    received <- quote_at(log, stream, cutoffs[i])
    source <- quote_at(log, stream, cutoffs[i], clock = "updated")
    received$source_state <- source$state
    received$source_updated <- source$updated
    received$source_price <- source$price
    received$different <- received$state != source$state ||
      (received$state == "quoted" && received$price != source$price)
    received
  })
  do.call(rbind, rows)
}

# Neither view changes between source or receipt timestamps for this stream.
# Evaluate the left edge of every interval; the end of the window is excluded.
clock_intervals <- function(log, stream, start, end) {
  stopifnot(inherits(start, "POSIXct"), inherits(end, "POSIXct"),
            length(start) == 1L, length(end) == 1L,
            is.finite(start), is.finite(end), end > start)
  selected <- log[log$stream == stream, , drop = FALSE]
  changes <- c(selected$updated, selected$received)
  bounds <- sort(unique(c(start, changes[changes > start & changes < end], end)))
  rows <- compare_clocks(log, stream, head(bounds, -1L))
  rows$end <- tail(bounds, -1L)
  rows$seconds <- as.numeric(difftime(rows$end, rows$cutoff, units = "secs"))
  rows
}

if (sys.nframe() == 0L) {
  times <- example_start() + c(0, 4, 6, 7, 8, 9, 10, 11)
  print(compare_clocks(example_log(), "home", times), row.names = FALSE)
}
