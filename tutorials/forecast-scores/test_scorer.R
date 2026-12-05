asset_dir <- "pkgdown/assets/forecast-audit"
source(file.path(asset_dir, "score-games.R"))
path <- file.path(asset_dir, "basketball.csv")
sample <- read.csv(path, colClasses = "character")
scores <- score_games(path)
stopifnot(all(scores$games == 12), all(scores$picks == c(12, 12, 0)),
          all(scores$correct == c(8, 8, 0)),
          isTRUE(all.equal(scores$brier, c(17/75, 83/300, 1/4))))

check_change <- function(column, value, error = NULL) {
  changed <- sample
  changed[[column]][1] <- value
  f <- tempfile(fileext = ".csv")
  on.exit(unlink(f))
  write.csv(changed, f, row.names = FALSE)
  if (is.null(error)) return(score_games(f))
  message <- tryCatch({score_games(f); ""}, error = conditionMessage)
  stopifnot(grepl(error, message, fixed = TRUE))
}
check_change("game_id", sample$game_id[2], "unique ID")
check_change("home_won", "", "settled result")
check_change("forecast_utc", sample$tipoff_utc[1], "before tipoff")
check_change("forecast_utc", "2026-01-01", "UTC timestamps")
check_change("forecast_utc", "2026-02-30T12:00:00Z", "UTC timestamps")
check_change("p_b", "Inf", "probabilities")
check_change("p_a", "-0.01", "probabilities")
tie <- check_change("p_a", "0.5")
stopifnot(tie$picks[1] == 11L, tie$correct[1] == 7L, tie$games[1] == 12L)
