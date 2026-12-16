# Run with Rscript sampling.R. No packages, API calls or credentials.
# This separate fictional example assumes instantaneous observations.
# Home moneyline 1.90, then 2.10 in minutes [7, 9), then 1.90 again.
sample_window <- function(every, offset = 0) {
  whole <- function(x) is.numeric(x) && length(x) == 1L && is.finite(x) && x == floor(x)
  stopifnot(whole(every), every %in% c(1, 5, 15),
            whole(offset), offset >= 0, offset < every)
  minutes <- seq.int(offset, 14, by = every)
  price <- ifelse(minutes >= 7 & minutes < 9, 2.10, 1.90)
  # The demo covers 15 minutes. A full night has 24 such windows.
  # One NBA moneyline request in one region per check, six hours x 30 nights.
  data.frame(
    interval_min = every,
    offset_min = offset,
    observations = length(minutes),
    high_seen = any(price == 2.10),
    monthly_credits = length(minutes) * 24 * 30
  )
}

if (sys.nframe() == 0L) {
  print(rbind(sample_window(15), sample_window(5),
              sample_window(5, 3), sample_window(1)), row.names = FALSE)
}
