# Compare the last received moneyline observations for two named books.
# Source replay.R and replay-log.R first when calling compare_books() in R.
compare_books <- function(path, cutoff, max_age_ms, event_id, period, selection, book_a, book_b) {
  compare_snapshot(replay_file(path, cutoff), cutoff, max_age_ms, event_id, period, selection, book_a, book_b)
}

# A sequence of decisions can reuse a validated local log and replay it at each cutoff.
compare_snapshot <- function(snapshot, cutoff, max_age_ms, event_id, period, selection, book_a, book_b) {
  identity <- list(event_id, period, selection, book_a, book_b)
  valid_id <- function(x) is.character(x) && length(x) == 1L && !is.na(x) && nzchar(trimws(x))
  if (!all(vapply(identity, valid_id, logical(1))) || book_a == book_b)
    stop("Enter one event, period and selection, and two different bookmakers.")
  if (!is.numeric(max_age_ms) || length(max_age_ms) != 1L || !is.finite(max_age_ms) ||
      max_age_ms < 0 || max_age_ms != floor(max_age_ms))
    stop("The maximum source age must be a nonnegative whole number of milliseconds.")

  matched <- snapshot[snapshot$event_id == event_id & snapshot$market == "h2h" &
                      snapshot$period == period & snapshot$selection == selection, , drop = FALSE]
  books <- c(book_a, book_b)
  index <- match(books, matched$book)
  state <- matched$state[index]
  state[is.na(index)] <- "unseen"
  updated <- matched$updated_utc[index]
  age <- rep(NA_real_, 2L)
  known <- !is.na(index)
  if (any(known)) {
    # Subtract integer milliseconds so decimal clock boundaries stay inclusive.
    decision_ms <- round(as.numeric(parse_utc(cutoff)) * 1000)
    age[known] <- decision_ms - round(as.numeric(parse_utc(updated[known])) * 1000)
  }
  state[state == "quoted" & age > max_age_ms] <- "stale"
  price <- matched$decimal_price[index]
  price[state != "quoted"] <- NA_real_
  comparison <- rep("unavailable", 2L)
  if (all(state == "quoted")) {
    comparison <- if (price[1L] == price[2L]) rep("tied", 2L) else ifelse(price == max(price), "higher", "lower")
  }
  data.frame(event_id = event_id, market = "h2h", period = period, selection = selection,
             book = books, cutoff_utc = cutoff, max_age_ms = max_age_ms, state = state,
             source_updated_utc = updated, source_age_ms = age,
             eligible_decimal_price = price, comparison = comparison, stringsAsFactors = FALSE)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 8L)
    stop("Usage: Rscript compare-books.R FILE.csv CUTOFF_UTC MAX_AGE_MS EVENT PERIOD SELECTION BOOK_A BOOK_B",
         call. = FALSE)
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  here <- dirname(normalizePath(script))
  source(file.path(here, "replay.R"))
  source(file.path(here, "replay-log.R"))
  output <- compare_books(args[1], args[2], suppressWarnings(as.numeric(args[3])),
                          args[4], args[5], args[6], args[7], args[8])
  write.csv(output, stdout(), row.names = FALSE, na = "")
}
