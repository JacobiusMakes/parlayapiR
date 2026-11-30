# Which game does this price belong to?

North Dock plays East Bank twice in a week. At 18:55 UTC on October 3, an editor needs both sides of that evening’s basketball game from Pier Desk. Three away prices are already on the desk. One belongs to next week’s game, one to a different bookmaker, and one to the first half. Can the editor publish a complete comparison?

[Download the offline exercise][download] and unzip it. From the extracted folder, run the command below with base R. The fixtures, bookmaker names and observations are invented.

```sh
Rscript tutorials/fixture-report/run.R
```

## Choose the fixture before inspecting prices

The editable [scope card](scope.csv) records the editor’s request. Match these fields against the [fixture catalogue](fixtures.csv) before opening the [observation log](observations.csv).

| Required field | Editor’s entry |
| --- | --- |
| Competition | Harbour League |
| Home and away | North Dock at home, East Bank away |
| Scheduled start | October 3, 2026 at 19:00 UTC |
| Book and market | Pier Desk, two-way moneyline |
| Period | Full game including overtime |
| Evidence deadline | Received by October 3 at 18:55:00 UTC |
| Acceptance condition | Both home and away have a quoted decimal price for that fixture, book, market and period at the deadline |

Both fixtures match the team names. Only **HL-103** matches the required start. Try clearing `start_utc` in a copy of the card. The script asks for the missing start and stops before reporting a price.

## Decide what the editor can publish

The report writes one CSV row per side. Each row carries the requested scope, selected fixture ID, state, source update time, decimal price and pair status. An empty price cell means the price is unknown at that cutoff.

| Cutoff (UTC) | Home | Away | Pair | Editorial decision |
| --- | ---: | --- | --- | --- |
| 18:55:00 | 1.91 | Unknown · unseen | Incomplete | Report the home observation. Hold the two-sided comparison. |
| 18:55:06 | 1.91 | 2.02 | Complete | Publish both with the fixture, book and deadline. |
| 18:55:10 | 1.91 | Unknown · withdrawn | Incomplete | Record the withdrawal and leave the current away price blank. |

The away quote carries a source time of 18:54:59 but arrives at 18:55:06. Inspect the [replay rules][replay] for late messages and ties. Here “complete” describes the two quoted sides under those rules. The exercise sets no maximum quote age.

To rerun a deadline, copy `scope.csv` to `my-scope.csv`, edit `cutoff_utc`, and pass its path. Redirect the output to keep a report for the editor.

```sh
Rscript tutorials/fixture-report/run.R my-scope.csv > report.csv
```

For your own two-way example, pass three paths in this order. Keep the sample headers and UTC timestamp format. Use stable fixture IDs in both data files. A withdrawal has an empty price. When the latest source timestamp has conflicting observations, the affected side is marked `conflict` and the pair is incomplete.

```sh
Rscript tutorials/fixture-report/run.R my-scope.csv my-fixtures.csv my-observations.csv
```

ParlayAPI maintains this exercise. For a live-feed evaluation, take the fixture ID, market, period and missing side into the [evaluation lab][lab] and record the exact evidence your own report needs.

[download]: https://github.com/JacobiusMakes/parlayapiR/releases/download/fixture-report-v1/fixture-report-v1.zip
[replay]: https://github.com/JacobiusMakes/parlayapiR/tree/main/tutorials/point-in-time
[lab]: https://parlay-api.com/tools/evaluation-lab?utm_source=github&utm_medium=r_tutorial&utm_campaign=fixture_report
