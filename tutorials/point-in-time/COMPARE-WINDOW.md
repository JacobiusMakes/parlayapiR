# When could both prices be compared?

In a fictional basketball final, compare North and South on the Harbor Owls to win. The CSV contains six observations. Five belong to this team and one belongs to its opponent.

Extract the ZIP, open a terminal in the extracted directory and run this command with base R.

```sh
Rscript compare-window.R example-log.csv 2026-10-01T14:00:00Z 2026-10-01T14:00:11Z 1000 4000 fictional-final game "Harbor Owls" north south > decisions.csv
```

Open the CSV after the command succeeds. Twelve rows represent decisions one second apart. With a four-second maximum source age, both books qualify at 14:00:05 and 14:00:07 UTC. South offers 1.95 against North's 1.90 at the first deadline. At the second, North's delayed 2.10 has arrived. The age limit is inclusive. Change 4000 to 2000 or 5000 to see how the eligible sample changes.

## Bring a local observation log

Use the nine named columns in [example-log.csv](example-log.csv). Keep the event, bookmaker, market, period and selection identifiers consistent. This tool compares decimal prices on the same moneyline selection. A quoted price must exceed 1. Record a withdrawal explicitly with an empty price. A selection missing from a partial response does not establish a withdrawal.

Use UTC timestamps ending in Z, with up to three fractional digits. Supply both the source update and the time your collector received each observation. The first cutoff is included. The final cutoff is included only if it falls on the grid. Each report supports up to 2,000 decisions.

Each row shows both books' states and the age of each known source update at that decision. A book can be unseen, stale, withdrawn, in conflict, or quoted. Both books must be quoted and within the age limit for a comparison. Equal eligible prices count as tied. The counts describe the chosen instants in your log. They do not measure continuous availability, fills or a provider's update latency.

Run `Rscript test_compare_window.R` in the project directory to check the included examples. The script reads local files. It needs no API account or additional R packages.
