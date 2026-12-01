# Working with sports odds in R

Start with a reproducible example or look up the inputs and return value of a function in the [R package reference](reference/index.html).

## Which price was known at the decision time?

At 14:00:04 an analyst had seen a price of 1.90. A 2.10 update stamped 14:00:03 reached the analyst at 14:00:06. Use the six-message fictional log to find when each price became available. You can run the tutorial in base R or in your browser.

[Open the replay tutorial](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/point-in-time). The tutorial appears in [R Weekly, issue 49 of 2026](https://rweekly.org/2026-W49.html).

## Try a calculation in a fresh R session

Install the dependencies from CRAN and the documented client from the project’s R package repository. The calculation below runs locally once the package is installed.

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
