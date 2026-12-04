# Rebuild what was known at a decision time in base R

At 14:00:04, an analyst records the home team's price as **1.90**. The archive later shows a **2.10** update stamped 14:00:03. Was 1.90 a mistake? Check when the update arrived. The analyst received it at 14:00:06, two seconds after the decision. Giving the analyst 2.10 in a backtest introduces look-ahead bias.

[Try the six decision times in your browser][interactive]. The interactive version loads R and Shiny in your browser and uses the six fictional messages below. For the offline version, download [replay.R](replay.R) and run `Rscript replay.R` with base R.

| Selection | Source updated (UTC) | Received (UTC) | Decimal price |
|---|---|---|---:|
| Home | 14:00:01 | 14:00:02 | 1.90 |
| Away | 14:00:02 | 14:00:03 | 1.80 |
| Home | 14:00:03 | 14:00:06 | 2.10 |
| Home | 14:00:02 | 14:00:07 | 1.85 |
| Home | 14:00:08 | 14:00:09 | Withdrawn |
| Home | 14:00:10 | 14:00:11 | 1.97 |

Each selection here belongs to the same fictional event, bookmaker, period and moneyline market. In a real log, identify that entire stream before comparing records. Both clocks in this example share a UTC time base. The receipt timestamp records when the observation became available to this analyst.

For a worked example with two games between the same teams, try [choosing the right fixture for a two-sided report](../fixture-report/README.md). An editor has several away prices in hand and must decide which one belongs in the report.

