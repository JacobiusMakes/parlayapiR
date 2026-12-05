# Which book had the higher recorded price when the decision was made?

North and South both quoted the Harbor Owls to win a fictional basketball final. At 14:00:06.049 UTC, South’s 1.95 was higher than North’s 1.90. A millisecond later the analyst received North’s 2.10. Both prices met the analyst’s six-second source-age limit at those cutoffs.

[Download the two-book replay kit](https://github.com/JacobiusMakes/parlayapiR/releases/download/two-book-replay-v1/two-book-replay.zip). Extract the ZIP, open a terminal in the extracted directory and run the following command with base R. It reads the included CSV locally.

```sh
Rscript compare-books.R example-log.csv 2026-10-01T14:00:06.049Z 6000 fictional-final game "Harbor Owls" north south
```

Change the cutoff to `2026-10-01T14:00:06.050Z` and run it again. The result contains one CSV row per requested book. Each row names the event, market, period and selection. It also gives the source timestamp chosen from messages received by the cutoff, its age, and the comparison result.

| Decision time (UTC) | Maximum source age | North | South | Higher recorded price |
| --- | ---: | --- | --- | --- |
| 14:00:06.049 | 6,000 ms | 1.90 | 1.95 | South |
| 14:00:06.050 | 6,000 ms | 2.10 | 1.95 | North |
| 14:00:06.050 | 3,049 ms | Stale at 3,050 ms | 1.95 | Unavailable |
| 14:00:09.000 | 6,000 ms | Withdrawn | 1.95 | Unavailable |

[Download the eight output rows as CSV](https://github.com/JacobiusMakes/parlayapiR/releases/download/two-book-replay-v1/worked-cutoffs.csv) to inspect both books at all four settings in a spreadsheet.

The cutoff admits messages the collector received at or before that instant. Source age is the cutoff time minus the selected message’s source update time. A source age exactly at the limit qualifies. If the log has a withdrawal, conflicting messages, an over-age quote or no observation for either book, both comparison fields say `unavailable`. Equal eligible prices produce `tied`.

## Use your own two-book log

Supply the [nine-column moneyline CSV](log-guide.md#supply-your-observations) with timestamps from comparable UTC clocks. Replace the event, period, team and two book identifiers with the exact values in your log. A repeat meeting or another period has a separate identity. Choose an age limit for your use case. This exercise describes quotes visible in the recorded observations. Confirm settlement rules and actual availability separately before treating prices as interchangeable.

Run `Rscript test_compare_books.R` from the extracted directory to check the cutoff and source-age boundaries, duplicate-timestamp conflict, withdrawal, tie and separate scopes.

The maintainer’s [NBA preview](https://parlay-api.com/try?utm_source=github&utm_medium=r_tutorial&utm_campaign=decision_log_replay&utm_content=two_book_cutoff) lets you inspect a small current sample without a key. To replay a real decision you also need a history of when your collector received each observation.

### Bring one NBA snapshot from Python

[Record one public NBA preview and its receipt time](https://github.com/JacobiusMakes/parlay-api-python/blob/nba-csv-report-v1.2/examples/nba-csv-report/README.md#record-a-board-for-a-deadline-replay) if your collector runs in Python. The report lists the event and bookmaker IDs. Once you select the same team at two books, the Python converter writes the nine columns used by this R example. Keep its `nba_preview_unspecified` period when choosing the replay scope.

A single capture lets you ask which price your collector had **by that receipt time**. Observing a change over time takes additional captures. Use your own source-age limit and inspect each book’s market timestamp.
