# Evaluate one moneyline selection at equally spaced decision times, including endpoints on the grid.
compare_window <- function(path, start, end, step_ms, max_age_ms, event_id, period, selection, book_a, book_b) {
  if (length(start) != 1L || length(end) != 1L) stop("Enter one start and one end.")
  bounds <- round(as.numeric(parse_utc(c(start, end))) * 1000)
  if (bounds[2] < bounds[1]) stop("The end precedes the start.")
  if (!is.numeric(step_ms) || length(step_ms) != 1L || !is.finite(step_ms) ||
      step_ms <= 0 || step_ms != floor(step_ms))
    stop("Use a positive whole number of milliseconds for the step.")
  count <- floor((bounds[2] - bounds[1]) / step_ms) + 1
  if (count > 2000) stop("Choose a shorter window or a larger step (up to 2,000 decisions).")

  rows <- read_log(path)
  chosen <- rows$event_id == event_id & rows$period == period & rows$selection == selection &
    rows$market == "h2h" & rows$book %in% c(book_a, book_b)
  rows <- rows[chosen, , drop = FALSE]
  grid <- as.POSIXct((bounds[1] + (seq_len(count) - 1) * step_ms) / 1000,
                    origin = "1970-01-01", tz = "UTC")

  decisions <- lapply(seq_along(grid), function(i) {
    cutoff <- utc_text(grid[i])
    pair <- compare_snapshot(replay_rows(rows, grid[i]), cutoff, max_age_ms,
                             event_id, period, selection, book_a, book_b)
    verdict <- switch(pair$comparison[1], higher = "book_a_higher", lower = "book_b_higher",
                      tied = "tied", unavailable = "unavailable")
    data.frame(cutoff_utc = cutoff, event_id = event_id, market = "h2h", period = period,
               selection = selection, max_age_ms = max_age_ms,
               book_a = book_a, a_state = pair$state[1], a_age_ms = pair$source_age_ms[1],
               a_price = pair$eligible_decimal_price[1], book_b = book_b,
               b_state = pair$state[2], b_age_ms = pair$source_age_ms[2],
               b_price = pair$eligible_decimal_price[2], comparison = verdict,
               stringsAsFactors = FALSE)
  })
  do.call(rbind, decisions)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 10L)
    stop(paste("Usage: Rscript compare-window.R FILE.csv START_UTC END_UTC STEP_MS",
               "MAX_AGE_MS EVENT PERIOD SELECTION BOOK_A BOOK_B"), call. = FALSE)
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  here <- dirname(normalizePath(script))
  for (file in c("replay.R", "replay-log.R", "compare-books.R")) source(file.path(here, file))
  output <- compare_window(args[1], args[2], args[3], suppressWarnings(as.numeric(args[4])),
                           suppressWarnings(as.numeric(args[5])), args[6], args[7], args[8],
                           args[9], args[10])
  write.csv(output, stdout(), row.names = FALSE, na = "")
}