To follow new exercises and changes to the tools behind them, [import the sports data reading list](https://jacobiusmakes.github.io/parlayapi-notebooks/sports-data-reading-desk/) or subscribe to [Field Notes alone](https://jacobiusmakes.github.io/parlayapi-notebooks/field-notes.atom.xml).

## Replay a CSV from your own system

[Download the local replay kit](https://github.com/JacobiusMakes/parlayapiR/releases/download/decision-log-kit-v1.2/decision-log-kit.zip). Extract it, open a terminal in the extracted directory and run this command. It uses base R and reads only the local file.

```sh
Rscript replay-log.R example-log.csv 2026-10-01T14:00:06.049Z
```

In this fictional final, North’s last known Owls price is **1.90**. Move the cutoff forward one millisecond to `14:00:06.050Z` on the same date and the delayed **2.10** becomes available. South still has its own **1.95** observation. Redirect stdout to a CSV to save the snapshot.

[See the file format and output states](log-guide.md). For your own log, use the nine columns in [example-log.csv](example-log.csv). Keep event ID, bookmaker, market, period and selection separate. Use `h2h`, decimal prices, and UTC source and receipt timestamps ending in `Z` with up to three fractional digits. Leave the price blank on a withdrawal. The output includes only selections observed by the cutoff. A withdrawn or conflicting selection has an empty price. Receipt times must come from your collector. A file containing only final prices cannot establish arrival history.

## Watch two plausible shortcuts fail

Save the script, start R in that directory, and run these lines. Filtering on source time alone makes the delayed update visible too early.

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

[interactive]: https://shinylive.io/r/app/#code=NobwRAdghgtgpmAXGKAHVA6ASmANGAYwHsIAXOMpMAGwEsAjAJykYE8AKAZwAtaJWAlAB0InIgFdGBOOyFhGcVNSitsc3AAJqRAlGoaAvBoAqWAKoBRYRBHaA5hoA8AWg1wAHrCVwA%2BvfbW4rROrgBm1EEAJgAKUHYyIhoapHGcACQwUHxcpKzUcIYacpnuzgDutJGk3IgALAAcCjAA3JmMdnyIAExNGlDipETNqFCRkXx2iAAMGgCMTeqJSRrcs7JgAOq8BNwaAI7iROQro32MjLQAbnCRAPxyArhLSajrWIrKrH0aobQEpLQSHoVkR4M5yLANDASHA8nw4BgNABZIjXZLcAqROAEWicQEQZK0eDJIgaThwAplba7VAXaTogpQaDUVicUgnSIaBTSK43DAPJ4E5bMcZEABCA0GonW5OIEEi6iKYAAItjcfjCcT2GZjABhYR4Z7LY0mpI7Ih-OCcQrk0gAOVgVvYBHYU00tU0ADZNAB2TQATk0s1mjyNpvDEcjLygbLgU3Ws1q0ymiEVLrkUymioztWzYCmnrzUx9Rf9eeDDwEoaFUZN5Py-xuhQ9Gj4dAgBSMpks1eN3C67AABixaFBnHRroPCnJUEQ6ORFeR3KQAPIDVADdZMzhlOCMRVt%2BGFbtWXvLV5L1frzdyDxKJlQAEkA8QdudkzmU%2BCvsAZnWSKtTg4itLlsTgXlOXoL5qkxNU8RITU4AFI0UnofI11IDdSC3c4rj0TgHiWaxrHJRhrkYEIfnECB-nxdg%2BCwzQJEwgZNHJTh4IgAQNBAJYCAGIhQlCSiFCgWjrnYDwvHyHw2RYbDuIAaj6TgMD4ch4kYeiICwtJZRISIqyWBROHEah2RcUCxIBCSDiOXxH3YexNDkbhQSQvANH4wYhICIyhWY3Tt13CjLIUeU92MDxsN4msuREq0zIUo1aGE9hGD0lJjgMIw5Ds8gFTAbiFFISQIC4Wl1NCdYAAl3I0SrpEQDQAFIMC6UJFQyxq4H841Uo0dLMsfTtcrACpqkiZgyhsIrQNKxhyrkOriXyylaEm6bZusY05DtUk3NWw5jm5cDrkKpYAF8do0QKBjSO9lGgJ8CTCigsUYKLl3YWLjR3Dadm03T9Plb8TQzORpzAYwMS0IgHDlFI%2BGtZRyAotbVI0faOw5M4LnOjQqQodFcQ0LEcU4wmYyhUYEUWOKkjkXMwChmGCi6DBZhmcRUEiEaqetAhRIKvp2UTZNph-REAEl2RYfGQNIMpSRByJrSgUI0ZJ61yfVEh%2BUNBmlULFmxrZjQOa5jQeb5455d5a0pP%2BFlRYZLyBKEvp5Vba0ICIMo3DoDo0Lpw3TTkEtTaVABBMm4E%2BJtZgweoAFYoUA4CNAAK3ENk8YgmXSGtMRJHpG3%2BdJucPvRJk3ct7neZGg2wd2sAyyjuRzZLqR1s2uAA5g-ZjoRDRdXl1gJgtzmZlCIhGDKFhOWVszOT4a4yC9vpLiyZQQ4aulQ5b5Y5ArDvodh7v6VxUymygDQOwDta%2Bk1vc3Ym7gpqgBfqANo0buupYd1SBpHttvag1o3oRU%2BlAEOP0jSMH9hA1w9hgD2DSKdCCTgjDeUEtVR4GgAC6RpbZQAwKEZg8B2AAGV47YheoUBBZR0hslEjAI%2BtYzCNxFkYWejBMjYUYekcuBUXJgBajVRALUkSSKoYuAAXlDHUupkJG0jO8HkBMeFz34elRB6CwIQVEeIyR0iWqyM8qQBRY0lEqNrMaKhWV3yCOGuQTQ0QD4ML0T1f%2BmhxgdCLoULomhoBQ0ACgEhEICXREDwPgrBo7oHYEENie5yLWDwGAXIqAEDIEvGAS6uBwDQHgFQBQ95VA4HwIjCgpAqAAGINCxxYXASElRqmpVoCBGEPxaDLkkHATQ9AiBEAANaZGGXuTQbRxmkE0Fki4RBORMk5PWOh%2BJ%2BQQHqdHag%2BgiD0FItvF61o%2BDazcJ4GA3gzgFDXtUvkJgiQgRYAUJR6ypLnJknJRgFkwjUVoiQAIKkMDRBXFQ6WAANf46wuhTC6J6ZwXNnBTFmHMJMmZkzyMUXqCJIhXneD8PDSioQfkvX%2Bb9ZIMxLI4veSkT5AQlgkLIRQhIcUmmQmwesQ6HlRFfxUHmDlvL3L8vgIKjyZ4kjCKbEYUgMxlIulmJoIJGgfzys0PUIMUxRWgQ0RKslGgZXsAVUqjQ3oNB%2Bg0IGOYIYj5yWyl5dYa1CqiPtXmJ1nk8rDwdUqd%2Bn8ZrOvdbY88Hi2VJ39G6OYydQ31yDMnFOmg7TRx8KJagPgo3%2Bh9BqlhExODR04AAMWsnPa0Rgc3RwADJUIsEREQUSbAQDWj4R8BKiV0WcmSUgrDNA4KEtxUlbIiCoFSn7bCuIMD0vIY6Jy8MNURj0NQZ0Mo23NJgHmcVHq5AYPOnma1nKlQ9QeK1PgLV76Ok4BOuwVZ2HhmHTsFg1k9w5FYfg-IEA7DVHvYu7iOU5gls0AAQmHdAN9sB8EQDkderSLKYBTsvRADEFwi7Og9qEURQKQXgtIAKLQFAX3cAQz5UIH6jCzG-T7MhfANoyE7fhi9po%2BCwY2ietBK7kPArBf8DDtG9z0dPforVkRmOobY0VajJoZ30VUr8CA5HuMrvPX0bZYnSOSfINx9dNxz1hnDKJtBqnOQAD4jCMa4Wp39TJWBxu4xBqDppRMgbAxZhdQH8Fafhi4goLUD22rdfZVd40Nofy2pWYT-VVIQHEPAOk3HvE3XtZRNBW7DBjRdUsXt-bQiDvYKJ4dEmpNoJ6sAe1BDuIADI4Z2DSHlgrGhdNzCsyJ%2BT-6oCRYPsAH9BWqzWCWMMv2M1Yvw1QS5iDCXW2sI0CV7TBiCaOGwYhzQviEGoEKMWstFgiFChMklSio7GWAZgDaBzbD3Z4cKJRtijiobUXJBQemdjawrsKDGQFLG0PsDjQm5pSamIXA6ASMasxU1TARbMQH6LrGYqExpm7xoeqFFe4m5Nw3M3Zrzf8Ati3S3lpugNdgP6ICMPYF1-2XFipwAWuVdb5kOtrcSuZNId3LIlHx91iAtOjOGSWKjK0XyNAE5msAHnzO7ufvJ8ApjGg5t9rR8t1bSQt1IOtpJg4MgOdsmAOmMAW68y7qKoVpYWPcf%2BxyCNTg3FqtEe7fA6nwD4uWTkHKcIfx0NgAt6T9Klv-7GUt65yisvXMe9MjT6Hlkfe7qp-79DkSRAiCx5wVkGAIBjsoQRjQUwS3m6FPYSilLfD%2BBuqUz4sW0BKA4C6UNLZjWmvNcGfBhKaLEuNzxI0dbHIttcgKzyWfZLUoUrqsk-8bqVTIOwSIRAMC6Hk4wegfA%2BOgTKfgxhcfj2S4x1WkQ6TMnZIydFPJBCgA

[capture-browser]: https://webr.r-wasm.org/latest/#code=eJyVVmtv2zYU%2FSuMVhcyoNhJh30x6gHZ0GEbshTIY8AWBQIt0RVniVRJKrbb5r%2FvXj5kSTGSLR8ciTy8j3PPvdT910jQmkWLKKeNaRU7bRR75Gw7u46SqKGmhK15KWs237JV1mqm5seQhu0MIAGjFgsutKFVFafRP1qKihuWRtNUpOI7ciNblTNiSq7JmleMcEGuE3hngqhWEC1oo0tpyPtT4v1kYkUz7yueztDKbckIGN4TwcxWqg1R7HPLtEFrYIqwHa0bNA5OpLJLTbuqeA4%2BH9kpe2TCkBB%2BKo44Qv%2FrVuSGSxFPyddUEMLXJD5BT1yxKyBNNzRngyQTApvMQGBLcnt992HqTxKijWwA%2BptjhoQjZMUgQIapCy4%2BuUhDXMgZIU%2F4s5LFHkMyrG6Qthh%2FgHLwk0YztObRUszYjpu4BfNiE%2BO5qd0Av6bVaKM1vNKLRSG3opK0mFl7aVQa0%2BjFfN5QVdH9KW34LJf1%2FPF8btR%2BvqJ6w8wKYkeW5rIoNKTrcnvxDyNISC0LZmPdrjqWAkdoRLGcQWWKrDW5pV6qmpr4Zq9nhtcsniZwdvLX6aQ%2BnRS3k18Xkz8Wk4833%2F%2BN1swXa%2Fru9mdPgi0UL6DIPKdV7FJPyNkl1MMXAhUUGCBrChQUMysrp41ctvAL8mnFRgAsFGMlqSowwFDAxWKtZP37zcer2GWqOSiPr%2Fd%2FstyA9Jbkl4vLG5ekL2wGyUpVxNZWMkgdYE%2FYJ0PkQIvHTjmRCcTZ7fv7NLJ5aLAAyhasSKOHBwS55SPIABhx16F0I5XJNmyPQKzGUBHAD%2Fn2LejhhOtZxbWJnW3csmuihamA80aHnfEp0dZM8TwW9kzFxCdT4svJkpxfBjNrLoB6hwmHBUI8vudVkB%2FJD%2BMu%2FLBroDqssO129dNFqAzZclMSKgYiAB3mJfYmB96oUnQ%2F6Eyb5kC%2By0FxEjKqBOyLxAtp6f6Hsq%2B50iarpWB76F6WfW4ljIh%2B9cN49BlpKBFVGQ7fAWzXZYzlBMbykioKKSvcevs2EAUvS0ssLFn2qd8XX%2FBEbBSvtxrWoE47wioNdF1knbGsYwGnrKMdR3CI8o3N7k0oRy%2BkoUC8PjrR2cX%2FJropXAE74w3bTulxcjDEbQNMHc4wWtsWyOOjYLztMgTZM8lxi3RL9wfQdMA20MgLmxQV%2B6uL2Dq07%2Fbp%2FvwBaXfP7x76KVgeV1JukMbOFy7UdMOU7dKOyBGViLJOXAT9qHELDXkmpwPavNeaKqAW%2FQa0Wxn7HHl1oHEF3WrPJRavfFeOKtY5l9ApwDp6Pxz1i88DGIXgcc8su0qPNeHR6AAnUU8X7q%2BB8WObrge0a2FCDmKwHiZcTLyqukHnxpg92B9lfiGMs%2FEF2ptuh6N0pcPbe3J%2BdvY8Tzdb4oIaOlsryMrpNOM4YniRkE5BduQMxJB4xu0dakv0yrUeauUUnBBqU6Uic8wtHYOvGHE%2Bs7aBmGFQKrqFg%2F0yHWRQUR2AriFftozpvWA3ZP8%2FrSr42pNCs2w06rtRN7iQe4J6Co%2F%2B4ambmVd3l5d%2B8L%2F61YvfqAZuLrys%2FBUe7pMFfgJ1YYwuG2y7NHUfh1AWYeKjd8zhXgFc9PTwL8B787g%3D&jz
