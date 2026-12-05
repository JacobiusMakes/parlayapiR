source("lesson.R")
g <- read.csv("team-games.csv", stringsAsFactors = FALSE)
k <- read.csv("kickers.csv", stringsAsFactors = FALSE)
b <- join_kickers(g, k)
x <- compare_denominators(b)
stopifnot(nrow(b) == 544, length(unique(b$game_id)) == 272,
          sum(b$attempts) == 1262, sum(b$made) == 1210,
          all(x$made_at_least_one == 487), all(x$team_games == c(495, 544)),
          all(x$percent == c(98.38, 89.52)))
lv <- compare_denominators(subset(b, team == "LV"))
stopifnot(all(lv$team_games == c(12, 17)), all(lv$percent == c(100, 70.59)))
last <- subset(b, game_id == "2025_18_KC_LV")
stopifnot(setequal(last$team, c("KC", "LV")), all(last$attempts == 0))
det <- k$team == "DET" & k$game_id == "2025_02_CHI_DET"
stopifnot(sum(det) == 1L)
expect_error <- function(expr) stopifnot(inherits(try(expr, silent = TRUE), "try-error"))
expect_error(join_kickers(g, k[!det, ]))
expect_error(join_kickers(g, rbind(k, k[1, ])))
changed <- k
changed$made[det] <- 6
expect_error(join_kickers(g, changed))
orphan <- k[1, ]
orphan$game_id <- "unknown"
expect_error(join_kickers(g, rbind(k, orphan)))
# Two fictional identities can share a team-game without duplicating the denominator.
split <- k[det, ]
split$player_id <- "fictional-second-kicker"
split$attempts <- split$made <- 1
changed <- k
changed$attempts[det] <- changed$made[det] <- 6
stopifnot(identical(join_kickers(g, rbind(changed, split)), b))
no_kicks <- compare_denominators(last)
stopifnot(is.na(no_kicks$percent[1]), no_kicks$percent[2] == 0)
