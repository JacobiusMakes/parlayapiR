# Working with sports odds in R

Start with a reproducible example or look up the inputs and return value of a function in the [R package reference](reference/index.html).

[Where did the NFL forecast gap come from?](articles/nfl-forecast-gap.html) The model and the market picked the same team in 879 games. Reproduce the comparison in base R with the full four-season CSV.

## How much does an NBA odds dashboard cost?

Suppose you have a price chart, a table of games and a list of books.
All three use the same US pregame moneylines. How many credits do you
save if they read a single board instead of each making a request?

```r
# One region, one moneyline market, six hours per day, 30 days
interval_minutes <- c(1, 15)
refreshes <- 6 * 60 * 30 / interval_minutes
data.frame(interval_minutes, shared = refreshes, separate = 3 * refreshes)
```

At one credit per billable call, sharing the board cuts the one-minute
estimate from 32,400 to 10,800 credits. Refresh the shared board every
15 minutes and the estimate drops to 720. Add retries and any other jobs
to your budget. A slower schedule can miss price changes between checks.

[Check the one-minute schedule against monthly plans](https://parlay-api.com/playground?sport=basketball_nba&markets=h2h&interval=1&hours=6&days=30&live=0&utm_source=r_package&utm_medium=reference&utm_campaign=r_first_poll&utm_content=nba_moneyline#plan)
or [fetch one private board in R](https://github.com/JacobiusMakes/parlayapiR#going-live).
The calculation above runs offline.

## How can a probability move while the price stands still?

Anaheim stays at **-250**. Change only Colorado from +190 to +220 and
Anaheim's share after removing the margin goes from **67.44% to 69.57%**.
An alert set to fire at 69% would go off even though the Ducks still pay
the same.

Try the same experiment with a third outcome. Keep Everton at +410 and
Manchester City at -165. Change the draw from +330 to +250. Which way
does Everton's share move?

```r
# Each row is a complete market at one book. Only the first row
# of each pair was observed. The second is a what-if.
nhl <- rbind(saved = c(Ducks = -250, Avalanche = 190),
             test  = c(Ducks = -250, Avalanche = 220))
epl <- rbind(saved = c(Everton = 410, Draw = 330, City = -165),
             test  = c(Everton = 410, Draw = 250, City = -165))

first_share <- function(prices) {
  result <- parlayapiR::pa_devig(prices, odds_format = "american")
  round(100 * result$fair_prob[1], 2)
}
apply(nhl, 1, first_share)  # 67.44, 69.57
apply(epl, 1, first_share)  # 18.65, 17.75
```

Everton falls to **17.75%**. Proportional margin removal divides each
implied probability by the sum for the whole market. Changing the draw
changes that sum. Keep the complete quote at each observation and flag a
missing outcome before calculating. Save the raw price separately if your
alert is about the payout.

The starting prices are FanDuel examples from December 28, 2026 at
03:13 UTC. You can edit them in the browser and compare with Python.

* [NHL in Canada](https://parlay-api.com/tools/nhl-odds-canada?utm_source=r_package&utm_medium=lesson&utm_campaign=r_ref_move_nhl_ca) · Set Colorado to +220 and leave Anaheim alone.
* [LNH au Canada](https://parlay-api.com/tools/cotes-lnh?utm_source=r_package&utm_medium=lesson&utm_campaign=r_ref_move_lnh_ca) · Passez la cote du Colorado à +220. Que devient la probabilité des Ducks?
* [Fútbol en español](https://parlay-api.com/tools/cuotas-futbol-1x2?utm_source=r_package&utm_medium=lesson&utm_campaign=r_ref_move_futbol_es) · Cambia solo la cuota del empate a +250 y fíjate en el Everton.
* [Futebol em português](https://parlay-api.com/tools/odds-futebol-1x2?utm_source=r_package&utm_medium=lesson&utm_campaign=r_ref_move_futebol_br) · Troque só a odd do empate para +250 e confira a porcentagem do Everton.

One standard pregame odds request for one league, one market and one
region covers all available outcomes in that response. A three-way result
still costs one credit. Checking every five minutes for four hours on 20
days uses 960 credits, within Free. Every minute uses 4,800, within Starter.
Budget separately for another league, retries and other requests.

## Do the schedules describe the same games?

[Match games across two sports APIs](https://jacobiusmakes.github.io/parlayapi-notebooks/match-games/) before you join odds in R. Start with the fictional basketball schedules and apply the verified NVU name. At five minutes, two pairs qualify. At zero minutes, only one does.

Download `schedule-comparison.json` at the five-minute setting. In `decisions`, A2 pairs with B9 despite a one-minute difference. A3 has two possible IDs in `other_ids`. Keep both out of the price join until you identify the game.

## How long did a basketball backtest see a different price?

In a twelve-second fictional log, a withdrawal and two delayed prices change what the analyst could have known. [Read the worked quote history](clock-report/) or [download the editable R Markdown report](clock-report/project.zip).

## Which price was known at the decision time?

At 14:00:04 an analyst had seen a price of 1.90. A 2.10 update stamped 14:00:03 reached the analyst at 14:00:06. Use the six-message fictional log to find when each price became available. You can run the tutorial in base R or in your browser.

[Compare two deadlines in your own log](decision-changes/). The worked report shows how one millisecond changed one of three fictional quotes. The download includes everything needed to run the comparison in base R.

[Open the replay tutorial](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/point-in-time). The tutorial appears in [R Weekly, issue 49 of 2026](https://rweekly.org/2026-W49.html).

**How often should I collect NBA odds?** Two collectors check every five minutes. One records a move from 1.90 to 2.10 and back. The other sees 1.90 each time. [Shift the first check in base R](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/point-in-time#can-a-five-minute-check-miss-the-entire-move) or [estimate the monthly credits](https://jacobiusmakes.github.io/parlayapi-collections/odds-api-cost/#schedule-v1/nba/5/6/30/1/h2h) for the fictional example. Neither exercise needs a key.

## How often did an NFL team make an extra point?

Las Vegas made at least one extra point in 12 games in 2025. Counting only games with an attempt gives 12 of 12. Counting the full schedule gives 12 of 17. [Run the editable 32-team comparison in webR](https://webr.r-wasm.org/latest/#code=eNp1VGFv2zgM%2FSuEtwLO4NhxkrbX4vrBdZM1PTcLmnS7Yh4K2ZETX23JkOT1imH%2FfZTsrCoOByiIKL9H8lGkvv5wGKmpc%2B6wohrSf5Ugw4aXTA0FUVT6d47nNETtERDseU2DZ5o9tpKK4P%2FxCo8R%2Fw7Go%2FExLOcJCLprKyJAUiI58yHecy4pEFCU1JDzLYWMVvzZAy4gdaIkSR0ocK%2F2FCpKdi31U2bAfw4RkHxOnZSl7B3EvGUKOKOdq5KZ%2FQ4l%2BTAj%2Bb47biryQrcQnpov0tfMNW9FTs8BdXynArPRoGH2MtT%2FHqZa0VwhiTD87XYogWgze4EVEQiJVgtw4xguH2DqjwbG516pRp4Hwa5U%2Bzbzc14HNyTnWdnKW%2FJEZdAYKmnKuyCreBaEo%2BlJQYvj46IIMzoiZ5N8O96Ss7OTcJKP8z%2FC0%2FF0dDLJA9UqLkpSSVP3pzJ%2FomL4DxZeBlrhsNOVy%2B8p64qsCyUo2eozV98IXGDhNNYzWO8Zc3wkStG6UZ1RY4opi%2B4WXnjaLbQ2idke40rZZdRZJ7jQup8fkGjF0d3hGyLj64WFjBdLY029cIJWMjtY05RdvfF5NVta0a9mGyvCx0sLeP3p3kpssbyyaDfR3xbtr9iKnUQWLoliy0fy2RhjXCm7XXTAiWHdvuaPGS9nlo%2FlJ8vF8uGjVYPlw43lcXW9sJJaLTYWbz2LLGnruWVsbNGbmZ3Hl2j9%2Bs3BllWiZDsZyTnJsVsk3vg8StazgR4VqXhTFowrt6Jsp%2FauboUBXFxA6HVDclSyI8jdfvy8fljfG9xAt1U%2FENhYZQGGr%2Bk9ftDjgVY4S93%2Bq%2BVCQ033wbeU1QQnHv3ItnYPft%2F%2F7kEMtqWM1yUjRgYCc%2Fe%2F0L53B95bN6a7dcKCNlwozd4SRfxC4Ac3ZdCp7bPRdsMbfJ1UiclfmAJ8Qff4OK2iDfRBdD1QaFXB67ShZkPvkjGZI19L8w5RHg0QT209XUyKjw%2FTQynwBdu64WgEHwwZgrdoGKMWXA1ernI7UR6ynn3WOz9csvPz2y8mf8ty&jz). Select **Run** to see the Raiders, then change `team` to another abbreviation or `ALL` for the league. The script contains the season totals and uses base R.

[Open the full NFL kicker project](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/nfl-kicker-joins) to rebuild both counts from the game and player files, or [download the short R script](nfl-extra-point-rates.R).

## Which book offers the better home price?

Two fictional books price the same game. North shows +150 on the home side and −175 on the away side. South shows +145 and −165. North offers the higher home return, while South has the lower excess implied probability across both sides.

[Open the editable two-book comparison in webR](https://webr.r-wasm.org/latest/#code=eJyVU9Fu01AM%2FRUr4yGBtF0RBSliDwiB9jCBtPG2TJWTuM3Vkutwr7N0Qvz7fJOWDqliog9RE%2FscH9vHt78iiy1FWVRy26Gj%2BXWURh1KrZ8WNbe0GKhY957c4nmG0E40Q2Muy4z1gk0T5wp0DT5iZ67zKAVHHXu4gFIjtUjns0UgaXtr5HHuZm3fiHkg52nObhsQx7yA1ZQBfTsFkyS3uT2DHwPDxpRi2GIDBfO9T0FqAq99QIH%2BnqRQNZq0k95RCt5U5AFtBVxoHw8YsCCmpXkg%2FFyj3RKwJeicKWlks%2BB6O9JuTEOAWzT6yuCJYKhNWcM0DeOVquUH8sr1s2fRSh9nUKHgfONUURwU7mfwjZ3UU5s33Ie%2FSZpbOPULkx9Ry9V5Cst3qyQFHPBx%2FDZbflilMFu%2BX4WhTFVfBcS6otK0OhaVcFxFlnW4VinaHNq18CErfoZUnpGgc1ycQJu2awxVY%2Fg5LAWuKr%2FesGtRVFseHepob7kNiv%2BHMuS%2FQLnP1Ik7x71VfCmBfXyJl%2Bfn8BriYytv4KhhBkud4lsl0T1b2RdVm%2FIwD0cQrPr109XNlyTY4vuhAhg%2FGoF2JXkPe90QKLEwjVoZsHSsoYKlBl2sWmP0wxlchjUelrLnEdZj0dtQc1royEE4B7UfIAzGWmO30%2FY9NTTaXJlKFPXPpdnWmj9GJ3wW3NShFzqMMNjt9pQlLi6gxV18IpTcpermpsHO0zjwYNAkPPJ8GvpU%2FooHrS4Dz8JFwZ8V%2FFvE35sKKoyNT8VelhH9vnsCe9GeGA%3D%3D&jz). Press **Run** to load the R package and print both measures. Change +145 to +155 and run it again. You can also [download the R script](https://raw.githubusercontent.com/JacobiusMakes/parlayapiR/main/tutorials/two-book-comparison/compare.R) to use with the locally installed package.

## Try a calculation in a fresh R session

The [R-multiverse Community listing](https://community.r-multiverse.org/parlayapiR) and the project’s package repository both distribute the client. The commands below use the project repository and CRAN dependencies. The calculation below runs locally once the package is installed.

```r
install.packages(c("httr2", "jsonlite"), repos = "https://cloud.r-project.org")
install.packages("parlayapiR", repos = "https://jacobiusmakes.github.io/parlayapiR/r",
                 type = "source")

parlayapiR::pa_american_to_decimal(c(-125, 150))
# 1.8  2.5
```

[Check whether two rounded prices really match](odds-rounding.html). The worked example compares American −110 with decimal 1.91 and runs with the same local R helpers.

To explore the shape of a response, use [the sports list](reference/pa_sports.html) in sandbox mode. Its synthetic records demonstrate the interface. For a report with two games between the same teams, try [choosing the right fixture](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/fixture-report).

## Read an NBA score without a key

The following call returns fictional events. Select one completed event by ID and inspect the team names beside its scores. On a live board, a scheduled game can have an empty score.

```r
games <- parlayapiR::pa_scores("basketball_nba", sandbox = TRUE)
finals <- games[games$completed %in% TRUE, ]
if (nrow(finals)) {
  print(finals[1, c("id", "home_team", "away_team")])
  print(finals$scores[[1]])
}
```

[Look up the score fields and live lookback cost](reference/pa_scores.html).

## Use your own project scope

Choose an event, bookmaker, market, period and outcome. Look up the relevant arguments for [game odds](reference/pa_odds.html), [player props](reference/pa_props.html) or [historical odds](reference/pa_historical.html). Coverage and access depend on the requested scope and account. If you need an account for a private request, [get a ParlayAPI key](https://parlay-api.com/signup?utm_source=r_package&utm_medium=reference&utm_campaign=r_first_request) and keep it in your own environment.
