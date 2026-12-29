# Rebuild what was known at a decision time in base R

At 14:00:04, an analyst records the home team's price as **1.90**. The archive later shows a **2.10** update stamped 14:00:03. Was 1.90 a mistake? Check when the update arrived. The analyst received it at 14:00:06, two seconds after the decision. Giving the analyst 2.10 in a backtest introduces look-ahead bias.

**Try this with a real game.** [Check the two books in a public NBA sample](https://jacobiusmakes.github.io/parlayapi-collections/two-books/?via=r) and click **Check the NBA sample**. Compare the market clock under each pair of prices with the time your browser read the response. If only one book quotes both teams, keep the game in your data and leave the comparison missing. A single snapshot cannot reconstruct earlier quotes. This optional step needs no account or API key.

**Did the price move, or did the order of the teams change?** [Match two samples in R](#compare-two-nba-samples) before comparing the numbers. [Count the quotes you could actually compare](#how-many-quotes-could-you-compare) when a book drops a team from the sample. For a project beyond the public preview, [get a free ParlayAPI key and open the NBA moneyline request](https://parlay-api.com/signup?next=%2Fplayground%3Fsport%3Dbasketball_nba%26markets%3Dh2h%23project&utm_source=github&utm_medium=r_tutorial&utm_campaign=point_in_time_replay&utm_content=nba_capture_project). The examples here work without a key.

**Change the arrival time yourself.** At 14:00:07, would the analyst still see 2.10 if that message arrived two seconds later? [Read the worked R notebook](receipt-delay.ipynb) or [open it in Colab](https://colab.research.google.com/github/JacobiusMakes/parlayapiR/blob/main/tutorials/point-in-time/receipt-delay.ipynb) to edit the delay and replay the decision. The six fictional messages are included.

[Compare the two clocks at eight decision times in your browser][interactive]. The interactive version loads R and Shiny in your browser and uses the six fictional messages below. [Read the twelve-second report](https://jacobiusmakes.github.io/parlayapiR/clock-report/) to see how long the two histories disagreed. It opens without starting R. To reproduce both columns at all eight decision times, [download the report project](https://jacobiusmakes.github.io/parlayapiR/clock-report/project.zip), extract it and run `Rscript replay.R` in that directory with base R.

| Selection | Source updated (UTC) | Received (UTC) | Decimal price |
|---|---|---|---:|
| Home | 14:00:01 | 14:00:02 | 1.90 |
| Away | 14:00:02 | 14:00:03 | 1.80 |
| Home | 14:00:03 | 14:00:06 | 2.10 |
| Home | 14:00:02 | 14:00:07 | 1.85 |
| Home | 14:00:08 | 14:00:09 | Withdrawn |
| Home | 14:00:10 | 14:00:11 | 1.97 |

Three cutoffs show how a research result changes when the backtest treats a source update as immediately available.

| Decision time (UTC) | Received by the analyst | Source clock alone |
|---|---|---|
| 14:00:04 | 1.90 | 2.10 |
| 14:00:08 | 2.10 | Withdrawn |
| 14:00:10 | Withdrawn | 1.97 |

Across [twelve one-second decisions](https://jacobiusmakes.github.io/parlayapiR/two-book-window/), how often could you compare two books on the Owls? Open the worked table and choose a maximum quote age of two, four or five seconds. The downloadable base R project repeats the check on your own log.

The withdrawal took one second to reach the analyst. So did the next quote. Even a message that removes a price can change which decision a backtest would have allowed.

Each selection here belongs to the same fictional event, bookmaker, period and moneyline market. In a real log, identify that entire stream before comparing records. Both clocks in this example share a UTC time base. The receipt timestamp records when the observation became available to this analyst.

[Score two pregame basketball models](https://jacobiusmakes.github.io/parlayapiR/articles/scoring-basketball-forecasts.html) that both picked eight of twelve winners. Download the fictional games and run the same Brier-score comparison on your own saved forecasts in base R. [Redraw the same games for both models](https://github.com/JacobiusMakes/parlayapiR/blob/main/tutorials/forecast-scores/paired-games.ipynb) to see how even identical forecasts can appear to score differently when their slates get separated.

For a worked example with two games between the same teams, try [choosing the right fixture for a two-sided report](../fixture-report/README.md). An editor has several away prices in hand and must decide which one belongs in the report.

To follow new exercises and changes to the tools behind them, [import the sports data reading list](https://jacobiusmakes.github.io/parlayapi-notebooks/sports-data-reading-desk/) or subscribe to [Field Notes alone](https://jacobiusmakes.github.io/parlayapi-notebooks/field-notes.atom.xml).

## Can a five-minute check miss the entire move?

Imagine a separate NBA example. The home team’s decimal moneyline is **1.90** at 6 p.m. The price jumps to **2.10** at 6:07 and returns to **1.90** at 6:09. One collector checks at 6:00, 6:05 and 6:10. Another checks at 6:03, 6:08 and 6:13. Only the second records the higher price. Both used the same number of requests.

| First check | Then every | Saw 2.10? | Estimated credits per month |
| --- | --- | --- | ---: |
| 6:00 | 15 minutes | No | [720](https://jacobiusmakes.github.io/parlayapi-collections/odds-api-cost/?via=r_sampling#schedule-v1/nba/15/6/30/1/h2h) |
| 6:00 | 5 minutes | No | [2,160](https://jacobiusmakes.github.io/parlayapi-collections/odds-api-cost/?via=r_sampling#schedule-v1/nba/5/6/30/1/h2h) |
| 6:03 | 5 minutes | Yes | [2,160](https://jacobiusmakes.github.io/parlayapi-collections/odds-api-cost/?via=r_shift#schedule-v1/nba/5/6/30/1/h2h) |
| 6:00 | 1 minute | Yes | [10,800](https://jacobiusmakes.github.io/parlayapi-collections/odds-api-cost/?via=r_sampling#schedule-v1/nba/1/6/30/1/h2h) |

[Download the base R example](https://raw.githubusercontent.com/JacobiusMakes/parlayapiR/main/tutorials/point-in-time/sampling.R) and run `Rscript sampling.R`. Change `sample_window(5, 3)` to `sample_window(5, 4)`. That moves the middle check to 6:09, just as the price returns to 1.90.

**Try the 6:03 row.** Open its 2,160-credit link and change the first check to 6:04. The collector arrives just as the price drops. The monthly bill stays the same. The replay runs in your browser with JavaScript and makes no odds requests.

Each estimate assumes six hours a night for 30 nights and one billable NBA moneyline call in one US region per check, with no retries. This fictional exercise assumes instant responses. In practice, checking more often can return the same quote.

## Replay a CSV from your own system

[Download the local replay kit](https://github.com/JacobiusMakes/parlayapiR/releases/download/decision-log-kit-v1.2/decision-log-kit.zip). Extract it, open a terminal in the extracted directory and run this command. It uses base R and reads only the local file.

```sh
Rscript replay-log.R example-log.csv 2026-10-01T14:00:06.049Z
```

In this fictional final, North’s last known Owls price is **1.90**. Move the cutoff forward one millisecond to `14:00:06.050Z` on the same date and the delayed **2.10** becomes available. South still has its own **1.95** observation. Redirect stdout to a CSV to save the snapshot.

[See the file format and output states](log-guide.md). For your own log, use the nine columns in [example-log.csv](example-log.csv). Keep event ID, bookmaker, market, period and selection separate. Use `h2h`, decimal prices, and UTC source and receipt timestamps ending in `Z` with up to three fractional digits. Leave the price blank on a withdrawal. The output includes only selections observed by the cutoff. A withdrawn or conflicting selection has an empty price. Receipt times must come from your collector. A file containing only final prices cannot establish arrival history.

[See which selections changed between two deadlines](https://jacobiusmakes.github.io/parlayapiR/decision-changes/). In the worked report, one millisecond changes North’s Owls price from 1.90 to 2.10 while two other quotes stay put. Download the project there to generate an HTML comparison from your own CSV with base R.

## Compare two books at the same deadline

[Run the two-book replay](compare-books.md) on the same fictional final. At 14:00:06.049 South leads with 1.95. One millisecond later North leads with 2.10. Tighten the source-age limit or move past the withdrawal to see when a comparison becomes unavailable.

## Watch two plausible shortcuts fail

Save [replay.R](https://raw.githubusercontent.com/JacobiusMakes/parlayapiR/main/tutorials/point-in-time/replay.R), start R in that directory, and run these lines. Filtering on source time alone makes the delayed update visible too early.

```r
source("replay.R")
log <- example_log()
home <- log[log$stream == "home", ]
cutoff <- example_start() + 4
early <- home[home$updated <= cutoff, ]
early$price[which.max(early$updated)]  # 2.10
quote_at(log, "home", cutoff)$price   # 1.90
```

Now move to 14:00:07. The newest arrival contains the older 1.85 price. Picking the last message received would roll the quote backward.

```r
cutoff <- example_start() + 7
arrived <- home[home$received <= cutoff, ]
arrived$price[which.max(arrived$received)]  # 1.85
quote_at(log, "home", cutoff)$price         # 2.10
```

## Choose the games your backtest counts

Once you have matched prices at the cutoff, check which games survive the outcome join. [Rebuild the 2025 NFL kicker sample in base R](../nfl-kicker-joins/README.md). The Raiders won their finale 14–12, yet neither team appears in a table of players who attempted an extra point.

## Apply the two clocks in order

1. Keep messages for the selection whose receipt time is at or before the decision. If the set is empty, return `unseen`.
2. Among those messages, select the greatest source update time. Identical observations at that timestamp agree. If their state or price differs, return `conflict` with an unknown price. A feed with an authoritative revision sequence can resolve some of these ties.
3. Preserve withdrawals. At 14:00:09 the latest known state is `withdrawn`. Carrying the last numeric price across that gap would invent a quote. The new 1.97 observation becomes available at 14:00:11.

The same pattern applies to delayed sensor readings and corrections to operational reports. It depends on keeping the arrival history. A final snapshot with one timestamp per row cannot tell you when your own system first saw each revision.

## Check your implementation

Download [test_replay.R](test_replay.R) alongside the script, then run `Rscript test_replay.R` from that directory. The tests shuffle arrival order, append a conflicting observation, replay an exact cutoff and verify that a delayed message cannot reopen a withdrawn quote. Missing clock values and receipt times before the source update raise an error under the example’s clock assumptions.

## Capture the first observation of a real NBA preview

In the [browser R console][capture-browser], press **Run** to load the parser and request one preview. To run the same capture locally, [download capture-preview.R](https://raw.githubusercontent.com/JacobiusMakes/parlayapiR/main/tutorials/point-in-time/capture-preview.R) into your working directory. With `jsonlite` installed, run:

```r
source("capture-preview.R")
snapshot <- capture_nba_preview()
snapshot$events_returned
first_moneyline_quote(snapshot)
```

That call downloads one public NBA sample and records your UTC clock when the download finishes. It needs no key. The last line inspects the saved response without another request. It shows the first identifiable priced team, with separate fields for the market update, the bookmaker update and local receipt. A missing update prints as `NA`. A successful zero-event board has a count of zero. A nonempty board can still return `NULL` from the quote helper if it has no usable moneyline selection.

Use `snapshot$board` to inspect the original parsed fields. A single observation gives you a starting record. Measuring a change requires another observation of the same selection. If the request fails or is rate limited, leave the count unknown and respect any retry instructions.

### Compare two NBA samples

Suppose the first row in your first download is Owls at −120. Later the first row says Vale at +110. Those are two teams. To compare the Owls, look up the same game, bookmaker and team in both downloads.

In a local R session, keep `snapshot` from the previous step. [Save compare-previews.R](https://raw.githubusercontent.com/JacobiusMakes/parlayapiR/main/tutorials/point-in-time/compare-previews.R) alongside `capture-preview.R`. When you want a second observation, run this block once. It makes one additional public request.

```r
source("compare-previews.R")
second <- capture_nba_preview()
pairs <- compare_previews(snapshot, second)
if (is.null(pairs)) {
  message("No unique matching quotes. The price comparison is unknown.")
} else {
  print(pairs[c("event_id", "book", "team", "price_first", "price_second", "prices_differ")])
}
```

If the Owls now show −130 at the same book for the same game, `prices_differ` is true for that row. The example prices are fictional. The helper joins NBA moneylines by event ID, both team names, book and selected team. It skips duplicate or unpriced selections. Missing rows do not prove a withdrawal.

Use `received_first` and `received_second` for your two download times. The `market_time_raw` columns preserve the supplied market clocks when available. Two observations cannot tell you when a price moved or whether it moved and came back. The preview does not establish settlement rules or a specific period.

### Can a team stay at the same price and still trigger an alert?

Keep Anaheim at -250 and change only Colorado. A price alert on Anaheim
should stay quiet. An alert on Anaheim's share of the two implied
probabilities can still fire. Store each complete market together so you
can tell the two alerts apart.

[Run the hockey and three-way football examples in R](https://jacobiusmakes.github.io/parlayapiR/#how-can-a-probability-move-while-the-price-stands-still).
The examples use two saved starting markets and two hypothetical changes.
You can change one price at a time in English, French, Spanish or Portuguese.

### How many quotes could you compare?

Imagine your first NBA download has three quotes. In the second, one
price changes, one team goes from +100 to −100 and one quote is missing.
Did two prices change? Both versions of even money return $200 including
the stake on a winning $100 bet. Only one payout changed.

Run this fictional example with the two R files above in your working
directory. It works offline with base R.

```r
source("capture-preview.R")
source("compare-previews.R")

demo <- function(stamp, north, south) {
  book <- function(key, prices) {
    sides <- lapply(names(prices), function(team) {
      list(name = team, price = prices[[team]])
    })
    list(key = key, markets = list(list(key = "h2h", outcomes = sides)))
  }
  game <- list(id = "demo", sport_key = "basketball_nba",
               home_team = "Owls", away_team = "Vale",
               bookmakers = list(book("north", north), book("south", south)))
  preview_record(list(sport_key = "basketball_nba", events_returned = 1L,
                      events = list(game)), stamp)
}

a <- demo("2026-12-01T18:00:00.000Z", c(Owls = -120, Vale = 100), c(Owls = -115))
b <- demo("2026-12-01T18:02:00.000Z", c(Vale = -100, Owls = -130), numeric())
report <- compare_previews(a, b, keep_unmatched = TRUE)
print(report[c("book", "team", "price_first", "price_second", "prices_differ")])
table(report$prices_differ, useNA = "always")
```

At north, the Owls changed price and Vale stayed at even money.
At south, the Owls comparison is unknown. Report **one change in two
comparable quotes**, with **two of three** covered. A missing reply or
failed download gives you no second sample to compare.

Use `keep_unmatched = TRUE` on your own snapshots to retain every selection
with a unique usable price in at least one. A missing, duplicate or invalid
price on the other side leaves the comparison as `NA`. This measures overlap
within the samples. It can't tell you how many books were missing from both.

**Budget the observation pair.** For a regular project, use the authenticated
US NBA moneyline board. One league request per check can cover multiple teams.
At one credit per request, six hours a night for 30 nights gives you two choices:

- Take one snapshot every 15 minutes and compare neighbors within each night.
  That's 24 checks and 23 comparisons per night, or 720 credits a month.
  [Free includes 1,000 monthly credits](https://parlay-api.com/signup?utm_source=github&utm_medium=r_tutorial&utm_campaign=r_quote_overlap&utm_content=neighbors).
- Want to compare 6:00 with 6:02, then 6:15 with 6:17? Add a second check
  two minutes into each 15-minute window. That's 48 checks and 24 pairs
  per night, or 1,440 credits a month.
  [Starter includes 20,000 credits for $5 monthly](https://parlay-api.com/signup?tier=starter&billing_interval=month&utm_source=github&utm_medium=r_tutorial&utm_campaign=r_quote_overlap&utm_content=paired).

These counts assume a single region and market with no retries. A scheduled
pair can still have zero comparable prices. The helper above reads public
preview records. For a private project, [start with one authenticated R request](../../README.md#going-live)
and check the response shape and odds format before adapting your code.
[See current plans](https://parlay-api.com/pricing) or [review your billing](https://parlay-api.com/dashboard/billing).

### Replay the exact moment your sample arrived

[Download the replay kit with the preview adapter](https://github.com/JacobiusMakes/parlayapiR/releases/download/decision-log-kit-v1.2/decision-log-kit.zip) and extract the files together. From that directory, use the same `snapshot` you captured above. These steps make no further API calls.

```r
source("replay.R")
source("replay-log.R")
row <- preview_log_row(first_moneyline_quote(snapshot))
local_log <- tempfile(fileext = ".csv")
write.csv(row, local_log, row.names = FALSE)
before <- utc_text(parse_utc(row$received_utc) - 0.001)
replay_file(local_log, before)           # zero rows
replay_file(local_log, row$received_utc) # one quoted selection
```

The output preserves the event, bookmaker, team and receipt time. It converts the American price to decimal and uses the market update clock. If that clock is missing, the adapter stops. The preview does not identify the period or settlement rule, so its rows use the separate label `nba_preview_unspecified`. Keep them apart from observations whose period or overtime rule you have verified. One sample establishes one observation.

For a larger integration, [read the authenticated request examples](https://parlay-api.com/docs?utm_source=github&utm_medium=r_tutorial&utm_campaign=point_in_time_replay&utm_content=first_observation).

To repeat this replay on a real feed, save each quote's source time and the time your application received it. The R client's [historical odds lookup](https://jacobiusmakes.github.io/parlayapiR/reference/pa_historical.html) returns available archived odds for a UTC game date. Supplying 14:00:04 to that lookup cannot reconstruct the 1.90 price the analyst had received by then.

For work with a real feed, record the two timestamp definitions and the selection identifiers in the [ParlayAPI evaluation lab](https://parlay-api.com/tools/evaluation-lab?utm_source=github&utm_medium=r_tutorial&utm_campaign=point_in_time_replay). ParlayAPI maintains this tutorial. The six teaching messages are fictional. The optional capture reads the public NBA preview.

[interactive]: https://shinylive.io/r/app/#code=NobwRAdghgtgpmAXGKAHVA6ASmANGAYwHsIAXOMpMAGwEsAjAJykYE8AKAZwAtaJWAlAB0InIgFdGBOOyFhGcVNSitsc3AAJqRAlGoaAvBoAqWAKoBRYRBHaA5hoA8AWg1wAHrCVwA%2BvfbW4rROrgBm1EEAJgAKUHYyIhoapHGcACQwUHxcpKzUcIYacpnuzgDutJGk3IgALAAcCjAA3JmMdnyIAExNGlDipETNqFCRkXx2iAAMGgCMTeqJSRrcs7JgAOq8BNwaAI7iROQro32MjLQAbnCRAPxyArhLSajrAIIaobQEpLQkehp6FBOABrOCkIHUfR2WAFbjAjScWjufaHY7wTicOJwTgYDTRb4gvoaSJwAi0JEkZK0eDJIgaYgwEYKZLcOFEWmoC7SVkFKDQaisTikE6RDQKaRXG4aCrVXkaLnfPmAqAEEHkYUyiTUMXApF2CAacRIiAOMSSHm-DEpJmcPraCBwDAPJ6G5bMcZEABCA0GonWnDJJEi6iKYAAImSKX9DVaCuwzMYAMLCPDPZYZzNJHZEJV2oyB0gAOVhnHYBHYU00tU0ADZNAB2TT1TQATk0syrc1mj3TWf7A8HL2B5Cm61mtWmU0QoYrcimU1D89qS7AU1rq6mDc39U3rdXnYPsweAl7bqHmcD%2BR%2B0qMNY0fDojsKpksZ4zKTs6XGl3YAAMWFoKBnDoa4-0KORUCIOhyFDACLmAqBBhgb5wKMORSEYcQ4EWc9lnCKIsCIMpZDwjNiAiGAIHYesVi6dYsDJOApTFehWHlfk9CFUgXQVHJGBIOx2HIdxSAAeQGVABnWflODKOBGFDR8%2BAKIxXysU9337CjxComjNG4ei5AAZQkKQCgIbQ1XtEgcLAR4%2BOFATTWEjxxMk6S5HNcyfFk%2BTFLwB8ICfVSTHMDTTz7DRrAzLSXlc0SJNIKTSHWDwlE434SCU4KVJfcLT1dDNuAAZnWABZHEsXiO0JWY65WPY6oClJclKVjGk7Li5JUjSH8cjyUK5CIa5GHCYjnHcRB%2BkGVooFKCoqhqTspgAUlDAT8gg%2BQ4A6bK0zIgd4KAkCoHoOBqDQsNGMlBrUSOAoMWqnFQxSeg%2BFJFF0LXXCLySN78iSlKZPOK49E4E8iuWV45GMNhWQpGVaDlfk%2Bh%2BcQARheA8V%2BzMoHWABJURUDJEVmoVcR6DoAgNCLL0Pi5OBLloOAylxrNuAUUJtu4Uhks4RAAHpBeZZRWGcNBaAwRlBcw1hbgGGAfG86QDB4Pg8ilAAyRWfHgcZdIMRgfFIAYiAQ6gddIJXdCZLIDSNnxLJ0EEnY5ZkKX2qGsxSdpwW2nwqf5EENou7aICIIgScdRgNAjrmFIUALuqSOQ%2BggMUJXNsUyjZQ1WDMhk6AoEU6qlO1yYUTgoNEJ0TDZDQ2jBMnOuFLwgvlKua8DB87SgRFFBYJCCiIehA0YS4kJjZ17KWaxrHH0aQk%2BcQIB%2BGN2D4FLNAkZKBk0QNMRjAQNBAJYCDN0JuZccU4FVX5rnYDwvHyZXfdSk%2BAGo%2BlxPhyHiRgm8IApTSIGYgGdIpunGNXMWPgDgPWXqEVe68SDsAEmUE%2BZ88JyWRjsNBxFQEpHIN7ZY8DyBigLIqMgoR1irQwF0bmrUaR6A2gQxU0gU5GlrhQbaRZ6RkIKKwcE7Nliym4JEZgZRDTfQ2MjcRkibAHSzOA8I3wRTfSTCQVR69TSNyqtiCGYB0wxQ0AAXyWLvEBfkFLLwUBnBSxg3LsGgRlVgcC0QyAEb5VK9hNByG4ByOymgL6DCvgETSFiPKkFAWZaQvlRD%2BVsRQUkjBHGiWcRSVx7iHrsC8UhdgviwwBPgLOS%2BNCHLO2st9cQqBIjDxDPZSBSRLEDDSOlZQ0AsqGhvnYlJaTUpYIzDg0geCt6tLAcGEhqcfpgG2sYBu9gGQkBSHwO0yhyCxwEbiWmtlRRnAuHdXOPDqiIyYe1GUCJMikhnlMsMK5ZnfXmQULoGBOxGlqcPC5doCAKHqX0EUE4pzTBKniAmIoWAHJxMkMo9IJkZz7qEDZCM7RnOniI6ZG4HlhieRoF5byal1OOBC8ubhPA-EFP8%2BUISiBX3TmKRGEcyhuDoB0KmTp0Vhm3FiuQHxSRi2lLMDA9QACsejMTYg0AAK2NOC0GDVQWkDtCrAoBLPmI2gik1kqNyZ4pmKq8gNyopyF3NysAOLlWIhtCTXUSNqgSKgGUAESE5iTgXNMeoeIcWcUFJqYUtAoSIgdbi15eqyD%2BvlE9CVxK7q7LhWKdZClDWHTkPuU15rYkFDERI1m8oBF4iTBC1gExg1vNCObR1jAc7anpRAa4ZB059Env6s6W12HsqUZmOQh400NwtW3Jk0p%2B6OiZYK1sDZ7pEoBa66cnZPUN29dxS1-r9BYiZf3LNkiASr1%2BPoQFbrZiCo5V248PaCgWopJwbCNrh0Tr5Iimx5MN0Or0DPYxSxTEmJadE6N4Mkn2NSS2mQgz3TETtDfewwB7BpDLndRwRhqVhIcgAXXTISqAGBQjMHgOwYyF1SYxkKOg9ITk74wFuYOMwHzyGFDLYwTIqUiNpH1TcPxYBVoAAlECrXKlx4yr0ABe21ExJhdFFQcN16q3k%2BObej%2BCyjpBgyxsMHGuM8dWnxwKpBBPfWE6Jw6g5jJENCoxtuxD8TcmM6BtIbaTGmM0OMDoirChdE0NAbagAUAgeCIcxoheD8DeOgdgQQD4KVGtYPAYBcgkyoCJUgYA7PgGgPAKgChXHYAi%2BA8glBkAAGINAfBI7AB8pIw1fChbsr4olJBwE0PQSOIJMhgkYJoJu4JNAkwuEQXUGcB7Xi6c6CAeW3gBtHovKeJA7R8GRaSl%2BfIWR8DreQz1rczgFGEwN5%2BTJX5t0YCKG%2BSC15dICD-DA0QxLGQJgADR%2BOsLoUwui1mcJ2ZwUxZguqBQuATQnkxeZsI6TwW3fCLP28go7mClikBmDfTb3g34sA-ksNDGGsMJGwZhUjhQ5xgGKUEsMz7WCrhx4TwJxOSmBX8ST%2ByJDmMUOSDMb%2BFZZiaBcxoEqzPmwdimN1RTtPIcaAZ%2BwFnbONC0SbBods3ZuqmdCljgRDTWNy9XIr8nYBlesafVIpXHiGndTbZj9go6uyCvqF2XVHYhXCs0EWN4PhfnUB8ObsdUvMITE4G8TgAAxe%2B5t8waA928AAMsZCwc9vMiBEHkvbYRQcb0KYVsjDIynBKskSeD6weerhpyeU%2B58U-L3ozsDALAhKVJBCY4UUdaChAjqlCkGAkeYdhAUogdhOFZj0NQcsAZ0ewEz1Rm4q4M8q%2Bl6uNtDwNCrT4KtOOpZm%2Bt7b5mOvOwh43kAfHhy%2BRTTVH4qRk%2BBgjCzAD5oAAhHX6AO-YAOQgPx5fa%2Be8wAXxmPgbILiKvLEnsMZ2LvXZ4lTrQFA7Bt8ENQg98D8j9e4MM%2BBkYZBgDH9lhn8FJkYywoMadWMv8rsfheIEDX9kCW9oMmIWI0DzsMDf84CkgO9N5cQvgIBoC58mN%2B9IhCp7RO869qDaCoMedCoxM8YoQ6CecNAAA%2BIwFAhghyY-fkVga3Og9fcjHgzva-W-aQ%2B-JgigqDaXCfKfBkdYNXMMDXRRLg-TRfXECAXSRAisKDGzExOXZeNQozQwb6ZXJYCvVAKvGvdgCg1gqA8gOgttYAOXJDE%2BLWLQPA3w-wwQuYMg5gygjAc-CwizYAY-fwiJP7JIEERlbpVwCDWw35GAewy1HIjQIIiDYAUvJDJDJweDD-ezASVAQof3IPCwFDN0KucQagKPEkJCdDRvbDePQoePYJMpTHD-dQ6pbhRRWQv6ZYGnQoYEU7Ygn-dga3W3O%2Be3HeC4DoaRMMWYMdKYF7WYPYr7HTH7KnbgyYl4CzQoJYu3B3fI13d3L3H4H3OowPYPExKvDQdgY-CAdBdgNI4iCAU8W%2BU2RgaiFoto6wJYME6JaYm%2BEoX49I%2BgwlG4ExBNTUG%2BP4qRYADEiAREv5ffW%2BS9No3E8hTQaoqOZ4hopopIaXMDVwVeWgA4GQVE0gEo7vYeUfCzB4AIpYd49gb44iHIYeTgE%2BAQuYAPcHPCKEwhT5G%2BOQFRamX-dMBQYE0EnEVo0gWzSEtUok9Qm%2BGk6U2CZo7U6JPXPUozdIMfI0wkniCAHzEQXkzgIUGI7omQUAjQKYcUnPN0YHVwGHV%2BfwExVLMWGwtAJQDgCsLse8UXNsDsHsTQA7FBaiYUr0jMSPOfVjInQKP03wHbD%2BfnREWzExKhVKSIIgaWCgxgd6DOTQIMlQBydBGI0sCk14sPCACLKLBAZAWLeLJDIAA

[capture-browser]: https://webr.r-wasm.org/latest/#code=eJyVVmtv2zYU%2FSuMVhcyoNhJh30x6gHZ0GEbshTIY8AWBQIt0RVniVRJKrbb5r%2FvXj5kSTGSLR8ciTy8j3PPvdT910jQmkWLKKeNaRU7bRR75Gw7u46SqKGmhK15KWs237JV1mqm5seQhu0MIAGjFgsutKFVFafRP1qKihuWRtNUpOI7ciNblTNiSq7JmleMcEGuE3hngqhWEC1oo0tpyPtT4v1kYkUz7yueztDKbckIGN4TwcxWqg1R7HPLtEFrYIqwHa0bNA5OpLJLTbuqeA4%2BH9kpe2TCkBB%2BKo44Qv%2FrVuSGSxFPyddUEMLXJD5BT1yxKyBNNzRngyQTApvMQGBLcnt992HqTxKijWwA%2BptjhoQjZMUgQIapCy4%2BuUhDXMgZIU%2F4s5LFHkMyrG6Qthh%2FgHLwk0YztObRUszYjpu4BfNiE%2BO5qd0Av6bVaKM1vNKLRSG3opK0mFl7aVQa0%2BjFfN5QVdH9KW34LJf1%2FPF8btR%2BvqJ6w8wKYkeW5rIoNKTrcnvxDyNISC0LZmPdrjqWAkdoRLGcQWWKrDW5pV6qmpr4Zq9nhtcsniZwdvLX6aQ%2BnRS3k18Xkz8Wk4833%2F%2BN1swXa%2Fru9mdPgi0UL6DIPKdV7FJPyNkl1MMXAhUUGCBrChQUMysrp41ctvAL8mnFRgAsFGMlqSowwFDAxWKtZP37zcer2GWqOSiPr%2Fd%2FstyA9Jbkl4vLG5ekL2wGyUpVxNZWMkgdYE%2FYJ0PkQIvHTjmRCcTZ7fv7NLJ5aLAAyhasSKOHBwS55SPIABhx16F0I5XJNmyPQKzGUBHAD%2Fn2LejhhOtZxbWJnW3csmuihamA80aHnfEp0dZM8TwW9kzFxCdT4svJkpxfBjNrLoB6hwmHBUI8vudVkB%2FJD%2BMu%2FLBroDqssO129dNFqAzZclMSKgYiAB3mJfYmB96oUnQ%2F6Eyb5kC%2By0FxEjKqBOyLxAtp6f6Hsq%2B50iarpWB76F6WfW4ljIh%2B9cN49BlpKBFVGQ7fAWzXZYzlBMbykioKKSvcevs2EAUvS0ssLFn2qd8XX%2FBEbBSvtxrWoE47wioNdF1knbGsYwGnrKMdR3CI8o3N7k0oRy%2BkoUC8PjrR2cX%2FJropXAE74w3bTulxcjDEbQNMHc4wWtsWyOOjYLztMgTZM8lxi3RL9wfQdMA20MgLmxQV%2B6uL2Dq07%2Fbp%2FvwBaXfP7x76KVgeV1JukMbOFy7UdMOU7dKOyBGViLJOXAT9qHELDXkmpwPavNeaKqAW%2FQa0Wxn7HHl1oHEF3WrPJRavfFeOKtY5l9ApwDp6Pxz1i88DGIXgcc8su0qPNeHR6AAnUU8X7q%2BB8WObrge0a2FCDmKwHiZcTLyqukHnxpg92B9lfiGMs%2FEF2ptuh6N0pcPbe3J%2BdvY8Tzdb4oIaOlsryMrpNOM4YniRkE5BduQMxJB4xu0dakv0yrUeauUUnBBqU6Uic8wtHYOvGHE%2Bs7aBmGFQKrqFg%2F0yHWRQUR2AriFftozpvWA3ZP8%2FrSr42pNCs2w06rtRN7iQe4J6Co%2F%2B4ambmVd3l5d%2B8L%2F61YvfqAZuLrys%2FBUe7pMFfgJ1YYwuG2y7NHUfh1AWYeKjd8zhXgFc9PTwL8B787g%3D&jz
