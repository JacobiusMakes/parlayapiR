# parlayapiR 0.1.9

- `pa_odds()` and `pa_props()` say when a request returns nothing, and `pa_props()` says when more rows are available on the next page.
- The package's author and maintainer is listed as ParlayAPI with the public support address.
- Help corrected: sandbox odds follow `odds_format`; an empty archive lookup costs nothing; the Free plan looks back 48 hours. Archive examples use yesterday's date.

# parlayapiR 0.1.8

- The line-shopping article now runs offline on a packaged basketball fixture. It matches the event, market and outcome before comparing two books, and explicitly requests American prices in the optional account example.

# parlayapiR 0.1.7

- The package listing and help distinguish keyless fictional examples from archive requests. The two archive functions explain when sandbox mode stops a request.

# parlayapiR 0.1.6

- Registry and Git source installs now include help for every exported function. Open `?pa_odds` for the current-board arguments or `?pa_historical` for the archive's game-date and credit rules.

# parlayapiR 0.1.5

- The package metadata links to the R function reference and the Community registry record, where you can check the version and available builds.

# parlayapiR 0.1.4

- Installed help for `pa_historical()` now explains how to choose the UTC game date, check coverage and interpret an empty response. Intraday replay requires a separate record of when quotes arrived.

# parlayapiR 0.1.3

- Added `pa_hold()` to measure overround in a complete market using decimal prices, American prices or implied probabilities.

# parlayapiR 0.1.2

- Use short league names in sport-scoped requests. For example, `pa_odds("nba", sandbox = TRUE)` retrieves the fictional NBA board. Full sport keys remain available.

# parlayapiR 0.1.1

- Retrieve event scores and completion flags with `pa_scores()`. A keyless example returns fictional NBA events.

# parlayapiR 0.1.0

Initial release.

- Request functions: `pa_sports()`, `pa_odds()`, `pa_props()`,
  `pa_historical()`, `pa_closing_odds()`.
- Local math: `pa_devig()` (multiplicative, additive, power),
  `pa_kelly()`, and odds conversion helpers.
- `pa_auth()` / `PARLAY_API_KEY` authentication and a keyless
  `pa_sandbox()` mode.
- Vignette: "Line shopping and devigging in R".
