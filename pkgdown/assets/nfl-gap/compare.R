# Run in the directory containing forecasts.csv with source("compare.R").
# Derived from Lee Sharpe via nflverse by ParlayAPI, data CC BY 4.0.
# https://jacobiusmakes.github.io/parlayapiR/articles/nfl-forecast-gap.html

g <- read.csv("forecasts.csv", stringsAsFactors = FALSE)
stopifnot(nrow(g) == 1084, !anyDuplicated(g$game_id), !anyNA(g),
          all(g$home_win %in% 0:1), all(g$season %in% 2022:2025),
          all(g$model_home >= 0 & g$model_home <= 1),
          all(g$market_home >= 0 & g$market_home <= 1))
g$model_error <- (g$model_home - g$home_win)^2
g$market_error <- (g$market_home - g$home_win)^2
g$gap <- g$model_error - g$market_error
jax <- g[g$game_id == "2023_13_CIN_JAX", ]
print(round(jax[c("model_home", "market_home", "model_error", "market_error")], 4))

side <- (g$model_home - 0.5) * (g$market_home - 0.5)
g$group <- ifelse(side > 0, "Same pick",
                  ifelse(side < 0, "Opposite picks", "Neutral"))
same <- g[g$group == "Same pick", ]
print(c(games = nrow(same),
        model_hits = sum((same$model_home > 0.5) == same$home_win),
        market_hits = sum((same$market_home > 0.5) == same$home_win),
        market_closer = sum(same$gap > 0)))

groups <- c("Same pick", "Opposite picks", "Neutral")
by_group <- function(x) {
  s <- split(x, factor(x$group, levels = groups))
  total <- sum(x$gap)
  do.call(rbind, lapply(s, function(z) {
    data.frame(games = nrow(z), model = mean(z$model_error),
               market = mean(z$market_error), per_game = mean(z$gap),
               gap_sum = sum(z$gap),
               share_pct = if (abs(total) < 1e-10) NA_real_ else 100 * sum(z$gap) / total)
  }))
}
scores <- by_group(g)
print(round(scores, 4))
print(round(colMeans(g[c("model_error", "market_error")]), 4))

stopifnot(nrow(same) == 879, sum(same$gap > 0) == 580,
          sum((same$model_home > 0.5) == same$home_win) == 613,
          nrow(jax) == 1, jax$gap == min(same$gap),
          identical(as.integer(scores$games), c(879L, 200L, 5L)),
          all(round(scores$share_pct, 1) == c(75.0, 24.4, 0.6)),
          round(mean(g$model_error), 4) == 0.2271,
          round(mean(g$market_error), 4) == 0.2105)

season_share <- vapply(split(g, g$season), function(x) {
  by_group(x)["Same pick", "share_pct"]
}, numeric(1))
print(round(season_share, 1))

stopifnot(all(round(season_share, 1) == c(82.3, 73.1, 66.3, 75.8)))
par(mar = c(1, 4.2, 2.4, 0.5), las = 1, family = "sans")
vals <- rev(season_share)
y <- barplot(vals, horiz = TRUE, col = "#006B65", border = NA,
             xlim = c(0, 102), axes = FALSE, cex.names = 1.05)
text(vals + 2, y, labels = sprintf("%.1f%%", vals), adj = 0, font = 2)
title("Share of the net score gap from same-pick games", adj = 0, cex.main = 1.05)
