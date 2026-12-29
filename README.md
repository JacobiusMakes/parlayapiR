# parlayapiR

<!-- badges: start -->
[![R-CMD-check](https://github.com/JacobiusMakes/parlayapiR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/JacobiusMakes/parlayapiR/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

R client for [ParlayAPI](https://parlay-api.com), a sports
odds API with about 30 sportsbooks, exchanges and fantasy apps, player props
and historical endpoints. Free 1,000 credits a month, no card. Starter is $5 a month for 20,000 credits ([all plans](https://parlay-api.com/pricing)). Availability varies by sport, bookmaker, market, date and
account access. The package provides HTTP clients and local calculations
for devigging and Kelly sizing; those calculations depend on their inputs
and do not establish a profitable betting strategy.

[Browse the searchable R function reference](https://jacobiusmakes.github.io/parlayapiR/reference/index.html) for package arguments, return values and examples.

Try a fictional board with `pa_odds("nba", sandbox = TRUE)`. The sandbox
also provides sports, scores and player props. Price calculations run locally.
For historical odds or closing lines, check your account’s archive access
and the request cost before using your key.

Building an NBA dashboard? [Use one odds call for three charts](#going-live)
and compare the monthly cost of refreshing every minute or every 15 minutes.

[Why did my alert fire if the Ducks stayed at -250?](#how-can-a-probability-move-while-the-price-stands-still)
Replay one hockey and one football market without a key.

## First result, no key

```r
install.packages("parlayapiR",
  repos = c("https://community.r-multiverse.org", "https://cloud.r-project.org"))
events <- parlayapiR::pa_odds("nba", markets = "h2h", sandbox = TRUE)
events$home_team   # fictional sandbox games
```

On Windows and macOS, a current R installs ready-built packages. On Linux, R builds them from source and needs the libcurl and OpenSSL development packages. [Installation](#installation) has the other ways to install.

More calls are in the [quickstart](#quickstart-no-key-needed).

## Start with an offline tutorial

[Rebuild what was known at a decision time](tutorials/point-in-time/README.md)
compares the price a backtest would assign with the quote the analyst had received.
Try eight cutoffs in your browser, inspect the [illustrated timeline](https://jacobiusmakes.github.io/parlayapi-notebooks/point-in-time-replay/#compare-eight-decision-times), or run the fictional replay offline.
For two bookmakers, [compare the recorded prices at one cutoff](https://github.com/JacobiusMakes/parlayapiR/blob/main/tutorials/point-in-time/compare-books.md) and see when a withdrawal or a source-age limit rules out the comparison.

[Score two pregame basketball models](https://jacobiusmakes.github.io/parlayapiR/articles/scoring-basketball-forecasts.html) that both picked eight of twelve winners. Download the fictional games and run the same Brier-score comparison on your own saved forecasts in base R.

[Match games across two sports APIs](https://jacobiusmakes.github.io/parlayapi-notebooks/match-games/) before joining odds in R. Try the fictional college basketball schedules, change the time window and download the candidate pairs as JSON. Both schedules stay in your browser.

[Choose the right fixture for a two-sided report](tutorials/fixture-report/README.md)
uses two games between the same teams. Download the base-R exercise to see
which away price the editor could publish at each deadline.

[Prevent accidental many-to-many joins in R](tutorials/quote-joins/README.md)
uses synthetic quotes to show why event, period, outcome and handicap line
belong in a comparison key. Run it with base R, no packages or API key.

Featured as a Highlight in [R Weekly 2026-W38](https://rweekly.org/2026-W38.html).
The tutorial includes a next step for checking your own books, markets and
request budget before selecting a paid plan.

[Where did 49 NFL team-games go?](https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/nfl-kicker-joins) Compare two ways of counting teams that made an extra point. The offline RStudio project includes the 2025 game and kicker tables.

## Plan the first private request

Use the free [API workload planner](https://parlay-api.com/tools/api-workload?utm_source=github&utm_medium=r_readme&utm_campaign=request-planning)
to record active time, refresh interval, required endpoints and pages, separately
polled sports and active days. It needs no key and makes no API request. Leave
credit cost unknown until you verify the cost for your exact request shape.

For several request shapes with different or unknown unit costs, use the
[offline request-budget kit](https://github.com/JacobiusMakes/parlayapi-notebooks/tree/main/labs/request-budget).
It includes a CSV template, exact JSON export and a self-contained notebook
for Python 3.9 or later. Unpriced work keeps the total credit estimate unknown.

## Installation

The released package is available from [R-multiverse Community](https://community.r-multiverse.org/parlayapiR). In R, install it and check one American price locally:

```r
install.packages(
  "parlayapiR",
  repos = c(Community = "https://community.r-multiverse.org",
            CRAN = "https://cloud.r-project.org")
)
packageVersion("parlayapiR")
parlayapiR::pa_american_to_decimal(150)
# 2.5
```

The calculation uses no API key or sports data request. You can also use the maintainer's package repository. It holds the source package only, so install the two dependencies first:

```r
install.packages(c("httr2", "jsonlite"), repos = "https://cloud.r-project.org")
install.packages("parlayapiR", repos = "https://jacobiusmakes.github.io/parlayapiR/r",
                 type = "source")
packageVersion("parlayapiR")
```

This repository supports R 4.1 or later. For development builds, use `pak::pak("JacobiusMakes/parlayapiR")`. The [CRAN submission notes](CRAN.md) track the separate CRAN process.

### Try the package in a browser

Open the [webR console](https://webr.r-wasm.org/latest/) and paste the following. The first line downloads the community WebAssembly package and its dependencies into the browser session. The second runs locally.

```r
webr::install("parlayapiR", repos = c("https://community.r-multiverse.org", "https://repo.r-wasm.org"))
parlayapiR::pa_american_to_decimal(150)
# 2.5
```

## Inspect a completed score

Use the [documented R package](https://jacobiusmakes.github.io/parlayapiR/) for this keyless example. The sandbox returns fictional NBA events with team names, scores and a completion flag.

```r
games <- parlayapiR::pa_scores("basketball_nba", sandbox = TRUE)
finals <- games[games$completed %in% TRUE, ]
if (nrow(finals)) finals$scores[[1]]
```

## Quickstart, no key needed

These examples list fictional sports and inspect game odds and player props
from the keyless sandbox.

```r
library(parlayapiR)

pa_sports(sandbox = TRUE)

# Short league names work too, including nba, nfl, mlb, nhl and epl.
events <- pa_odds("nba", markets = "h2h", sandbox = TRUE)
events$home_team

props <- pa_props("basketball_nba", sandbox = TRUE)
head(props[, c("bookmaker", "player", "market_key", "line",
               "over_price", "under_price")])
```

The math functions never touch the network at all:

```r
# Remove the bookmaker margin from a -110 / -110 market
# Both sides of one fictional two-way market quoted by the same book
100 * pa_hold(c(-110, -110), odds_format = "american")
#> [1] 4.761905
pa_devig(c(-110, -110), odds_format = "american")
#>     implied fair_prob fair_decimal
#> 1 0.5238095       0.5            2
#> 2 0.5238095       0.5            2

# Three-way market, power method (shrinks long shots harder)
pa_devig(c(2.45, 3.40, 3.10), method = "power")

# Kelly stake: 55% win probability at +110, quarter Kelly, 1000 bankroll
pa_kelly(0.55, +110, odds_format = "american", fraction = 0.25,
         bankroll = 1000)
```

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

* [NHL in Canada](https://parlay-api.com/tools/nhl-odds-canada?utm_source=r_package&utm_medium=lesson&utm_campaign=r_move_nhl_ca) · Set Colorado to +220 and leave Anaheim alone.
* [LNH au Canada](https://parlay-api.com/tools/cotes-lnh?utm_source=r_package&utm_medium=lesson&utm_campaign=r_move_lnh_ca) · Passez la cote du Colorado à +220. Que devient la probabilité des Ducks?
* [Fútbol en español](https://parlay-api.com/tools/cuotas-futbol-1x2?utm_source=r_package&utm_medium=lesson&utm_campaign=r_move_futbol_es) · Cambia solo la cuota del empate a +250 y fíjate en el Everton.
* [Futebol em português](https://parlay-api.com/tools/odds-futebol-1x2?utm_source=r_package&utm_medium=lesson&utm_campaign=r_move_futebol_br) · Troque só a odd do empate para +250 e confira a porcentagem do Everton.

One standard pregame odds request for one league, one market and one
region covers all available outcomes in that response. A three-way result
still costs one credit. Checking every five minutes for four hours on 20
days uses 960 credits, within Free. Every minute uses 4,800, within Starter.
Budget separately for another league, retries and other requests.

## Going live

### What does an NBA odds dashboard cost to run?

Three charts can use the same NBA board. If each chart fetches its own copy
every minute for six hours a day, that's 32,400 requests in 30 days. Fetch
once per minute and pass the result to all three charts and it's 10,800.
Both schedules show the same number of snapshots per chart.

For pregame moneylines (`h2h`) in one region (`us`), budget one credit per
billable request. [Open this one-minute schedule in the plan calculator](https://parlay-api.com/playground?sport=basketball_nba&markets=h2h&interval=1&hours=6&days=30&live=0&utm_source=github&utm_medium=r_readme&utm_campaign=r_first_poll&utm_content=nba_moneyline#plan)
to check Starter monthly or change the interval to 15 minutes for 720 credits,
within Free. The calculator makes no odds requests. Allow for retries, other
jobs and any additional server processes fetching their own copies.

### Try one private request from R

After the sandbox example works, [create a free account](https://parlay-api.com/signup?utm_source=github&utm_medium=sdk_readme&utm_campaign=r_first_request)
and set `PARLAY_API_KEY` in your private user-level `~/.Renviron`. Restart R
and load `library(parlayapiR)`. Keep the key out of notebooks and source control.
The block below makes one client call, even if your session was in sandbox
mode. The client can retry a transient failure.

```r
board <- NULL
board <- local({
  if (!nzchar(trimws(Sys.getenv("PARLAY_API_KEY")))) {
    stop("Set PARLAY_API_KEY in ~/.Renviron and restart R.")
  }
  x <- pa_odds("basketball_nba", regions = "us", markets = "h2h",
               sandbox = FALSE)
  if (identical(x, list())) {
    message("No matching pregame events in this response.")
  } else if (is.data.frame(x) && nrow(x) > 0 &&
             all(c("away_team", "home_team", "bookmakers") %in% names(x))) {
    print(head(x[c("away_team", "home_team")], 3))
  } else {
    stop("Unexpected odds response. Check the structure before plotting.")
  }
  x
})
```

Use `board` for each chart. An event in the table doesn't guarantee your
book quoted both teams. If the table has rows, inspect
`board$bookmakers[[1]]` for the first event before plotting prices.
Props and closing lines use separate requests
with their own costs and access rules. `pa_odds()` lists games that have not
started. When it or `pa_props()` comes back empty, the development version
says so in a message. When your credits run out, the call stops with an error
that shows the service's reason and reset date. Check [current plans and credit allowances](https://parlay-api.com/pricing?utm_source=github&utm_medium=sdk_readme&utm_campaign=r_first_request)
before adding them.

### Look up a game date

Start with the [free archive lookup](https://parlay-api.com/historical-coverage) for your sport and source. The earliest and latest dates can have gaps between them. Choose a UTC game date inside your plan's lookback: 48 hours on Free, 7 days on Starter, longer on [larger plans](https://parlay-api.com/pricing). This moneyline request costs 10 credits. A lookup that returns no events costs nothing.

```r
# Yesterday (UTC) is inside every plan's lookback, Free included.
yesterday <- format(Sys.time() - 86400, "%Y-%m-%d", tz = "UTC")
games <- pa_historical("basketball_nba", date = yesterday,
                       regions = "us", markets = "h2h")
```

Passing a timestamp still selects its first ten characters for the game-date lookup. For example, `2026-11-29T23:30:00-05:00` falls on November 30 UTC. Pass `"2026-11-30"` if that is the game date you intend. To replay the price your system saw at a particular time, retain timestamped quote arrivals as shown in the [decision-time tutorial](tutorials/point-in-time/README.md).

## Functions

| Function | What it does |
|---|---|
| `pa_sports()` | List available sports |
| `pa_odds()` | Game odds across books, The Odds API v4 event shape |
| `pa_props()` | Player props as a flat over/under quote table |
| `pa_historical()` | Available archived game odds for a UTC game date |
| `pa_closing_odds()` | Historical closing lines, including prop closes |
| `pa_hold()` | Calculate quoted overround for one complete market |
| `pa_devig()` | Remove the vig: multiplicative, additive, or power |
| `pa_kelly()` | Kelly criterion stake sizing (vectorized, clamped at 0) |
| `pa_implied_prob()`, `pa_american_to_decimal()`, `pa_decimal_to_american()` | Odds conversions |
| `pa_auth()`, `pa_sandbox()` | Key management and sandbox toggle |

[Compare two fictional basketball books in R](https://community.r-multiverse.org/parlayapiR/doc/line-shopping-and-devigging.html). The Comets are −110 at North and +105 at South. Use the four moneyline quotes bundled with the package to find the best price for each team, then see how changing your win estimate from 50% to 48% changes the expected return. The exercise runs offline after installation. The last section includes an optional, metered request for current NBA odds.

To open the vignette from an installed copy of version 0.1.8 or later:

```r
vignette("line-shopping-and-devigging", package = "parlayapiR")
```

## The Odds API compatibility

`pa_odds()` uses nested event, bookmaker, market and outcome objects and
accepts familiar filters such as regions, markets and bookmakers. Check
the actual returned R structures, supported parameters, event identities
and odds formats when migrating an existing client. Similar JSON shapes
do not guarantee unchanged parsing or equivalent coverage.

## Notes for modelers

- `pa_devig()` implements the multiplicative, additive, and power
  methods and returns the overround as an attribute. For a broader set
  of devigging methods (Shin, odds ratio, and others), see the
  `implied` package on CRAN; the two compose fine since `pa_devig()`
  accepts raw probabilities too.
- `pa_kelly()` matches the semantics of the keyless
  `/v1/calc/kelly` endpoint, including clamping negative-edge stakes
  to zero.
- WebSocket streaming exists on the API (Business tier and up) but is
  not wrapped here; this package is deliberately plain HTTP.

## Private data use

Use your own account and API key for personal analysis or internal tools.
The package's code license does not grant rights to publicly display odds,
share a data feed or redistribute API data. Sandbox examples are synthetic;
inspect actual coverage and source timestamps when working with your key.

## License

MIT. R packages are often GPL-licensed by tradition, but MIT is fully
CRAN-compatible (via the standard `MIT + file LICENSE` template) and
matches the rest of the ParlayAPI SDK family.

---

Part of the [ParlayAPI](https://parlay-api.com) ecosystem: a sports odds API with a free tier of 1,000 credits per month, no card required. Explore all the tools at [github.com/JacobiusMakes](https://github.com/JacobiusMakes).
