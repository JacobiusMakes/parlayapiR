# Compare two moneyline decisions with base R

Extract the ZIP to a directory. From that directory, write a report to a new file:

```sh
Rscript change-report.R example-log.csv 2026-10-01T14:00:06.049Z 2026-10-01T14:00:06.050Z > comparison.html
```

Open `comparison.html` in your browser. North’s Harbor Owls quote changes from 1.90 to 2.10. North’s Valley Foxes quote and South’s Harbor Owls quote keep their earlier prices. Set the second cutoff to `2026-10-01T14:00:09Z` to see North’s withdrawal. All observations in the supplied CSV are fictional.

For your own report, replace the CSV filename and both UTC cutoffs. Use the nine columns in `example-log.csv`. The five identity fields are event_id, book, market (h2h), period and selection. Supply updated_utc and received_utc as UTC timestamps ending in Z with up to three fractional digits. Receipt must be at or after the source update. For state quoted, decimal_price must exceed 1. For withdrawn, leave decimal_price empty. The two cutoffs must be in increasing order. No R packages, network requests or API key are required. Use a new output filename each time you want to keep a previous report.

The report includes event IDs, books, markets, periods, selections, source timestamps, states and prices from your file. Anyone you give the HTML to can read those values. Only selections observed by the second cutoff are shown. A later message with an older source update cannot roll a price back. Conflicting observations with the same latest update have an unknown price. The comparison describes the two endpoints; a selection may change and revert in between.

To check the supplied example and the other cases, run `Rscript test_change_report.R` from the extracted directory.
