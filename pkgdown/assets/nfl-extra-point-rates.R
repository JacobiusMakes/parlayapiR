# 2025 NFL regular season. Choose a team code below, or "ALL" for the league.
team <- "LV"

# Count one team in one game. Each team played 17 games.
# Source: nflverse play-by-play, selected and aggregated by ParlayAPI (CC BY 4.0).
# https://github.com/JacobiusMakes/parlayapiR/blob/1046fef55ff1be0a93cd2da99613c2c81724063c/tutorials/nfl-kicker-joins/team-games.csv
season <- read.csv(text = "team,games,with_attempt,with_make
ARI,17,17,17
ATL,17,15,15
BAL,17,16,16
BUF,17,17,16
CAR,17,16,15
CHI,17,16,16
CIN,17,14,13
CLE,17,14,14
DAL,17,16,16
DEN,17,17,17
DET,17,17,16
GB,17,16,16
HOU,17,15,15
IND,17,17,17
JAX,17,17,16
KC,17,14,13
LA,17,17,17
LAC,17,15,15
LV,17,12,12
MIA,17,13,13
MIN,17,14,14
NE,17,17,17
NO,17,15,15
NYG,17,16,15
NYJ,17,12,12
PHI,17,17,16
PIT,17,15,15
SEA,17,16,16
SF,17,16,16
TB,17,16,16
TEN,17,14,14
WAS,17,16,16", stringsAsFactors = FALSE)

stopifnot(length(team) == 1, team %in% c("ALL", season$team))
selected <- if (team == "ALL") season else season[season$team == team, ]
made <- sum(selected$with_make)
denominators <- c(sum(selected$with_attempt), sum(selected$games))
report <- data.frame(
  team = team,
  population = c("With a PAT attempt", "All team-games"),
  with_a_make = made,
  team_games = denominators,
  percent = round(100 * made / denominators, 2)
)
print(report, row.names = FALSE)
