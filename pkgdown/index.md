# Working with sports odds in R

Start with a reproducible example or look up the inputs and return value of a function in the [R package reference](reference/index.html).

## Which price was known at the decision time?

At 14:00:04 an analyst had seen a price of 1.90. A 2.10 update stamped 14:00:03 reached the analyst at 14:00:06. Use the six-message fictional log to find when each price became available. You can run the tutorial in base R or in your browser.

[Open the replay tutorial](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/point-in-time). The tutorial appears in [R Weekly, issue 49 of 2026](https://rweekly.org/2026-W49.html).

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
