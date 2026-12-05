# Run in the directory containing team-games.csv and kickers.csv.
# A team-game can have zero, one, or more named kickers.
join_kickers <- function(games, kickers) {
  key <- c("game_id", "team")
  required <- list(
    games = c(key, "week", "game_date", "opponent", "play_attempts", "play_made"),
    kickers = c(key, "player_id", "attempts", "made")
  )
  stopifnot(all(required$games %in% names(games)),
            all(required$kickers %in% names(kickers)))
  valid_ids <- function(df, cols) {
    all(vapply(df[cols], function(x) all(!is.na(x) & nzchar(trimws(x))), logical(1)))
  }
  valid_counts <- function(x) is.numeric(x) && all(is.finite(x) & x >= 0 & x == floor(x))
  stopifnot(nrow(games) > 0, valid_ids(games, key), valid_ids(kickers, c(key, "player_id")),
            !anyDuplicated(games[key]), !anyDuplicated(kickers[c(key, "player_id")]),
            valid_counts(games$play_attempts), valid_counts(games$play_made),
            valid_counts(kickers$attempts), valid_counts(kickers$made),
            all(kickers$attempts > 0), all(kickers$made <= kickers$attempts),
            all(games$play_made <= games$play_attempts))

  counts <- kickers[c(key, "made", "attempts")]
  if (nrow(counts)) {
    counts <- aggregate(counts[c("made", "attempts")], counts[key], sum)
  }
  board <- merge(games, counts, by = key, all = TRUE)
  if (anyNA(board$play_attempts)) stop("Kicker record has no matching team-game")
  missing <- is.na(board$attempts)
  if (any(missing & board$play_attempts > 0)) {
    stop("Kicker data missing for a team with a recorded PAT attempt")
  }
  # The complete play log establishes these team zeroes.
  board$attempts[missing] <- 0
  board$made[missing] <- 0
  if (any(board$attempts != board$play_attempts | board$made != board$play_made)) {
    stop("Kicker totals disagree with the team play log")
  }
  board[order(board$week, board$game_id, board$team), ]
}

compare_denominators <- function(board) {
  total <- nrow(board)
  with_attempt <- sum(board$attempts > 0)
  made <- sum(board$made > 0)
  counts <- c(with_attempt, total)
  percent <- rep(NA_real_, 2)
  usable <- counts > 0
  percent[usable] <- 100 * made / counts[usable]
  data.frame(population = c("Team-games with a PAT attempt", "All scheduled team-games"),
             made_at_least_one = made, team_games = counts, percent = round(percent, 2))
}

if (sys.nframe() == 0L) {
  games <- read.csv("team-games.csv", stringsAsFactors = FALSE)
  kickers <- read.csv("kickers.csv", stringsAsFactors = FALSE)
  board <- join_kickers(games, kickers)
  print(compare_denominators(board), row.names = FALSE)
  print(board[board$game_id == "2025_18_KC_LV", c("team", "opponent", "attempts", "made")],
        row.names = FALSE)
}
