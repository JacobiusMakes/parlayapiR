# Prevent accidental many-to-many joins in R with synthetic sports odds

**Every event, team, bookmaker, and price below is synthetic.** This tutorial runs offline with base R. It needs no API key, package installation, or downloaded dataset.

A join can succeed technically and still create comparisons that make no sense. Imagine two bookmakers quoting the Harbor Owls at both -3.5 and -4.5 points. Joining on the team name produces four combinations. Two pair different handicaps. A later calculation that selects the highest price can then present an attractive number for the wrong selection.

This is a data identity problem before it is a calculation problem. The same mistake appears when joining product variants, laboratory measurements, or repeated survey responses using an incomplete identifier.

[Try the join with real NFL results](../nfl-kicker-joins/README.md). A join that starts with recorded PAT attempts drops 49 team-games from the 2025 regular season. The downloadable RStudio project includes both input tables.

## Reproduce the mistake

Save [odds_join.R](odds_join.R) and [test_odds_join.R](test_odds_join.R) together. Run:

```sh
Rscript odds_join.R
Rscript test_odds_join.R
```

Or explore the example interactively:

```r
source("odds_join.R")
q <- synthetic_quotes()

bad <- merge(q$left, q$right, by = "team_name")
bad[c("team_name", "line.x", "line.y")]
```

Both inputs contain two rows for the same display name, so this join produces four rows. Compare `line.x` with `line.y`: two combinations disagree. The row count grew because the key was duplicated on both sides. Nothing in `merge()` knows whether that multiplication was intended.

Do not repair this by taking the first row or calling `unique()` afterward. Neither operation establishes which two selections describe the same thing.

## Define the comparison before joining

For this deliberately narrow point-spread example, the key is:

```r
SPREAD_KEY <- c("event_id", "market", "period", "outcome_id", "line")
```

Each component earns its place. The event distinguishes repeat meetings. The market distinguishes a point spread from a set handicap. The period distinguishes a full match from its first period. The outcome identifies the selected competitor. The signed line distinguishes -3.5 from -4.5, and -3.5 from +3.5.

These identifiers must already refer to the same entities across the two inputs. Source-local event IDs cannot simply be assumed equivalent. Entity resolution is a separate prerequisite, not something a stricter join magically supplies.

Bookmaker identifies the input snapshot rather than the cross-book match key. The helper therefore accepts one book on each side and rejects mixing books within an input.

```r
good <- join_spread_quotes(q$left, q$right)
good[c("line", "decimal_price_left", "decimal_price_right")]
```

The two matching handicaps now produce two rows. The synthetic -3.5 selection pairs 1.91 with 1.95; the -4.5 selection pairs 2.08 with 2.12. Changing a display name does not break the match because display names are not keys.

Matching the selection is the first step. For a moneyline example using source and receipt times, [compare two bookmakers at one decision time](../point-in-time/compare-books.md). A delayed price changes which book offered the higher recorded quote a millisecond later.

## Make ambiguity an error

`validate_spread_quotes()` rejects missing identifiers, missing or nonfinite spread lines, invalid decimal prices, and repeated complete keys. Even two duplicate rows with identical prices fail: silently choosing one would conceal an upstream snapshot problem.

This matters because R can match missing join values. Two unknown handicaps are not evidence of the same selection. Reject them before joining. Other market families need their own rules; this helper intentionally rejects anything other than `point_spread`.

There is also a subtle numeric issue: multi-column joins can construct character keys internally. The script encodes finite handicap values as exact hexadecimal floating-point text for matching, then restores the original numeric line. It does not round near-equal lines into equality. Normalize externally only when a documented source contract justifies it.

## Keep the boundary visible

The accompanying tests exercise duplicate keys, opposite signs, nearly equal lines, missing values, different events, different outcomes, and mismatched periods. An inner join omits unmatched selections; an empty result means no exact matches, not that either book has no quotes. Monitor unmatched rows separately when adapting this pattern to a pipeline.

Correct identity establishes comparability only. It does not establish quote availability, recency, execution, or profitability. This example makes no timing claims and carries no real sportsbook data.

## Try the pattern on your own project

If you are building a sports model or an internal odds tool, start with one
league, two books and one market. Check that the response contains the exact
events, periods, outcomes and lines you need before choosing a paid plan.

1. [Plan your request schedule](https://parlay-api.com/tools/api-workload?utm_source=parlayapir&utm_medium=tutorial&utm_campaign=quote_joins_20260917&utm_content=estimate_usage)
   before adding polling. Count the required endpoints and pages, active time,
   refresh interval and active days. The free browser planner needs no account
   or key. Leave credit cost unknown until the request's unit cost is verified.
2. [Create your own ParlayAPI account](https://parlay-api.com/signup?utm_source=parlayapir&utm_medium=tutorial&utm_campaign=quote_joins_20260917&utm_content=start_private)
   when you are ready for a private evaluation. Follow the
   [R client's account quickstart](../../README.md#going-live) and keep your key
   in your own environment. Confirm exact returned records before relying on
   historical dates or expanding the requested scope.
3. Read the [current plans](https://parlay-api.com/pricing?utm_source=parlayapir&utm_medium=tutorial&utm_campaign=quote_joins_20260917&utm_content=plans)
   and documentation for current entitlement, allowances and request-cost rules.
   A teaching exercise does not establish those account terms.

Want help checking the fit? Email [support@parlay-api.com](mailto:support@parlay-api.com?subject=R%20tutorial%20project%20fit%20%5Bquote_joins_20260917%5D)
with your league, books, markets, pregame or live requirement, and intended
polling interval. For historical work, include the dates and sampling interval
you need. A sanitized example response helps; leave out your API key. We can
check a concrete request and help estimate the credits it would use.

Written and reviewed with AI assistance by the ParlayAPI team. Private research
must use your own credentials and applicable account permissions. This tutorial
grants no permission to redistribute API data publicly.
