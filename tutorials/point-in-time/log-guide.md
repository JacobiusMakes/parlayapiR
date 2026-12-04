# Replay your own odds log in R

What could your system have reported at the instant you made a decision? This kit uses base R to rebuild a moneyline snapshot from a local CSV. Replaying a file makes no network requests. The supplied CSV is fictional. The optional capture below makes one public request when you call it.

Extract the files together. In that directory, run:

```sh
Rscript replay-log.R example-log.csv 2026-10-01T14:00:06.049Z
Rscript replay-log.R example-log.csv 2026-10-01T14:00:06.050Z
```

Compare North’s Harbor Owls row. Advancing one millisecond admits the delayed update, moving the known decimal price from 1.90 to 2.10. South’s 1.95 observation belongs to a separate bookmaker. At 14:00:09Z North’s Owls row says `withdrawn` and its price is empty.

## Supply your observations

Use the exact column names in `example-log.csv`. Column order can vary. The following groups explain what each field identifies.

| Columns | Content |
| --- | --- |
| `event_id`, `book`, `market`, `period`, `selection` | Stable identifiers for one selection. This exercise supports `h2h`. Separate game and period markets even if the teams have the same names. |
| `updated_utc` | The source update timestamp for that selection or market. |
| `received_utc` | When your system observed the update. Use a comparable UTC clock. |
| `state`, `decimal_price` | Use `quoted` with a decimal price greater than 1, or `withdrawn` with an empty field for a recorded withdrawal. A selection missing from a partial response does not establish withdrawal. |

Use UTC timestamps with a literal `Z` and up to three fractional digits. Keep your original log. An observation missing a source or receipt clock cannot be used to establish a replay price. A single API snapshot gives you one observation window.

```sh
Rscript replay-log.R observations.csv 2026-10-01T14:00:06.050Z > snapshot.csv
```

Each output row belongs to one selection observed by the cutoff. A header alone means no selections in the supplied log had been received by then. If two eligible observations disagree at the winning source timestamp, the row says `conflict` and the price is empty. An invalid input exits with an error. Check the exit status before using an output file.

## Start with one NBA preview

For one public sample, install `jsonlite` and run the following from the extracted folder. The capture makes one request and records your local UTC time when the response finishes downloading.

```r
source("capture-preview.R")
source("replay.R")
source("replay-log.R")
snapshot <- capture_nba_preview()
row <- preview_log_row(first_moneyline_quote(snapshot))
local_log <- tempfile(fileext = ".csv")
write.csv(row, local_log, row.names = FALSE)
before <- utc_text(parse_utc(row$received_utc) - 0.001)
replay_file(local_log, before)           # zero rows
replay_file(local_log, row$received_utc) # one quoted selection
```

If the first identifiable priced selection has no usable market timestamp, keep the raw observation for inspection. The adapter needs that timestamp and its receipt, both in the CSV time format above. The separate bookmaker timestamp cannot substitute for the market timestamp. Rows use `nba_preview_unspecified` as their scope because the preview does not identify a period or settlement rule.

To see which fields a public request returns, [inspect one NBA preview](https://parlay-api.com/v1/try/basketball_nba/odds). For an account-backed capture in your own project, [get a ParlayAPI key](https://parlay-api.com/signup?utm_source=github&utm_medium=r_tutorial&utm_campaign=decision_log_replay&utm_content=csv_kit).
