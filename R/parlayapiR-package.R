#' parlayapiR: Client for the ParlayAPI Sports Odds API
#'
#' Query real-time and historical sports betting odds from
#' [ParlayAPI](https://parlay-api.com). The package mirrors the core of
#' the official Python SDK (`pip install parlay-api`):
#'
#' * [pa_sports()] lists available sports.
#' * [pa_odds()] fetches game odds (moneyline, spreads, totals) across
#'   sportsbooks, with bookmakers, markets and outcomes nested under each event.
#' * [pa_props()] fetches player props as a flat data frame of paired
#'   over/under quotes.
#' * [pa_historical()] and [pa_closing_odds()] retrieve game-date
#'   odds and closing lines.
#' * [pa_devig()] removes the bookmaker margin from a set of quoted
#'   prices by the multiplicative, additive, or power method.
#' * [pa_kelly()] sizes a bet with the Kelly criterion.
#'
#' Authentication uses the `PARLAY_API_KEY` environment variable or
#' [pa_auth()]. Use the keyless sandbox to explore fictional sports, odds,
#' scores and player props. Price calculations run locally. Historical odds
#' and closing lines require an API key and archive access.
#'
#' @importFrom stats uniroot
#' @keywords internal
"_PACKAGE"
